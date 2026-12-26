import SwiftUI

struct RootView: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink("Device & OS") { DeviceView() }
                NavigationLink("Network") { NetworkView() }
                NavigationLink("Sensors & Hardware") { SensorsView() }
                NavigationLink("Notifications & Background") { NotificationsView() }
                NavigationLink("Storage & Files") { StorageView() }
                NavigationLink("Permissions Matrix") { PermissionsView() }
                NavigationLink("Export Log") { ExportView() }
            }
            .navigationTitle("QA Diagnostic")
        }
    }
}

struct Row: View {
    let name, value: String
    init(_ name: String, _ value: String) { self.name = name; self.value = value }
    var body: some View { LabeledContent(name, value: value) }
}

extension View {
    @ViewBuilder func glassIfAvailable() -> some View {
        if #available(iOS 26.0, *) { self.buttonStyle(.glass) } else { self.buttonStyle(.bordered) }
    }
}
