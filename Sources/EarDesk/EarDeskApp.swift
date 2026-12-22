import SwiftUI
import AppKit
import EarDeskCore

@MainActor
func openSettingsWindow() {
    NSApp.activate(ignoringOtherApps: true)
    NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
        for window in NSApp.windows {
            let title = window.title.lowercased()
            let className = window.className
            if title.contains("settings") || title.contains("preferences") || className.contains("Preferences") {
                if window.isMiniaturized {
                    window.deminiaturize(nil)
                }
                window.setIsVisible(true)
                window.makeKeyAndOrderFront(nil)
                window.orderFrontRegardless()
                NSApp.activate(ignoringOtherApps: true)
                return
            }
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        UserDefaults.standard.set(false, forKey: "menuBarOnlyEnabled")
        NSApp.setActivationPolicy(.regular)
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            for window in sender.windows {
                let title = window.title.lowercased()
                if title.contains("settings") || title.contains("preferences") || window.className.contains("Preferences") {
                    continue
                }
                if window.isMiniaturized {
                    window.deminiaturize(nil)
                }
                window.setIsVisible(true)
                window.makeKeyAndOrderFront(nil)
                sender.activate(ignoringOtherApps: true)
                return false
            }
        }
        return true
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }
}

@main
struct EarDeskApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var controller = EarbudsController()
    @StateObject private var updater = AppUpdater.shared
    @StateObject private var iconManager = AppIconManager.shared

    var body: some Scene {
        WindowGroup("Ear-Desk") {
            ContentView()
                .background(WindowAccessor())
                .environmentObject(controller)
                .environmentObject(updater)
                .environmentObject(iconManager)
        }
        .defaultSize(width: 1120, height: 800)
        .windowResizability(.contentMinSize)
        Settings {
            SettingsView()
                .environmentObject(controller)
                .environmentObject(updater)
                .environmentObject(iconManager)
        }
        .commands {
            // Remove the macOS system "Services" menu
            CommandGroup(replacing: .systemServices) {}

            CommandGroup(after: .appInfo) {
                Button("Check for Updates…") {
                    Task {
                        await updater.checkForUpdates(manual: true)
                    }
                    openSettingsWindow()
                }
            }
        }

        MenuBarExtra(isInserted: .constant(true)) {
            MenuBarPopoverView()
                .environmentObject(controller)
                .environmentObject(updater)
        } label: {
            HStack(spacing: 3) {
                if let image = controller.menuBarIcon {
                    Image(nsImage: image)
                        .renderingMode(.template)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 18, height: 18)
                        .accessibilityLabel("Ear-Desk")
                } else {
                    Image(systemName: controller.model?.systemIconName ?? "earbuds")
                        .symbolRenderingMode(.monochrome)
                        .accessibilityLabel("Ear-Desk")
                }
                if controller.showMenuBarBatteryPercentage, let pct = controller.primaryBatteryPercentageString {
                    Text(pct)
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                }
            }
        }
        .menuBarExtraStyle(.window)
    }
}




struct MenuContent: View {
    @EnvironmentObject var ctl: EarbudsController
    @EnvironmentObject var updater: AppUpdater
    @ObservedObject var iconManager = AppIconManager.shared
    @ObservedObject var hotkeyManager = GlobalHotkeyManager.shared
    @ObservedObject var typoManager = TypographyManager.shared

    private func bringAppToFront() {
        // If dock icon is hidden, keep accessory or switch to regular temporarily to activate window
        NSApp.activate(ignoringOtherApps: true)

        DispatchQueue.main.async {
            // Find existing main window without spawning a new one
            for window in NSApp.windows {
                let className = window.className
                if className.contains("StatusBarWindow") || className.contains("MenuBarExtra") || className.contains("NSStatusBar") {
                    continue
                }
                // Unminimize if minimized and bring to front
                if window.isMiniaturized {
                    window.deminiaturize(nil)
                }
                window.setIsVisible(true)
                window.makeKeyAndOrderFront(nil)
                window.orderFrontRegardless()
                return
            }
        }
    }

    var body: some View {
        Button("Open Ear-Desk") {
            bringAppToFront()
        }
        Divider()

        if ctl.link == .connected {
            // Device header & Battery
            Button(ctl.deviceName) {
                bringAppToFront()
            }
            if let s = ctl.battery.stereo {
                Text("Headphones: \(s.level)%\(s.charging ? " ⚡" : "")")
            } else {
                let label: String = {
                    var items: [String] = []
                    if let l = ctl.battery.left { items.append("L: \(l.level)%\(l.charging ? "⚡" : "")") }
                    if let r = ctl.battery.right { items.append("R: \(r.level)%\(r.charging ? "⚡" : "")") }
                    if let c = ctl.battery.caseCell { items.append("Case: \(c.level)%\(c.charging ? "⚡" : "")") }
                    return items.joined(separator: "  ·  ")
                }()
                if !label.isEmpty {
                    Text(label)
                }
            }

            Divider()

            // MARK: Noise Control Menu Switcher
            if ctl.model?.hasANC ?? true {
                Menu("Noise Control") {
                    let hasAdaptive = ctl.model?.anc?.contains(.strengthAdaptive) == true
                    Button {
                        ctl.setANC(hasAdaptive ? .adaptive : .high)
                    } label: {
                        HStack {
                            Text(hasAdaptive ? "Adaptive Noise Cancellation" : "High Noise Cancellation")
                            if ctl.anc == .high || ctl.anc == .adaptive {
                                Image(systemName: "checkmark")
                            }
                        }
                    }

                    if ctl.model?.anc?.contains(.transparency) ?? true {
                        Button {
                            ctl.setANC(.transparency)
                        } label: {
                            HStack {
                                Text("Transparency")
                                if ctl.anc == .transparency {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }

                    Button {
                        ctl.setANC(.off)
                    } label: {
                        HStack {
                            Text("Off")
                            if ctl.anc == .off {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            }

            // MARK: Equaliser Menu Switcher
            Menu("Equaliser") {
                if case .listeningMode(let presets)? = ctl.model?.eqStyle {
                    ForEach(presets, id: \.wire) { p in
                        Button {
                            ctl.setEQ(wire: p.wire)
                        } label: {
                            HStack {
                                Text(p.name)
                                if ctl.eqWire == p.wire {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } else {
                    let classic: [(String, UInt8)] = [
                        ("Balanced", 0), ("More Voice", 1), ("More Treble", 2), ("More Bass", 3), ("Custom", 6)
                    ]
                    ForEach(classic, id: \.1) { item in
                        Button {
                            ctl.setEQ(wire: item.1)
                        } label: {
                            HStack {
                                Text(item.0)
                                if ctl.eqWire == item.1 {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                }
            }

            // MARK: Spatial Audio Menu Switcher (if supported)
            if let modes = ctl.model?.supportedSpatialModes, !modes.isEmpty {
                Menu("Spatial Audio") {
                    ForEach(modes) { mode in
                        Button {
                            ctl.setSpatialAudio(mode)
                        } label: {
                            HStack {
                                Text(mode.title)
                                if ctl.spatialAudio == mode {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                }
            }

            // MARK: Ultra Bass Menu Switcher (if supported)
            if ctl.model?.supportsBassEnhance ?? false {
                Menu("Ultra Bass") {
                    Button {
                        ctl.setBass(enabled: !ctl.bassEnabled, level: ctl.bassLevel)
                    } label: {
                        HStack {
                            Text(ctl.bassEnabled ? "Enabled" : "Disabled")
                            if ctl.bassEnabled { Image(systemName: "checkmark") }
                        }
                    }
                    Divider()
                    let maxLvl = (ctl.model?.threeStageBass ?? false) ? 2 : 5
                    ForEach(0...maxLvl, id: \.self) { lvl in
                        Button {
                            ctl.setBass(enabled: true, level: lvl)
                        } label: {
                            HStack {
                                Text("Level \(lvl)")
                                if ctl.bassEnabled && ctl.bassLevel == lvl {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                }
            }

            // MARK: Dual Connection Menu Switcher (if supported)
            if ctl.model?.supportsDualConnection ?? true {
                Menu("Dual Connection") {
                    Button {
                        ctl.setDualConnection(!ctl.dualConnectionEnabled)
                    } label: {
                        HStack {
                            Text(ctl.dualConnectionEnabled ? "Enabled" : "Disabled")
                            if ctl.dualConnectionEnabled { Image(systemName: "checkmark") }
                        }
                    }

                    if !ctl.dualDevices.isEmpty {
                        Divider()
                        ForEach(ctl.dualDevices) { dev in
                            Button {
                                if !dev.isCurrentHost {
                                    ctl.setDualDeviceConnected(mac: dev.mac, connect: !dev.isConnected)
                                }
                            } label: {
                                HStack {
                                    Text("\(dev.name)\(dev.isCurrentHost ? " (This Mac)" : "")")
                                    if dev.isConnected {
                                        Image(systemName: "link")
                                    }
                                }
                            }
                            .disabled(dev.isCurrentHost)
                        }
                    }
                }
            }

            Divider()
            Button("Disconnect") { ctl.disconnect() }
        } else {
            Text("Not Connected")
        }

        Divider()
        Toggle("Launch at Login", isOn: Binding(get: { ctl.launchAtLogin }, set: ctl.setLaunchAtLogin))
        Toggle("Hide Dock Icon (Menu Bar Only)", isOn: Binding(get: { ctl.menuBarOnly }, set: ctl.setMenuBarOnly))
        Toggle("Show Battery Percentage in Menu Bar", isOn: Binding(get: { ctl.showMenuBarBatteryPercentage }, set: ctl.setMenuBarBatteryPercentage))

        if case .updateAvailable(let ver, _, _) = updater.status {
            Divider()
            Button("✨ Update Available (v\(ver))") {
                bringAppToFront()
            }
        }

        Divider()
        Button("Quit Ear-Desk") { NSApplication.shared.terminate(nil) }
            .keyboardShortcut("q")
    }
}


// MARK: - Interactive Menu Bar Popover View (Native macOS Control Center Style)

private struct MacControlTileButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.975 : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.8), value: configuration.isPressed)
    }
}

private struct MacCircularIconButton: View {
    let systemName: String
    let helpText: String
    let action: () -> Void

    @State private var isHovered = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(isHovered ? Color.primary : Color.secondary)
                .frame(width: 26, height: 26)
                .background(
                    Circle()
                        .fill(Color.primary.opacity(isHovered ? (colorScheme == .dark ? 0.16 : 0.11) : (colorScheme == .dark ? 0.09 : 0.06)))
                )
                .overlay(
                    Circle()
                        .strokeBorder(Color.primary.opacity(colorScheme == .dark ? 0.12 : 0.08), lineWidth: 0.5)
                )
        }
        .buttonStyle(MacControlTileButtonStyle())
        .onHover { isHovered = $0 }
        .help(helpText)
    }
}

private struct MacFooterButton: View {
    let title: String
    let systemName: String?
    var trailingHint: String? = nil
    let action: () -> Void

    @State private var isHovered = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if let systemName {
                    Image(systemName: systemName)
                        .font(.system(size: 10.5, weight: .medium))
                }
                Text(title)
                    .font(.system(size: 11.5, weight: .medium))
                if let trailingHint {
                    Text(trailingHint)
                        .font(.system(size: 10, weight: .regular))
                        .foregroundStyle(.tertiary)
                }
            }
            .foregroundStyle(isHovered ? Color.primary : Color.secondary)
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(isHovered ? Color.primary.opacity(colorScheme == .dark ? 0.11 : 0.07) : Color.clear)
            )
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
    }
}

private struct PopoverHeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        let next = nextValue()
        if next > 0 { value = next }
    }
}

private struct PopoverWindowExpander: NSViewRepresentable {
    var contentHeight: CGFloat

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        view.setFrameSize(.zero)
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        guard contentHeight > 80 else { return }
        let targetHeight = ceil(contentHeight)
        guard abs(context.coordinator.lastHeight - targetHeight) > 0.5 else { return }
        context.coordinator.lastHeight = targetHeight

        DispatchQueue.main.async {
            guard let window = nsView.window else { return }
            let className = window.className
            guard className.contains("StatusBar") || className.contains("MenuBarExtra") || className.contains("Popover") else {
                return
            }
            let current = window.frame
            guard abs(current.height - targetHeight) > 0.5 else { return }
            // Keep top edge anchored to the menu bar so the popup expands/collapses downward smoothly.
            let newOriginY = current.maxY - targetHeight
            let targetFrame = NSRect(x: current.origin.x, y: newOriginY, width: current.width, height: targetHeight)
            window.contentView?.invalidateIntrinsicContentSize()
            NSAnimationContext.runAnimationGroup { ctx in
                ctx.duration = 0.22
                ctx.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                ctx.allowsImplicitAnimation = true
                window.animator().setFrame(targetFrame, display: true)
            }
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }
    final class Coordinator { var lastHeight: CGFloat = 0 }
}

struct MenuBarPopoverView: View {
    @EnvironmentObject var ctl: EarbudsController
    @EnvironmentObject var updater: AppUpdater
    @ObservedObject var iconManager = AppIconManager.shared
    @ObservedObject var hotkeyManager = GlobalHotkeyManager.shared
    @Environment(\.colorScheme) private var colorScheme

    @Namespace private var ancNamespace
    @Namespace private var strengthNamespace
    @Namespace private var spatialNamespace

    @State private var showEQPicker = false
    @State private var showBassLevels = false
    @State private var hoveredTileID: String? = nil
    @State private var measuredHeight: CGFloat = 0

    private var moduleFill: Color {
        Color.primary.opacity(colorScheme == .dark ? 0.065 : 0.045)
    }

    private var moduleHoverFill: Color {
        Color.primary.opacity(colorScheme == .dark ? 0.105 : 0.075)
    }

    private var moduleBorder: Color {
        Color.primary.opacity(colorScheme == .dark ? 0.10 : 0.08)
    }

    private var insetWellFill: Color {
        colorScheme == .dark ? Color.black.opacity(0.26) : Color.black.opacity(0.06)
    }

    private func bringAppToFront() {
        NSApp.activate(ignoringOtherApps: true)
        DispatchQueue.main.async {
            for window in NSApp.windows {
                let className = window.className
                if className.contains("StatusBarWindow") || className.contains("MenuBarExtra") || className.contains("NSStatusBar") {
                    continue
                }
                if window.isMiniaturized {
                    window.deminiaturize(nil)
                }
                window.setIsVisible(true)
                window.makeKeyAndOrderFront(nil)
                window.orderFrontRegardless()
                return
            }
        }
    }

    private var availableANCModes: [ANCMode] {
        guard let caps = ctl.model?.anc else { return ANCMode.allCases }
        var modes: [ANCMode] = [.off]
        if caps.contains(.transparency) { modes.append(.transparency) }
        if caps.contains(.strengthBase) { modes.append(.high) }
        if caps.contains(.strengthMid) { modes.append(.mid) }
        if caps.contains(.strengthBase) { modes.append(.low) }
        if caps.contains(.strengthAdaptive) { modes.append(.adaptive) }
        if !caps.contains(.strengthBase) { modes.append(.high) }
        return modes
    }

    private var availableStrengths: [ANCMode] {
        availableANCModes.filter { $0 == .high || $0 == .mid || $0 == .low || $0 == .adaptive }
    }

    private var isNCActive: Bool {
        ctl.anc == .high || ctl.anc == .mid || ctl.anc == .low || ctl.anc == .adaptive
    }

    private var eqPresets: [(name: String, wire: UInt8)] {
        switch ctl.model?.eqStyle {
        case .listeningMode(let p)?: return p
        default: return [("Balanced", 0), ("More Voice", 1), ("More Treble", 2), ("More Bass", 3), ("Custom", 6)]
        }
    }

    private var currentEQName: String {
        eqPresets.first(where: { $0.wire == ctl.eqWire })?.name ?? "Balanced"
    }

    private var headerSubtitle: String {
        if ctl.link == .connected {
            let modelName = ctl.model?.displayName ?? "Connected"
            return ctl.firmware.isEmpty ? modelName : "\(modelName) · FW \(ctl.firmware)"
        }
        return ctl.isAwaitingReboot ? "Rebooting…" : "Not Connected"
    }

    private var activeANCLabel: String {
        guard let anc = ctl.anc else { return "—" }
        switch anc {
        case .off: return "Off"
        case .transparency: return "Transparency"
        case .low: return "Low"
        case .mid: return "Mid"
        case .high: return "High"
        case .adaptive: return "Adaptive"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // MARK: Native macOS Control Center Header
            HStack(alignment: .center, spacing: 10) {
                ZStack(alignment: .bottomTrailing) {
                    Circle()
                        .fill(moduleFill)
                        .frame(width: 36, height: 36)
                        .overlay(
                            Group {
                                if ctl.link == .connected, let img = ProductAssets.image(for: ctl.model?.base) {
                                    Image(nsImage: img)
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .padding(4)
                                } else {
                                    Image(systemName: ctl.model?.systemIconName ?? "headphones")
                                        .font(.system(size: 15, weight: .medium))
                                        .foregroundStyle(ctl.link == .connected ? Color.primary : Color.secondary)
                                }
                            }
                        )
                        .overlay(Circle().strokeBorder(moduleBorder, lineWidth: 0.5))

                    Circle()
                        .fill(ctl.link == .connected ? Color.green : Color.secondary.opacity(0.55))
                        .frame(width: 9, height: 9)
                        .overlay(Circle().strokeBorder(colorScheme == .dark ? Color.black.opacity(0.7) : Color.white.opacity(0.9), lineWidth: 1.5))
                        .offset(x: 1, y: 1)
                }

                VStack(alignment: .leading, spacing: 1.5) {
                    Text(ctl.link == .connected ? ctl.deviceName : "Ear-Desk")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)

                    Text(headerSubtitle)
                        .font(.system(size: 11, weight: .regular))
                        .foregroundStyle(ctl.isAwaitingReboot ? Color.orange : Color.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 4)

                HStack(spacing: 6) {
                    MacCircularIconButton(
                        systemName: "arrow.up.left.and.arrow.down.right",
                        helpText: "Open Ear-Desk"
                    ) {
                        bringAppToFront()
                    }

                    MacCircularIconButton(
                        systemName: "gearshape",
                        helpText: "Settings (⌘,)"
                    ) {
                        openSettingsWindow()
                    }
                }
            }
            .padding(.horizontal, 2)

            if ctl.link == .connected {
                // Status / Reboot / Exclusivity banner
                if ctl.isAwaitingReboot {
                    HStack(spacing: 8) {
                        ProgressView()
                            .controlSize(.small)
                            .scaleEffect(0.78)
                        Text("Applying \(ctl.rebootReason)…")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.primary)
                        Spacer()
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(Color.accentColor.opacity(0.14), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Color.accentColor.opacity(0.30), lineWidth: 0.5))
                } else if let notice = ctl.exclusivityNotice {
                    HStack(spacing: 7) {
                        Image(systemName: "info.circle.fill")
                            .font(.system(size: 11.5))
                            .foregroundStyle(.orange)
                        Text(notice)
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundStyle(.primary)
                            .lineLimit(2)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Color.orange.opacity(0.28), lineWidth: 0.5))
                }

                // MARK: Battery Cards
                HStack(spacing: 7) {
                    if let s = ctl.battery.stereo {
                        batteryCard(label: "Battery", badge: "H", level: s.level, charging: s.charging, isWide: true)
                    } else {
                        if let l = ctl.battery.left {
                            batteryCard(label: "Left", badge: "L", level: l.level, charging: l.charging, isWide: false)
                        }
                        if let r = ctl.battery.right {
                            batteryCard(label: "Right", badge: "R", level: r.level, charging: r.charging, isWide: false)
                        }
                        if let c = ctl.battery.caseCell {
                            batteryCard(label: "Case", badge: "C", level: c.level, charging: c.charging, isWide: false)
                        }
                    }
                }

                // MARK: Noise Control Module
                if ctl.model?.hasANC ?? true {
                    VStack(alignment: .leading, spacing: 9) {
                        HStack {
                            Text("Noise Control")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.primary)
                            Spacer()
                            Text(activeANCLabel)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(isNCActive ? Color.accentColor : Color.secondary)
                        }

                        HStack(spacing: 3) {
                            if !availableStrengths.isEmpty {
                                ancSegment(
                                    title: "Noise Canc.",
                                    icon: "ear.badge.waveform",
                                    isSelected: isNCActive
                                ) {
                                    if !isNCActive {
                                        let preferred = availableStrengths.contains(.adaptive) ? .adaptive : (availableStrengths.contains(.high) ? .high : availableStrengths[0])
                                        ctl.setANC(preferred)
                                    }
                                }
                            }

                            if availableANCModes.contains(.transparency) {
                                ancSegment(
                                    title: "Transparency",
                                    icon: "waveform",
                                    isSelected: ctl.anc == .transparency
                                ) {
                                    ctl.setANC(.transparency)
                                }
                            }

                            ancSegment(
                                title: "Off",
                                icon: "circle.slash",
                                isSelected: ctl.anc == .off
                            ) {
                                ctl.setANC(.off)
                            }
                        }
                        .padding(3)
                        .background(insetWellFill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))

                        if isNCActive && availableStrengths.count > 1 {
                            HStack(spacing: 2) {
                                ForEach(availableStrengths, id: \.self) { mode in
                                    ancStrengthSegment(mode: mode)
                                }
                            }
                            .padding(2.5)
                            .background(insetWellFill, in: Capsule())
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }
                    }
                    .padding(11)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(moduleFill, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).strokeBorder(moduleBorder, lineWidth: 0.5))
                    .animation(.spring(response: 0.26, dampingFraction: 0.82), value: isNCActive)
                    .animation(.spring(response: 0.24, dampingFraction: 0.82), value: ctl.anc)
                }

                // MARK: Spatial Audio Selector (matches Noise Control directly below it)
                let spatialModes = ctl.model?.supportedSpatialModes ?? []
                if !spatialModes.isEmpty {
                    let isBlocked = ctl.isSpatialBlockedByBass
                    let isActive = ctl.spatialAudio != .off && !isBlocked
                    VStack(alignment: .leading, spacing: 9) {
                        HStack {
                            Text("Spatial Audio")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.primary)
                            Spacer()
                            Text(isBlocked ? "Bass On" : ctl.spatialAudio.title)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(isActive ? Color.accentColor : Color.secondary)
                        }

                        HStack(spacing: 3) {
                            ForEach(spatialModes) { mode in
                                spatialSegment(mode: mode, isSelected: ctl.spatialAudio == mode && !isBlocked) {
                                    ctl.setSpatialAudio(mode)
                                }
                            }
                        }
                        .padding(3)
                        .background(insetWellFill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))

                        if isBlocked {
                            Text("Turn off Ultra Bass to enable Spatial Audio.")
                                .font(.system(size: 10))
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(11)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(moduleFill, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).strokeBorder(moduleBorder, lineWidth: 0.5))
                    .opacity(isBlocked ? 0.58 : 1.0)
                    .disabled(isBlocked)
                    .animation(.spring(response: 0.25, dampingFraction: 0.82), value: ctl.spatialAudio)
                    .animation(.spring(response: 0.25, dampingFraction: 0.82), value: isBlocked)
                }

                // MARK: Low Lag (Left) + Equaliser (Right of Low Lag)
                let eqBlocked = ctl.isEQBlockedByClipProMode
                HStack(spacing: 7) {
                    controlTileButton(
                        id: "lowLag",
                        title: "Low Lag",
                        subtitle: ctl.lowLatency ? "On" : "Off",
                        icon: ctl.lowLatency ? "bolt.horizontal.fill" : "bolt.horizontal",
                        isActive: ctl.lowLatency,
                        isExpanded: false,
                        showsChevron: false
                    ) {
                        ctl.setLowLatency(!ctl.lowLatency)
                    }

                    controlTileButton(
                        id: "equaliser",
                        title: "Equaliser",
                        subtitle: eqBlocked ? "Disabled" : currentEQName,
                        icon: "slider.vertical.3",
                        isActive: ctl.eqWire != 0 && !eqBlocked,
                        isExpanded: showEQPicker,
                        showsChevron: true
                    ) {
                        withAnimation(.spring(response: 0.26, dampingFraction: 0.82)) {
                            showEQPicker.toggle()
                            if showEQPicker { showBassLevels = false }
                        }
                    }
                    .disabled(eqBlocked)
                    .opacity(eqBlocked ? 0.48 : 1.0)
                }

                // Inline Expandable macOS Equaliser Drawer
                if showEQPicker && !eqBlocked {
                    VStack(alignment: .leading, spacing: 7) {
                        HStack {
                            Text("Equaliser Preset")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.secondary)
                            Spacer()
                            Button("Done") {
                                withAnimation(.spring(response: 0.24, dampingFraction: 0.82)) {
                                    showEQPicker = false
                                }
                            }
                            .buttonStyle(.plain)
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundStyle(Color.accentColor)
                        }

                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6)], spacing: 6) {
                            ForEach(eqPresets, id: \.wire) { preset in
                                let selected = ctl.eqWire == preset.wire
                                Button {
                                    withAnimation(.spring(response: 0.22, dampingFraction: 0.82)) {
                                        ctl.setEQ(wire: preset.wire)
                                    }
                                } label: {
                                    HStack(spacing: 5) {
                                        Text(preset.name)
                                            .font(.system(size: 11, weight: selected ? .semibold : .regular))
                                            .lineLimit(1)
                                        Spacer(minLength: 0)
                                        if selected {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 9.5, weight: .bold))
                                        }
                                    }
                                    .foregroundStyle(selected ? Color.white : Color.primary)
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 6.5)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .fill(selected ? Color.accentColor : Color.primary.opacity(colorScheme == .dark ? 0.08 : 0.055))
                                    )
                                }
                                .buttonStyle(MacControlTileButtonStyle())
                            }
                        }
                    }
                    .padding(10)
                    .background(moduleFill, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(moduleBorder, lineWidth: 0.5))
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }

                // MARK: Ultra Bass Row (expandable level selector when active)
                if ctl.model?.supportsBassEnhance ?? false {
                    let isReadOnly = !(ctl.model?.canWriteBassEnhance ?? true)
                    let isBlocked = ctl.isBassBlockedBySpatial
                    let isActive = ctl.bassEnabled && !isBlocked
                    let threeStage = ctl.model?.threeStageBass ?? false
                    let bassSubtitle: String = {
                        if isBlocked { return "Spatial On" }
                        if !isActive { return "Off" }
                        if threeStage {
                            return ctl.bassLevel == 0 ? "Low" : (ctl.bassLevel == 1 ? "Mid" : "High")
                        }
                        return "Level \(ctl.bassLevel)"
                    }()
                    let levelRange: [(level: Int, label: String)] = threeStage
                        ? [(0, "Low"), (1, "Mid"), (2, "High")]
                        : (1...5).map { ($0, "\($0)") }

                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8.5) {
                            Button {
                                guard !isReadOnly && !isBlocked else { return }
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.82)) {
                                    if isActive {
                                        showBassLevels.toggle()
                                        if showBassLevels { showEQPicker = false }
                                    } else {
                                        ctl.setBass(enabled: true, level: ctl.bassLevel == 0 ? (threeStage ? 1 : 3) : ctl.bassLevel)
                                        showBassLevels = true
                                        showEQPicker = false
                                    }
                                }
                            } label: {
                                HStack(spacing: 8.5) {
                                    ZStack {
                                        Circle()
                                            .fill(isActive ? Color.accentColor : Color.primary.opacity(colorScheme == .dark ? 0.11 : 0.08))
                                            .frame(width: 28, height: 28)
                                        Image(systemName: "waveform.path")
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundStyle(isActive ? .white : .primary)
                                    }

                                    VStack(alignment: .leading, spacing: 1) {
                                        Text("Ultra Bass")
                                            .font(.system(size: 11.5, weight: .semibold))
                                            .foregroundStyle(.primary)
                                            .lineLimit(1)
                                        Text(bassSubtitle)
                                            .font(.system(size: 10, weight: .regular))
                                            .foregroundStyle(isActive ? Color.accentColor : Color.secondary)
                                            .lineLimit(1)
                                    }

                                    Spacer(minLength: 4)

                                    if isActive && !isReadOnly {
                                        Image(systemName: showBassLevels ? "chevron.up" : "chevron.down")
                                            .font(.system(size: 9.5, weight: .semibold))
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)

                            Toggle(
                                "",
                                isOn: Binding(
                                    get: { isActive },
                                    set: { on in
                                        guard !isReadOnly && !isBlocked else { return }
                                        withAnimation(.spring(response: 0.25, dampingFraction: 0.82)) {
                                            ctl.setBass(enabled: on, level: ctl.bassLevel == 0 ? (threeStage ? 1 : 3) : ctl.bassLevel)
                                            showBassLevels = on
                                            if on { showEQPicker = false }
                                        }
                                    }
                                )
                            )
                            .toggleStyle(.switch)
                            .controlSize(.mini)
                            .labelsHidden()
                            .disabled(isReadOnly || isBlocked)
                        }

                        if showBassLevels && isActive && !isReadOnly {
                            HStack(spacing: 3) {
                                ForEach(levelRange, id: \.level) { item in
                                    let selected = ctl.bassLevel == item.level
                                    Button {
                                        withAnimation(.spring(response: 0.2, dampingFraction: 0.82)) {
                                            ctl.setBass(enabled: true, level: item.level)
                                        }
                                    } label: {
                                        Text(item.label)
                                            .font(.system(size: 10.5, weight: selected ? .semibold : .medium))
                                            .foregroundStyle(selected ? Color.primary : Color.secondary)
                                            .padding(.vertical, 5)
                                            .frame(maxWidth: .infinity)
                                            .background {
                                                if selected {
                                                    Capsule()
                                                        .fill(colorScheme == .dark ? Color.white.opacity(0.18) : Color.white)
                                                        .shadow(color: Color.black.opacity(0.12), radius: 2, y: 1)
                                                }
                                            }
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(2.5)
                            .background(insetWellFill, in: Capsule())
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }
                    }
                    .padding(.horizontal, 9.5)
                    .padding(.vertical, 9)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(moduleFill, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(isActive ? Color.accentColor.opacity(0.28) : moduleBorder, lineWidth: 0.5)
                    )
                    .disabled(isReadOnly || isBlocked)
                    .opacity((isReadOnly || isBlocked) ? 0.52 : 1.0)
                }
            } else {
                // MARK: Disconnected State (Native macOS)
                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(Color.primary.opacity(colorScheme == .dark ? 0.09 : 0.06))
                            .frame(width: 54, height: 54)
                        Image(systemName: "headphones")
                            .font(.system(size: 23, weight: .light))
                            .foregroundStyle(.secondary)
                    }

                    VStack(spacing: 3) {
                        Text("No Device Connected")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.primary)
                        Text("Open Ear-Desk to connect your Nothing or CMF audio device.")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }

                    Button {
                        bringAppToFront()
                    } label: {
                        Text("Open Ear-Desk")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7.5)
                            .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                    }
                    .buttonStyle(MacControlTileButtonStyle())
                }
                .padding(.vertical, 14)
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity)
                .background(moduleFill, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).strokeBorder(moduleBorder, lineWidth: 0.5))
            }

            // MARK: Native Footer Bar
            Divider()
                .opacity(0.65)
                .padding(.vertical, 1)

            HStack(spacing: 4) {
                MacFooterButton(title: "Open App", systemName: "macwindow") {
                    bringAppToFront()
                }

                if ctl.link == .connected {
                    Spacer(minLength: 2)
                    MacFooterButton(title: "Disconnect", systemName: "eject") {
                        ctl.disconnect()
                    }
                } else {
                    Spacer()
                }

                Spacer(minLength: 2)

                MacFooterButton(title: "Quit", systemName: nil, trailingHint: "⌘Q") {
                    NSApplication.shared.terminate(nil)
                }
            }
        }
        .padding(12)
        .frame(width: 324)
        .fixedSize(horizontal: false, vertical: true)
        .background(
            GeometryReader { geo in
                Color.clear
                    .preference(key: PopoverHeightKey.self, value: geo.size.height)
            }
        )
        .background(PopoverWindowExpander(contentHeight: measuredHeight))
        .background(.regularMaterial)
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(moduleBorder, lineWidth: 0.5)
        )
        .onPreferenceChange(PopoverHeightKey.self) { height in
            if abs(measuredHeight - height) > 0.5 {
                measuredHeight = height
            }
        }
        .onChange(of: ctl.link) { newLink in
            if newLink != .connected {
                showEQPicker = false
                showBassLevels = false
            }
        }
    }

    private func spatialIcon(for mode: SpatialAudioMode) -> String {
        switch mode {
        case .off: return "circle.slash"
        case .fixed: return "speaker.wave.2"
        case .headTracked: return "dot.radiowaves.left.and.right"
        case .concert: return "music.note"
        case .theatre: return "film"
        }
    }

    @ViewBuilder
    private func spatialSegment(mode: SpatialAudioMode, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.82)) {
                action()
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: spatialIcon(for: mode))
                    .font(.system(size: 14, weight: .medium))
                Text(mode.title)
                    .font(.system(size: 10, weight: isSelected ? .semibold : .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .foregroundStyle(isSelected ? Color.white : Color.primary.opacity(0.78))
            .padding(.vertical, 7.5)
            .frame(maxWidth: .infinity)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.accentColor)
                        .shadow(color: Color.accentColor.opacity(0.28), radius: 3, y: 1)
                        .matchedGeometryEffect(id: "menubar_spatial_mode", in: spatialNamespace)
                }
            }
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func batteryCard(label: String, badge: String, level: Int, charging: Bool, isWide: Bool) -> some View {
        let clamped = Double(max(0, min(100, level))) / 100.0
        let ringColor: Color = charging ? .green : (level <= 15 ? .red : .primary)

        HStack(spacing: 8) {
            ZStack {
                Circle()
                    .stroke(Color.primary.opacity(0.12), lineWidth: 2.6)
                    .frame(width: 28, height: 28)
                Circle()
                    .trim(from: 0, to: CGFloat(clamped))
                    .stroke(ringColor, style: StrokeStyle(lineWidth: 2.6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 28, height: 28)
                    .animation(.spring(response: 0.42, dampingFraction: 0.82), value: clamped)

                if charging {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 9.5, weight: .bold))
                        .foregroundStyle(.green)
                } else {
                    Text(badge)
                        .font(.system(size: 9.5, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
            }

            VStack(alignment: .leading, spacing: 0.5) {
                Text("\(level)%")
                    .font(.system(size: 12.5, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(level <= 15 && !charging ? Color.red : Color.primary)
                Text(label)
                    .font(.system(size: 10, weight: .regular))
                    .foregroundStyle(.secondary)
            }
            if isWide { Spacer() }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(moduleFill, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(charging ? Color.green.opacity(0.32) : moduleBorder, lineWidth: 0.5)
        )
    }

    @ViewBuilder
    private func ancSegment(title: String, icon: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.82)) {
                action()
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .medium))
                Text(title)
                    .font(.system(size: 10, weight: isSelected ? .semibold : .medium))
                    .lineLimit(1)
            }
            .foregroundStyle(isSelected ? Color.white : Color.primary.opacity(0.78))
            .padding(.vertical, 7.5)
            .frame(maxWidth: .infinity)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.accentColor)
                        .shadow(color: Color.accentColor.opacity(0.28), radius: 3, y: 1)
                        .matchedGeometryEffect(id: "menubar_anc_mode", in: ancNamespace)
                }
            }
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func ancStrengthSegment(mode: ANCMode) -> some View {
        let isSelected = ctl.anc == mode
        let text: String = {
            switch mode {
            case .high: return "High"
            case .mid: return "Mid"
            case .low: return "Low"
            case .adaptive: return "Adaptive"
            default: return mode.shortTitle.capitalized
            }
        }()
        Button {
            withAnimation(.spring(response: 0.22, dampingFraction: 0.82)) {
                ctl.setANC(mode)
            }
        } label: {
            Text(text)
                .font(.system(size: 10.5, weight: isSelected ? .semibold : .medium))
                .lineLimit(1)
                .foregroundStyle(isSelected ? Color.primary : Color.secondary)
                .padding(.vertical, 4.5)
                .frame(maxWidth: .infinity)
                .background {
                    if isSelected {
                        Capsule()
                            .fill(colorScheme == .dark ? Color.white.opacity(0.18) : Color.white)
                            .shadow(color: Color.black.opacity(0.12), radius: 2, y: 1)
                            .matchedGeometryEffect(id: "menubar_anc_strength", in: strengthNamespace)
                    }
                }
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func controlTileButton(
        id: String,
        title: String,
        subtitle: String,
        icon: String,
        fallbackIcon: String? = nil,
        isActive: Bool,
        isExpanded: Bool,
        showsChevron: Bool,
        action: @escaping () -> Void
    ) -> some View {
        let isHovered = hoveredTileID == id
        let resolvedIcon: String = {
            if NSImage(systemSymbolName: icon, accessibilityDescription: nil) != nil {
                return icon
            }
            return fallbackIcon ?? icon
        }()

        let backgroundFill: Color = {
            if isExpanded {
                return Color.primary.opacity(colorScheme == .dark ? 0.14 : 0.09)
            }
            return isHovered ? moduleHoverFill : moduleFill
        }()

        let circleFill: Color = isActive
            ? Color.accentColor
            : Color.primary.opacity(colorScheme == .dark ? 0.11 : 0.08)

        let iconInk: Color = isActive ? .white : .primary
        let borderColor: Color = isExpanded
            ? Color.accentColor.opacity(0.45)
            : (isActive ? Color.accentColor.opacity(0.28) : moduleBorder)

        Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.82)) {
                action()
            }
        } label: {
            HStack(spacing: 8.5) {
                ZStack {
                    Circle()
                        .fill(circleFill)
                        .frame(width: 28, height: 28)
                    Image(systemName: resolvedIcon)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(iconInk)
                }

                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    Text(subtitle)
                        .font(.system(size: 10, weight: .regular))
                        .foregroundStyle(isActive ? Color.accentColor : Color.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)

                if showsChevron {
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 9.5, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 9.5)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(backgroundFill, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(borderColor, lineWidth: isExpanded ? 1 : 0.5)
            )
        }
        .buttonStyle(MacControlTileButtonStyle())
        .onHover { hovering in
            if hovering {
                hoveredTileID = id
            } else if hoveredTileID == id {
                hoveredTileID = nil
            }
        }
    }
}

// MARK: - App Settings View (Cmd + ,)

struct SettingsView: View {
    @EnvironmentObject var ctl: EarbudsController
    @EnvironmentObject var updater: AppUpdater
    @ObservedObject var iconManager = AppIconManager.shared
    @ObservedObject var hotkeyManager = GlobalHotkeyManager.shared
    @ObservedObject var typoManager = TypographyManager.shared

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "2.0.0"
    }

    private var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "11"
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 20) {
                // Header
                HStack(spacing: 12) {
                    Image(nsImage: NSApplication.shared.applicationIconImage)
                        .resizable()
                        .frame(width: 46, height: 46)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Ear-Desk")
                            .font(.system(size: 16, weight: .bold))
                        Text("Version \(appVersion) (\(buildNumber))")
                            .font(.system(size: 11))
                            .foregroundStyle(NothingTheme.textSecondary)
                    }
                    Spacer()

                    Button {
                        NotificationCenter.default.post(name: Notification.Name("ReopenWhatsNew"), object: nil)
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "gift")
                                .font(.system(size: 11))
                            Text("WHAT'S NEW")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .tracking(1.0)
                        }
                        .foregroundStyle(NothingTheme.red)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(NothingTheme.surface, in: Capsule())
                        .overlay(Capsule().strokeBorder(NothingTheme.red.opacity(0.35), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .help("View recent updates and new features")
                }

                // 1. General & Connection Section
                settingsSection(title: "GENERAL & CONNECTION") {
                    settingToggle(
                        title: "Launch at Login",
                        subtitle: "Automatically start Ear-Desk when you log in to your Mac",
                        isOn: Binding(
                            get: { ctl.launchAtLogin },
                            set: { ctl.setLaunchAtLogin($0) }
                        )
                    )

                    settingToggle(
                        title: "Auto-Connect to Paired Earbuds",
                        subtitle: "Automatically connect when earbuds become reachable via Bluetooth",
                        isOn: Binding(
                            get: { ctl.autoConnect },
                            set: { ctl.setAutoConnect($0) }
                        )
                    )
                }

                // 2. Notifications & Alerts Section
                settingsSection(title: "NOTIFICATIONS & ALERTS") {
                    settingToggle(
                        title: "Connection & Disconnection Alerts",
                        subtitle: "Show desktop banner notification when earbuds pair or unpair",
                        isOn: Binding(
                            get: { ctl.notifyConnection },
                            set: { ctl.setNotifyConnection($0) }
                        )
                    )

                    settingToggle(
                        title: "Show Battery Percentage in Menu Bar",
                        subtitle: "Display exact numerical battery percentage alongside the menu bar icon",
                        isOn: Binding(
                            get: { ctl.showMenuBarBatteryPercentage },
                            set: { ctl.setMenuBarBatteryPercentage($0) }
                        )
                    )

                    VStack(alignment: .leading, spacing: 10) {
                        settingToggle(
                            title: "Low Battery Notifications",
                            subtitle: "Show desktop alert when earbud or case battery falls below threshold",
                            isOn: Binding(
                                get: { ctl.notifyLowBattery },
                                set: { ctl.setNotifyLowBattery($0) }
                            )
                        )

                        if ctl.notifyLowBattery {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Alert Threshold:")
                                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                                        .foregroundStyle(NothingTheme.textSecondary)
                                    Spacer()
                                    Text("\(ctl.lowBatteryThreshold)%")
                                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                                        .foregroundStyle(ctl.lowBatteryThreshold <= 15 ? NothingTheme.red : Color.white)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 5))
                                }

                                HStack(spacing: 10) {
                                    Text("5%")
                                        .font(.system(size: 9.5, weight: .medium, design: .monospaced))
                                        .foregroundStyle(NothingTheme.textTertiary)

                                    Slider(
                                        value: Binding(
                                            get: { Double(ctl.lowBatteryThreshold) },
                                            set: { ctl.setLowBatteryThreshold(Int($0)) }
                                        ),
                                        in: 5...40,
                                        step: 5
                                    )
                                    .tint(NothingTheme.red)

                                    Text("40%")
                                        .font(.system(size: 9.5, weight: .medium, design: .monospaced))
                                        .foregroundStyle(NothingTheme.textTertiary)
                                }
                            }
                            .padding(.top, 4)
                            .padding(.horizontal, 4)
                        }
                    }
                }

                // 3. Global Shortcuts Section
                settingsSection(title: "GLOBAL SHORTCUTS") {
                    settingToggle(
                        title: "Noise Control (⌃⌥A)",
                        subtitle: "Press Control + Option + A anywhere to cycle Noise Cancellation, Transparency & Off",
                        isOn: Binding(
                            get: { hotkeyManager.isANCShortcutEnabled },
                            set: { hotkeyManager.isANCShortcutEnabled = $0 }
                        )
                    )

                    settingToggle(
                        title: "Low Lag Mode (⌃⌥L)",
                        subtitle: "Press Control + Option + L anywhere to toggle Low Lag Mode",
                        isOn: Binding(
                            get: { hotkeyManager.isGameModeShortcutEnabled },
                            set: { hotkeyManager.isGameModeShortcutEnabled = $0 }
                        )
                    )

                    settingToggle(
                        title: "Spatial Audio (⌃⌥S)",
                        subtitle: "Press Control + Option + S anywhere to cycle supported Spatial Audio modes",
                        isOn: Binding(
                            get: { hotkeyManager.isSpatialAudioShortcutEnabled },
                            set: { hotkeyManager.isSpatialAudioShortcutEnabled = $0 }
                        )
                    )

                    settingToggle(
                        title: "Ultra Bass (⌃⌥B)",
                        subtitle: "Press Control + Option + B anywhere to toggle Ultra Bass on supported models",
                        isOn: Binding(
                            get: { hotkeyManager.isBassEnhanceShortcutEnabled },
                            set: { hotkeyManager.isBassEnhanceShortcutEnabled = $0 }
                        )
                    )
                }

                // 4. Appearance & Icon Section
                settingsSection(title: "APPEARANCE & THEME") {
                    settingToggle(
                        title: "Nothing Dot Matrix Font (NDot)",
                        subtitle: "Render titles, cards, and branding in Nothing OS authentic dot-matrix typography",
                        isOn: Binding(
                            get: { typoManager.useDotMatrix },
                            set: { typoManager.useDotMatrix = $0 }
                        )
                    )

                    Divider()
                        .padding(.vertical, 2)

                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Icon & Widget Style")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(.white)
                                Text("Select an icon appearance or follow macOS System Settings")
                                    .font(.system(size: 10))
                                    .foregroundStyle(NothingTheme.textSecondary)
                            }
                            Spacer()
                            Picker("", selection: $iconManager.selectedTheme) {
                                ForEach(AppIconTheme.allCases) { theme in
                                    Text(theme.description).tag(theme)
                                }
                            }
                            .labelsHidden()
                            .frame(width: 140)
                        }

                        // 4 Swatches matching macOS System Settings: Default, Dark, Clear, Tinted
                        HStack(spacing: 8) {
                            ForEach([AppIconTheme.light, AppIconTheme.dark, AppIconTheme.clear, AppIconTheme.tinted], id: \.self) { theme in
                                let isDirectlySelected = iconManager.selectedTheme == theme
                                let isAutoMatching = iconManager.selectedTheme == .automatic && iconManager.iconName(for: .automatic).contains(theme.rawValue)
                                let isActive = isDirectlySelected || isAutoMatching

                                Button(action: {
                                    iconManager.selectedTheme = theme
                                }) {
                                    VStack(spacing: 6) {
                                        let assetName = iconManager.iconName(for: theme)
                                        if let img = iconManager.loadIconImage(named: assetName) {
                                            Image(nsImage: img)
                                                .resizable()
                                                .aspectRatio(contentMode: .fit)
                                                .frame(width: 36, height: 36)
                                                .shadow(color: Color.black.opacity(0.2), radius: 3, x: 0, y: 1)
                                        }
                                        Text(theme.rawValue)
                                            .font(.system(size: 9.5, weight: isActive ? .semibold : .regular))
                                            .foregroundStyle(isActive ? .white : NothingTheme.textSecondary)
                                    }
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 4)
                                    .frame(maxWidth: .infinity)
                                    .background(isActive ? Color.white.opacity(0.10) : Color.white.opacity(0.03), in: RoundedRectangle(cornerRadius: 8))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(isActive ? NothingTheme.red : Color.white.opacity(0.08), lineWidth: isActive ? 1.5 : 1)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }

                // 5. Software Updates Section
                settingsSection(title: "SOFTWARE UPDATES") {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Check for Updates")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(.white)
                                if let lastChecked = updater.lastChecked {
                                    Text("Last checked: \(lastChecked.formatted(date: .omitted, time: .shortened))")
                                        .font(.system(size: 10))
                                        .foregroundStyle(NothingTheme.textSecondary)
                                } else {
                                    Text("Check GitHub releases for updates")
                                        .font(.system(size: 10))
                                        .foregroundStyle(NothingTheme.textSecondary)
                                }
                            }
                            Spacer()

                            switch updater.status {
                            case .checking, .downloading, .installing:
                                ProgressView().controlSize(.small)
                            default:
                                Button("Check Now") {
                                    Task {
                                        await updater.checkForUpdates(manual: true)
                                    }
                                }
                                .font(.system(size: 11, weight: .medium))
                            }
                        }

                        switch updater.status {
                        case .upToDate:
                            HStack(spacing: 6) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Color.green)
                                    .font(.system(size: 11))
                                Text("Ear-Desk is up to date (v\(updater.currentVersion)).")
                                    .font(.system(size: 10))
                                    .foregroundStyle(NothingTheme.textSecondary)
                            }
                        case .updateAvailable(let version, _, let downloadUrl):
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(NothingTheme.red)
                                    .frame(width: 6, height: 6)
                                Text("Version \(version) is available!")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(.white)
                                Spacer()
                                Button("Update Now") {
                                    Task {
                                        await updater.downloadAndInstall(url: downloadUrl)
                                    }
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(NothingTheme.red)
                                .controlSize(.small)
                            }
                            .padding(10)
                            .background(Color.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 8))

                        case .downloading:
                            HStack(spacing: 8) {
                                ProgressView().controlSize(.small)
                                Text("Downloading update from GitHub…")
                                    .font(.system(size: 10))
                                    .foregroundStyle(NothingTheme.textSecondary)
                            }
                        case .installing:
                            HStack(spacing: 8) {
                                ProgressView().controlSize(.small)
                                Text("Installing and relaunching…")
                                    .font(.system(size: 10))
                                    .foregroundStyle(NothingTheme.textSecondary)
                            }
                        case .readyToRestart:
                            Text("Restarting Ear-Desk…")
                                .font(.system(size: 10))
                                .foregroundStyle(Color.green)
                        case .failed(let err):
                            HStack(spacing: 6) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundStyle(NothingTheme.red)
                                    .font(.system(size: 11))
                                Text(err)
                                    .font(.system(size: 10))
                                    .foregroundStyle(NothingTheme.red.opacity(0.9))
                            }
                        default:
                            EmptyView()
                        }
                    }
                }

                // Footer
                HStack {
                    Text("Designed for Nothing & CMF by Nothing Audio")
                        .font(.system(size: 10))
                        .foregroundStyle(NothingTheme.textTertiary)
                    Spacer()
                }
                .padding(.top, 4)
            }
            .padding(22)
        }
        .frame(width: 440, height: 560)
        .background(NothingTheme.bg)
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private func settingsSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Circle()
                    .fill(NothingTheme.red)
                    .frame(width: 4.5, height: 4.5)
                Text(title)
                    .font(typoManager.dotFont(size: typoManager.useDotMatrix ? 11 : 9.5, weight: .bold))
                    .tracking(1.4)
                    .foregroundStyle(NothingTheme.textSecondary)
            }

            VStack(spacing: 12) {
                content()
            }
            .padding(16)
            .background(NothingTheme.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(NothingTheme.border, lineWidth: 1)
            )
        }
    }

    private func settingToggle(title: String, subtitle: String, isOn: Binding<Bool>) -> some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.system(size: 10))
                    .foregroundStyle(NothingTheme.textSecondary)
            }
            Spacer()
            Toggle("", isOn: isOn)
                .toggleStyle(NothingToggleStyle())
                .labelsHidden()
        }
    }
}

// MARK: - Dynamic App Icon Manager

public enum AppIconTheme: String, CaseIterable, Identifiable {
    case automatic = "Automatic"
    case light = "Default"
    case dark = "Dark"
    case clear = "Clear"
    case tinted = "Tinted"

    public var id: String { rawValue }

    public var description: String {
        switch self {
        case .automatic: return "System Icon Style"
        case .light: return "Default (Light)"
        case .dark: return "Dark"
        case .clear: return "Clear"
        case .tinted: return "Tinted"
        }
    }
}

@MainActor
public final class AppIconManager: ObservableObject {
    public static let shared = AppIconManager()

    private let userDefaultsKey = "AppIconSelectedTheme"

    @Published public var selectedTheme: AppIconTheme {
        didSet {
            UserDefaults.standard.set(selectedTheme.rawValue, forKey: userDefaultsKey)
            applyCurrentIcon()
        }
    }

    public init() {
        let savedRaw = UserDefaults.standard.string(forKey: userDefaultsKey) ?? AppIconTheme.automatic.rawValue
        self.selectedTheme = AppIconTheme(rawValue: savedRaw) ?? .automatic
        applyCurrentIcon()

        // 1. Observe macOS Icon & Widget Style changes via NSWorkspaceIconAppearanceConfigurationDidChangeNotification
        let iconAppearanceChanged = NSNotification.Name("NSWorkspaceIconAppearanceConfigurationDidChangeNotification")
        DistributedNotificationCenter.default().addObserver(
            forName: iconAppearanceChanged,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self = self, self.selectedTheme == .automatic else { return }
                self.applyCurrentIcon()
            }
        }
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: iconAppearanceChanged,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self = self, self.selectedTheme == .automatic else { return }
                self.applyCurrentIcon()
            }
        }

        // 2. Observe system appearance theme transitions (Light/Dark mode)
        DistributedNotificationCenter.default().addObserver(
            forName: NSNotification.Name("AppleInterfaceThemeChangedNotification"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self = self, self.selectedTheme == .automatic else { return }
                self.applyCurrentIcon()
            }
        }

        // 3. Re-verify when application becomes active
        NotificationCenter.default.addObserver(
            forName: NSApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self = self, self.selectedTheme == .automatic else { return }
                self.applyCurrentIcon()
            }
        }
    }

    public var isSystemDark: Bool {
        if let appearance = NSApp?.effectiveAppearance,
           appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua {
            return true
        }
        let global = UserDefaults.standard.persistentDomain(forName: UserDefaults.globalDomain) ?? [:]
        if let style = global["AppleInterfaceStyle"] as? String,
           style.caseInsensitiveCompare("Dark") == .orderedSame {
            return true
        }
        return false
    }

    /// Returns the asset name corresponding to a given theme, honoring system dark/light mode for glass styles
    public func iconName(for theme: AppIconTheme) -> String {
        switch theme {
        case .automatic:
            return determineSystemIconName()
        case .light:
            return "AppIcon-Light"
        case .dark:
            return "AppIcon-Dark"
        case .clear:
            return isSystemDark ? "AppIcon-Clear-Dark" : "AppIcon-Clear-Light"
        case .tinted:
            return isSystemDark ? "AppIcon-Tinted-Dark" : "AppIcon-Tinted-Light"
        }
    }

    /// True when the app bundle contains a compiled Icon Composer asset catalog (`Assets.car`).
    private var hasCompiledIconCatalog: Bool {
        Bundle.main.url(forResource: "Assets", withExtension: "car") != nil
    }

    /// Uses macOS's native dynamic Icon Composer catalog (`Assets.car`) when Automatic is selected,
    /// or applies the corresponding Icon Composer rendered image for explicit style overrides.
    public func applyCurrentIcon() {
        if selectedTheme == .automatic && hasCompiledIconCatalog {
            if #available(macOS 26.0, *) {
                NSApplication.shared.applicationIconImage = nil
                self.objectWillChange.send()
                return
            }
        }
        let name = iconName(for: selectedTheme)
        guard let image = loadIconImage(named: name) else { return }
        NSApplication.shared.applicationIconImage = image
        self.objectWillChange.send()
    }

    /// Queries the exact macOS System Settings -> Appearance -> "Icon & widget style" setting:
    /// [Default] -> AppIcon-Light
    /// [Dark]    -> AppIcon-Dark
    /// [Clear]   -> AppIcon-Clear
    /// [Tinted]  -> AppIcon-Clear
    /// Queries the exact macOS System Settings -> Appearance -> "Icon & widget style" setting:
    /// Uses the exact Apple SkyLight SLSIconAppearanceConfiguration lookup tables:
    /// Variant 0 (fullColor) -> AppIcon-Light / AppIcon-Dark
    /// Variant 1 (clear)     -> AppIcon-Clear
    /// Variant 2 (tinted)    -> AppIcon-Tinted
    /// Queries the exact macOS System Settings -> Appearance -> "Icon & widget style" setting
    /// and resolves Light/Dark sub-modes for Clear and Tinted flat liquid glass styles:
    /// - Default: Light (AppIcon-Light)
    /// - Dark: Dark (AppIcon-Dark)
    /// - Clear: Flat Liquid Glass (Light: AppIcon-Clear-Light, Dark: AppIcon-Clear-Dark)
    /// - Tinted: Flat Liquid Glass (Light: AppIcon-Tinted-Light, Dark: AppIcon-Tinted-Dark)
    private func determineSystemIconName() -> String {
        let isSystemDark: Bool = {
            if let appearance = NSApp?.effectiveAppearance,
               appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua {
                return true
            }
            let global = UserDefaults.standard.persistentDomain(forName: UserDefaults.globalDomain) ?? [:]
            if let style = global["AppleInterfaceStyle"] as? String,
               style.caseInsensitiveCompare("Dark") == .orderedSame {
                return true
            }
            return false
        }()

        let ws = NSWorkspace.shared
        let configSel = NSSelectorFromString("currentIconAppearanceConfiguration")

        if ws.responds(to: configSel),
           let config = ws.perform(configSel)?.takeUnretainedValue() as? NSObject {
            typealias IntGetter = @convention(c) (AnyObject, Selector) -> Int

            let themeSel = NSSelectorFromString("iconAppearanceTheme")
            if config.responds(to: themeSel) {
                let getTheme = unsafeBitCast(class_getMethodImplementation(object_getClass(config), themeSel), to: IntGetter.self)
                let rawTheme = getTheme(config, themeSel)

                // Exact lookup table from macOS Appearance framework
                // Table 1 (Theme):   0=Auto, 1=Light, 2=Dark
                // Table 2 (Variant): 0=FullColor, 1=Clear, 2=Tinted
                let themeTable: [UInt8]   = [0, 0, 0, 1, 1, 1, 2, 2, 2]
                let variantTable: [UInt8] = [2, 0, 1, 2, 0, 1, 2, 0, 1]

                if rawTheme >= 0 && rawTheme < 9 {
                    let themeIdx = themeTable[rawTheme]
                    let variantIdx = variantTable[rawTheme]

                    let isDarkStyle = (themeIdx == 2) || (themeIdx == 0 && isSystemDark)

                    switch variantIdx {
                    case 1:
                        // Clear Mode (Flat Liquid Glass)
                        return isDarkStyle ? "AppIcon-Clear-Dark" : "AppIcon-Clear-Light"
                    case 2:
                        // Tinted Mode (Flat Liquid Glass Tinted)
                        return isDarkStyle ? "AppIcon-Tinted-Dark" : "AppIcon-Tinted-Light"
                    default:
                        // FullColor (Default or Dark)
                        return (themeIdx == 2 || (themeIdx == 0 && isSystemDark)) ? "AppIcon-Dark" : "AppIcon-Light"
                    }
                }
            }
        }

        // Fallback
        return isSystemDark ? "AppIcon-Dark" : "AppIcon-Light"
    }

    public func loadIconImage(named name: String) -> NSImage? {
        // 1. Bundle AppIcons directory
        if let url = Bundle.main.url(forResource: name, withExtension: "png", subdirectory: "AppIcons"),
           let img = NSImage(contentsOf: url) { return img }
        // 2. Main bundle image resource
        if let img = Bundle.main.image(forResource: name) { return img }
        // 3. Fallback: check standard app icon
        return NSImage(named: NSImage.applicationIconName)
    }
}


// MARK: - Window Delegate to Hide on Close Instead of Quitting or Destroying
final class MainWindowDelegate: NSObject, NSWindowDelegate {
    static let shared = MainWindowDelegate()
    static let minWidth: CGFloat = 460
    static let minHeight: CGFloat = 620

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        if sender.styleMask.contains(.fullScreen) {
            sender.toggleFullScreen(nil)
            return false
        }
        sender.orderOut(nil)
        return false
    }

    func windowWillResize(_ sender: NSWindow, to frameSize: NSSize) -> NSSize {
        let clampedWidth = max(frameSize.width, Self.minWidth)
        let clampedHeight = max(frameSize.height, Self.minHeight)
        return NSSize(width: clampedWidth, height: clampedHeight)
    }

    static func enforceSizeConstraints(on window: NSWindow) {
        window.minSize = NSSize(width: minWidth, height: minHeight)
        window.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        window.contentMinSize = NSSize(width: minWidth, height: minHeight)
        window.contentMaxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        window.collectionBehavior.insert(.fullScreenPrimary)
    }
}

struct WindowAccessor: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            if let window = view.window {
                window.delegate = MainWindowDelegate.shared
                window.isReleasedWhenClosed = false
                MainWindowDelegate.enforceSizeConstraints(on: window)
            }
        }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        DispatchQueue.main.async {
            if let window = nsView.window {
                MainWindowDelegate.enforceSizeConstraints(on: window)
            }
        }
    }
}
