import Foundation

/// Guarda el diario en un fichero de la app, entero y de una vez.
public struct Almacen: Sendable {
    public let carpeta: URL
    public init(carpeta: URL) { self.carpeta = carpeta }
    private var fichero: URL { carpeta.appendingPathComponent("diario.json") }

    public func leer() -> Diario {
        guard let d = try? Data(contentsOf: fichero) else { return Diario() }
        if let r = try? JSONDecoder().decode(Diario.self, from: d) { return r }
        // Ilegible: se aparta en vez de pisarlo, por si se puede recuperar.
        let copia = carpeta.appendingPathComponent("diario-ilegible.json")
        try? FileManager.default.removeItem(at: copia)
        try? FileManager.default.moveItem(at: fichero, to: copia)
        return Diario()
    }
    public func guardar(_ r: Diario) throws {
        try FileManager.default.createDirectory(at: carpeta, withIntermediateDirectories: true)
        try JSONEncoder().encode(r).write(to: fichero, options: .atomic)
    }
    public func borrar() throws {
        if FileManager.default.fileExists(atPath: carpeta.path) { try FileManager.default.removeItem(at: carpeta) }
    }
}
