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

/// El tiempo de una sesión. Al empezar, y al volver de una interrupción, da unos segundos para vaciar
/// los pulmones y arranca siempre por el principio de una respiración.
public struct Reloj: Equatable, Sendable {
    public static let previo = 4.0
    public let ritmo: Ritmo
    public let total: Double
    /// Lo respirado antes de la última pausa, en respiraciones enteras.
    public private(set) var hecho = 0.0
    private var desde: Date?

    public init(_ ritmo: Ritmo, total: Double) { self.ritmo = ritmo; self.total = max(total, 1) }

    public var enMarcha: Bool { desde != nil }
    public mutating func seguir(_ d: Date) { if desde == nil { desde = d } }
    public mutating func parar(_ d: Date) {
        guard desde != nil else { return }
        let r = respirado(d)
        hecho = r >= total ? total : (r / ritmo.ciclo + 1e-6).rounded(.down) * ritmo.ciclo
        desde = nil
    }
    public func respirado(_ d: Date) -> Double {
        min(hecho + (desde.map { max(d.timeIntervalSince($0) - Self.previo, 0) } ?? 0), total)
    }
    /// Segundos que faltan para coger aire, o nada si ya se está respirando.
    public func falta(_ d: Date) -> Double? {
        guard let desde else { return Self.previo }
        let f = Self.previo - d.timeIntervalSince(desde)
        return f > 0 ? min(f, Self.previo) : nil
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
    /// Lo que se puede elegir al empezar.
    public static let duraciones = [1, 3, 5]
    public init() {}

    /// Un dato que falte o esté mal no se lleva por delante los demás: así se puede leer lo que
    /// guardó otra versión de la app sin perder los días.
    public init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        sesiones = (try c.decodeIfPresent([Suelto<Sesion>].self, forKey: .sesiones) ?? []).compactMap(\.valor)
        let m = (try? c.decodeIfPresent(Int.self, forKey: .minutos)) ?? 5
        minutos = Self.duraciones.contains(m) ? m : 5
        ritmo = (try? c.decodeIfPresent(Ritmo.self, forKey: .ritmo)) ?? .normal
        vibrar = (try? c.decodeIfPresent(Bool.self, forKey: .vibrar)) ?? true
    }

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

/// Un elemento de una lista que, si no se entiende, se salta.
private struct Suelto<T: Decodable>: Decodable {
    let valor: T?
    init(from decoder: any Decoder) throws { valor = try? T(from: decoder) }
}
