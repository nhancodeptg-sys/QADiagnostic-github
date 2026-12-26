import SwiftUI

struct ExportView: View {
    @Environment(DiagnosticLog.self) private var log
    @State private var files: [URL] = []
    @State private var error: String?
    var body: some View {
        List {
            Section {
                ForEach(files, id: \.self) { ShareLink("Chia sẻ \($0.lastPathComponent)", item: $0) }
                if let error { Text(error) }
            }
            Section("\(log.entries.count) mục") {
                ForEach(log.entries) { Row("\($0.category) · \($0.name)", $0.value) }
            }
        }
        .navigationTitle("Export Log")
        .onAppear {
            do { files = [try log.export(json: true), try log.export(json: false)] }
            catch { self.error = error.localizedDescription }
        }
    }
}
