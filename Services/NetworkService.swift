import Foundation
import Network
import Observation

@MainActor @Observable
final class NetworkService {
    var status = "checking", wifi = "?", cellular = "?", latency = "-"
    @ObservationIgnored private var monitor: NWPathMonitor?

    func start() {
        stop()
        let m = NWPathMonitor()
        m.pathUpdateHandler = { [weak self] p in
            Task { @MainActor in
                guard let self else { return }
                self.status = p.status == .satisfied ? "online" : "offline"
                func state(_ t: NWInterface.InterfaceType) -> String {
                    if p.usesInterfaceType(t) { return "in use" }
                    return p.availableInterfaces.contains { $0.type == t } ? "available" : "not available"
                }
                self.wifi = state(.wifi)
                self.cellular = state(.cellular)
            }
        }
        m.start(queue: DispatchQueue(label: "qa.net"))
        monitor = m
    }
    func stop() { monitor?.cancel(); monitor = nil }

    /// Đo thời gian HTTPS HEAD (gồm DNS/TLS), không phải ICMP ping.
    func ping() async {
        var r = URLRequest(url: URL(string: "https://www.apple.com/library/test/success.html")!,
                           cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 10)
        r.httpMethod = "HEAD"
        let start = ContinuousClock.now
        do {
            _ = try await URLSession.shared.data(for: r)
            let d = (ContinuousClock.now - start).components
            latency = "\(d.seconds * 1000 + d.attoseconds / 1_000_000_000_000_000) ms"
        } catch { latency = error.localizedDescription }
    }
}
