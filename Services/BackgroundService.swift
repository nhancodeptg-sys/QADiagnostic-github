import BackgroundTasks

enum BackgroundService {
    static let id = "com.example.qadiagnostic.refresh"
    static func schedule() -> String {
        let r = BGAppRefreshTaskRequest(identifier: id)
        r.earliestBeginDate = .now.addingTimeInterval(15 * 60)
        do { try BGTaskScheduler.shared.submit(r); return "scheduled" }
        catch { return "error: \(error.localizedDescription)" }
    }
    static func markRun() { UserDefaults.standard.set(Date.now.ISO8601Format(), forKey: "lastRefresh") }
    static var lastRun: String { UserDefaults.standard.string(forKey: "lastRefresh") ?? "never" }
    // [VERIFY] iOS 26+: BGContinuedProcessingTaskRequest (tác vụ tiếp diễn do người dùng khởi tạo).
}
