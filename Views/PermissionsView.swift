import SwiftUI

struct PermissionsView: View {
    @Environment(DiagnosticLog.self) private var log
    @Environment(\.scenePhase) private var phase
    @Environment(\.openURL) private var openURL
    @State private var rows: [(String, String)] = []
    var body: some View {
        List {
            ForEach(rows, id: \.0) { Row($0.0, $0.1) }
            Button("Mở Settings") {
                if let u = URL(string: UIApplication.openSettingsURLString) { openURL(u) }
            }.glassIfAvailable()
        }
        .navigationTitle("Permissions")
        .task(id: phase) { await load() }
    }
    private func load() async {
        rows = [("Camera", PermissionService.media(.video)),
                ("Microphone", PermissionService.media(.audio)),
                ("Motion & Fitness", PermissionService.motion),
                ("Notifications", await PermissionService.notifications())]
        rows.forEach { log.add("Permissions", $0.0, $0.1) }
    }
}
