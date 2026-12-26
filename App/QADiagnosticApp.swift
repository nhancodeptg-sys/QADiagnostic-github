import SwiftUI

@main
struct QADiagnosticApp: App {
    @State private var log = DiagnosticLog()
    var body: some Scene {
        WindowGroup { RootView().environment(log) }
            .backgroundTask(.appRefresh(BackgroundService.id)) {
                BackgroundService.markRun()
            }
    }
}
