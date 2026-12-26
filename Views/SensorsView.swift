import SwiftUI
import AVFoundation

struct SensorsView: View {
    @Environment(DiagnosticLog.self) private var log
    @State private var s = SensorService()
    @State private var camera = PermissionService.media(.video)
    @State private var mic = PermissionService.media(.audio)
    @State private var taps = 0
    var body: some View {
        List {
            Section("Motion (x y z)") { Row("Accel (g)", s.accel); Row("Gyro (rad/s)", s.gyro) }
            Section("Quyền") {
                Row("Camera", camera)
                Button("Xin quyền camera") { request(.video) }
                Row("Microphone", mic)
                Button("Xin quyền micro") { request(.audio) }
            }
            Section("Phần cứng") {
                Row("Haptics", s.haptics)
                Button("Rung thử") { taps += 1; log.add("Sensors", "Haptic triggered", "\(taps)") }
                Row("Biometrics", s.biometrics)
            }
        }
        .navigationTitle("Sensors")
        .sensoryFeedback(.success, trigger: taps)
        .onAppear { s.start() }
        .onDisappear { record(); s.stop() }
    }
    private func request(_ t: AVMediaType) {
        Task {
            _ = await AVCaptureDevice.requestAccess(for: t)
            camera = PermissionService.media(.video); mic = PermissionService.media(.audio)
        }
    }
    private func record() {
        for (k, v) in [("Accel", s.accel), ("Gyro", s.gyro), ("Camera", camera), ("Mic", mic),
                       ("Haptics", s.haptics), ("Biometrics", s.biometrics)] { log.add("Sensors", k, v) }
    }
}
