import SwiftUI

@main
struct ResuelloApp: App {
    @State private var estado = Estado.compartido
    var body: some Scene {
        WindowGroup {
            RaizVista().environment(estado).tint(Color.tinta).fontDesign(.rounded)
                #if DEBUG
                .preferredColorScheme(ProcessInfo.processInfo.arguments.contains("-oscuro") ? .dark : nil)
                #endif
        }
    }
}

struct RaizVista: View {
    @Environment(Estado.self) private var estado
    var body: some View {
        @Bindable var estado = estado
        InicioVista()
            .fullScreenCover(isPresented: $estado.respirando) { SesionVista().id(estado.sesion) }
            .alert("No se ha podido guardar", isPresented: $estado.falloAlGuardar) {
                Button("Vale", role: .cancel) {}
            } message: { Text("Puede que el iPhone esté sin espacio.") }
    }
}
