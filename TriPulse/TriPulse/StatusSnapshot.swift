import Foundation

/// Data only. A future authorized system host can supply this same shape
/// without changing the presentation. Missing readings remain nil.
struct StatusSnapshot: Equatable {
    var battery: Double? = nil
    var charging: Bool? = nil
    var full: Bool = false
    var network: Network? = nil
    // Not available from the public monitor. No fabricated bars.
    var wifiStrength: Double? = nil
    var cellularStrength: Double? = nil

    struct Network: Equatable {
        let reachable: Bool
        let wifiInUse: Bool
        let cellularInUse: Bool
        let otherInUse: Bool
        let constrained: Bool
        let expensive: Bool
    }

    var batteryPercent: String {
        guard let battery, battery.isFinite else { return "—" }
        return String(Int((min(1, max(0, battery)) * 100).rounded()))
    }
}
