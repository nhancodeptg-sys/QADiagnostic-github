import SwiftUI
import UniformTypeIdentifiers

struct StorageView: View {
    @Environment(DiagnosticLog.self) private var log
    @State private var sandbox = "-"
    @State private var picked = "-"
    @State private var showPicker = false
    var body: some View {
        List {
            Button("Test ghi/đọc sandbox") { test() }
            Row("Sandbox", sandbox)
            Button("Chọn tài liệu") { showPicker = true }
            Row("Tài liệu", picked)
        }
        .navigationTitle("Storage")
        .fileImporter(isPresented: $showPicker, allowedContentTypes: [.item]) { r in
            switch r {
            case .success(let url):
                let scoped = url.startAccessingSecurityScopedResource()
                defer { if scoped { url.stopAccessingSecurityScopedResource() } }
                do {
                    let h = try FileHandle(forReadingFrom: url); defer { try? h.close() }
                    _ = try h.read(upToCount: 1)
                    picked = "đọc được (\(url.pathExtension))"   // không log tên file
                } catch { picked = error.localizedDescription }
            case .failure(let e): picked = e.localizedDescription
            }
            log.add("Storage", "Picker", picked)
        }
    }
    private func test() {
        let url = URL.documentsDirectory.appending(path: "qa-\(UUID().uuidString).tmp")
        do {
            let data = Data("qa".utf8)
            try data.write(to: url, options: .atomic)
            let ok = try Data(contentsOf: url) == data
            try FileManager.default.removeItem(at: url)
            sandbox = ok ? "PASS" : "FAIL"
        } catch { sandbox = "FAIL: \(error.localizedDescription)" }
        log.add("Storage", "Sandbox", sandbox)
    }
}
