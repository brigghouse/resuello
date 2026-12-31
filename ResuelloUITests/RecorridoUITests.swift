import XCTest

@MainActor
final class RecorridoUITests: XCTestCase {
    override func setUp() async throws { continueAfterFailure = false }
    private func lanzar(_ extra: String...) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-limpio", "-AppleLanguages", "(es)", "-AppleLocale", "es_ES"] + extra
        app.launch(); return app
    }
    private func foto(_ n: String) { let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot()); a.name = n; a.lifetime = .keepAlways; add(a) }
    private func que(_ app: XCUIApplication, _ id: String) -> XCUIElement { app.descendants(matching: .any).matching(identifier: id).firstMatch }
    private func toca(_ app: XCUIApplication, _ id: String) { let e = que(app, id); XCTAssertTrue(e.waitForExistence(timeout: 30), "No sale \(id)"); e.tap() }

    func testSesionEntera() {
        let app = lanzar("-segundos", "34")
        toca(app, "inicio.empezar")
        XCTAssertTrue(que(app, "sesion.fase").waitForExistence(timeout: 15)); foto("sesion previa")
        XCTAssertTrue(app.staticTexts["Coge aire"].waitForExistence(timeout: 15)); foto("sesion a")
        sleep(3); foto("sesion b"); sleep(4); foto("sesion c")
        XCTAssertTrue(que(app, "sesion.fin").waitForExistence(timeout: 60)); sleep(1); foto("sesion fin")
        toca(app, "sesion.listo")
        XCTAssertTrue(app.staticTexts["1 día de los últimos 28"].waitForExistence(timeout: 10) || que(app, "inicio.dias").label.contains("1 día de"))
    }
    func testCortarProntoNoApunta() {
        let app = lanzar()
        toca(app, "inicio.empezar"); toca(app, "sesion.terminar")
        XCTAssertTrue(que(app, "inicio.dias").waitForExistence(timeout: 10))
        XCTAssertTrue(que(app, "inicio.dias").label.contains("0 días"))
    }
    func testPantallas() {
        let app = lanzar("-ejemplo")
        XCTAssertTrue(que(app, "inicio.dias").waitForExistence(timeout: 30)); foto("inicio")
        toca(app, "inicio.porque"); sleep(1); foto("por que"); app.navigationBars.buttons.firstMatch.tap()
        toca(app, "inicio.ajustes"); sleep(1); foto("ajustes"); toca(app, "ajustes.borrar")
        XCTAssertTrue(app.alerts.firstMatch.waitForExistence(timeout: 5))
    }
    func testOscuroYGrande() {
        let app = lanzar("-ejemplo", "-oscuro", "-segundos", "12", "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL")
        XCTAssertTrue(que(app, "inicio.empezar").waitForExistence(timeout: 30)); foto("grande inicio")
        for _ in 0..<4 where !que(app, "inicio.empezar").isHittable { app.swipeUp() }
        toca(app, "inicio.empezar"); foto("grande previa"); sleep(6); foto("grande sesion")
        XCTAssertTrue(que(app, "sesion.fin").waitForExistence(timeout: 60)); sleep(1); foto("grande fin")
        XCTAssertTrue(que(app, "sesion.listo").isHittable)
    }
    /// La acción de Atajos llega con Ajustes abierto, que es donde se deja al ir a crearla.
    func testAtajoConAjustesAbierto() {
        let app = lanzar("-atajo", "30")
        toca(app, "inicio.ajustes")
        XCTAssertTrue(que(app, "ajustes.borrar").waitForExistence(timeout: 10))
        XCTAssertTrue(que(app, "sesion.fase").waitForExistence(timeout: 60), "El atajo no empieza la sesión")
    }
    /// La acción de Atajos llega con el final de la sesión anterior en pantalla: empieza otra.
    func testAtajoConElFinalEnPantalla() {
        let app = lanzar("-segundos", "10", "-atajo", "70")
        toca(app, "inicio.empezar")
        XCTAssertTrue(que(app, "sesion.fin").waitForExistence(timeout: 50))
        XCTAssertTrue(que(app, "sesion.fase").waitForExistence(timeout: 90), "El atajo no empieza otra sesión")
    }
    /// Las capturas de la ficha. Solo las hace el flujo `capturas`.
    func testTienda() throws {
        try XCTSkipUnless(ProcessInfo.processInfo.environment["CAPTURAS_TIENDA"] == "1")
        let app = lanzar("-ejemplo")
        XCTAssertTrue(que(app, "inicio.dias").waitForExistence(timeout: 60)); sleep(2); foto("tienda-4-inicio")
        toca(app, "inicio.porque"); sleep(4); foto("tienda-5-porque"); app.terminate()
        for (t, texto, nombre) in [("2.1", "Coge aire", "tienda-1-tomar"), ("4.9", "Un sorbo más", "tienda-2-sorbo"), ("8.7", "Suelta despacio", "tienda-3-soltar")] {
            let s = lanzar("-ejemplo", "-instante", t); toca(s, "inicio.empezar")
            XCTAssertTrue(s.staticTexts[texto].waitForExistence(timeout: 30)); sleep(4); foto(nombre); s.terminate()
        }
    }
}
