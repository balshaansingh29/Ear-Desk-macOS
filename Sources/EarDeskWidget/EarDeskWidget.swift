import WidgetKit
import SwiftUI

struct EarDeskWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> EarDeskEntry {
        EarDeskEntry(date: Date(), state: SharedDeviceBatteryState(
            isConnected: true,
            deviceName: "Ear (a)",
            modelBase: "B164",
            leftLevel: 85,
            leftCharging: false,
            rightLevel: 90,
            rightCharging: false,
            caseLevel: 65,
            caseCharging: true,
            ancMode: "high"
        ))
    }

    func getSnapshot(in context: Context, completion: @escaping (EarDeskEntry) -> Void) {
        let state = SharedDeviceBatteryState.load()
        completion(EarDeskEntry(date: Date(), state: state))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<EarDeskEntry>) -> Void) {
        let state = SharedDeviceBatteryState.load()
        let entry = EarDeskEntry(date: Date(), state: state)
        // Refresh every 15 minutes or when system refreshes
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}

struct EarDeskEntry: TimelineEntry {
    let date: Date
    let state: SharedDeviceBatteryState
}

struct EarDeskWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    var entry: EarDeskEntry

    private var shortANCLabel: String? {
        guard let raw = entry.state.ancMode?.trimmingCharacters(in: .whitespacesAndNewlines),
              !raw.isEmpty else { return nil }
        let upper = raw.uppercased()
        if upper.contains("ADAPTIVE") { return "ADAPTIVE" }
        if upper.contains("HIGH") { return "ANC HIGH" }
        if upper.contains("MID") { return "ANC MID" }
        if upper.contains("LOW") { return "ANC LOW" }
        if upper.contains("TRANSP") { return "TRANSP" }
        if upper.contains("OFF") { return "OFF" }
        return String(upper.prefix(8))
    }

    private var codecBadge: String? {
        guard let raw = entry.state.audioCodec?.uppercased(),
              raw == "LDAC" || raw == "LHDC" else { return nil }
        return raw
    }

    private var backgroundView: some View {
        LinearGradient(
            colors: [
                Color(red: 0.08, green: 0.08, blue: 0.09),
                Color(red: 0.04, green: 0.04, blue: 0.05)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var body: some View {
        Group {
            if entry.state.isConnected {
                connectedView
            } else {
                disconnectedView
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .modifier(WidgetContainerBackgroundModifier(background: backgroundView))
    }

    private var disconnectedView: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                    .frame(width: 46, height: 46)
                Image(systemName: "earbuds")
                    .font(.system(size: 20, weight: .ultraLight))
                    .foregroundColor(Color.white.opacity(0.45))
                Circle()
                    .fill(Color(red: 0.88, green: 0.12, blue: 0.12))
                    .frame(width: 5, height: 5)
                    .offset(x: 16, y: -16)
            }

            Text("NO EARBUDS")
                .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                .tracking(1.2)
                .foregroundColor(.white)

            Text("Connect in Ear-Desk")
                .font(.system(size: 8.5, design: .monospaced))
                .foregroundColor(Color.white.opacity(0.4))
        }
        .padding(12)
    }

    private var connectedView: some View {
        VStack(alignment: .leading, spacing: family == .systemSmall ? 10 : 12) {
            // Header
            HStack(spacing: 6) {
                Circle()
                    .fill(Color(red: 0.2, green: 0.85, blue: 0.4))
                    .frame(width: 6, height: 6)

                Text(entry.state.deviceName.uppercased())
                    .font(.system(size: family == .systemSmall ? 9.5 : 11, weight: .heavy, design: .monospaced))
                    .tracking(0.8)
                    .foregroundColor(.white)
                    .lineLimit(1)

                Spacer(minLength: 4)

                if family == .systemMedium, let codec = codecBadge {
                    pillBadge(codec, accent: true)
                }

                if let anc = shortANCLabel {
                    pillBadge(anc, accent: false)
                }
            }

            Rectangle()
                .fill(Color.white.opacity(0.08))
                .frame(height: 1)

            // Battery Rings
            HStack(spacing: family == .systemSmall ? 8 : 22) {
                if let stereo = entry.state.stereoLevel {
                    batteryRing(
                        label: entry.state.deviceName.lowercased().contains("headphone") ? "HEADSET" : "STEREO",
                        level: stereo,
                        charging: entry.state.stereoCharging
                    )
                } else {
                    if let left = entry.state.leftLevel {
                        batteryRing(label: "L", level: left, charging: entry.state.leftCharging)
                    }
                    if let right = entry.state.rightLevel {
                        batteryRing(label: "R", level: right, charging: entry.state.rightCharging)
                    }
                }

                if let caseLvl = entry.state.caseLevel {
                    batteryRing(label: "CASE", level: caseLvl, charging: entry.state.caseCharging)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)

            if family == .systemSmall, let codec = codecBadge {
                HStack {
                    Spacer()
                    pillBadge(codec, accent: true)
                    Spacer()
                }
            }
        }
        .padding(family == .systemSmall ? 11 : 14)
    }

    private func pillBadge(_ text: String, accent: Bool) -> some View {
        Text(text)
            .font(.system(size: 7.5, weight: .bold, design: .monospaced))
            .tracking(0.6)
            .lineLimit(1)
            .padding(.horizontal, 5)
            .padding(.vertical, 2)
            .background(
                accent ? Color(red: 0.88, green: 0.12, blue: 0.12).opacity(0.22) : Color.white.opacity(0.10),
                in: Capsule()
            )
            .overlay(
                Capsule()
                    .strokeBorder(
                        accent ? Color(red: 0.88, green: 0.12, blue: 0.12).opacity(0.55) : Color.white.opacity(0.12),
                        lineWidth: 0.5
                    )
            )
            .foregroundColor(accent ? Color(red: 1.0, green: 0.45, blue: 0.45) : Color.white.opacity(0.85))
    }

    private func batteryRing(label: String, level: Int, charging: Bool) -> some View {
        let size: CGFloat = family == .systemSmall ? 36 : 48
        let stroke: CGFloat = family == .systemSmall ? 3.5 : 4.2
        let ringColor: Color = charging
            ? Color(red: 0.2, green: 0.85, blue: 0.4)
            : (level <= 20 ? Color(red: 0.88, green: 0.12, blue: 0.12) : .white)

        return VStack(spacing: 4) {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.12), lineWidth: stroke)
                    .frame(width: size, height: size)

                Circle()
                    .trim(from: 0.0, to: CGFloat(max(0.05, min(1.0, Double(level) / 100.0))))
                    .stroke(ringColor, style: StrokeStyle(lineWidth: stroke, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: size, height: size)

                VStack(spacing: 0) {
                    if charging {
                        Image(systemName: "bolt.fill")
                            .font(.system(size: family == .systemSmall ? 7 : 8.5, weight: .bold))
                            .foregroundColor(Color(red: 0.2, green: 0.85, blue: 0.4))
                    }
                    Text("\(level)%")
                        .font(.system(size: family == .systemSmall ? 8.5 : 10.5, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                }
            }

            Text(label)
                .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                .tracking(0.8)
                .foregroundColor(Color.white.opacity(0.55))
        }
    }
}

private struct WidgetContainerBackgroundModifier<BG: View>: ViewModifier {
    let background: BG

    func body(content: Content) -> some View {
        if #available(macOS 14.0, *) {
            content.containerBackground(for: .widget) {
                background
            }
        } else {
            content.background(background)
        }
    }
}

struct EarDeskWidget: Widget {
    let kind: String = "EarDeskWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: EarDeskWidgetProvider()) { entry in
            EarDeskWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Ear-Desk Status")
        .description("View live battery percentages for your Nothing earbuds directly on macOS.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

@main
struct EarDeskWidgetBundle: WidgetBundle {
    var body: some Widget {
        EarDeskWidget()
    }
}
