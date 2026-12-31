import Nucleo
import SwiftUI
import UIKit

struct SesionVista: View {
    @Environment(Estado.self) private var estado
    @Environment(\.dismiss) private var cerrar
    @Environment(\.scenePhase) private var escena
    @Environment(\.accessibilityReduceMotion) private var quieto
    @State private var fin = false
    @State private var vibracion = Vibracion()
    @State private var reloj = Reloj(.normal, total: 1)

    private var ritmo: Ritmo { reloj.ritmo }
    private var total: Double { reloj.total }
    private func llevo(_ d: Date) -> Double {
        #if DEBUG
        // Para las capturas: la respiración parada en un instante.
        let a = ProcessInfo.processInfo.arguments
        if let i = a.firstIndex(of: "-instante"), i + 1 < a.count, let t = Double(a[i + 1]) { return t }
        #endif
        return reloj.respirado(d)
    }
    /// Segundos de la cuenta para empezar, o nada si ya se respira.
    private func previa(_ d: Date) -> Int? {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-instante") { return nil }
        #endif
        return reloj.falta(d).map { Int($0.rounded(.up)) }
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
            reloj = Reloj(estado.diario.ritmo, total: estado.segundos)
            UIApplication.shared.isIdleTimerDisabled = true
            if estado.diario.vibrar { vibracion.encender() }
            seguir()
        }
        // Si ya había acabado, la pantalla puede ser de otra sesión nueva: no se toca.
        .onDisappear { if !fin { UIApplication.shared.isIdleTimerDisabled = false }; vibracion.apagar() }
        .onChange(of: escena) { _, e in if e == .active { seguir() } else { parar() } }
    }

    private var respirar: some View {
        TimelineView(.animation(minimumInterval: quieto ? 0.25 : nil, paused: !reloj.enMarcha)) { tl in
            let t = llevo(tl.date), cuenta = previa(tl.date)
            // Un pelo antes del final, para que no asome la respiración siguiente.
            let i = Instante(min(t, total - 0.01), ritmo)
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
                    Text(cuenta == nil ? frase(i.fase) : "Suelta el aire").font(.system(.largeTitle, design: .rounded, weight: .bold)).multilineTextAlignment(.center)
                        .accessibilityIdentifier("sesion.fase").accessibilityAddTraits(.updatesFrequently)
                    Text(cuenta.map { "Empezamos en \($0)" } ?? ayuda(i.fase)).font(.title3).monospacedDigit().multilineTextAlignment(.center)
                    Spacer()
                    Text(resto(total - t)).font(.headline).monospacedDigit().accessibilityLabel("Queda " + Duration.seconds(Int(total - t)).formatted(.units(allowed: [.minutes, .seconds], width: .wide)))
                    Button { acabar(t) } label: { Text("Terminar").font(.headline).frame(minWidth: 140, minHeight: 48).contentShape(.rect) }.accessibilityIdentifier("sesion.terminar")
                }
                .padding(24)
            }
            .onChange(of: cuenta == nil ? Marca(i) : nil, initial: true) { _, m in
                guard let m, reloj.enMarcha, t < total else { return }
                vibracion.marcar(m.fase, ritmo.dura(m.fase)); decir(frase(m.fase))
            }
            .onChange(of: t >= total) { _, ya in if ya { acabar(total) } }
        }
    }

    private var final: some View {
        VStack(alignment: .leading, spacing: 16) {
            ViewThatFits(in: .vertical) { despedida; ScrollView { despedida } }.frame(maxHeight: .infinity)
            Button("Listo") { cerrar() }.buttonStyle(BotonLleno()).accessibilityIdentifier("sesion.listo")
        }
        .padding(24).frame(maxWidth: .infinity, alignment: .leading)
        .background { VStack(spacing: 0) { Spacer(); Color.mar.frame(height: 170) }.ignoresSafeArea() }
    }
    private var despedida: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Ya está").font(.system(.largeTitle, design: .rounded, weight: .bold)).accessibilityAddTraits(.isHeader).accessibilityIdentifier("sesion.fin")
            Text("Quédate un momento respirando normal antes de seguir.").font(.title3).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Cambia una vez por fase, también entre una respiración y la siguiente.
    private struct Marca: Equatable { let fase: Fase, vuelta: Int; init(_ i: Instante) { fase = i.fase; vuelta = i.vuelta } }

    private func seguir() { if !fin, !reloj.enMarcha { reloj.seguir(.now); decir("Suelta el aire") } }
    private func parar() { reloj.parar(.now); vibracion.callar() }
    /// Con VoiceOver, cada paso en voz alta: el texto cambia solo y si no, no se entera nadie.
    private func decir(_ x: String) {
        guard UIAccessibility.isVoiceOverRunning else { return }
        var t = AttributedString(x); t.accessibilitySpeechAnnouncementPriority = .high
        AccessibilityNotification.Announcement(t).post()
    }
    private func acabar(_ t: Double) {
        guard !fin else { return }
        estado.apuntar(t); vibracion.apagar()
        UIApplication.shared.isIdleTimerDisabled = false
        if t >= 30 || t >= total { estado.enElFinal = true; decir("Ya está"); withAnimation(quieto ? nil : .easeOut(duration: 0.6)) { fin = true } } else { cerrar() }
    }
    private func frase(_ f: Fase) -> String { switch f { case .tomar: "Coge aire"; case .sorbo: "Un sorbo más"; case .soltar: "Suelta despacio" } }
    private func ayuda(_ f: Fase) -> String { f == .soltar ? "por la boca" : "por la nariz" }
    private func resto(_ s: Double) -> String { Duration.seconds(s.rounded(.up)).formatted(.time(pattern: .minuteSecond)) }
}
