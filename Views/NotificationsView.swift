import SwiftUI
import UserNotifications

struct NotificationsView: View {
    @Environment(DiagnosticLog.self) private var log
    @State private var status = "-"
    @State private var result = "-"
    var body: some View {
        List {
            Section("Notifications") {
                Row("Status", status)
                Button("Xin quyền") { Task {
                    _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
                    await refresh()
                } }
                Button("Gửi thử sau 5s (khóa máy để thấy)") { Task { await send() } }
            }
            Section("Background") {
                Button("Schedule app refresh") { result = BackgroundService.schedule(); log.add("Background", "Schedule", result) }
                Row("Kết quả", result); Row("Lần chạy cuối", BackgroundService.lastRun)
            }
        }
        .navigationTitle("Notifications")
        .task { await refresh() }
    }
    private func refresh() async {
        status = await PermissionService.notifications()
        log.add("Notifications", "Status", status)
        log.add("Background", "Last run", BackgroundService.lastRun)
    }
    private func send() async {
        let c = UNMutableNotificationContent()
        c.title = "QA Test"; c.body = "Local notification OK"
        let req = UNNotificationRequest(identifier: "qa", content: c,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false))
        do { try await UNUserNotificationCenter.current().add(req); log.add("Notifications", "Send", "queued") }
        catch { log.add("Notifications", "Send", error.localizedDescription) }
    }
}
