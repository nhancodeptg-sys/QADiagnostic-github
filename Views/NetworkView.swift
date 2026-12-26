import SwiftUI

struct NetworkView: View {
    @Environment(DiagnosticLog.self) private var log
    @State private var net = NetworkService()
    var body: some View {
        List {
            Row("Status", net.status); Row("Wi-Fi", net.wifi)
            Row("Cellular", net.cellular); Row("Latency", net.latency)
            Button("Latency check") { Task { await net.ping(); record() } }.glassIfAvailable()
        }
        .navigationTitle("Network")
        .onAppear { net.start() }
        .onDisappear { record(); net.stop() }
    }
    private func record() {
        for (k, v) in [("Status", net.status), ("Wi-Fi", net.wifi), ("Cellular", net.cellular), ("Latency", net.latency)] {
            log.add("Network", k, v)
        }
    }
}
