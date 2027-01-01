import SwiftUI
import UIKit
import Network
import Combine

/// App-only implementation using public iOS SDKs.
final class PublicDeviceMonitor: ObservableObject {
    @Published private(set) var snapshot = StatusSnapshot()
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "TriPulse.network")
    private var observers: [NSObjectProtocol] = []

    init() {
        UIDevice.current.isBatteryMonitoringEnabled = true
        refreshBattery()
        let center = NotificationCenter.default
        for name in [UIDevice.batteryLevelDidChangeNotification,
                     UIDevice.batteryStateDidChangeNotification,
                     UIApplication.didBecomeActiveNotification] {
            observers.append(center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                self?.refreshBattery()
            })
        }
        monitor.pathUpdateHandler = { [weak self] path in
            let ok = path.status == .satisfied
            let next = StatusSnapshot.Network(
                reachable: ok,
                wifiInUse: ok && path.usesInterfaceType(.wifi),
                cellularInUse: ok && path.usesInterfaceType(.cellular),
                otherInUse: ok && !path.usesInterfaceType(.wifi) && !path.usesInterfaceType(.cellular),
                constrained: path.isConstrained,
                expensive: path.isExpensive
            )
            DispatchQueue.main.async { [weak self] in
                self?.snapshot.network = next
            }
        }
        monitor.start(queue: queue)
    }

    func refreshBattery() {
        let device = UIDevice.current
        let value = Double(device.batteryLevel)
        var next = snapshot
        next.battery = (0...1).contains(value) ? value : nil
        next.full = device.batteryState == .full
        switch device.batteryState {
        case .charging: next.charging = true
        case .full, .unplugged: next.charging = false
        case .unknown: next.charging = nil
        @unknown default: next.charging = nil
        }
        snapshot = next
    }

    deinit {
        monitor.cancel()
        observers.forEach { NotificationCenter.default.removeObserver($0) }
    }
}
