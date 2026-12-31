import Nucleo
import SwiftUI

struct AjustesVista: View {
    @Environment(Estado.self) private var estado
    @Environment(\.dismiss) private var cerrar
    @State private var preguntar = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Ritmo", selection: Binding(get: { estado.diario.ritmo }, set: { r in estado.cambiar { $0.ritmo = r } })) {
                        Text("Ligero").tag(Ritmo.ligero); Text("Normal").tag(Ritmo.normal); Text("Lento").tag(Ritmo.lento)
                    }
                    Toggle("Vibrar en cada paso", isOn: Binding(get: { estado.diario.vibrar }, set: { v in estado.cambiar { $0.vibrar = v } }))
                } footer: { Text("Elige el que te salga sin esfuerzo. Con la vibración puedes cerrar los ojos.") }
                Section("Con otras apps") {
                    Text("En Atajos puedes crear una automatización que abra Resuello al cerrar una red social. Usa la acción «Respirar».")
                    Button("Abrir Atajos") { if let u = URL(string: "shortcuts://") { UIApplication.shared.open(u) } }
                }
                Section("Privacidad") { Text("Sin cuenta, sin anuncios y sin conexión. Los días que respiras se quedan en este iPhone.") }
                Section {
                    if let u = URL(string: "https://brigghouse.github.io/resuello/privacidad.html") { Link("Política de privacidad", destination: u) }
                    if let u = URL(string: "mailto:ian@brighousesec.com?subject=Resuello") { Link("Escribirnos", destination: u) }
                    Button("Borrar mis días", role: .destructive) { preguntar = true }.accessibilityIdentifier("ajustes.borrar")
                }
            }
            .navigationTitle("Ajustes").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Listo") { cerrar() } } }
            .alert("¿Borrar todo?", isPresented: $preguntar) {
                Button("Borrar", role: .destructive) { estado.borrarTodo() }
                Button("Cancelar", role: .cancel) {}
            } message: { Text("Se borran tus días y tus ajustes. No se puede deshacer.") }
        }
    }
}
