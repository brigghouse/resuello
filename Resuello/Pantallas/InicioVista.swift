import Nucleo
import SwiftUI

struct InicioVista: View {
    @Environment(Estado.self) private var estado
    @State private var ajustes = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Suelta el aire despacio").font(.largeTitle.weight(.bold)).accessibilityAddTraits(.isHeader)
                        Text("Coge aire, un sorbo más y suéltalo largo. Siéntate o túmbate.").font(.title3).foregroundStyle(Color.suave)
                    }
                    Picker("Minutos", selection: Binding(get: { estado.diario.minutos }, set: { m in estado.cambiar { $0.minutos = m } })) {
                        ForEach([1, 3, 5], id: \.self) { Text($0 == 1 ? "1 minuto" : "\($0) minutos") }
                    }
                    .pickerStyle(.segmented)
                    Button("Respirar") { estado.respirando = true }.buttonStyle(BotonLleno()).accessibilityIdentifier("inicio.empezar")
                    DiasVista(dias: estado.diario.dias(28, hasta: .now))
                    NavigationLink { PorQueVista() } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Qué hace esto en el cuerpo").font(.headline)
                                Text("El estudio, sus límites y quién debe tener cuidado").font(.subheadline).foregroundStyle(Color.suave)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(Color.suave)
                        }
                        .multilineTextAlignment(.leading).padding(18)
                        .background(Color.mar.opacity(0.35), in: .rect(cornerRadius: 20)).contentShape(.rect)
                    }
                    .buttonStyle(.plain).accessibilityIdentifier("inicio.porque")
                }
                .padding(24).frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(Color.arena.ignoresSafeArea()).foregroundStyle(Color.tinta)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Ajustes", systemImage: "gearshape") { ajustes = true }.accessibilityIdentifier("inicio.ajustes")
                }
            }
            .sheet(isPresented: $ajustes) { AjustesVista() }
        }
    }
}

private struct DiasVista: View {
    let dias: [(dia: Date, si: Bool)]
    private var n: Int { dias.count { $0.si } }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(n == 1 ? "1 día de los últimos 28" : "\(n) días de los últimos 28").font(.headline)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 14), spacing: 8) {
                ForEach(dias, id: \.dia) { d in
                    Circle().fill(d.si ? Color.tinta : Color.mar.opacity(0.45)).aspectRatio(1, contentMode: .fit)
                }
            }
            .accessibilityHidden(true)
            Text("En el estudio lo hicieron a diario durante un mes. Aquí no hay rachas: si un día no puedes, no pasa nada.").font(.footnote).foregroundStyle(Color.suave)
        }
        .accessibilityElement(children: .combine).accessibilityIdentifier("inicio.dias")
    }
}
