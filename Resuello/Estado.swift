import Foundation
import Nucleo
import Observation

@MainActor @Observable
final class Estado {
    /// Uno solo: lo usan las pantallas y la acción de Atajos, que corre en este mismo proceso.
    static let compartido = Estado()

    private(set) var diario: Diario
    var respirando = false
    var ajustes = false
    /// Cambia al empezar otra sesión sin haber cerrado la pantalla de la anterior.
    private(set) var sesion = 0
    /// La sesión en pantalla ya ha terminado.
    var enElFinal = false
    private var alCerrarAjustes = false
    var falloAlGuardar = false
    private let almacen: Almacen

    /// Lo que dura la sesión. Las pruebas lo acortan.
    var segundos: Double {
        #if DEBUG
        let a = ProcessInfo.processInfo.arguments
        if let i = a.firstIndex(of: "-segundos"), i + 1 < a.count, let n = Double(a[i + 1]) { return n }
        #endif
        // Respiraciones enteras: no se corta a media.
        return Double(diario.ritmo.respiraciones(en: Double(diario.minutos * 60))) * diario.ritmo.ciclo
    }

    private init() {
        var carpeta = URL.applicationSupportDirectory.appending(path: "Resuello")
        #if DEBUG
        let args = ProcessInfo.processInfo.arguments
        if args.contains("-limpio") { carpeta = URL.temporaryDirectory.appending(path: UUID().uuidString) }
        #endif
        almacen = Almacen(carpeta: carpeta)
        diario = almacen.leer()
        #if DEBUG
        // Como si a los N segundos llegara la acción de Atajos.
        if let i = args.firstIndex(of: "-atajo"), i + 1 < args.count, let n = Double(args[i + 1]) {
            Task { try? await Task.sleep(for: .seconds(n)); empezar() }
        }
        if args.contains("-ejemplo") {
            for i in [0, 1, 3, 4, 5, 8, 9, 12, 13, 15, 19, 22] { diario.apuntar(.now.addingTimeInterval(-86_400 * Double(i)), segundos: 300) }
        }
        #endif
    }

    /// Desde el botón o desde Atajos, esté lo que esté en pantalla.
    func empezar() {
        // Con la hoja de Ajustes abierta iOS no enseña la sesión: primero se cierra.
        if ajustes { alCerrarAjustes = true; ajustes = false; return }
        if respirando, enElFinal { sesion += 1 }
        enElFinal = false
        respirando = true
    }
    func ajustesCerrados() { if alCerrarAjustes { alCerrarAjustes = false; empezar() } }

    func apuntar(_ s: Double) { cambiar { $0.apuntar(.now, segundos: Int(s)) } }
    func cambiar(_ f: (inout Diario) -> Void) {
        var d = diario; f(&d)
        guard d != diario else { return }
        diario = d
        do { try almacen.guardar(d) } catch { falloAlGuardar = true }
    }
    func borrarTodo() { do { try almacen.borrar(); diario = Diario() } catch { falloAlGuardar = true } }
}
