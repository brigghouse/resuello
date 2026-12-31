import Nucleo
import SwiftUI
import UIKit

struct SesionVista: View {
    @Environment(Estado.self) private var estado
    @Environment(\.dismiss) private var cerrar
    @Environment(\.scenePhase) private var escena
    @Environment(\.accessibilityReduceMotion) private var quieto
    @State private var hecho = 0.0
    @State private var desde: Date?
    @State private var fin = false
    @State private var fase: Fase?
    @State private var vibracion = Vibracion()
    @State private var total = 1.0

    private var ritmo: Ritmo { estado.diario.ritmo }
    private func llevo(_ d: Date) -> Double {
        #if DEBUG
        // Para las capturas: la respiración parada en un instante.
        let a = ProcessInfo.processInfo.arguments
        if let i = a.firstIndex(of: "-instante"), i + 1 < a.count, let t = Double(a[i + 1]) { return t }
        #endif
        return min(hecho + (desde.map { max(d.timeIntervalSince($0), 0) } ?? 0), total)
    }

    var body: some View {
        ZStack {
            Color.arena.ignoresSafeArea()
            if fin { final } else { respirar }
        }
        .foregroundStyle(Color.tinta)
        .statusBarHidden(!fin)
        .persistentSystemOverlays(fin ? .automatic : .hidden)
        .onAppear {
            total = estado.segundos
            UIApplication.shared.isIdleTimerDisabled = true
            if estado.diario.vibrar { vibracion.encender() }
            seguir()
        }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false; vibracion.apagar() }
        .onChange(of: escena) { _, e in if e == .active { seguir() } else { parar() } }
    }

    private var respirar: some View {
        TimelineView(.animation(minimumInterval: quieto ? 0.25 : nil, paused: desde == nil)) { tl in
            let t = llevo(tl.date), i = Instante(t, ritmo)
            ZStack {
                // El mar sube al coger aire y baja al soltarlo. Con menos movimiento, solo cambia de tono.
                GeometryReader { g in
                    VStack(spacing: 0) {
                        Spacer(minLength: 0)
                        Color.mar.opacity(quieto ? 0.35 + 0.65 * i.aire : 1).frame(height: g.size.height * (quieto ? 1 : 0.12 + 0.8 * i.aire))
                    }
                }
                .ignoresSafeArea()
                VStack(spacing: 10) {
                    Spacer()
                    Text(frase(i.fase)).font(.system(.largeTitle, design: .rounded, weight: .bold)).multilineTextAlignment(.center)
                        .accessibilityIdentifier("sesion.fase").accessibilityAddTraits(.updatesFrequently)
                    Text(ayuda(i.fase)).font(.title3)
                    Spacer()
                    Text(resto(total - t)).font(.headline).monospacedDigit().accessibilityLabel("Quedan \(Int(total - t)) segundos")
                    Button { acabar(t) } label: { Text("Terminar").font(.headline).frame(minWidth: 140, minHeight: 48).contentShape(.rect) }.accessibilityIdentifier("sesion.terminar")
                }
                .padding(24)
            }
            .onChange(of: Marca(i), initial: true) { _, m in
                fase = m.fase
                if desde != nil, t < total { vibracion.marcar(m.fase, ritmo.dura(m.fase)) }
            }
            .onChange(of: t >= total) { _, ya in if ya { acabar(total) } }
        }
    }

    private var final: some View {
        VStack(alignment: .leading, spacing: 16) {
            Spacer()
            Text("Ya está").font(.system(.largeTitle, design: .rounded, weight: .bold)).accessibilityAddTraits(.isHeader).accessibilityIdentifier("sesion.fin")
            Text("Quédate un momento respirando normal antes de seguir.").font(.title3)
            Spacer()
            Button("Listo") { cerrar() }.buttonStyle(BotonLleno()).accessibilityIdentifier("sesion.listo")
        }
        .padding(24).frame(maxWidth: .infinity, alignment: .leading)
        .background { VStack(spacing: 0) { Spacer(); Color.mar.frame(height: 170) }.ignoresSafeArea() }
    }

    /// Cambia una vez por fase, también entre una respiración y la siguiente.
    private struct Marca: Equatable { let fase: Fase, vuelta: Int; init(_ i: Instante) { fase = i.fase; vuelta = i.vuelta } }

    private func seguir() { if !fin, desde == nil { desde = .now } }
    private func parar() { if desde != nil { hecho = llevo(.now); desde = nil } }
    private func acabar(_ t: Double) {
        guard !fin else { return }
        estado.apuntar(t); vibracion.apagar()
        UIApplication.shared.isIdleTimerDisabled = false
        if t >= 30 || t >= total { withAnimation(quieto ? nil : .easeOut(duration: 0.6)) { fin = true } } else { cerrar() }
    }
    private func frase(_ f: Fase) -> String { switch f { case .tomar: "Coge aire"; case .sorbo: "Un sorbo más"; case .soltar: "Suelta despacio" } }
    private func ayuda(_ f: Fase) -> String { f == .soltar ? "por la boca" : "por la nariz" }
    private func resto(_ s: Double) -> String { Duration.seconds(s.rounded(.up)).formatted(.time(pattern: .minuteSecond)) }
}
