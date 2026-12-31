import Foundation
import Testing
@testable import Nucleo

@Test(arguments: Ritmo.allCases) func elAireNoDaSaltos(r: Ritmo) {
    var antes = Instante(0, r)
    #expect(antes.aire == 0 && antes.fase == .tomar)
    for i in 1...Int(r.ciclo * 300) {
        let a = Instante(Double(i) / 100, r)
        #expect((0...1).contains(a.aire))
        #expect(abs(a.aire - antes.aire) < 0.02, "salto en \(Double(i) / 100)")
        if a.fase == .soltar, antes.fase == .soltar { #expect(a.aire <= antes.aire) }
        if a.fase != .soltar, antes.fase != .soltar { #expect(a.aire >= antes.aire) }
        antes = a
    }
    // Soltar dura más que coger: es lo que define este ejercicio.
    #expect(r.dura(.soltar) > r.dura(.tomar) + r.dura(.sorbo))
    #expect(r.dura(.sorbo) < r.dura(.tomar))
}

@Test func fasesYVueltas() {
    let r = Ritmo.normal
    #expect(Instante(3.4, r).fase == .tomar)
    #expect(Instante(3.6, r).fase == .sorbo)
    #expect(Instante(5.1, r).fase == .soltar)
    #expect(Instante(12.01, r).vuelta == 1)
    #expect(Instante(12.01, r).fase == .tomar)
    #expect(Instante(-4, r).aire == 0)
    #expect(r.respiraciones(en: 300) == 25)
}

@Test func diasSinRepetir() {
    var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "Europe/Madrid")!
    let hoy = c.date(from: DateComponents(year: 2026, month: 12, day: 31, hour: 11))!
    var d = Diario()
    d.apuntar(hoy, segundos: 300); d.apuntar(hoy.addingTimeInterval(-3600), segundos: 60)
    d.apuntar(hoy.addingTimeInterval(-86_400 * 3), segundos: 300)
    d.apuntar(hoy.addingTimeInterval(-86_400), segundos: 10)
    let u = d.dias(28, hasta: hoy, calendario: c)
    #expect(u.count == 28 && u.last?.si == true)
    #expect(u.count { $0.si } == 2)
}

@Test func guardarYLeer() throws {
    let a = Almacen(carpeta: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString))
    var d = Diario(); d.ritmo = .lento; d.apuntar(Date(timeIntervalSince1970: 50), segundos: 300)
    try a.guardar(d)
    #expect(a.leer() == d)
    try a.borrar()
    #expect(a.leer() == Diario())
}

@Test func elRelojDaTiempoAVaciarYVuelveAlPrincipio() {
    let t0 = Date(timeIntervalSince1970: 1000), r = Ritmo.normal, previo = Reloj.previo
    var k = Reloj(r, total: 60)
    #expect(k.falta(t0) == previo && !k.enMarcha)
    k.seguir(t0)
    #expect(k.falta(t0 + 1) == previo - 1 && k.respirado(t0 + 1) == 0)
    #expect(k.falta(t0 + previo) == nil)
    #expect(abs(k.respirado(t0 + previo + 5) - 5) < 0.001)
    // Una llamada a mitad de la segunda respiración: se repite esa, no se sigue a medias.
    k.parar(t0 + previo + 17)
    #expect(k.hecho == 12 && !k.enMarcha)
    #expect(k.respirado(t0 + 9999) == 12, "en segundo plano no cuenta")
    k.seguir(t0 + 9999)
    #expect(k.falta(t0 + 9999) == previo)
    #expect(Instante(k.respirado(t0 + 9999 + previo), r).aire == 0)
    // Parar durante la cuenta no quita ni pone nada.
    k.parar(t0 + 10_000)
    #expect(k.hecho == 12)
    k.seguir(t0 + 20_000)
    #expect(k.respirado(t0 + 30_000) == 60)
    k.parar(t0 + 30_000)
    #expect(k.hecho == 60)
}

@Test func leeLoQueSePuedaDeUnDiarioRaro() throws {
    let c = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let a = Almacen(carpeta: c)
    try FileManager.default.createDirectory(at: c, withIntermediateDirectories: true)
    let f = c.appendingPathComponent("diario.json")
    // Sin «vibrar», con un ritmo que no existe, una duración imposible y una sesión a medias.
    try Data(#"{"sesiones":[{"fecha":100,"segundos":300},{"fecha":5}],"minutos":0,"ritmo":"turbo"}"#.utf8).write(to: f)
    let d = a.leer()
    #expect(d.sesiones.count == 1 && d.minutos == 5 && d.ritmo == .normal && d.vibrar)
    try Data("roto".utf8).write(to: f)
    #expect(a.leer() == Diario())
    #expect(FileManager.default.fileExists(atPath: c.appendingPathComponent("diario-ilegible.json").path))
    try a.borrar()
}
