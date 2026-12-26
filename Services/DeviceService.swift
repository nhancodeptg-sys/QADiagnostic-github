import UIKit

enum DeviceService {
    static var machine: String {
        var s = utsname(); uname(&s)
        return withUnsafeBytes(of: &s.machine) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
    }
    static var thermal: String {
        switch ProcessInfo.processInfo.thermalState {
        case .nominal: "nominal"
        case .fair: "fair"
        case .serious: "serious"
        case .critical: "critical"
        @unknown default: "unknown"
        }
    }
    static var freeSpace: String {
        let v = try? URL(fileURLWithPath: NSHomeDirectory())
            .resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey])
        guard let b = v?.volumeAvailableCapacityForImportantUsage else { return "n/a" }
        return ByteCountFormatter.string(fromByteCount: b, countStyle: .file)
    }
    @MainActor static func snapshot() -> [(String, String)] {
        [("Model", UIDevice.current.model), ("Hardware ID", machine),
         ("OS", "\(UIDevice.current.systemName) \(UIDevice.current.systemVersion)"),
         ("Thermal", thermal),
         ("Low Power", ProcessInfo.processInfo.isLowPowerModeEnabled ? "on" : "off"),
         ("Free space", freeSpace),
         ("RAM", ByteCountFormatter.string(fromByteCount: Int64(ProcessInfo.processInfo.physicalMemory), countStyle: .memory))]
    }
}
