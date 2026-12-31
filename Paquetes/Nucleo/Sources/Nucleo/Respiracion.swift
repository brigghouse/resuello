import Foundation

public enum Fase: Int, CaseIterable, Sendable { case tomar, sorbo, soltar }

/// Coger aire, un sorbo más y soltarlo largo. El estudio no fija los segundos: estos son nuestros.
public enum Ritmo: String, Codable, CaseIterable, Sendable {
    case ligero, normal, lento

    public func dura(_ f: Fase) -> Double {
        switch (self, f) {
        case (.ligero, .tomar): 2.5
        case (.ligero, .sorbo): 1
        case (.ligero, .soltar): 5
        case (.normal, .tomar): 3.5
        case (.normal, .sorbo): 1.5
        case (.normal, .soltar): 7
        case (.lento, .tomar): 4.5
        case (.lento, .sorbo): 1.5
        case (.lento, .soltar): 9
        }
    }
    public var ciclo: Double { Fase.allCases.reduce(0) { $0 + dura($1) } }
    public func respiraciones(en segundos: Double) -> Int { max(1, Int((segundos / ciclo).rounded())) }
}

public struct Instante: Equatable, Sendable {
    public let fase: Fase
    /// Cuántas respiraciones enteras han pasado.
    public let vuelta: Int
    /// Aire en los pulmones, de 0 a 1. Sin saltos entre fases.
    public let aire: Double

    /// Con el primer aire se llega a 0,8 y el sorbo lleva a 1.
    public init(_ t: Double, _ r: Ritmo) {
        let s = max(t, 0)
        vuelta = Int(s / r.ciclo)
        var resto = s - Double(vuelta) * r.ciclo
        var f = Fase.tomar
        for x in Fase.allCases { f = x; if resto < r.dura(x) { break }; if x != .soltar { resto -= r.dura(x) } }
        fase = f
        let a = min(resto / r.dura(f), 1), suave = a * a * (3 - 2 * a)
        aire = switch f { case .tomar: 0.8 * suave; case .sorbo: 0.8 + 0.2 * suave; case .soltar: 1 - suave }
    }
}

public struct Diario: Codable, Equatable, Sendable {
    public struct Sesion: Codable, Hashable, Sendable {
        public let fecha: Date
        public let segundos: Int
    }
    public private(set) var sesiones: [Sesion] = []
    public var minutos = 5
    public var ritmo = Ritmo.normal
    public var vibrar = true
    public init() {}

    /// Lo de menos de medio minuto no se apunta.
    public mutating func apuntar(_ fecha: Date, segundos: Int) {
        guard segundos >= 30 else { return }
        sesiones.append(Sesion(fecha: fecha, segundos: segundos))
        if sesiones.count > 5000 { sesiones.removeFirst(sesiones.count - 5000) }
    }

    /// Los últimos días, del más antiguo a hoy, y si se respiró en cada uno.
    public func dias(_ n: Int, hasta hoy: Date, calendario c: Calendar = .current) -> [(dia: Date, si: Bool)] {
        let hechos = Set(sesiones.map { c.startOfDay(for: $0.fecha) }), h = c.startOfDay(for: hoy)
        return (0..<n).reversed().compactMap { i in c.date(byAdding: .day, value: -i, to: h).map { ($0, hechos.contains($0)) } }
    }
}
