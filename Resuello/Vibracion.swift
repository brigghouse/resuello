import CoreHaptics
import Nucleo
import OSLog

/// Marca cada fase con la vibración, para poder cerrar los ojos: crece al coger aire, un toque en el
/// sorbo y casi nada al soltar.
@MainActor
final class Vibracion {
    private var motor: CHHapticEngine?

    func encender() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics, motor == nil else { return }
        motor = try? CHHapticEngine()
        motor?.isAutoShutdownEnabled = true
        try? motor?.start()
    }
    /// Corta lo que esté sonando sin perder el motor: al volver, `marcar` lo arranca otra vez.
    func callar() { motor?.stop() }
    func apagar() { motor?.stop(); motor = nil }

    func marcar(_ f: Fase, _ dura: Double) {
        #if DEBUG
        // El simulador no vibra: queda escrito para que las pruebas comprueben el ritmo.
        Logger(subsystem: "resuello", category: "vibra").notice("VIBRA \(String(describing: f), privacy: .public) \(dura, privacy: .public)")
        #endif
        guard let motor else { return }
        func toque(_ t: Double, _ i: Float) -> CHHapticEvent {
            CHHapticEvent(eventType: .hapticTransient, parameters: [.init(parameterID: .hapticIntensity, value: i), .init(parameterID: .hapticSharpness, value: 0.3)], relativeTime: t)
        }
        func seguida(_ i: Float) -> CHHapticEvent {
            CHHapticEvent(eventType: .hapticContinuous, parameters: [.init(parameterID: .hapticIntensity, value: i), .init(parameterID: .hapticSharpness, value: 0.1)], relativeTime: 0, duration: dura)
        }
        func curva(_ a: Float, _ b: Float) -> CHHapticParameterCurve {
            .init(parameterID: .hapticIntensityControl, controlPoints: [.init(relativeTime: 0, value: a), .init(relativeTime: dura, value: b)], relativeTime: 0)
        }
        let patron: CHHapticPattern? = switch f {
        case .tomar: try? CHHapticPattern(events: [seguida(0.6)], parameterCurves: [curva(0.15, 1)])
        case .sorbo: try? CHHapticPattern(events: [toque(0, 1), seguida(0.7)], parameterCurves: [curva(1, 1)])
        case .soltar: try? CHHapticPattern(events: [toque(0, 0.5)], parameterCurves: [])
        }
        guard let patron else { return }
        try? motor.start()
        try? motor.makePlayer(with: patron).start(atTime: CHHapticTimeImmediate)
    }
}
