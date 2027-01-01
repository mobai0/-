import SwiftUI

private let mint = Color(red: 0.18, green: 0.76, blue: 0.64)

struct Dashboard: View {
    @StateObject private var monitor = PublicDeviceMonitor()
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var compact = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("TriPulse").font(.system(size: 29, weight: .semibold, design: .rounded))
                        Text("三合一状态 · 设备实时读取")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    Spacer()
                    TriIndicator(status: monitor.snapshot, reduceMotion: reduceMotion)
                        .frame(width: 76, height: 44)
                        .accessibilityHidden(true)
                }

                VStack(spacing: 16) {
                    Picker("显示尺寸", selection: $compact) {
                        Text("放大").tag(false)
                        Text("紧凑").tag(true)
                    }
                    .pickerStyle(.segmented)

                    ZStack {
                        RoundedRectangle(cornerRadius: 24)
                            .fill(scheme == .dark ? Color.white.opacity(0.035) : Color.black.opacity(0.025))
                        TriIndicator(status: monitor.snapshot, reduceMotion: reduceMotion)
                            .frame(width: compact ? 93 : 284, height: compact ? 54 : 165)
                    }
                    .frame(height: 225)
                    .animation(reduceMotion ? nil : .spring(response: 0.43, dampingFraction: 0.82), value: compact)
                    Text("实时 App 内预览")
                        .font(.caption).foregroundStyle(.secondary)
                }
                .padding(18)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 29))

                VStack(spacing: 0) {
                    detail("电量", icon: "battery.75percent",
                           value: monitor.snapshot.battery == nil ? "不可读取" : monitor.snapshot.batteryPercent + "%",
                           note: monitor.snapshot.full ? "已充满" : (monitor.snapshot.charging == true ? "正在充电" : monitor.snapshot.charging == false ? "未在充电" : "充电状态未知"))
                    Divider().padding(.leading, 44)
                    detail("Wi-Fi", icon: "wifi",
                           value: routeLabel(monitor.snapshot.network?.wifiInUse),
                           note: "信号强度：未获公开接口")
                    Divider().padding(.leading, 44)
                    detail("蜂窝网络", icon: "antenna.radiowaves.left.and.right",
                           value: routeLabel(monitor.snapshot.network?.cellularInUse),
                           note: "信号强度：未获公开接口")
                }
                .padding(.horizontal, 18)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22))

                VStack(alignment: .leading, spacing: 8) {
                    Label("系统适配尚未启用", systemImage: "lock.shield")
                        .font(.subheadline.weight(.semibold))
                    Text("这是原生 App 内的实时原型，不替换系统状态栏。网络仅表示当前数据路径是否使用该接口，不代表信号格数、Wi-Fi 开关或 SIM 注册状态。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("无账号、无服务器、无私有权限。")
                        .font(.caption).foregroundStyle(.secondary)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(scheme == .dark ? Color.white.opacity(0.045) : Color.black.opacity(0.035),
                            in: RoundedRectangle(cornerRadius: 18))
            }
            .padding(22)
        }
        .background {
            LinearGradient(colors: scheme == .dark
                           ? [Color(red: 0.04, green: 0.07, blue: 0.09), .black]
                           : [Color(red: 0.91, green: 0.97, blue: 0.96), Color(white: 0.99)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()
        }
    }

    private func routeLabel(_ active: Bool?) -> String {
        guard let active else { return "检测中" }
        return active ? "使用中" : "未用于当前路径"
    }

    private func detail(_ title: String, icon: String, value: String, note: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(mint)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.subheadline.weight(.medium))
                Text(note).font(.caption).foregroundStyle(.secondary)
            }
            Spacer(minLength: 5)
            Text(value).font(.subheadline.weight(.semibold)).multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 14)
    }
}

/// An original asymmetric capsule: circular energy gauge and two independent
/// transport nodes. Same view scales down to compact UI.
struct TriIndicator: View {
    let status: StatusSnapshot
    var reduceMotion: Bool = false
    @Environment(\.colorScheme) private var scheme

    private var batteryColor: Color {
        if status.charging == true || status.full { return mint }
        if let battery = status.battery, battery <= 0.2 { return .orange }
        return scheme == .dark ? .white : Color(red: 0.05, green: 0.18, blue: 0.22)
    }

    var body: some View {
        GeometryReader { geo in
            let scale = min(geo.size.width / 284, geo.size.height / 165)
            let ink: Color = scheme == .dark ? .white : Color(red: 0.06, green: 0.16, blue: 0.19)
            ZStack {
                RoundedRectangle(cornerRadius: 52)
                    .fill(scheme == .dark ? Color(red: 0.075, green: 0.10, blue: 0.12) : .white)
                    .overlay(RoundedRectangle(cornerRadius: 52).strokeBorder(ink.opacity(0.10), lineWidth: 1.4))
                    .shadow(color: .black.opacity(0.12), radius: 18, y: 9)

                HStack(spacing: 14) {
                    ZStack {
                        Circle().stroke(ink.opacity(0.09), lineWidth: 10)
                        if let level = status.battery {
                            Circle().trim(from: 0, to: min(1, max(0, level)))
                                .stroke(batteryColor, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                                .animation(reduceMotion ? nil : .easeInOut(duration: 0.35), value: level)
                        }
                        if status.charging == true && !reduceMotion {
                            TimelineView(.animation(minimumInterval: 1.0/24)) { context in
                                let t = context.date.timeIntervalSinceReferenceDate
                                Circle().stroke(mint.opacity(0.12 + 0.12 * (1 + sin(t * 3)) / 2), lineWidth: 3)
                                    .padding(-7)
                            }
                        }
                        VStack(spacing: 1) {
                            Text(status.batteryPercent)
                                .font(.system(size: 41, weight: .semibold, design: .rounded))
                                .monospacedDigit()
                                .foregroundStyle(ink)
                            Image(systemName: status.charging == true ? "bolt.fill" : status.full ? "checkmark" : "percent")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(batteryColor)
                        }
                    }
                    .frame(width: 111, height: 111)
                    Rectangle()
                        .fill(ink.opacity(0.10))
                        .frame(width: 1, height: 89)
                    VStack(spacing: 12) {
                        node(symbol: "wifi", active: status.network?.wifiInUse, ink: ink)
                        node(symbol: "antenna.radiowaves.left.and.right", active: status.network?.cellularInUse, ink: ink)
                    }
                    .frame(width: 84)
                }
            }
            .frame(width: 284, height: 165)
            .scaleEffect(scale)
            .frame(width: geo.size.width, height: geo.size.height)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("电量 " + status.batteryPercent
                + "，Wi-Fi " + description(status.network?.wifiInUse)
                + "，蜂窝网络 " + description(status.network?.cellularInUse))
        }
    }

    private func description(_ value: Bool?) -> String {
        value == true ? "当前路径使用中" : value == false ? "未用于当前路径" : "未知"
    }

    private func node(symbol: String, active: Bool?, ink: Color) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(active == true ? ink : ink.opacity(0.32))
                .frame(width: 34)
            Circle()
                .fill(active == true ? mint : active == false ? ink.opacity(0.16) : .orange.opacity(0.55))
                .frame(width: 9, height: 9)
        }
        .frame(width: 76, height: 43)
        .background(ink.opacity(0.045), in: RoundedRectangle(cornerRadius: 15))
    }
}
