import Foundation
import Nucleo
import Observation

@MainActor @Observable
final class Estado {
    /// Uno solo: lo usan las pantallas y la acción de Atajos, que corre en este mismo proceso.
    static let compartido = Estado()

    private(set) var diario: Diario
    var respirando = false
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
        if args.contains("-ejemplo") {
            for i in [0, 1, 3, 4, 5, 8, 9, 12, 13, 15, 19, 22] { diario.apuntar(.now.addingTimeInterval(-86_400 * Double(i)), segundos: 300) }
        }
        #endif
    }

    func apuntar(_ s: Double) { cambiar { $0.apuntar(.now, segundos: Int(s)) } }
    func cambiar(_ f: (inout Diario) -> Void) {
        var d = diario; f(&d)
        guard d != diario else { return }
        diario = d
        do { try almacen.guardar(d) } catch { falloAlGuardar = true }
    }
    func borrarTodo() { do { try almacen.borrar(); diario = Diario() } catch { falloAlGuardar = true } }
}
