import CoreMotion
import CoreHaptics
import LocalAuthentication
import Observation

@MainActor @Observable
final class SensorService {
    var accel = "-", gyro = "-"
    @ObservationIgnored private let motion = CMMotionManager()

    func start() {
        if motion.isAccelerometerAvailable {
            motion.accelerometerUpdateInterval = 0.2
            motion.startAccelerometerUpdates(to: .main) { [weak self] d, _ in
                guard let a = d?.acceleration else { return }
                MainActor.assumeIsolated { self?.accel = String(format: "%.2f %.2f %.2f", a.x, a.y, a.z) }
            }
        } else { accel = "unavailable" }
        if motion.isGyroAvailable {
            motion.gyroUpdateInterval = 0.2
            motion.startGyroUpdates(to: .main) { [weak self] d, _ in
                guard let g = d?.rotationRate else { return }
                MainActor.assumeIsolated { self?.gyro = String(format: "%.2f %.2f %.2f", g.x, g.y, g.z) }
            }
        } else { gyro = "unavailable" }
    }
    func stop() { motion.stopAccelerometerUpdates(); motion.stopGyroUpdates() }

    var haptics: String { CHHapticEngine.capabilitiesForHardware().supportsHaptics ? "supported" : "unsupported" }

    var biometrics: String {
        let c = LAContext(); var err: NSError?
        let ok = c.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &err)
        let type = switch c.biometryType {
        case .faceID: "Face ID"
        case .touchID: "Touch ID"
        case .opticID: "Optic ID"
        default: "none"
        }
        return ok ? "\(type): ready" : "\(type): \(err?.localizedDescription ?? "unavailable")"
    }
}
