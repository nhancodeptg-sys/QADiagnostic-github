import SwiftUI

struct DeviceView: View {
    @Environment(DiagnosticLog.self) private var log
    @State private var rows: [(String, String)] = []
    var body: some View {
        List(rows, id: \.0) { Row($0.0, $0.1) }
            .navigationTitle("Device & OS")
            .toolbar { Button("Refresh", action: load) }
            .onAppear(perform: load)
    }
    private func load() {
        rows = DeviceService.snapshot()
        rows.forEach { log.add("Device", $0.0, $0.1) }
    }
}
