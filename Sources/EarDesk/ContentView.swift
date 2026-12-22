// MARK: - Dynamic Desktop Typography Scale

private struct UIScaleKey: EnvironmentKey {
    static let defaultValue: CGFloat = 1.0
}

extension EnvironmentValues {
    var uiScale: CGFloat {
        get { self[UIScaleKey.self] }
        set { self[UIScaleKey.self] = newValue }
    }
}

private struct SettingsButton: View {
    var expanded: Bool = false
    @Environment(\.uiScale) private var uiScale
    @State private var isHovered = false

    var body: some View {
        Button {
            openSettingsWindow()
        } label: {
            if expanded {
                HStack(spacing: 6) {
                    Image(systemName: "gearshape")
                        .font(.system(size: 13 * uiScale, weight: .medium))
                    Text("Settings")
                        .font(.system(size: 12.5 * uiScale, weight: .medium))
                }
                .foregroundStyle(NothingTheme.boneWhite)
                .padding(.horizontal, 14)
                .frame(height: 36)
                .background(isHovered ? NothingTheme.surfaceHover : NothingTheme.surface, in: Capsule())
                .overlay(
                    Capsule()
                        .strokeBorder(isHovered ? NothingTheme.borderHover : NothingTheme.border, lineWidth: 1)
                )
            } else {
                Image(systemName: "gearshape")
                    .font(.system(size: 14 * uiScale, weight: .medium))
                    .foregroundStyle(NothingTheme.boneWhite)
                    .frame(width: 36, height: 36)
                    .background(isHovered ? NothingTheme.surfaceHover : NothingTheme.surface, in: Circle())
                    .overlay(
                        Circle()
                            .strokeBorder(isHovered ? NothingTheme.borderHover : Color.clear, lineWidth: 1)
                    )
            }
        }
        .buttonStyle(PressScaleButtonStyle(scale: 0.94))
        .onHover { isHovered = $0 }
        .help("Settings (⌘,)")
        .accessibilityLabel("Settings")
    }
}

// MARK: - Dot Matrix Motifs (Nothing OS 3.0)

struct DotMatrixGridView: View {
    var spacing: CGFloat = 12
    var dotSize: CGFloat = 1.6
    var opacity: Double = 0.06
    var color: Color = .white

    var body: some View {
        Canvas { context, size in
            guard spacing > 0 else { return }
            let cols = Int(ceil(size.width / spacing))
            let rows = Int(ceil(size.height / spacing))
            let dotColor = color.opacity(opacity)

            for row in 0...rows {
                let y = CGFloat(row) * spacing + spacing * 0.5
                for col in 0...cols {
                    let x = CGFloat(col) * spacing + spacing * 0.5
                    let rect = CGRect(x: x - dotSize * 0.5, y: y - dotSize * 0.5, width: dotSize, height: dotSize)
                    context.fill(Path(ellipseIn: rect), with: .color(dotColor))
                }
            }
        }
        .allowsHitTesting(false)
    }
}

struct DotDivider: View {
    var color: Color = Color.white.opacity(0.14)
    var dotSize: CGFloat = 2.0
    var spacing: CGFloat = 7.0

    var body: some View {
        Canvas { context, size in
            let midY = size.height * 0.5
            var x: CGFloat = dotSize * 0.5
            while x < size.width {
                let rect = CGRect(x: x - dotSize * 0.5, y: midY - dotSize * 0.5, width: dotSize, height: dotSize)
                context.fill(Path(ellipseIn: rect), with: .color(color))
                x += spacing
            }
        }
        .frame(height: dotSize + 2)
        .allowsHitTesting(false)
    }
}

// MARK: - Product Hero View

// MARK: - Thin Red Arc Connecting Spinner (Nothing X Screenshot 3)

struct RedArcSpinner: View {
    var size: CGFloat = 28
    var lineWidth: CGFloat = 2.4
    @State private var angle: Double = 0

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.12), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: 0.28)
                .stroke(NothingTheme.red, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(angle))
        }
        .frame(width: size, height: size)
        .onAppear {
            withAnimation(.linear(duration: 0.95).repeatForever(autoreverses: false)) {
                angle = 360
            }
        }
    }
}

struct ProductHeroView: View {
    let image: NSImage?
    var fallbackIcon: String = "headphones"
    var ancMode: ANCMode? = nil
    var spatialMode: SpatialAudioMode = .off
    var bassActive: Bool = false
    var isRinging: Bool = false
    var statusLabel: String? = nil
    var compact: Bool = false
    var showStageCard: Bool = false
    var customHeight: CGFloat? = nil

    @State private var isHovered = false
    @State private var isFloating = false
    @State private var ringRotation: Double = 0
    @State private var auraPulse = false
    @State private var tiltX: Double = 0
    @State private var tiltY: Double = 0

    private var isNCActive: Bool {
        ancMode == .high || ancMode == .mid || ancMode == .low || ancMode == .adaptive
    }

    private var isTransparency: Bool {
        ancMode == .transparency
    }

    private var isSpatialActive: Bool {
        spatialMode != .off
    }

    private var auraColor: Color {
        if isRinging { return NothingTheme.red }
        if isNCActive { return Color.white }
        if isTransparency { return Color(red: 1.0, green: 0.90, blue: 0.72) }
        if isSpatialActive { return NothingTheme.boneWhite }
        if bassActive { return NothingTheme.red }
        return Color.white
    }

    var body: some View {
        let stageHeight: CGFloat = customHeight ?? (compact ? 156 : 218)
        let imageMaxHeight: CGFloat = compact ? 132 : max(140, stageHeight - 20)
        let haloSize: CGFloat = compact ? 168 : max(240, stageHeight * 1.05)
        let ringSize: CGFloat = compact ? 128 : max(180, stageHeight * 0.78)
        let orbitWidth: CGFloat = compact ? 168 : max(236, stageHeight * 1.02)
        let orbitHeight: CGFloat = compact ? 52 : max(68, stageHeight * 0.28)

        GeometryReader { geo in
            ZStack {
                if showStageCard && !compact {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(NothingTheme.surface)
                        .overlay(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .strokeBorder(NothingTheme.border, lineWidth: 1)
                        )
                }

                // Ultra-subtle ambient glow behind the floating hardware on pure black
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                auraColor.opacity(isRinging ? (auraPulse ? 0.24 : 0.06) : (isNCActive || isTransparency || bassActive ? 0.095 : (isHovered ? 0.075 : 0.025))),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: compact ? 8 : 20,
                            endRadius: haloSize * 0.5
                        )
                    )
                    .frame(width: haloSize, height: haloSize)
                    .animation(.easeInOut(duration: isRinging ? 0.55 : 2.6).repeatForever(autoreverses: true), value: auraPulse)

                // Live ANC / Transparency / Ringing concentric acoustic rings
                if isRinging || isNCActive || isTransparency {
                    Circle()
                        .strokeBorder(
                            auraColor.opacity(isRinging ? 0.55 : (isNCActive ? 0.14 : 0.18)),
                            style: StrokeStyle(
                                lineWidth: isRinging ? 1.5 : 0.9,
                                dash: isTransparency ? [3, 6] : (isRinging ? [] : [2, 8])
                            )
                        )
                        .frame(width: ringSize, height: ringSize)
                        .scaleEffect(auraPulse ? (isRinging ? 1.22 : (isNCActive ? 0.96 : 1.06)) : 1.0)
                        .opacity(auraPulse ? (isRinging ? 0.15 : 0.45) : 0.80)
                        .animation(
                            .easeInOut(duration: isRinging ? 0.75 : (isNCActive ? 2.5 : 2.9))
                                .repeatForever(autoreverses: isRinging ? false : true),
                            value: auraPulse
                        )
                }

                // Live Spatial Audio tilted 3D orbital soundstage ring
                if isSpatialActive {
                    Ellipse()
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color.white.opacity(0.38), Color.white.opacity(0.04), NothingTheme.red.opacity(0.28), Color.white.opacity(0.04)],
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            lineWidth: 1.1
                        )
                        .frame(width: orbitWidth, height: orbitHeight)
                        .rotationEffect(.degrees(ringRotation * 0.14 - 12))
                        .rotation3DEffect(.degrees(58), axis: (x: 1, y: 0, z: 0))
                        .opacity(0.80)
                }

                // Floating live hardware render (pure OLED black studio look + gentle 3D tilt)
                Group {
                    if let image {
                        Image(nsImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(maxHeight: imageMaxHeight)
                    } else {
                        Image(systemName: fallbackIcon)
                            .font(.system(size: compact ? 52 : 84, weight: .ultraLight))
                            .foregroundStyle(NothingTheme.boneWhite.opacity(0.92))
                    }
                }
                .scaleEffect(isHovered ? 1.03 : (bassActive && auraPulse ? 1.015 : 1.0))
                .offset(y: isFloating ? -3 : 3)
                .rotation3DEffect(.degrees(tiltY), axis: (x: 0, y: 1, z: 0), perspective: 0.65)
                .rotation3DEffect(.degrees(tiltX), axis: (x: 1, y: 0, z: 0), perspective: 0.65)
                .animation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true), value: isFloating)
                .animation(.spring(response: 0.30, dampingFraction: 0.78), value: isHovered)
                .animation(.spring(response: 0.25, dampingFraction: 0.82), value: tiltX)
                .animation(.spring(response: 0.25, dampingFraction: 0.82), value: tiltY)
            }
            .frame(width: geo.size.width, height: stageHeight)
            .contentShape(Rectangle())
            .onContinuousHover(coordinateSpace: .local) { phase in
                switch phase {
                case .active(let loc):
                    isHovered = true
                    let nx = (loc.x / max(1, geo.size.width) - 0.5) * 2.0
                    let ny = (loc.y / max(1, stageHeight) - 0.5) * 2.0
                    tiltY = Double(nx * 9.0)
                    tiltX = Double(-ny * 7.0)
                case .ended:
                    isHovered = false
                    tiltX = 0
                    tiltY = 0
                }
            }
        }
        .frame(height: stageHeight)
        .onAppear {
            isFloating = true
            auraPulse = true
            withAnimation(.linear(duration: 28.0).repeatForever(autoreverses: false)) {
                ringRotation = 360
            }
        }
    }
}

// MARK: - Pulsing Status Dot

struct PulsingStatusDot: View {
    var color: Color = NothingTheme.green
    @State private var pulse = false

    var body: some View {
        ZStack {
            Circle()
                .fill(color.opacity(0.35))
                .frame(width: 12, height: 12)
                .scaleEffect(pulse ? 1.45 : 0.9)
                .opacity(pulse ? 0.0 : 0.85)
                .animation(.easeOut(duration: 1.6).repeatForever(autoreverses: false), value: pulse)

            Circle()
                .fill(color)
                .frame(width: 6, height: 6)
        }
        .onAppear { pulse = true }
    }
}

// MARK: - Product Asset Helper

enum ProductAssets {
    private static let repoRoot: URL = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent() // EarDesk
        .deletingLastPathComponent() // Sources
        .deletingLastPathComponent() // Ear-Desk-macOS

    static func image(for base: String?) -> NSImage? {
        guard let rawBase = base, !rawBase.isEmpty else { return nil }
        let candidates = Array(Set([rawBase, rawBase.uppercased()]))

        for name in candidates {
            if let bundlePath = Bundle.main.path(forResource: name, ofType: "png", inDirectory: "Products"),
               let img = NSImage(contentsOfFile: bundlePath) {
                return img
            }
            // Fallback for development / CWD at repo root
            let devPath = "Resources/Products/\(name).png"
            if FileManager.default.fileExists(atPath: devPath),
               let img = NSImage(contentsOfFile: devPath) {
                return img
            }
            // Fallback for unbundled Xcode DerivedData launches
            let sourcePath = repoRoot.appendingPathComponent("Resources/Products/\(name).png").path
            if FileManager.default.fileExists(atPath: sourcePath),
               let img = NSImage(contentsOfFile: sourcePath) {
                return img
            }
        }
        return nil
    }
}

import SwiftUI
import EarDeskCore

// MARK: - Nothing Design System

@MainActor
final class TypographyManager: ObservableObject {
    static let shared = TypographyManager()

    @Published var useDotMatrix: Bool = UserDefaults.standard.object(forKey: "use_dot_matrix_font") != nil ? UserDefaults.standard.bool(forKey: "use_dot_matrix_font") : true {
        didSet {
            UserDefaults.standard.set(useDotMatrix, forKey: "use_dot_matrix_font")
        }
    }

    init() {
        registerBundledFonts()
    }

    private func registerBundledFonts() {
        // Look in bundle Resources/Fonts
        if let fontURL = Bundle.main.url(forResource: "Ndot57-Regular", withExtension: "otf", subdirectory: "Fonts") ??
                         Bundle.main.url(forResource: "Ndot57-Regular", withExtension: "otf") {
            var err: Unmanaged<CFError>?
            CTFontManagerRegisterFontsForURL(fontURL as CFURL, .process, &err)
        }
        // Fallback for dev / spm folder
        let devURL = URL(fileURLWithPath: "Resources/Fonts/Ndot57-Regular.otf")
        if FileManager.default.fileExists(atPath: devURL.path) {
            var err: Unmanaged<CFError>?
            CTFontManagerRegisterFontsForURL(devURL as CFURL, .process, &err)
        }
    }

    func dotFont(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        if useDotMatrix {
            return Font.custom("Ndot57Regular", size: size)
        } else {
            return Font.system(size: size, weight: weight, design: .monospaced)
        }
    }
}

enum NothingTheme {
    @MainActor static func dotFont(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        TypographyManager.shared.dotFont(size: size, weight: weight)
    }

    static let red = Color(red: 229/255, green: 62/255, blue: 70/255)    // #E53E46 Nothing X Coral-Red
    static let green = Color(red: 46/255, green: 214/255, blue: 92/255)   // #2ED65C Live / Charging
    static let amber = Color(red: 245/255, green: 173/255, blue: 46/255)
    static let boneWhite = Color(red: 245/255, green: 245/255, blue: 245/255) // #F5F5F5 Primary Ink / Active Circle
    static let bg = Color.black                                            // #000000 Pure OLED Black
    static let surface = Color(red: 21/255, green: 21/255, blue: 23/255)  // #151517 Matte Charcoal Card
    static let surfaceHover = Color(red: 28/255, green: 28/255, blue: 31/255) // #1C1C1F Hover Card
    static let circleSurface = Color(red: 36/255, green: 36/255, blue: 39/255) // #242427 Inactive Circle Button
    static let surfaceElevated = Color.white.opacity(0.08)
    static let border = Color.white.opacity(0.055)
    static let borderHover = Color.white.opacity(0.14)
    static let borderSubtle = Color.white.opacity(0.04)
    static let textSecondary = Color.white.opacity(0.54)
    static let textTertiary = Color.white.opacity(0.36)
}

// MARK: - Nothing X Signature Micro-Components

struct DottedChevron: View {
    var color: Color = Color.white.opacity(0.62)
    var dotSize: CGFloat = 2.0

    var body: some View {
        Canvas { context, size in
            let points: [(CGFloat, CGFloat)] = [
                (0.25, 0.15),
                (0.50, 0.32),
                (0.75, 0.50),
                (0.50, 0.68),
                (0.25, 0.85)
            ]
            for (nx, ny) in points {
                let rect = CGRect(
                    x: nx * size.width - dotSize * 0.5,
                    y: ny * size.height - dotSize * 0.5,
                    width: dotSize,
                    height: dotSize
                )
                context.fill(Path(ellipseIn: rect), with: .color(color))
            }
        }
        .frame(width: 9, height: 12)
        .allowsHitTesting(false)
    }
}

struct GestureGlyphView: View {
    let type: UInt8
    var color: Color = NothingTheme.boneWhite

    var body: some View {
        HStack(spacing: 3) {
            switch type {
            case 1: // Single press
                Circle().fill(color).frame(width: 5, height: 5)
            case 2: // Double pinch
                VStack(spacing: 2.5) {
                    Circle().fill(color).frame(width: 4, height: 4).offset(x: 3)
                    Circle().fill(color).frame(width: 4, height: 4).offset(x: -3)
                }
            case 3: // Triple pinch
                ZStack {
                    Circle().fill(color).frame(width: 3.5, height: 3.5).offset(x: -4, y: 4)
                    Circle().fill(color).frame(width: 3.5, height: 3.5)
                    Circle().fill(color).frame(width: 3.5, height: 3.5).offset(x: 4, y: -4)
                }
            case 7: // Pinch & hold
                HStack(spacing: 2) {
                    Circle().fill(color).frame(width: 4, height: 4)
                    Capsule().fill(color).frame(width: 11, height: 2.4)
                }
            case 9: // Double pinch & hold
                HStack(spacing: 2) {
                    Circle().fill(color).frame(width: 3.5, height: 3.5)
                    Circle().fill(color).frame(width: 3.5, height: 3.5)
                    Capsule().fill(color).frame(width: 8, height: 2.4)
                }
            default:
                Circle().fill(color).frame(width: 4.5, height: 4.5)
            }
        }
        .frame(width: 24, height: 20)
    }
}

struct NothingCheckbox: View {
    let isChecked: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(isChecked ? NothingTheme.boneWhite : Color.clear)
                .frame(width: 20, height: 20)
                .overlay(
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .strokeBorder(isChecked ? NothingTheme.boneWhite : Color.white.opacity(0.28), lineWidth: 1.5)
                )

            if isChecked {
                Image(systemName: "checkmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.black)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.24, dampingFraction: 0.72), value: isChecked)
    }
}

// MARK: - Reusable Motion & UI Primitives

struct PressScaleButtonStyle: ButtonStyle {
    var scale: CGFloat = 0.965
    var dimOpacity: Double = 0.88

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1.0)
            .opacity(configuration.isPressed ? dimOpacity : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.68), value: configuration.isPressed)
    }
}

struct CardAppearModifier: ViewModifier {
    let index: Int
    @State private var appeared = false

    func body(content: Content) -> some View {
        content
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 12)
            .scaleEffect(appeared ? 1.0 : 0.985)
            .onAppear {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.84).delay(Double(min(index, 10)) * 0.04)) {
                    appeared = true
                }
            }
    }
}

extension View {
    func cardEntrance(index: Int) -> some View {
        modifier(CardAppearModifier(index: index))
    }
}

struct StatusChip: View {
    let text: String
    var color: Color = NothingTheme.textSecondary
    var filled: Bool = false

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 7.5, weight: .bold, design: .monospaced))
            .tracking(0.8)
            .foregroundStyle(filled ? .white : color)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(filled ? color : color.opacity(0.14), in: Capsule())
            .overlay(
                Capsule()
                    .strokeBorder(filled ? Color.clear : color.opacity(0.28), lineWidth: 0.8)
            )
    }
}

struct SlidingPillPicker<Option: Identifiable & Hashable>: View {
    let options: [Option]
    let selection: Option
    let label: (Option) -> String
    var icon: ((Option) -> String?)? = nil
    var activeColor: Color = NothingTheme.boneWhite
    var activeTextColor: Color = .black
    var accentDot: Bool = true
    let onSelect: (Option) -> Void

    @Namespace private var pillNamespace

    var body: some View {
        HStack(spacing: 4) {
            ForEach(options) { option in
                let isSelected = option == selection
                Button {
                    withAnimation(.spring(response: 0.30, dampingFraction: 0.78)) {
                        onSelect(option)
                    }
                } label: {
                    HStack(spacing: 5) {
                        if accentDot && isSelected {
                            Circle()
                                .fill(activeColor == NothingTheme.boneWhite || activeColor == .white ? NothingTheme.red : Color.white)
                                .frame(width: 4, height: 4)
                                .transition(.scale.combined(with: .opacity))
                        }
                        if let iconName = icon?(option) {
                            Image(systemName: iconName)
                                .font(.system(size: 9, weight: .semibold))
                        }
                        Text(label(option))
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .tracking(0.8)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8.5)
                    .padding(.horizontal, 8)
                    .foregroundStyle(isSelected ? activeTextColor : NothingTheme.textSecondary)
                    .background {
                        if isSelected {
                            Capsule()
                                .fill(activeColor)
                                .matchedGeometryEffect(id: "sliding_pill_bg", in: pillNamespace)
                        }
                    }
                }
                .buttonStyle(PressScaleButtonStyle(scale: 0.96))
            }
        }
        .padding(4)
        .background(Color.black.opacity(0.45), in: Capsule())
        .overlay(
            Capsule()
                .strokeBorder(NothingTheme.border, lineWidth: 1)
        )
    }
}

struct NothingToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.label
            Spacer()
            ZStack(alignment: configuration.isOn ? .trailing : .leading) {
                Capsule()
                    .fill(configuration.isOn ? NothingTheme.boneWhite : Color.white.opacity(0.28))
                    .frame(width: 44, height: 24)
                Circle()
                    .fill(Color.black)
                    .frame(width: 18, height: 18)
                    .padding(3)
            }
            .animation(.spring(response: 0.24, dampingFraction: 0.74), value: configuration.isOn)
            .contentShape(Capsule())
            .onTapGesture { configuration.isOn.toggle() }
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var ctl: EarbudsController
    @EnvironmentObject var updater: AppUpdater
    @AppStorage("hasCompletedOnboarding_v1") private var hasCompletedOnboarding: Bool = false
    @AppStorage("lastSeenAppVersion") private var lastSeenAppVersion: String = ""
    @State private var showOnboardingModal: Bool = false
    @State private var showWhatsNewModal: Bool = false

    private var currentAppVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "2.0.0"
    }

    private func centeredColumnWidth(for totalWidth: CGFloat) -> CGFloat {
        // Fill full screen cleanly across laptops and desktop displays (graceful cap on ultrawide)
        min(totalWidth, 1480)
    }

    private func dynamicUIScale(for width: CGFloat) -> CGFloat {
        // Smoothly adapts typography from 1.0× (compact < 620pt) to 1.18× (desktop >= 1260pt)
        let t = max(0, min(1, (width - 620) / 640))
        return 1.0 + t * 0.18
    }

    var body: some View {
        GeometryReader { geo in
            let columnWidth = centeredColumnWidth(for: geo.size.width)
            let uiScale = dynamicUIScale(for: geo.size.width)

            VStack(spacing: 0) {
                // Update Banner (shows when newer release is available)
                if case .updateAvailable(let version, _, let dlUrl) = updater.status {
                    HStack(spacing: 10) {
                        Circle()
                            .fill(NothingTheme.red)
                            .frame(width: 6, height: 6)

                        Text("UPDATE AVAILABLE: v\(version)")
                            .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                            .tracking(1.2)
                            .foregroundStyle(.white)

                        Spacer()

                        Button {
                            Task {
                                await updater.downloadAndInstall(url: dlUrl)
                            }
                        } label: {
                            Text("UPDATE & RESTART")
                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                .tracking(1.0)
                                .foregroundStyle(.black)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color.white, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .frame(maxWidth: columnWidth)
                    .frame(maxWidth: .infinity)
                    .background(Color(red: 22/255, green: 22/255, blue: 24/255))
                    .overlay(
                        Rectangle()
                            .frame(height: 1)
                            .foregroundStyle(Color.white.opacity(0.08)),
                        alignment: .bottom
                    )
                    .transition(.move(edge: .top).combined(with: .opacity))
                }

                ZStack {
                    if ctl.link == .connected {
                        ControlsView(contentWidth: columnWidth)
                            .transition(
                                .asymmetric(
                                    insertion: .opacity.combined(with: .scale(scale: 0.98)).combined(with: .offset(y: 8)),
                                    removal: .opacity.combined(with: .scale(scale: 1.02))
                                )
                            )
                    } else {
                        ConnectView(contentWidth: columnWidth)
                            .transition(
                                .asymmetric(
                                    insertion: .opacity.combined(with: .scale(scale: 1.02)),
                                    removal: .opacity.combined(with: .scale(scale: 0.98)).combined(with: .offset(y: -8))
                                )
                            )
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .environment(\.uiScale, uiScale)
            .animation(.spring(response: 0.38, dampingFraction: 0.82), value: ctl.link == .connected)
        }
        .frame(minWidth: 460, minHeight: 620)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(NothingTheme.bg.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .overlay {
            if showWhatsNewModal && !showOnboardingModal {
                ZStack {
                    Color.black.opacity(0.80)
                        .ignoresSafeArea()
                        .transition(.opacity)

                    WhatsNewModal(version: currentAppVersion, onDismiss: {
                        withAnimation(.easeOut(duration: 0.25)) {
                            showWhatsNewModal = false
                        }
                        lastSeenAppVersion = currentAppVersion
                    })
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .strokeBorder(NothingTheme.borderHover, lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.7), radius: 30, x: 0, y: 15)
                    .transition(
                        .asymmetric(
                            insertion: .opacity.combined(with: .scale(scale: 0.94)),
                            removal: .opacity.combined(with: .scale(scale: 0.97))
                        )
                    )
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                .ignoresSafeArea()
                .zIndex(150)
            }

            if showOnboardingModal {
                ZStack {
                    // Smooth dimming backdrop covering the whole window
                    Color.black.opacity(0.80)
                        .ignoresSafeArea()
                        .transition(.opacity)

                    OnboardingFlowView(onComplete: {
                        withAnimation(.easeOut(duration: 0.25)) {
                            showOnboardingModal = false
                        }
                        hasCompletedOnboarding = true
                    })
                    .environmentObject(ctl)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.6), radius: 30, x: 0, y: 15)
                    .transition(
                        .asymmetric(
                            insertion: .opacity.combined(with: .scale(scale: 0.94)),
                            removal: .opacity.combined(with: .scale(scale: 0.97))
                        )
                    )
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                .ignoresSafeArea()
                .zIndex(100)
            }

            let isUpdating: Bool = {
                switch updater.status {
                case .downloading, .installing, .readyToRestart:
                    return true
                default:
                    return false
                }
            }()

            if isUpdating {
                ZStack {
                    // Dark, fixed backdrop pinning the background window securely
                    Color.black.opacity(0.85)
                        .ignoresSafeArea()

                    UpdateProgressModal()
                        .environmentObject(updater)
                }
                .transition(.opacity)
                .zIndex(200)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: Notification.Name("ReopenOnboarding"))) { _ in
            withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                showOnboardingModal = true
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: Notification.Name("ReopenWhatsNew"))) { _ in
            withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                showWhatsNewModal = true
            }
        }
        .onAppear {
            if !hasCompletedOnboarding {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    if !hasCompletedOnboarding {
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                            showOnboardingModal = true
                        }
                    }
                }
            } else {
                // If onboarding already done and app version has incremented (user updated)
                if lastSeenAppVersion.isEmpty {
                    // First time version tracking is activated: record current version
                    lastSeenAppVersion = currentAppVersion
                } else if lastSeenAppVersion != currentAppVersion {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                            showWhatsNewModal = true
                        }
                    }
                }
            }
            // Background check for updates on startup
            Task {
                await updater.checkForUpdates()
            }
        }
    }
}

// MARK: - Animated Onboarding Flow (First-Time Launch Experience)

// Isolated rotating ring view so continuous animation does not conflict with step transitions
private struct AnimatedGlyphRingView: View {
    let systemImage: String
    let iconSize: CGFloat
    let accentDot: Bool

    @State private var rotation: Double = 0
    @State private var pulse: Bool = false

    var body: some View {
        ZStack {
            // Outer subtle circle
            Circle()
                .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                .frame(width: 140, height: 140)

            // Continuously rotating dashed glyph ring
            Circle()
                .strokeBorder(Color.white.opacity(0.20), style: StrokeStyle(lineWidth: 1.5, dash: [4, 8]))
                .frame(width: 118, height: 118)
                .rotationEffect(.degrees(rotation))

            // Center pulsating disc
            Circle()
                .fill(Color.white.opacity(0.04))
                .frame(width: 90, height: 90)
                .scaleEffect(pulse ? 1.04 : 0.96)
                .overlay(Circle().strokeBorder(Color.white.opacity(0.14), lineWidth: 1))

            Image(systemName: systemImage)
                .font(.system(size: iconSize, weight: .ultraLight))
                .foregroundStyle(.white)
                .shadow(color: NothingTheme.red.opacity(pulse ? 0.5 : 0.15), radius: 10)

            if accentDot {
                Circle()
                    .fill(NothingTheme.red)
                    .frame(width: 8, height: 8)
                    .offset(x: 46, y: -46)
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 16.0).repeatForever(autoreverses: false)) {
                rotation = 360
            }
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}

private struct AnimatedCompletionCheckView: View {
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0.0

    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(Color.white.opacity(0.10), lineWidth: 1)
                .frame(width: 120, height: 120)

            Circle()
                .strokeBorder(NothingTheme.red, lineWidth: 2)
                .frame(width: 90, height: 90)

            Image(systemName: "checkmark")
                .font(.system(size: 38, weight: .bold))
                .foregroundStyle(Color.green)
        }
        .scaleEffect(scale)
        .opacity(opacity)
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.65)) {
                scale = 1.0
                opacity = 1.0
            }
        }
    }
}

struct OnboardingFlowView: View {
    @EnvironmentObject var ctl: EarbudsController
    let onComplete: () -> Void

    @State private var currentStep: Int = 0

    // Step configuration options
    @State private var optLaunchAtLogin: Bool = true
    @State private var optMenuBarOnly: Bool = false
    @State private var optShowBatteryPercentage: Bool = true
    @State private var optLowBatteryAlerts: Bool = true
    @State private var optDotMatrixFont: Bool = TypographyManager.shared.useDotMatrix

    private let totalSteps = 4

    var body: some View {
        ZStack {
            NothingTheme.bg.ignoresSafeArea()

            // Subtle background radial gradient
            RadialGradient(
                colors: [NothingTheme.red.opacity(0.10), Color.clear],
                center: .top,
                startRadius: 20,
                endRadius: 360
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Top Progress Matrix Bar
                topProgressBar
                    .padding(.top, 24)
                    .padding(.horizontal, 32)

                Spacer(minLength: 8)

                // Slide Content with explicit slide animation
                Group {
                    switch currentStep {
                    case 0:
                        welcomeStep
                            .id(0)
                    case 1:
                        bluetoothPairingStep
                            .id(1)
                    case 2:
                        setupPreferencesStep
                            .id(2)
                    default:
                        completionStep
                            .id(3)
                    }
                }
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .offset(x: 20)),
                    removal: .opacity.combined(with: .offset(x: -20))
                ))
                .frame(height: 405)

                Spacer(minLength: 8)

                // Bottom Action Footer
                bottomFooter
                    .padding(.horizontal, 32)
                    .padding(.bottom, 24)
            }
        }
        .frame(width: 530, height: 580)
        .preferredColorScheme(.dark)
    }

    // MARK: - Top Progress Dots
    private var topProgressBar: some View {
        HStack {
            HStack(spacing: 6) {
                Circle()
                    .fill(NothingTheme.red)
                    .frame(width: 6, height: 6)
                Text("SETUP // 0\(currentStep + 1)")
                    .font(TypographyManager.shared.dotFont(size: 11, weight: .bold))
                    .tracking(2.0)
                    .foregroundStyle(.white)
            }

            Spacer()

            // Stepper capsules
            HStack(spacing: 8) {
                ForEach(0..<totalSteps, id: \.self) { idx in
                    Capsule()
                        .fill(idx <= currentStep ? (idx == currentStep ? NothingTheme.red : Color.white) : Color.white.opacity(0.15))
                        .frame(width: idx == currentStep ? 24 : 8, height: 4)
                        .animation(.spring(response: 0.35, dampingFraction: 0.75), value: currentStep)
                }
            }
        }
    }

    // MARK: - Step 1: Welcome Hero
    private var welcomeStep: some View {
        VStack(spacing: 20) {
            AnimatedGlyphRingView(systemImage: "earbuds", iconSize: 42, accentDot: true)

            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    Text("WELCOME TO")
                        .font(TypographyManager.shared.dotFont(size: 17, weight: .bold))
                        .tracking(3.0)
                        .foregroundStyle(NothingTheme.textSecondary)
                    Text("EAR-DESK")
                        .font(TypographyManager.shared.dotFont(size: 19, weight: .bold))
                        .tracking(3.5)
                        .foregroundStyle(NothingTheme.red)
                }

                Text("The native, transparent companion designed for Nothing & CMF by Nothing audio gear on macOS.")
                    .font(.system(size: 12))
                    .lineSpacing(3)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(NothingTheme.textSecondary)
                    .frame(maxWidth: 380)
            }

            // Highlights
            HStack(spacing: 12) {
                featureBadge(icon: "waveform.path", title: "Parametric EQ", desc: "Studio tuning")
                featureBadge(icon: "shield.lefthalf.filled", title: "Smart ANC", desc: "Noise modes")
                featureBadge(icon: "bolt.batteryblock.fill", title: "Battery Hub", desc: "Menu bar glance")
            }
            .padding(.top, 4)
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Step 2: Bluetooth & Device Connection
    private var bluetoothPairingStep: some View {
        VStack(spacing: 14) {
            AnimatedGlyphRingView(systemImage: "antenna.radiowaves.left.and.right", iconSize: 32, accentDot: false)

            VStack(spacing: 4) {
                Text("PAIRING & DISCOVERY")
                    .font(TypographyManager.shared.dotFont(size: 16, weight: .bold))
                    .tracking(2.5)
                    .foregroundStyle(.white)

                Text("How Ear-Desk connects to your earbuds:")
                    .font(.system(size: 11.5))
                    .foregroundStyle(NothingTheme.textSecondary)
            }

            VStack(alignment: .leading, spacing: 11) {
                pairingTipRow(
                    stepNum: "1",
                    title: "Pair in macOS System Settings",
                    subtitle: "Open System Settings → Bluetooth and pair your Ear / Ear (a) / CMF Buds."
                )

                pairingTipRow(
                    stepNum: "2",
                    title: "Native Direct Bluetooth RFCOMM",
                    subtitle: "Ear-Desk talks directly to your hardware over standard Bluetooth serial, without internet required."
                )

                pairingTipRow(
                    stepNum: "3",
                    title: "Instant Model Detection",
                    subtitle: "Ear-Desk automatically recognizes your model, fetches accurate product render art, and unlocks supported features."
                )
            }
            .padding(14)
            .background(Color.white.opacity(0.025), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.06), lineWidth: 1)
            )
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Step 3: Setup Preferences
    private var setupPreferencesStep: some View {
        VStack(spacing: 16) {
            VStack(spacing: 4) {
                Text("CUSTOMIZE YOUR WORKFLOW")
                    .font(TypographyManager.shared.dotFont(size: 16, weight: .bold))
                    .tracking(2.5)
                    .foregroundStyle(.white)

                Text("Pick initial settings. You can modify these anytime in Settings (⌘,).")
                    .font(.system(size: 11.5))
                    .foregroundStyle(NothingTheme.textSecondary)
            }

            VStack(spacing: 10) {
                onboardingToggleRow(
                    title: "Launch at Login",
                    desc: "Start automatically with macOS to monitor battery and connection",
                    isOn: $optLaunchAtLogin
                )

                onboardingToggleRow(
                    title: "Low Battery Desktop Alerts",
                    desc: "Receive desktop notifications before your earbuds or case run out",
                    isOn: $optLowBatteryAlerts
                )

                onboardingToggleRow(
                    title: "Nothing Dot Matrix Typography",
                    desc: "Enable authentic NDot 57 retro dot typography throughout headers",
                    isOn: $optDotMatrixFont
                )
            }
            .padding(14)
            .background(Color.white.opacity(0.025), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.06), lineWidth: 1)
            )
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Step 4: Ready to Rock
    private var completionStep: some View {
        VStack(spacing: 22) {
            AnimatedCompletionCheckView()

            VStack(spacing: 8) {
                Text("ALL READY TO GO")
                    .font(TypographyManager.shared.dotFont(size: 18, weight: .bold))
                    .tracking(3.0)
                    .foregroundStyle(.white)

                Text("Your preferences have been saved. Click below to start controlling your earbuds from the desktop.")
                    .font(.system(size: 12))
                    .lineSpacing(3)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(NothingTheme.textSecondary)
                    .frame(maxWidth: 380)
            }

            // Shortcut Reminder Card
            HStack(spacing: 12) {
                shortcutBadge(keys: "⌃⌥A", action: "Noise Control")
                shortcutBadge(keys: "⌃⌥L", action: "Low Lag Mode")
                shortcutBadge(keys: "⌃⌥S", action: "Spatial Audio")
                shortcutBadge(keys: "⌃⌥B", action: "Ultra Bass")
            }
            .padding(.top, 4)
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Bottom Navigation Footer
    private var bottomFooter: some View {
        HStack {
            if currentStep > 0 {
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.28)) {
                        currentStep -= 1
                    }
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 10, weight: .bold))
                        Text("BACK")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .tracking(1.2)
                    }
                    .foregroundStyle(NothingTheme.textSecondary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9)
                    .background(Color.white.opacity(0.04), in: Capsule())
                    .overlay(Capsule().strokeBorder(NothingTheme.border, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }

            Spacer()

            if currentStep < totalSteps - 1 {
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.28)) {
                        currentStep += 1
                    }
                }) {
                    HStack(spacing: 6) {
                        Text("CONTINUE")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .tracking(1.5)
                        Image(systemName: "arrow.right")
                            .font(.system(size: 10, weight: .bold))
                    }
                    .foregroundStyle(.black)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 9)
                    .background(Color.white, in: Capsule())
                }
                .buttonStyle(.plain)
            } else {
                Button(action: {
                    applyPreferences()
                    onComplete()
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 11, weight: .bold))
                        Text("GET STARTED")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .tracking(1.5)
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 10)
                    .background(NothingTheme.red, in: Capsule())
                    .shadow(color: NothingTheme.red.opacity(0.4), radius: 6)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func applyPreferences() {
        ctl.setLaunchAtLogin(optLaunchAtLogin)
        ctl.setNotifyLowBattery(optLowBatteryAlerts)
        TypographyManager.shared.useDotMatrix = optDotMatrixFont
    }

    private func featureBadge(icon: String, title: String, desc: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .light))
                .foregroundStyle(NothingTheme.red)
            Text(title)
                .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                .foregroundStyle(.white)
            Text(desc)
                .font(.system(size: 9))
                .foregroundStyle(NothingTheme.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
        .background(Color.white.opacity(0.025), in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Color.white.opacity(0.06), lineWidth: 1))
    }

    private func pairingTipRow(stepNum: String, title: String, subtitle: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(stepNum)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundStyle(NothingTheme.red)
                .frame(width: 22, height: 22)
                .background(NothingTheme.red.opacity(0.12), in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
                Text(subtitle)
                    .font(.system(size: 10.5))
                    .lineSpacing(2)
                    .foregroundStyle(NothingTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
        }
    }

    private func onboardingToggleRow(title: String, desc: String, isOn: Binding<Bool>) -> some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white)
                Text(desc)
                    .font(.system(size: 10))
                    .foregroundStyle(NothingTheme.textSecondary)
            }
            Spacer()
            Toggle("", isOn: isOn)
                .toggleStyle(NothingToggleStyle())
                .labelsHidden()
        }
    }

    private func shortcutBadge(keys: String, action: String) -> some View {
        VStack(spacing: 4) {
            Text(keys)
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundStyle(NothingTheme.red)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 6))
            Text(action)
                .font(.system(size: 9.5, design: .monospaced))
                .foregroundStyle(NothingTheme.textTertiary)
        }
        .frame(width: 90)
    }
}

// MARK: - Connect View (Nothing X Reconnect & Connecting UI)

struct ConnectView: View {
    var contentWidth: CGFloat = 520
    @Environment(\.uiScale) private var uiScale
    @EnvironmentObject var ctl: EarbudsController
    @ObservedObject private var typoManager = TypographyManager.shared
    @State private var showDeviceInfoPopover = false

    private var selectedDevice: PairedDevice? {
        ctl.pairedDevices.first(where: { $0.id == ctl.selectedAddress }) ?? ctl.pairedDevices.first
    }

    private var selectedModel: DeviceModel? {
        if ctl.manualModelBase != "auto",
           let override = DeviceCatalog.all.first(where: { $0.base == ctl.manualModelBase }) {
            return override
        }
        if let name = selectedDevice?.name,
           let matched = DeviceCatalog.match(name: name) {
            return matched
        }
        return ctl.model
    }

    private var displayTitle: String {
        if let name = selectedDevice?.name, !name.isEmpty {
            return name
        }
        if let modelName = selectedModel?.displayName {
            return modelName
        }
        return "No Device"
    }

    private var isConnecting: Bool {
        ctl.link == .connecting
    }

    private var connectingCaption: String {
        if ctl.isAwaitingReboot {
            let r = ctl.rebootReason.trimmingCharacters(in: .whitespacesAndNewlines)
            return r.isEmpty ? "Reconnecting…" : "Applying \(r)…"
        }
        return "Connecting..."
    }

    private var isDesktop: Bool {
        contentWidth >= 620
    }

    private var connectHeader: some View {
        Group {
            if isDesktop {
                HStack(alignment: .center, spacing: 12) {
                    ZStack(alignment: .topTrailing) {
                        Circle()
                            .fill(NothingTheme.boneWhite)
                            .frame(width: 38, height: 38)
                            .overlay(
                                Image(systemName: selectedModel?.systemIconName ?? "headphones")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundStyle(.black)
                            )
                        Circle()
                            .fill(isConnecting ? NothingTheme.amber : Color.white.opacity(0.45))
                            .frame(width: 9, height: 9)
                            .overlay(Circle().strokeBorder(Color.black, lineWidth: 1.5))
                            .offset(x: 2, y: -1)
                    }

                    VStack(alignment: .leading, spacing: 1) {
                        Text("My devices")
                            .font(typoManager.dotFont(size: (typoManager.useDotMatrix ? 22 : 23) * uiScale, weight: .regular))
                            .foregroundStyle(NothingTheme.boneWhite)
                        Text(isConnecting ? "Connecting…" : "Disconnected")
                            .font(.system(size: 11 * uiScale, weight: .regular))
                            .foregroundStyle(isConnecting ? NothingTheme.amber : NothingTheme.textTertiary)
                    }

                    Spacer()

                    HStack(spacing: 10) {
                        connectDeviceMenuButton
                        SettingsButton(expanded: true)
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .center) {
                        Text("My devices")
                            .font(typoManager.dotFont(size: (typoManager.useDotMatrix ? 24 : 26) * uiScale, weight: .regular))
                            .foregroundStyle(NothingTheme.boneWhite)

                        Spacer()

                        SettingsButton(expanded: false)
                    }

                    HStack(alignment: .center) {
                        ZStack(alignment: .topTrailing) {
                            Circle()
                                .fill(NothingTheme.boneWhite)
                                .frame(width: 40, height: 40)
                                .overlay(
                                    Image(systemName: selectedModel?.systemIconName ?? "headphones")
                                        .font(.system(size: 17, weight: .medium))
                                        .foregroundStyle(.black)
                                )
                            Circle()
                                .fill(isConnecting ? NothingTheme.amber : Color.white.opacity(0.45))
                                .frame(width: 9, height: 9)
                                .overlay(Circle().strokeBorder(Color.black, lineWidth: 1.5))
                                .offset(x: 2, y: -1)
                        }

                        Spacer()

                        connectDeviceMenuButton
                    }
                }
            }
        }
    }

    private var connectDeviceMenuButton: some View {
        Menu {
            if !ctl.pairedDevices.isEmpty {
                Section("Paired Devices") {
                    ForEach(ctl.pairedDevices) { d in
                        Button {
                            ctl.selectedAddress = d.id
                        } label: {
                            HStack {
                                Text(d.isConnected ? "\(d.name) ●" : d.name)
                                if ctl.selectedAddress == d.id {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                }
                Divider()
            }
            Button("Refresh Paired Devices") {
                ctl.refreshDevices()
            }
            Button("Settings…") {
                openSettingsWindow()
            }
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 15, weight: .light))
                .foregroundStyle(NothingTheme.boneWhite)
                .frame(width: 36, height: 36)
                .background(NothingTheme.surface, in: Circle())
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
        .help("Select or refresh device")
    }

    private var isWideStudio: Bool {
        contentWidth >= 880
    }

    private var connectActionControls: some View {
        Group {
            if isConnecting {
                VStack(spacing: 14) {
                    RedArcSpinner(size: 28, lineWidth: 2.3)
                    Text(connectingCaption)
                        .font(.system(size: 14 * uiScale, weight: .regular))
                        .foregroundStyle(NothingTheme.textSecondary)
                }
                .frame(height: 64)
                .frame(maxWidth: .infinity)
                .transition(.opacity.combined(with: .scale(scale: 0.96)))
            } else {
                HStack(spacing: 14) {
                    // Left circle button: Switch / Refresh paired device
                    Menu {
                        if !ctl.pairedDevices.isEmpty {
                            ForEach(ctl.pairedDevices) { d in
                                Button {
                                    ctl.selectedAddress = d.id
                                } label: {
                                    HStack {
                                        Text(d.isConnected ? "\(d.name) ●" : d.name)
                                        if ctl.selectedAddress == d.id {
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                            Divider()
                        }
                        Button("Refresh Devices") {
                            ctl.refreshDevices()
                        }
                    } label: {
                        Image(systemName: "arrow.left.arrow.right")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundStyle(NothingTheme.boneWhite)
                            .frame(width: 52, height: 52)
                            .background(isWideStudio ? NothingTheme.circleSurface : NothingTheme.surface, in: Circle())
                    }
                    .menuStyle(.borderlessButton)
                    .menuIndicator(.hidden)
                    .fixedSize()
                    .help("Switch or refresh paired device")

                    // Center vibrant coral-red Reconnect capsule pill
                    Button {
                        if ctl.selectedAddress == nil {
                            ctl.refreshDevices()
                        } else {
                            ctl.connect()
                        }
                    } label: {
                        Text(ctl.selectedAddress == nil ? "Scan" : "Reconnect")
                            .font(.system(size: 15.5 * uiScale, weight: .medium))
                            .foregroundStyle(Color.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(NothingTheme.red, in: Capsule())
                    }
                    .buttonStyle(PressScaleButtonStyle(scale: 0.97))
                    .keyboardShortcut(.defaultAction)

                    // Right circle button: Info / Model Override popover
                    Button {
                        showDeviceInfoPopover.toggle()
                    } label: {
                        Image(systemName: "info.circle")
                            .font(.system(size: 18, weight: .light))
                            .foregroundStyle(NothingTheme.boneWhite)
                            .frame(width: 52, height: 52)
                            .background(isWideStudio ? NothingTheme.circleSurface : NothingTheme.surface, in: Circle())
                    }
                    .buttonStyle(PressScaleButtonStyle(scale: 0.92))
                    .help("Device info & model override")
                    .popover(isPresented: $showDeviceInfoPopover, arrowEdge: .top) {
                        deviceSetupPopover
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            connectHeader
                .padding(.horizontal, isWideStudio ? 36 : (isDesktop ? 24 : 22))
                .padding(.top, isWideStudio ? 28 : (isDesktop ? 28 : 20))

            if isWideStudio {
                // Full-Screen 2-Column Studio Showcase + Reconnect Panel
                HStack(alignment: .center, spacing: 40) {
                    // Left Hero Stage
                    ProductHeroView(
                        image: ProductAssets.image(for: selectedModel?.base),
                        fallbackIcon: selectedModel?.systemIconName ?? "headphones",
                        customHeight: 420
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    // Right Control Card
                    VStack(alignment: .leading, spacing: 24) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(isConnecting ? NothingTheme.amber : Color.white.opacity(0.4))
                                    .frame(width: 7, height: 7)
                                Text(isConnecting ? "CONNECTING" : "NOT CONNECTED")
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .tracking(1.4)
                                    .foregroundStyle(isConnecting ? NothingTheme.amber : NothingTheme.textTertiary)
                            }

                            Text(displayTitle)
                                .font(typoManager.dotFont(size: (typoManager.useDotMatrix ? 30 : 32) * uiScale, weight: .regular))
                                .foregroundStyle(NothingTheme.boneWhite)
                                .lineLimit(2)

                            if let modelName = selectedModel?.displayName, modelName != displayTitle {
                                Text(modelName)
                                    .font(.system(size: 13 * uiScale))
                                    .foregroundStyle(NothingTheme.textSecondary)
                            }

                            if case .failed(let msg) = ctl.link {
                                Text(msg)
                                    .font(.system(size: 12))
                                    .foregroundStyle(NothingTheme.red)
                                    .padding(.top, 4)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }

                        // Inline Paired Device Selector
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("PAIRED DEVICES")
                                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                    .tracking(1.3)
                                    .foregroundStyle(NothingTheme.textTertiary)
                                Spacer()
                                Button {
                                    ctl.refreshDevices()
                                } label: {
                                    HStack(spacing: 4) {
                                        Image(systemName: "arrow.clockwise")
                                            .font(.system(size: 10, weight: .semibold))
                                        Text("Refresh")
                                            .font(.system(size: 11, weight: .medium))
                                    }
                                    .foregroundStyle(NothingTheme.textSecondary)
                                }
                                .buttonStyle(.plain)
                            }

                            if ctl.pairedDevices.isEmpty {
                                Text("Pair your Nothing or CMF device in System Settings › Bluetooth, then click Refresh.")
                                    .font(.system(size: 12.5))
                                    .foregroundStyle(NothingTheme.textSecondary)
                                    .padding(14)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Color.black.opacity(0.32), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            } else {
                                VStack(spacing: 6) {
                                    ForEach(ctl.pairedDevices.prefix(5)) { d in
                                        let isSelected = ctl.selectedAddress == d.id
                                        Button {
                                            ctl.selectedAddress = d.id
                                        } label: {
                                            HStack(spacing: 12) {
                                                Circle()
                                                    .fill(d.isConnected ? NothingTheme.green : Color.white.opacity(0.22))
                                                    .frame(width: 7, height: 7)
                                                Text(d.name)
                                                    .font(.system(size: 13.5 * uiScale, weight: isSelected ? .medium : .regular))
                                                    .foregroundStyle(isSelected ? NothingTheme.boneWhite : NothingTheme.textSecondary)
                                                    .lineLimit(1)
                                                Spacer()
                                                if isSelected {
                                                    Image(systemName: "checkmark")
                                                        .font(.system(size: 11, weight: .bold))
                                                        .foregroundStyle(NothingTheme.red)
                                                }
                                            }
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 11)
                                            .background(
                                                isSelected ? Color.white.opacity(0.08) : Color.black.opacity(0.26),
                                                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            )
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                    .strokeBorder(isSelected ? Color.white.opacity(0.16) : Color.clear, lineWidth: 1)
                                            )
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }

                        connectActionControls
                            .padding(.top, 4)
                    }
                    .padding(28)
                    .frame(width: min(max(contentWidth * 0.38, 360), 430))
                    .background(NothingTheme.surface, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .strokeBorder(NothingTheme.border, lineWidth: 1)
                    )
                }
                .padding(.horizontal, 44)
                .padding(.vertical, 28)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Spacer(minLength: 16)

                // Center Pure-Black Headphone Render + Name
                VStack(spacing: isDesktop ? 22 : 18) {
                    ProductHeroView(
                        image: ProductAssets.image(for: selectedModel?.base),
                        fallbackIcon: selectedModel?.systemIconName ?? "headphones",
                        customHeight: isDesktop ? 320 : 268
                    )
                    .padding(.horizontal, 12)

                    VStack(spacing: 8) {
                        Text(displayTitle)
                            .font(typoManager.dotFont(size: typoManager.useDotMatrix ? (isDesktop ? 28 : 24) : (isDesktop ? 30 : 26), weight: .regular))
                            .foregroundStyle(NothingTheme.boneWhite)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)

                        if case .failed(let msg) = ctl.link {
                            Text(msg)
                                .font(.system(size: 11.5))
                                .foregroundStyle(NothingTheme.red)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 24)
                                .transition(.opacity.combined(with: .move(edge: .top)))
                        } else if ctl.pairedDevices.isEmpty {
                            Text("Pair your Nothing or CMF device in System Settings › Bluetooth")
                                .font(.system(size: 11.5))
                                .foregroundStyle(NothingTheme.textSecondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 28)
                        }
                    }
                }

                Spacer(minLength: 20)

                // Bottom Pinned Action Area
                connectActionControls
                    .frame(maxWidth: isDesktop ? 420 : .infinity)
                    .padding(.horizontal, isDesktop ? 24 : 26)
                    .padding(.bottom, isDesktop ? 36 : 26)
            }
        }
        .frame(maxWidth: contentWidth)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(NothingTheme.bg.ignoresSafeArea())
        .animation(.spring(response: 0.36, dampingFraction: 0.84), value: ctl.link)
        .onAppear { ctl.refreshDevices() }
    }

    private var deviceSetupPopover: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Device Setup")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(NothingTheme.boneWhite)

            VStack(alignment: .leading, spacing: 6) {
                Text("PAIRED DEVICE")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .tracking(1.1)
                    .foregroundStyle(NothingTheme.textTertiary)
                if ctl.pairedDevices.isEmpty {
                    Text("No paired devices found")
                        .font(.system(size: 11.5))
                        .foregroundStyle(NothingTheme.textSecondary)
                } else {
                    Picker("Device", selection: $ctl.selectedAddress) {
                        ForEach(ctl.pairedDevices) { d in
                            Text(d.isConnected ? "\(d.name) ●" : d.name).tag(Optional(d.id))
                        }
                    }
                    .labelsHidden()
                    .frame(maxWidth: .infinity)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("MODEL OVERRIDE")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .tracking(1.1)
                    .foregroundStyle(NothingTheme.textTertiary)
                Picker("Model", selection: $ctl.manualModelBase) {
                    Text("Detect from name (Auto)").tag("auto")
                    ForEach(DeviceCatalog.all, id: \.base) {
                        Text("\($0.displayName) (\($0.base))").tag($0.base)
                    }
                }
                .labelsHidden()
                .frame(maxWidth: .infinity)
            }

            HStack(spacing: 8) {
                Button("Refresh") {
                    ctl.refreshDevices()
                }
                .buttonStyle(.bordered)

                Spacer()

                Button("Settings…") {
                    showDeviceInfoPopover = false
                    openSettingsWindow()
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(16)
        .frame(width: 280)
        .background(NothingTheme.surface)
        .preferredColorScheme(.dark)
    }
}

// MARK: - Bento Dashboard Navigation & Expandable Tiles

enum BentoPanelID: String, Identifiable {
    case equaliser
    case ultraBass
    case personalSound
    case controls
    case dualConnection
    case deviceSettings
    case superMic
    case audioPower
    case earFitTest

    var id: String { rawValue }
}

struct BentoTileItem: Identifiable {
    let id: String
    let panel: BentoPanelID?
    let title: String
    let subtitle: String
    let icon: String
    let isActive: Bool
    let isBlocked: Bool
    let inlineToggle: Binding<Bool>?
}

struct BentoTileCard: View {
    let item: BentoTileItem
    let isExpanded: Bool
    var compactDesktop: Bool = false
    let onTap: () -> Void

    @Environment(\.uiScale) private var uiScale
    @State private var isHovered = false

    var body: some View {
        Group {
            if let toggle = item.inlineToggle {
                tileBody(toggle: toggle)
            } else {
                Button(action: onTap) {
                    tileBody(toggle: nil)
                }
                .buttonStyle(PressScaleButtonStyle(scale: 0.965))
            }
        }
        .onHover { isHovered = $0 }
    }

    private func tileBody(toggle: Binding<Bool>?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 6) {
                Text(item.title)
                    .font(.system(size: 15.5 * uiScale, weight: .regular))
                    .foregroundStyle(NothingTheme.boneWhite)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(1.5)
                Spacer(minLength: 4)
                if item.panel != nil {
                    Circle()
                        .fill(isExpanded ? NothingTheme.red : (item.isActive ? NothingTheme.boneWhite.opacity(0.65) : Color.white.opacity(isHovered ? 0.35 : 0.0)))
                        .frame(width: 6, height: 6)
                        .padding(.top, 5)
                }
            }

            Text(item.subtitle)
                .font(.system(size: 11.5 * uiScale, weight: .regular))
                .foregroundStyle(item.isBlocked ? NothingTheme.amber : NothingTheme.textSecondary)
                .padding(.top, 4)
                .lineLimit(1)

            Spacer(minLength: 14)

            HStack(alignment: .center) {
                if let toggle {
                    Toggle("", isOn: toggle)
                        .toggleStyle(NothingToggleStyle())
                        .labelsHidden()
                        .frame(width: 44)
                } else {
                    Image(systemName: item.icon)
                        .font(.system(size: 20, weight: .light))
                        .foregroundStyle(item.isActive ? NothingTheme.red : NothingTheme.boneWhite.opacity(0.92))
                }

                Spacer()

                if item.panel != nil && isHovered {
                    DottedChevron(color: Color.white.opacity(0.5))
                        .transition(.opacity.combined(with: .scale(scale: 0.85)))
                }
            }
        }
        .padding(.horizontal, compactDesktop ? 16 : 18)
        .padding(.vertical, compactDesktop ? 15 : 17)
        .frame(maxWidth: .infinity, minHeight: compactDesktop ? 116 : 132, alignment: .topLeading)
        .background(
            isExpanded ? NothingTheme.surfaceHover : (isHovered ? NothingTheme.surfaceHover : NothingTheme.surface),
            in: RoundedRectangle(cornerRadius: 24, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(
                    isExpanded ? Color.white.opacity(0.24) : (isHovered ? NothingTheme.borderHover : NothingTheme.border),
                    lineWidth: 1
                )
        )
        .animation(.easeOut(duration: 0.16), value: isHovered)
        .animation(.spring(response: 0.28, dampingFraction: 0.8), value: isExpanded)
    }
}

struct ExpandablePanelFrame<Content: View>: View {
    let title: String
    let subtitle: String?
    let onCollapse: () -> Void
    @ViewBuilder var content: Content

    @Environment(\.uiScale) private var uiScale

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 10) {
                Button(action: onCollapse) {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 13 * uiScale, weight: .medium))
                        .foregroundStyle(NothingTheme.boneWhite)
                        .frame(width: 30, height: 30)
                        .background(NothingTheme.circleSurface, in: Circle())
                }
                .buttonStyle(PressScaleButtonStyle(scale: 0.92))
                .help("Collapse \(title)")

                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(.system(size: 16.5 * uiScale, weight: .regular))
                        .foregroundStyle(NothingTheme.boneWhite)
                    if let subtitle, !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.system(size: 11 * uiScale))
                            .foregroundStyle(NothingTheme.textSecondary)
                    }
                }

                Spacer()

                Button(action: onCollapse) {
                    Image(systemName: "chevron.up")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(NothingTheme.textSecondary)
                        .frame(width: 28, height: 28)
                        .background(NothingTheme.circleSurface, in: Circle())
                }
                .buttonStyle(PressScaleButtonStyle(scale: 0.92))
            }

            content
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(NothingTheme.surface, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(NothingTheme.borderHover, lineWidth: 1)
        )
    }
}

// MARK: - Controls View (Nothing X Bento Dashboard)

struct ControlsView: View {
    var contentWidth: CGFloat = 520
    @Environment(\.uiScale) private var uiScale
    @EnvironmentObject var ctl: EarbudsController
    @ObservedObject private var typoManager = TypographyManager.shared
    @State private var expandedPanel: BentoPanelID? = nil

    private var productImage: NSImage? {
        ProductAssets.image(for: ctl.model?.base)
    }

    private var currentEQName: String {
        let presets: [(name: String, wire: UInt8)] = {
            switch ctl.model?.eqStyle {
            case .listeningMode(let p)?: return p
            default: return [("Balanced", 0), ("More Voice", 1), ("More Treble", 2), ("More Bass", 3), ("Custom", 6)]
            }
        }()
        return presets.first(where: { $0.wire == ctl.eqWire })?.name ?? "Balanced"
    }

    private var bentoItems: [BentoTileItem] {
        var list: [BentoTileItem] = []

        // Equaliser
        list.append(BentoTileItem(
            id: "equaliser",
            panel: .equaliser,
            title: "Equaliser",
            subtitle: ctl.isEQBlockedByClipProMode ? "Disabled" : currentEQName,
            icon: "waveform.path.ecg",
            isActive: ctl.eqWire != 0 && !ctl.isEQBlockedByClipProMode,
            isBlocked: ctl.isEQBlockedByClipProMode,
            inlineToggle: nil
        ))

        // Ultra Bass (if supported)
        if ctl.model?.supportsBassEnhance ?? false {
            let threeStage = ctl.model?.threeStageBass ?? false
            let lvlText: String = {
                if ctl.isBassBlockedBySpatial { return "Spatial on" }
                if !ctl.bassEnabled { return "Off" }
                if threeStage {
                    return ctl.bassLevel == 0 ? "Low" : (ctl.bassLevel == 1 ? "Mid" : "High")
                }
                return "Level \(ctl.bassLevel)"
            }()
            list.append(BentoTileItem(
                id: "ultraBass",
                panel: .ultraBass,
                title: "Ultra Bass",
                subtitle: lvlText,
                icon: "waveform.path",
                isActive: ctl.bassEnabled && !ctl.isBassBlockedBySpatial,
                isBlocked: ctl.isBassBlockedBySpatial,
                inlineToggle: nil
            ))
        }

        // Personal Sound Profile (if supported)
        if ctl.model?.personalSoundBackend != nil {
            let blocked = ctl.isMimiBlockedByLDAC
            list.append(BentoTileItem(
                id: "personalSound",
                panel: .personalSound,
                title: "Personal Sound\nProfile",
                subtitle: blocked ? "LDAC locked" : (ctl.personalSoundEnabled ? "On" : "Off"),
                icon: "dot.radiowaves.left.and.right",
                isActive: ctl.personalSoundEnabled && !blocked,
                isBlocked: blocked,
                inlineToggle: nil
            ))
        }

        // Low Lag Mode (live inline toggle directly on tile, matching Nothing X screenshot!)
        list.append(BentoTileItem(
            id: "lowLag",
            panel: nil,
            title: "Low Lag Mode",
            subtitle: ctl.lowLatency ? "On" : "Off",
            icon: "bolt.horizontal",
            isActive: ctl.lowLatency,
            isBlocked: false,
            inlineToggle: Binding(get: { ctl.lowLatency }, set: { ctl.setLowLatency($0) })
        ))

        // Controls (if gestures reported)
        if !ctl.gestures.isEmpty {
            list.append(BentoTileItem(
                id: "controls",
                panel: .controls,
                title: "Controls",
                subtitle: "Customised",
                icon: "hand.tap",
                isActive: false,
                isBlocked: false,
                inlineToggle: nil
            ))
        }

        // Dual Connection
        if ctl.model?.supportsDualConnection ?? true {
            let connectedCount = ctl.dualDevices.filter(\.isConnected).count
            let dualSub: String = {
                if !ctl.dualConnectionEnabled { return "Off" }
                if connectedCount > 0 { return "\(connectedCount)/2 connected" }
                return "On"
            }()
            list.append(BentoTileItem(
                id: "dualConnection",
                panel: .dualConnection,
                title: "Dual Connection",
                subtitle: dualSub,
                icon: "square.2.layers.3d",
                isActive: ctl.dualConnectionEnabled,
                isBlocked: false,
                inlineToggle: nil
            ))
        }

        // Super Mic (Ear 3)
        if ctl.model?.supportsSuperMicSuite ?? false {
            list.append(BentoTileItem(
                id: "superMic",
                panel: .superMic,
                title: "Super Mic",
                subtitle: ctl.superMicEnabled ? ctl.micMode.title : "Off",
                icon: "mic",
                isActive: ctl.superMicEnabled,
                isBlocked: false,
                inlineToggle: nil
            ))
        }

        // Audio & Power (CMF Clip Pro)
        if (ctl.model?.supportsAntiLeakage ?? false) || (ctl.model?.supportsLongBatteryMode ?? false) {
            list.append(BentoTileItem(
                id: "audioPower",
                panel: .audioPower,
                title: "Audio & Power",
                subtitle: ctl.longBatteryModeEnabled ? "Long Battery" : ctl.antiLeakageMode.title,
                icon: "battery.75",
                isActive: ctl.longBatteryModeEnabled || ctl.antiLeakageMode != .off,
                isBlocked: false,
                inlineToggle: nil
            ))
        }

        // Ear Tip Fit Test
        if ctl.model?.supportsEarFitTest ?? false {
            let fitSub: String = {
                if ctl.isTestingEarFit { return "Testing…" }
                if let res = ctl.earFitResult {
                    return (res.left == .good && res.right == .good) ? "Good Seal" : "Adjust Fit"
                }
                return "Check seal"
            }()
            list.append(BentoTileItem(
                id: "earFitTest",
                panel: .earFitTest,
                title: "Ear Tip Fit Test",
                subtitle: fitSub,
                icon: "ear.and.waveform",
                isActive: ctl.isTestingEarFit,
                isBlocked: false,
                inlineToggle: nil
            ))
        }

        // Device Settings (includes Find my earbuds + Audio Codec + About!)
        list.append(BentoTileItem(
            id: "deviceSettings",
            panel: .deviceSettings,
            title: "Device Settings",
            subtitle: ctl.firmware.isEmpty ? (ctl.model?.displayName ?? "About") : "v\(ctl.firmware)",
            icon: "gearshape",
            isActive: false,
            isBlocked: false,
            inlineToggle: nil
        ))

        return list
    }

    private var isDesktop: Bool {
        contentWidth >= 620
    }

    private var isSplitStudio: Bool {
        contentWidth >= 980
    }

    private var bentoColumns: Int {
        if isSplitStudio {
            let rightPaneWidth = contentWidth - 72 - 24 - min(max(contentWidth * 0.34, 300), 400)
            return rightPaneWidth >= 620 ? 3 : 2
        }
        return contentWidth >= 680 ? 3 : 2
    }

    private var bentoRows: [[BentoTileItem]] {
        let items = bentoItems
        let columns = bentoColumns
        var rows: [[BentoTileItem]] = []
        var idx = 0
        while idx < items.count {
            let end = min(idx + columns, items.count)
            rows.append(Array(items[idx..<end]))
            idx += columns
        }
        return rows
    }

    private func togglePanel(_ panel: BentoPanelID) {
        withAnimation(.spring(response: 0.38, dampingFraction: 0.84)) {
            expandedPanel = (expandedPanel == panel) ? nil : panel
        }
    }

    private var activeStatusChips: [(String, Color)] {
        var chips: [(String, Color)] = []
        if let anc = ctl.anc, anc != .off {
            let label = anc == .transparency ? "TRANSPARENCY" : "ANC · \(anc.title.uppercased())"
            chips.append((label, NothingTheme.boneWhite))
        }
        if ctl.spatialAudio != .off {
            chips.append(("SPATIAL · \(ctl.spatialAudio.title.uppercased())", NothingTheme.boneWhite))
        }
        if ctl.bassEnabled && !ctl.isBassBlockedBySpatial {
            chips.append(("BASS LVL \(ctl.bassLevel)", NothingTheme.red))
        }
        if ctl.lowLatency {
            chips.append(("LOW LAG", NothingTheme.red))
        }
        return chips
    }

    private var heroBlock: some View {
        VStack(spacing: isSplitStudio ? 16 : (isDesktop ? 10 : 12)) {
            ProductHeroView(
                image: productImage,
                fallbackIcon: ctl.model?.systemIconName ?? "headphones",
                ancMode: ctl.anc,
                spatialMode: ctl.spatialAudio,
                bassActive: ctl.bassEnabled && !ctl.isBassBlockedBySpatial,
                isRinging: ctl.ringing.left || ctl.ringing.right,
                customHeight: isSplitStudio ? 300 : (isDesktop ? 216 : 204)
            )

            VStack(spacing: 6) {
                Text(ctl.deviceName)
                    .font(typoManager.dotFont(size: (typoManager.useDotMatrix ? (isSplitStudio ? 24 : 22) : (isSplitStudio ? 26 : 24)) * uiScale, weight: .regular))
                    .foregroundStyle(NothingTheme.boneWhite)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)

                if isSplitStudio, let modelName = ctl.model?.displayName, modelName != ctl.deviceName {
                    Text(modelName)
                        .font(.system(size: 12 * uiScale))
                        .foregroundStyle(NothingTheme.textSecondary)
                }
            }

            BatteryView(info: ctl.battery)
                .padding(.top, isSplitStudio ? 4 : 0)
        }
    }

    private var studioStatusStrip: some View {
        let chips = activeStatusChips
        return Group {
            if !chips.isEmpty {
                VStack(spacing: 8) {
                    Divider()
                        .background(Color.white.opacity(0.06))
                    HStack(spacing: 6) {
                        ForEach(Array(chips.prefix(3).enumerated()), id: \.offset) { _, chip in
                            Text(chip.0)
                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                                .tracking(1.0)
                                .foregroundStyle(chip.1)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 4)
                                .background(chip.1.opacity(0.11), in: Capsule())
                                .lineLimit(1)
                        }
                    }
                    .padding(.top, 4)
                }
            }
        }
    }

    private var bannersStack: some View {
        VStack(spacing: 10) {
            if let notice = ctl.exclusivityNotice {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(NothingTheme.amber)
                    Text(notice)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(NothingTheme.boneWhite)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Button {
                        withAnimation(.easeOut(duration: 0.2)) {
                            ctl.exclusivityNotice = nil
                        }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(NothingTheme.textSecondary)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(NothingTheme.amber.opacity(0.14), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .transition(.move(edge: .top).combined(with: .opacity))
            }

            if ctl.isAwaitingReboot {
                HStack(spacing: 8) {
                    ProgressView().scaleEffect(0.65)
                    Text("Applying \(ctl.rebootReason) — reconnecting…")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(NothingTheme.boneWhite)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(NothingTheme.red.opacity(0.18), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }

    private var bentoGridSection: some View {
        VStack(spacing: isSplitStudio ? 14 : 12) {
            ForEach(Array(bentoRows.enumerated()), id: \.offset) { _, row in
                let activePanelInRow = row.compactMap(\.panel).first(where: { $0 == expandedPanel })
                let missingCount = max(0, bentoColumns - row.count)

                VStack(spacing: 12) {
                    HStack(spacing: isSplitStudio ? 14 : 12) {
                        ForEach(row) { item in
                            BentoTileCard(
                                item: item,
                                isExpanded: item.panel == expandedPanel && item.panel != nil,
                                compactDesktop: isDesktop && !isSplitStudio
                            ) {
                                if let panel = item.panel {
                                    togglePanel(panel)
                                }
                            }
                        }
                        ForEach(0..<missingCount, id: \.self) { _ in
                            Color.clear
                                .frame(maxWidth: .infinity)
                                .allowsHitTesting(false)
                        }
                    }

                    if let active = activePanelInRow {
                        expandedContent(for: active)
                            .transition(
                                .asymmetric(
                                    insertion: .opacity
                                        .combined(with: .scale(scale: 0.97, anchor: .top))
                                        .combined(with: .offset(y: -6)),
                                    removal: .opacity
                                        .combined(with: .scale(scale: 0.98, anchor: .top))
                                )
                            )
                    }
                }
            }
        }
        .animation(.spring(response: 0.36, dampingFraction: 0.84), value: expandedPanel)
        .cardEntrance(index: 4)
    }

    var body: some View {
        let hasANC = ctl.model?.hasANC ?? true
        let hasSpatial = !(ctl.model?.supportedSpatialModes.isEmpty ?? true)

        Group {
            if isSplitStudio {
                // Full-Screen 2-Pane Split Audio Studio
                VStack(spacing: 0) {
                    header
                        .padding(.horizontal, 36)
                        .padding(.top, 26)
                        .padding(.bottom, 18)
                        .cardEntrance(index: 0)

                    HStack(alignment: .top, spacing: 24) {
                        // Left Sticky Hero Showcase Card
                        VStack(spacing: 18) {
                            Spacer(minLength: 8)
                            heroBlock
                            Spacer(minLength: 8)
                            studioStatusStrip
                        }
                        .padding(.horizontal, 22)
                        .padding(.vertical, 24)
                        .frame(width: min(max(contentWidth * 0.34, 300), 400))
                        .frame(maxHeight: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 28, style: .continuous)
                                .fill(Color.white.opacity(0.02))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 28, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.07), lineWidth: 1)
                        )
                        .cardEntrance(index: 1)

                        // Right Independently Scrollable Control Dashboard
                        ScrollView {
                            VStack(alignment: .leading, spacing: 16) {
                                bannersStack

                                if hasANC || hasSpatial {
                                    HStack(alignment: .top, spacing: 14) {
                                        if hasANC {
                                            ANCSection(equalHeight: hasSpatial)
                                                .cardEntrance(index: 2)
                                        }
                                        if hasSpatial {
                                            SpatialAudioSection(equalHeight: hasANC)
                                                .cardEntrance(index: 3)
                                        }
                                    }
                                    .fixedSize(horizontal: false, vertical: true)
                                }

                                bentoGridSection
                            }
                            .padding(.bottom, 28)
                            .padding(.trailing, 2)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    .padding(.horizontal, 36)
                    .padding(.bottom, 24)
                }
                .frame(maxWidth: contentWidth, maxHeight: .infinity)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: isDesktop ? 16 : 14) {
                        header
                            .cardEntrance(index: 0)

                        bannersStack

                        if isDesktop && (hasANC || hasSpatial) {
                            HStack(alignment: .center, spacing: 18) {
                                heroBlock
                                    .frame(width: min(max(contentWidth * 0.37, 232), 296))
                                    .cardEntrance(index: 1)

                                VStack(spacing: 12) {
                                    if hasANC {
                                        ANCSection(compactDesktop: true)
                                            .cardEntrance(index: 2)
                                    }
                                    if hasSpatial {
                                        SpatialAudioSection(compactDesktop: true)
                                            .cardEntrance(index: 3)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .padding(.vertical, 4)
                        } else {
                            heroBlock
                                .frame(maxWidth: .infinity)
                                .padding(.bottom, 6)
                                .cardEntrance(index: 1)

                            if hasANC {
                                ANCSection()
                                    .cardEntrance(index: 2)
                            }

                            if hasSpatial {
                                SpatialAudioSection()
                                    .cardEntrance(index: 3)
                            }
                        }

                        bentoGridSection
                    }
                    .padding(.horizontal, isDesktop ? 24 : 20)
                    .padding(.vertical, isDesktop ? 28 : 20)
                    .frame(maxWidth: contentWidth)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .background(NothingTheme.bg)
        .animation(.spring(response: 0.34, dampingFraction: 0.82), value: ctl.exclusivityNotice)
        .animation(.spring(response: 0.34, dampingFraction: 0.82), value: ctl.isAwaitingReboot)
    }

    @ViewBuilder
    private func expandedContent(for panel: BentoPanelID) -> some View {
        let collapse = {
            withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) {
                expandedPanel = nil
            }
        }

        switch panel {
        case .equaliser:
            ExpandablePanelFrame(
                title: "Equaliser",
                subtitle: "Customise your sound or select a pre-tuned preset.",
                onCollapse: collapse
            ) {
                EQSection(embedded: true)
            }
        case .ultraBass:
            ExpandablePanelFrame(
                title: "Ultra Bass",
                subtitle: "Adaptive low-frequency tuning",
                onCollapse: collapse
            ) {
                BassSection(embedded: true)
            }
        case .personalSound:
            let backendTitle = ctl.model?.personalSoundBackend?.title ?? "Profile"
            let blocked = ctl.isMimiBlockedByLDAC
            ExpandablePanelFrame(
                title: "Personal Sound Profile",
                subtitle: "\(backendTitle) hearing profile",
                onCollapse: collapse
            ) {
                VStack(spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Enable Personal Sound Profile")
                                .font(.system(size: 13.5, weight: .regular))
                                .foregroundStyle(NothingTheme.boneWhite)
                            Text(blocked ? "Unavailable while LDAC is active" : "Tailored via \(backendTitle)")
                                .font(.system(size: 11))
                                .foregroundStyle(blocked ? NothingTheme.amber : NothingTheme.textSecondary)
                        }
                        Spacer()
                        Toggle("", isOn: Binding(get: { ctl.personalSoundEnabled }, set: ctl.setPersonalSound))
                            .toggleStyle(NothingToggleStyle())
                            .labelsHidden()
                            .disabled(blocked)
                    }
                    .padding(14)
                    .background(Color.black.opacity(0.45), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .opacity(blocked ? 0.55 : 1.0)
                }
            }
        case .controls:
            ExpandablePanelFrame(
                title: "Controls",
                subtitle: "Customise pinch and hold actions",
                onCollapse: collapse
            ) {
                GesturesSection(embedded: true)
            }
        case .dualConnection:
            ExpandablePanelFrame(
                title: "Dual Connection",
                subtitle: "Connect to two devices at once",
                onCollapse: collapse
            ) {
                DualConnectionSection(embedded: true)
            }
        case .superMic:
            ExpandablePanelFrame(
                title: "Super Mic",
                subtitle: "Case microphone & call modes",
                onCollapse: collapse
            ) {
                SuperMicSection(embedded: true)
            }
        case .audioPower:
            ExpandablePanelFrame(
                title: "Audio & Power",
                subtitle: "Anti-leakage & battery saving",
                onCollapse: collapse
            ) {
                ClipProSection(embedded: true)
            }
        case .earFitTest:
            ExpandablePanelFrame(
                title: "Ear Tip Fit Test",
                subtitle: "Check acoustic seal",
                onCollapse: collapse
            ) {
                EarFitTestSection(embedded: true)
            }
        case .deviceSettings:
            ExpandablePanelFrame(
                title: "Device Settings",
                subtitle: ctl.model?.displayName ?? "Device & About",
                onCollapse: collapse
            ) {
                VStack(spacing: 14) {
                    QuickSettings(embedded: true)
                    FindSection(embedded: true)

                    // About Device Info Group (Screenshot 6 style!)
                    VStack(spacing: 0) {
                        aboutRow(label: "Model", value: ctl.model?.displayName ?? ctl.deviceName)
                        Divider().overlay(Color.black)
                        aboutRow(label: "Device Name", value: ctl.deviceName)
                        if !ctl.firmware.isEmpty {
                            Divider().overlay(Color.black)
                            aboutRow(label: "Firmware Version", value: ctl.firmware)
                        }
                    }
                    .background(Color.black.opacity(0.45), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                    // Disconnect action styled like Screenshot 7 Forget button
                    Button {
                        ctl.disconnect()
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "link.badge.plus")
                                .font(.system(size: 13, weight: .medium))
                            Text("Disconnect")
                                .font(.system(size: 13.5, weight: .medium))
                            Spacer()
                        }
                        .foregroundStyle(NothingTheme.red)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 13)
                        .background(Color.black.opacity(0.45), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(PressScaleButtonStyle(scale: 0.98))
                }
            }
        }
    }

    private func aboutRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 12.5, weight: .regular))
                .foregroundStyle(NothingTheme.boneWhite)
            Spacer()
            Text(value)
                .font(.system(size: 12, weight: .regular, design: .monospaced))
                .foregroundStyle(NothingTheme.textSecondary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
    }

    private var deviceActionsMenu: some View {
        Menu {
            Button("Settings…") {
                openSettingsWindow()
            }
            Divider()
            Button("Disconnect", role: .destructive) {
                ctl.disconnect()
            }
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 15, weight: .light))
                .foregroundStyle(NothingTheme.boneWhite)
                .frame(width: 36, height: 36)
                .background(NothingTheme.surface, in: Circle())
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
        .help("Device actions & settings")
    }

    private var header: some View {
        Group {
            if isDesktop {
                HStack(alignment: .center, spacing: 12) {
                    ZStack(alignment: .topTrailing) {
                        Circle()
                            .fill(NothingTheme.boneWhite)
                            .frame(width: 38, height: 38)
                            .overlay(
                                Image(systemName: ctl.model?.systemIconName ?? "headphones")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundStyle(.black)
                            )
                        Circle()
                            .fill(NothingTheme.green)
                            .frame(width: 9, height: 9)
                            .overlay(Circle().strokeBorder(Color.black, lineWidth: 1.5))
                            .offset(x: 2, y: -1)
                    }

                    VStack(alignment: .leading, spacing: 1) {
                        Text("My devices")
                            .font(typoManager.dotFont(size: (typoManager.useDotMatrix ? 22 : 23) * uiScale, weight: .regular))
                            .foregroundStyle(NothingTheme.boneWhite)
                        HStack(spacing: 6) {
                            Text("Connected")
                                .font(.system(size: 11 * uiScale, weight: .regular))
                                .foregroundStyle(NothingTheme.green)
                            if !ctl.firmware.isEmpty {
                                Text("·  v\(ctl.firmware)")
                                    .font(.system(size: 11 * uiScale, weight: .regular, design: .monospaced))
                                    .foregroundStyle(NothingTheme.textTertiary)
                            }
                        }
                    }

                    if ctl.model?.supportsAudioCodec ?? false, ctl.audioCodec != .aac {
                        StatusChip(text: ctl.audioCodec.title, color: NothingTheme.red)
                            .padding(.leading, 4)
                            .transition(.scale.combined(with: .opacity))
                    }

                    Spacer()

                    HStack(spacing: 10) {
                        deviceActionsMenu
                        SettingsButton(expanded: true)
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .center) {
                        Text("My devices")
                            .font(typoManager.dotFont(size: (typoManager.useDotMatrix ? 24 : 26) * uiScale, weight: .regular))
                            .foregroundStyle(NothingTheme.boneWhite)

                        Spacer()

                        SettingsButton(expanded: false)
                    }

                    // Active Device Avatar (green dot) + Quick Device Menu (+) matching Screenshots 1–3
                    HStack(alignment: .center) {
                        ZStack(alignment: .topTrailing) {
                            Circle()
                                .fill(NothingTheme.boneWhite)
                                .frame(width: 40, height: 40)
                                .overlay(
                                    Image(systemName: ctl.model?.systemIconName ?? "headphones")
                                        .font(.system(size: 17, weight: .medium))
                                        .foregroundStyle(.black)
                                )
                            Circle()
                                .fill(NothingTheme.green)
                                .frame(width: 9, height: 9)
                                .overlay(Circle().strokeBorder(Color.black, lineWidth: 1.5))
                                .offset(x: 2, y: -1)
                        }

                        if ctl.model?.supportsAudioCodec ?? false, ctl.audioCodec != .aac {
                            StatusChip(text: ctl.audioCodec.title, color: NothingTheme.red)
                                .padding(.leading, 6)
                                .transition(.scale.combined(with: .opacity))
                        }

                        Spacer()

                        deviceActionsMenu
                    }
                }
            }
        }
        .padding(.bottom, 2)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: ctl.audioCodec)
    }
}

// MARK: - Card Component

struct Card<Content: View>: View {
    let title: String
    var icon: String? = nil
    var badge: String? = nil
    var badgeColor: Color = NothingTheme.textSecondary
    @ViewBuilder var content: Content

    @ObservedObject private var typoManager = TypographyManager.shared
    @State private var isHovered = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Circle()
                    .fill(NothingTheme.red)
                    .frame(width: 5, height: 5)
                    .scaleEffect(isHovered ? 1.25 : 1.0)
                    .shadow(color: isHovered ? NothingTheme.red.opacity(0.6) : .clear, radius: 4)
                    .animation(.spring(response: 0.28, dampingFraction: 0.65), value: isHovered)
                Text(title.uppercased())
                    .font(typoManager.dotFont(size: typoManager.useDotMatrix ? 13 : 10.5, weight: .bold))
                    .tracking(1.8)
                    .foregroundStyle(isHovered ? NothingTheme.boneWhite : NothingTheme.textSecondary)
                Spacer(minLength: 0)
                if let badge {
                    StatusChip(text: badge, color: badgeColor)
                }
            }
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(isHovered ? NothingTheme.surfaceHover : NothingTheme.surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(isHovered ? NothingTheme.borderHover : NothingTheme.border, lineWidth: 1)
        )
        .animation(.easeOut(duration: 0.18), value: isHovered)
        .onHover { isHovered = $0 }
    }
}

// MARK: - Battery View

struct BatteryRingView: View {
    let label: String
    let cell: BatteryInfo.Cell
    let iconName: String

    @ObservedObject private var typoManager = TypographyManager.shared

    private var progress: Double {
        Double(max(0, min(100, cell.level))) / 100.0
    }

    private var ringColor: Color {
        if cell.charging {
            return NothingTheme.green
        } else if cell.level <= 15 {
            return NothingTheme.red
        } else {
            return NothingTheme.boneWhite
        }
    }

    var body: some View {
        HStack(spacing: 11) {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.08), lineWidth: 3.5)
                    .frame(width: 40, height: 40)

                if cell.charging {
                    Circle()
                        .trim(from: 0, to: CGFloat(progress))
                        .stroke(NothingTheme.green.opacity(0.32), style: StrokeStyle(lineWidth: 6.5, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 40, height: 40)
                        .blur(radius: 2.5)
                }

                Circle()
                    .trim(from: 0, to: CGFloat(progress))
                    .stroke(ringColor, style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 40, height: 40)
                    .animation(.spring(response: 0.55, dampingFraction: 0.8), value: progress)

                if cell.charging {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(NothingTheme.green)
                } else {
                    Image(systemName: iconName)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(NothingTheme.textSecondary)
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("\(cell.level)%")
                    .font(typoManager.dotFont(size: typoManager.useDotMatrix ? 17 : 15, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(cell.level <= 15 && !cell.charging ? NothingTheme.red : NothingTheme.boneWhite)
                Text(label)
                    .font(.system(size: 9, weight: .semibold, design: .monospaced))
                    .tracking(1.0)
                    .foregroundStyle(NothingTheme.textSecondary)
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.black.opacity(0.38), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(cell.charging ? NothingTheme.green.opacity(0.28) : Color.white.opacity(0.05), lineWidth: 1)
        )
    }
}

struct BatteryView: View {
    @Environment(\.uiScale) private var uiScale
    @EnvironmentObject var ctl: EarbudsController
    let info: BatteryInfo

    private func barColor(for cell: BatteryInfo.Cell) -> Color {
        if cell.charging { return NothingTheme.green }
        if cell.level <= 15 { return NothingTheme.red }
        return NothingTheme.boneWhite
    }

    private func slimBarCell(label: String?, cell: BatteryInfo.Cell, width: CGFloat) -> some View {
        let clamped = CGFloat(max(0.03, min(1.0, Double(cell.level) / 100.0)))
        return VStack(spacing: 6) {
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.18))
                    .frame(width: width, height: 2.5)
                Capsule()
                    .fill(barColor(for: cell))
                    .frame(width: width * clamped, height: 2.5)
                    .animation(.spring(response: 0.45, dampingFraction: 0.8), value: clamped)
            }

            HStack(spacing: 3) {
                if cell.charging {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 8.5, weight: .bold))
                        .foregroundStyle(NothingTheme.green)
                }
                if let label {
                    Text("\(label) \(cell.level)%")
                        .font(.system(size: 11.5 * uiScale, weight: .regular))
                        .monospacedDigit()
                        .foregroundStyle(cell.level <= 15 && !cell.charging ? NothingTheme.red : NothingTheme.boneWhite.opacity(0.92))
                } else {
                    Text("\(cell.level)%")
                        .font(.system(size: 12 * uiScale, weight: .regular))
                        .monospacedDigit()
                        .foregroundStyle(cell.level <= 15 && !cell.charging ? NothingTheme.red : NothingTheme.boneWhite.opacity(0.92))
                }
            }
        }
    }

    var body: some View {
        Group {
            if let s = info.stereo {
                slimBarCell(label: nil, cell: s, width: 64)
            } else if info.left != nil || info.right != nil || info.caseCell != nil {
                HStack(spacing: 18) {
                    if let l = info.left {
                        slimBarCell(label: "L", cell: l, width: 44)
                    }
                    if let r = info.right {
                        slimBarCell(label: "R", cell: r, width: 44)
                    }
                    if let c = info.caseCell {
                        slimBarCell(label: "CASE", cell: c, width: 44)
                    }
                }
            } else {
                HStack(spacing: 6) {
                    RedArcSpinner(size: 12, lineWidth: 1.5)
                    Text("Reading battery…")
                        .font(.system(size: 11))
                        .foregroundStyle(NothingTheme.textSecondary)
                }
            }
        }
        .padding(.top, 2)
    }
}

// MARK: - ANC Section

struct ANCSection: View {
    var compactDesktop: Bool = false
    var equalHeight: Bool = false
    @Environment(\.uiScale) private var uiScale
    @EnvironmentObject var ctl: EarbudsController
    @Namespace private var primaryNamespace
    @Namespace private var strengthNamespace

    private var available: [ANCMode] {
        guard let caps = ctl.model?.anc else { return ANCMode.allCases }
        var modes: [ANCMode] = [.off]
        if caps.contains(.transparency) { modes.append(.transparency) }
        if caps.contains(.strengthBase) { modes += [.high] }
        if caps.contains(.strengthMid) { modes.append(.mid) }
        if caps.contains(.strengthBase) { modes.append(.low) }
        if caps.contains(.strengthAdaptive) { modes.append(.adaptive) }
        if !caps.contains(.strengthBase) { modes.append(.high) }
        return modes
    }

    private var availableStrengths: [ANCMode] {
        available.filter { $0 == .high || $0 == .mid || $0 == .low || $0 == .adaptive }
    }

    private var isNCActive: Bool {
        ctl.anc == .high || ctl.anc == .mid || ctl.anc == .low || ctl.anc == .adaptive
    }

    private var statusSubtitle: String {
        switch ctl.anc {
        case .off: return "Off"
        case .transparency: return "Transparency"
        case .high: return "High"
        case .mid: return "Mid"
        case .low: return "Low"
        case .adaptive: return "Adaptive"
        case .none: return "Off"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: compactDesktop ? 14 : 18) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Noise Cancellation")
                        .font(.system(size: (compactDesktop ? 15 : 15.5) * uiScale, weight: .regular))
                        .foregroundStyle(NothingTheme.boneWhite)
                    if !compactDesktop {
                        Text(statusSubtitle)
                            .font(.system(size: 12 * uiScale, weight: .regular))
                            .foregroundStyle(NothingTheme.textSecondary)
                    }
                }
                if compactDesktop {
                    Spacer()
                    Text(statusSubtitle)
                        .font(.system(size: 11.5 * uiScale, weight: .medium))
                        .foregroundStyle(isNCActive ? NothingTheme.boneWhite : NothingTheme.textSecondary)
                }
            }

            // Large circular buttons matching Nothing X home cards
            HStack(spacing: 12) {
                if !availableStrengths.isEmpty {
                    circleModeButton(title: "Noise\nCancellation", icon: "shield.fill", isSelected: isNCActive) {
                        if !isNCActive {
                            let preferred = availableStrengths.contains(.adaptive) ? .adaptive : (availableStrengths.contains(.high) ? .high : availableStrengths[0])
                            withAnimation(.spring(response: 0.30, dampingFraction: 0.78)) {
                                ctl.setANC(preferred)
                            }
                        }
                    }
                }

                if available.contains(.transparency) {
                    circleModeButton(title: "Transparency", icon: "waveform", isSelected: ctl.anc == .transparency) {
                        withAnimation(.spring(response: 0.30, dampingFraction: 0.78)) {
                            ctl.setANC(.transparency)
                        }
                    }
                }

                if available.contains(.off) {
                    circleModeButton(title: "Off", icon: "circle.slash", isSelected: ctl.anc == .off) {
                        withAnimation(.spring(response: 0.30, dampingFraction: 0.78)) {
                            ctl.setANC(.off)
                        }
                    }
                }
            }

            // Smooth expandable sub-strength pills when Noise Cancellation is active
            if isNCActive && availableStrengths.count > 1 {
                HStack(spacing: 4) {
                    ForEach(availableStrengths, id: \.self) { mode in
                        strengthButton(mode: mode)
                    }
                }
                .padding(3)
                .background(Color.black.opacity(0.45), in: Capsule())
                .transition(.opacity.combined(with: .move(edge: .top)).combined(with: .scale(scale: 0.96, anchor: .top)))
            }

            if equalHeight {
                Spacer(minLength: 0)
            }
        }
        .padding(compactDesktop ? 15 : 18)
        .frame(maxWidth: .infinity, maxHeight: equalHeight ? .infinity : nil, alignment: .topLeading)
        .background(NothingTheme.surface, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(NothingTheme.border, lineWidth: 1)
        )
        .animation(.spring(response: 0.32, dampingFraction: 0.80), value: isNCActive)
        .animation(.spring(response: 0.30, dampingFraction: 0.78), value: ctl.anc)
    }

    private func circleModeButton(title: String, icon: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        let circleSize: CGFloat = compactDesktop ? 50 : 60
        return Button(action: action) {
            VStack(spacing: compactDesktop ? 7 : 9) {
                ZStack {
                    Circle()
                        .fill(isSelected ? NothingTheme.boneWhite : NothingTheme.circleSurface)
                        .frame(width: circleSize, height: circleSize)
                    Image(systemName: icon)
                        .font(.system(size: compactDesktop ? 17 : 20, weight: .medium))
                        .foregroundStyle(isSelected ? Color.black : NothingTheme.boneWhite)
                }
                Text(title)
                    .font(.system(size: (compactDesktop ? 10.5 : 11.5) * uiScale, weight: isSelected ? .medium : .regular))
                    .foregroundStyle(isSelected ? NothingTheme.boneWhite : NothingTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PressScaleButtonStyle(scale: 0.94))
    }

    private func strengthButton(mode: ANCMode) -> some View {
        let isSelected = ctl.anc == mode
        let label: String = {
            switch mode {
            case .high: return "HIGH"
            case .mid: return "MID"
            case .low: return "LOW"
            case .adaptive: return "ADAPTIVE"
            default: return mode.title.uppercased()
            }
        }()

        return Button {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
                ctl.setANC(mode)
            }
        } label: {
            HStack(spacing: 4) {
                if isSelected {
                    Circle()
                        .fill(NothingTheme.red)
                        .frame(width: 4, height: 4)
                        .transition(.scale.combined(with: .opacity))
                }
                Text(label)
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .tracking(1.2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6.5)
            .foregroundStyle(isSelected ? .white : NothingTheme.textSecondary)
            .background {
                if isSelected {
                    Capsule()
                        .fill(Color.white.opacity(0.13))
                        .overlay(Capsule().strokeBorder(Color.white.opacity(0.28), lineWidth: 1))
                        .matchedGeometryEffect(id: "anc_strength_pill", in: strengthNamespace)
                }
            }
        }
        .buttonStyle(PressScaleButtonStyle(scale: 0.96))
    }
}

// MARK: - EQ Section

struct EQBarView: View {
    let index: Int
    let targetRatio: CGFloat
    let maxHeight: CGFloat
    let barWidth: CGFloat

    @State private var pulse: CGFloat = 0.0

    private let maxDots = 10

    var body: some View {
        let harmonicFactor = CGFloat(sin(Double(index) * 0.55))
        let jitter = harmonicFactor * 0.08 * pulse
        let activeRatio = max(0.08, min(1.0, targetRatio + jitter))
        let litDots = max(1, Int(round(activeRatio * CGFloat(maxDots))))
        let dotDiameter = max(2.6, min(barWidth, (maxHeight - CGFloat(maxDots - 1) * 2.2) / CGFloat(maxDots)))

        VStack(spacing: 2.2) {
            ForEach((0..<maxDots).reversed(), id: \.self) { dotIdx in
                let isLit = dotIdx < litDots
                let isPeak = dotIdx == litDots - 1
                Circle()
                    .fill(
                        !isLit ? Color.white.opacity(0.07) :
                        isPeak ? NothingTheme.red :
                        NothingTheme.boneWhite.opacity(0.88)
                    )
                    .frame(width: dotDiameter, height: dotDiameter)
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.78), value: targetRatio)
        .onAppear {
            withAnimation(
                .easeInOut(duration: 0.8 + Double(index % 5) * 0.14)
                .repeatForever(autoreverses: true)
            ) {
                pulse = 1.0
            }
        }
    }
}

struct EQVisualizerView: View {
    let presetName: String
    var customEQ: CustomEQ? = nil

    // 16-band spectrum waveform
    private var barHeights: [CGFloat] {
        if presetName.lowercased() == "custom", let c = customEQ {
            let bFactor = CGFloat(c.bass) / 12.0
            let mFactor = CGFloat(c.mid) / 12.0
            let tFactor = CGFloat(c.treble) / 12.0

            let base: [CGFloat] = [
                0.50, 0.48, 0.46, 0.45, 0.46,
                0.48, 0.50, 0.52, 0.52, 0.50, 0.48,
                0.46, 0.47, 0.49, 0.51, 0.52
            ]

            return base.enumerated().map { i, val in
                var adjusted = val
                if i <= 4 {
                    let weight = 1.0 - (CGFloat(i) * 0.15)
                    adjusted += bFactor * weight
                } else if i >= 11 {
                    let weight = 0.4 + (CGFloat(i - 11) * 0.15)
                    adjusted += tFactor * weight
                } else {
                    let weight = 1.0 - abs(CGFloat(i) - 7.5) * 0.2
                    adjusted += mFactor * weight
                }
                return max(0.08, min(1.0, adjusted))
            }
        }

        switch presetName.lowercased() {
        case "more bass":
            return [1.0, 0.94, 0.84, 0.72, 0.58, 0.46, 0.36, 0.28, 0.24, 0.20, 0.18, 0.16, 0.15, 0.14, 0.13, 0.12]
        case "more treble":
            return [0.12, 0.15, 0.18, 0.24, 0.32, 0.42, 0.54, 0.68, 0.78, 0.88, 0.94, 0.98, 0.94, 0.88, 0.82, 0.76]
        case "more voice":
            return [0.18, 0.24, 0.38, 0.60, 0.84, 0.98, 0.96, 0.82, 0.62, 0.44, 0.32, 0.24, 0.20, 0.18, 0.15, 0.14]
        case "balanced":
            return [0.50, 0.52, 0.50, 0.53, 0.51, 0.50, 0.52, 0.50, 0.53, 0.51, 0.50, 0.52, 0.50, 0.52, 0.50, 0.50]
        case "rock":
            return [0.92, 0.84, 0.70, 0.52, 0.40, 0.44, 0.56, 0.70, 0.82, 0.92, 0.90, 0.84, 0.80, 0.76, 0.72, 0.68]
        case "pop":
            return [0.62, 0.72, 0.80, 0.85, 0.82, 0.74, 0.68, 0.72, 0.78, 0.74, 0.66, 0.56, 0.48, 0.42, 0.38, 0.35]
        case "electronic":
            return [0.96, 0.88, 0.76, 0.62, 0.48, 0.42, 0.54, 0.72, 0.86, 0.96, 0.92, 0.84, 0.78, 0.70, 0.64, 0.58]
        case "classical":
            return [0.44, 0.50, 0.54, 0.58, 0.64, 0.70, 0.76, 0.82, 0.84, 0.80, 0.72, 0.64, 0.56, 0.48, 0.42, 0.38]
        case "custom":
            return [0.72, 0.65, 0.58, 0.52, 0.48, 0.55, 0.68, 0.75, 0.82, 0.85, 0.78, 0.70, 0.65, 0.60, 0.58, 0.55]
        case "enhance vocals":
            return [0.16, 0.22, 0.36, 0.62, 0.88, 1.0, 0.92, 0.76, 0.58, 0.38, 0.26, 0.20, 0.18, 0.15, 0.13, 0.12]
        case "dirac opteo":
            return [0.65, 0.68, 0.70, 0.68, 0.70, 0.72, 0.70, 0.68, 0.72, 0.70, 0.68, 0.66, 0.64, 0.62, 0.60, 0.58]
        default:
            return [0.50, 0.51, 0.50, 0.52, 0.50, 0.51, 0.50, 0.52, 0.50, 0.51, 0.50, 0.52, 0.50, 0.51, 0.50, 0.50]
        }
    }

    var body: some View {
        GeometryReader { geo in
            let totalWidth = geo.size.width
            let count = barHeights.count
            let spacing: CGFloat = 2.5
            let barW = max(2.5, (totalWidth - (CGFloat(count - 1) * spacing)) / CGFloat(count))
            let usableHeight = max(10, geo.size.height - 4)

            HStack(alignment: .bottom, spacing: spacing) {
                ForEach(0..<count, id: \.self) { i in
                    EQBarView(
                        index: i,
                        targetRatio: barHeights[i],
                        maxHeight: usableHeight,
                        barWidth: barW
                    )
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.black.opacity(0.42))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(NothingTheme.borderSubtle, lineWidth: 1)
                )
        )
    }
}

// MARK: - Custom EQ Modal Sheet

struct CustomEQSheet: View {
    @ObservedObject var profileManager = EQProfileManager.shared
    @EnvironmentObject var ctl: EarbudsController
    @Binding var isPresented: Bool

    @State private var bass: Double = 0
    @State private var mid: Double = 0
    @State private var treble: Double = 0
    @State private var showSaveAlert: Bool = false
    @State private var newProfileName: String = ""

    var body: some View {
        VStack(spacing: 16) {
            // Header
            HStack(alignment: .center) {
                HStack(spacing: 8) {
                    Circle()
                        .fill(NothingTheme.red)
                        .frame(width: 6, height: 6)
                    Text("CUSTOM EQUALISER")
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .tracking(1.4)
                        .foregroundStyle(.white)
                }
                Spacer()
                Button {
                    isPresented = false
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(NothingTheme.textSecondary)
                }
                .buttonStyle(.plain)
            }

            Text("Fine-tune acoustic frequency responses from -6 dB to +6 dB.")
                .font(.system(size: 11.5))
                .foregroundStyle(NothingTheme.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            // Organic glowing blob live preview with current custom sliders
            EqualiserBlobView(
                presetName: "custom",
                customEQ: CustomEQ(bass: Int(bass), mid: Int(mid), treble: Int(treble))
            )
            .frame(width: 158, height: 158)
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.vertical, 2)

            // Saved Profiles Horizontal Chips Bar
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("SAVED PROFILES")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .tracking(1.2)
                        .foregroundStyle(NothingTheme.textTertiary)
                    Spacer()
                    Button {
                        newProfileName = ""
                        showSaveAlert = true
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "plus")
                                .font(.system(size: 8, weight: .bold))
                            Text("SAVE CURRENT")
                                .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                                .tracking(0.8)
                        }
                        .foregroundStyle(NothingTheme.red)
                    }
                    .buttonStyle(.plain)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(profileManager.profiles) { p in
                            profileChip(p)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }

            // 3 Vertical/Horizontal Band Tuning Sliders
            HStack(spacing: 16) {
                BandSlider(title: "BASS", subtitle: "140 Hz", value: $bass) {
                    applyBands()
                }
                BandSlider(title: "MID", subtitle: "980 Hz", value: $mid) {
                    applyBands()
                }
                BandSlider(title: "TREBLE", subtitle: "\(Int(ctl.model?.customEQHighShelfFreq ?? 3500)) Hz", value: $treble) {
                    applyBands()
                }
            }
            .padding(.vertical, 4)

            // Footer controls
            HStack(spacing: 8) {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        bass = 0
                        mid = 0
                        treble = 0
                    }
                    applyBands()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 9))
                        Text("RESET FLAT")
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .tracking(0.8)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .foregroundStyle(NothingTheme.textSecondary)
                    .background(Color.white.opacity(0.04), in: Capsule())
                    .overlay(Capsule().strokeBorder(NothingTheme.border, lineWidth: 1))
                }
                .buttonStyle(.plain)

                Spacer()

                Button {
                    applyBands()
                    ctl.setEQ(wire: 6)
                    isPresented = false
                } label: {
                    Text("APPLY & SAVE")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .tracking(1.2)
                        .foregroundStyle(.black)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.white, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(22)
        .frame(width: 380)
        .background(NothingTheme.bg)
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(NothingTheme.border, lineWidth: 1)
        )
        .onAppear {
            bass = Double(ctl.customEQ.bass)
            mid = Double(ctl.customEQ.mid)
            treble = Double(ctl.customEQ.treble)
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showSaveAlert) {
            VStack(spacing: 16) {
                Text("Save EQ Profile")
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundStyle(.white)
                TextField("Profile Name (e.g. Acoustic Warmth)", text: $newProfileName)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 240)
                HStack(spacing: 12) {
                    Button("Cancel") {
                        showSaveAlert = false
                        newProfileName = ""
                    }
                    Button("Save") {
                        let trimmed = newProfileName.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !trimmed.isEmpty {
                            profileManager.addProfile(name: trimmed, bass: Int(bass), mid: Int(mid), treble: Int(treble))
                        }
                        showSaveAlert = false
                        newProfileName = ""
                    }
                    .keyboardShortcut(.defaultAction)
                    .disabled(newProfileName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .padding(22)
            .background(NothingTheme.bg)
            .preferredColorScheme(.dark)
        }
    }

    private func isCurrentProfile(_ p: EQProfile) -> Bool {
        return Int(bass) == p.bass && Int(mid) == p.mid && Int(treble) == p.treble
    }

    @ViewBuilder
    private func profileChip(_ p: EQProfile) -> some View {
        let isSelected = isCurrentProfile(p)
        HStack(spacing: 5) {
            Button {
                withAnimation(.easeInOut(duration: 0.18)) {
                    bass = Double(p.bass)
                    mid = Double(p.mid)
                    treble = Double(p.treble)
                }
                applyBands()
            } label: {
                HStack(spacing: 4) {
                    if isSelected {
                        Circle()
                            .fill(NothingTheme.red)
                            .frame(width: 4, height: 4)
                    }
                    Text(p.name)
                        .font(.system(size: 9, weight: isSelected ? .bold : .medium, design: .monospaced))
                }
            }
            .buttonStyle(.plain)

            Button {
                profileManager.deleteProfile(id: p.id)
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 7, weight: .bold))
                    .foregroundStyle(NothingTheme.textTertiary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .foregroundStyle(isSelected ? Color.white : NothingTheme.textSecondary)
        .background(isSelected ? Color.white.opacity(0.12) : Color.white.opacity(0.04), in: Capsule())
        .overlay(Capsule().strokeBorder(isSelected ? Color.white.opacity(0.3) : NothingTheme.borderSubtle, lineWidth: 1))
    }

    private func applyBands() {
        ctl.setCustomEQBands(bass: Int(bass), mid: Int(mid), treble: Int(treble))
    }
}


struct BandSlider: View {
    let title: String
    let subtitle: String
    @Binding var value: Double
    let onChange: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            // Title & frequency
            VStack(spacing: 2) {
                Text(title)
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .tracking(1.0)
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.system(size: 8.5, design: .monospaced))
                    .foregroundStyle(NothingTheme.textTertiary)
            }

            // dB value badge
            Text(value > 0 ? "+\(Int(value)) dB" : "\(Int(value)) dB")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundStyle(value == 0 ? NothingTheme.textSecondary : (value > 0 ? NothingTheme.red : Color.white))
                .padding(.vertical, 3)
                .padding(.horizontal, 6)
                .background(Color.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 5))

            // Custom styled slider
            Slider(value: $value, in: -6...6, step: 1) {
                Text(title)
            }
            .labelsHidden()
            .tint(NothingTheme.red)
            .onChange(of: value) { _ in
                onChange()
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .padding(.horizontal, 8)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.black.opacity(0.35))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(NothingTheme.borderSubtle, lineWidth: 1)
                )
        )
    }
}

// MARK: - Equaliser Organic Audio Blob (Nothing X Screenshot 8)

struct EqualiserBlobView: View {
    let presetName: String
    var customEQ: CustomEQ? = nil

    @State private var breathe: Double = 0.0

    // Normalized (bass, mid, treble) radii weights in [0.42 ... 1.0]
    private var gains: (bass: CGFloat, mid: CGFloat, treble: CGFloat) {
        if presetName.lowercased() == "custom", let c = customEQ {
            let norm: (Int) -> CGFloat = { val in
                max(0.40, min(1.0, 0.70 + CGFloat(val) / 6.0 * 0.30))
            }
            return (norm(c.bass), norm(c.mid), norm(c.treble))
        }
        switch presetName.lowercased() {
        case "more bass":       return (0.98, 0.56, 0.52)
        case "more treble":     return (0.50, 0.62, 0.98)
        case "more voice", "enhance vocals": return (0.52, 0.98, 0.62)
        case "balanced", "dirac opteo": return (0.72, 0.74, 0.72)
        case "rock":            return (0.92, 0.58, 0.88)
        case "pop":             return (0.78, 0.90, 0.76)
        case "electronic":      return (0.96, 0.52, 0.94)
        case "classical":       return (0.64, 0.84, 0.80)
        default:                return (0.76, 0.82, 0.74)
        }
    }

    var body: some View {
        let g = gains
        ZStack {
            // Matte circular dial surface
            Circle()
                .fill(Color(red: 28/255, green: 28/255, blue: 30/255))
                .overlay(Circle().strokeBorder(Color.white.opacity(0.05), lineWidth: 1))

            // Smooth organic blob + reference dots drawn via Canvas
            Canvas { context, size in
                let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
                let maxR = min(size.width, size.height) * 0.37

                // Subtle radial reference dots (Mid, Bass, Treble axes)
                let axes: [Double] = [-.pi / 2, .pi * 5 / 6, .pi / 6]
                for angle in axes {
                    for step in [0.42, 0.70, 0.98] {
                        let px = center.x + cos(angle) * maxR * CGFloat(step)
                        let py = center.y + sin(angle) * maxR * CGFloat(step)
                        let r: CGFloat = 1.6
                        context.fill(
                            Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2, height: r * 2)),
                            with: .color(Color.white.opacity(0.16))
                        )
                    }
                }

                // Sample 36 smooth organic points around 360 deg weighted by 3 lobes
                let samples = 36
                var pts: [CGPoint] = []
                for i in 0..<samples {
                    let theta = (Double(i) / Double(samples)) * .pi * 2
                    let midLobe = max(0, cos(theta + .pi / 2))
                    let bassLobe = max(0, cos(theta - .pi * 5 / 6))
                    let trebleLobe = max(0, cos(theta - .pi / 6))

                    let wMid = pow(midLobe, 2.0) * Double(g.mid)
                    let wBass = pow(bassLobe, 2.0) * Double(g.bass)
                    let wTreble = pow(trebleLobe, 2.0) * Double(g.treble)
                    let base = 0.42
                    let ripple = sin(theta * 3.0 + breathe * .pi * 2) * 0.025
                    let radius = maxR * CGFloat(min(1.02, max(0.38, base + (wMid + wBass + wTreble) * 0.56 + ripple)))
                    pts.append(CGPoint(x: center.x + cos(theta) * radius, y: center.y + sin(theta) * radius))
                }

                // Build smooth closed quadratic spline path
                var path = Path()
                let midFirst = CGPoint(
                    x: (pts[pts.count - 1].x + pts[0].x) * 0.5,
                    y: (pts[pts.count - 1].y + pts[0].y) * 0.5
                )
                path.move(to: midFirst)
                for i in 0..<pts.count {
                    let curr = pts[i]
                    let next = pts[(i + 1) % pts.count]
                    let mid = CGPoint(x: (curr.x + next.x) * 0.5, y: (curr.y + next.y) * 0.5)
                    path.addQuadCurve(to: mid, control: curr)
                }
                path.closeSubpath()

                // Soft glowing aura fill + rim stroke matching Nothing X
                context.fill(path, with: .color(Color(red: 46/255, green: 46/255, blue: 49/255).opacity(0.9)))
                context.stroke(path, with: .color(Color.white.opacity(0.14)), lineWidth: 10)
                context.stroke(path, with: .color(Color.white.opacity(0.38)), lineWidth: 2.2)

                // Dark center pupil dot
                let pupil: CGFloat = 7.5
                context.fill(
                    Path(ellipseIn: CGRect(x: center.x - pupil, y: center.y - pupil, width: pupil * 2, height: pupil * 2)),
                    with: .color(Color.black)
                )
            }
            .animation(.spring(response: 0.48, dampingFraction: 0.78), value: presetName)

            // Triangular axis labels matching Screenshot 8
            Text("Mid")
                .font(.system(size: 11, weight: .regular))
                .foregroundStyle(NothingTheme.textSecondary)
                .offset(y: -86)

            Text("Bass")
                .font(.system(size: 11, weight: .regular))
                .foregroundStyle(NothingTheme.textSecondary)
                .rotationEffect(.degrees(-55))
                .offset(x: -74, y: 46)

            Text("Treble")
                .font(.system(size: 11, weight: .regular))
                .foregroundStyle(NothingTheme.textSecondary)
                .rotationEffect(.degrees(55))
                .offset(x: 74, y: 46)
        }
        .frame(width: 212, height: 212)
        .onAppear {
            withAnimation(.easeInOut(duration: 6.0).repeatForever(autoreverses: true)) {
                breathe = 1.0
            }
        }
    }
}

struct EQSection: View {
    @EnvironmentObject var ctl: EarbudsController
    var embedded: Bool = false
    @State private var showCustomModal = false

    private var presets: [(name: String, wire: UInt8)] {
        switch ctl.model?.eqStyle {
        case .listeningMode(let p)?: return p
        default: return [("Balanced", 0), ("More Voice", 1), ("More Treble", 2), ("More Bass", 3), ("Custom", 6)]
        }
    }

    private var activePresetName: String {
        presets.first(where: { $0.wire == ctl.eqWire })?.name ?? "Balanced"
    }

    var body: some View {
        let inner = VStack(spacing: 16) {
            if ctl.isEQBlockedByClipProMode {
                HStack(spacing: 6) {
                    Image(systemName: "info.circle.fill")
                        .font(.system(size: 10))
                        .foregroundStyle(NothingTheme.amber)
                    Text("EQ is disabled while Long Battery Mode or Anti-Leakage (Audio & Calls) is active.")
                        .font(.system(size: 10.5))
                        .foregroundStyle(NothingTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(NothingTheme.amber.opacity(0.10), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            // Centerpiece organic blob visualizer (Screenshot 8!)
            EqualiserBlobView(presetName: activePresetName, customEQ: ctl.customEQ)
                .padding(.vertical, 4)
                .opacity(ctl.isEQBlockedByClipProMode ? 0.35 : 1.0)

            // 2-column full-capsule presets (active pill in coral-red #E53E46!)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                ForEach(presets, id: \.wire) { preset in
                    let isSelected = ctl.eqWire == preset.wire
                    let isCustom = preset.name.lowercased() == "custom"
                    let isDiracBlocked = preset.wire == 0 && ctl.isDiracBlockedByLDAC
                    Button {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
                            ctl.setEQ(wire: preset.wire)
                        }
                        if isCustom && !ctl.isEQBlockedByClipProMode {
                            showCustomModal = true
                        }
                    } label: {
                        HStack(spacing: 5) {
                            if isDiracBlocked {
                                Image(systemName: "lock.fill")
                                    .font(.system(size: 8.5))
                                    .foregroundStyle(NothingTheme.amber)
                            }
                            Text(preset.name.uppercased())
                                .font(.system(size: 11, weight: .medium))
                                .tracking(1.0)
                                .lineLimit(1)
                            if isCustom {
                                Image(systemName: "slider.vertical.3")
                                    .font(.system(size: 9))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 8)
                        .foregroundStyle(isSelected ? .white : (isDiracBlocked ? NothingTheme.textTertiary : NothingTheme.boneWhite.opacity(0.86)))
                        .background(
                            isSelected ? NothingTheme.red : Color(red: 30/255, green: 30/255, blue: 32/255),
                            in: Capsule()
                        )
                    }
                    .buttonStyle(PressScaleButtonStyle(scale: 0.96))
                    .help(isDiracBlocked ? "Dirac Opteo is unavailable while LDAC is enabled" : preset.name)
                }
            }
            .opacity(ctl.isEQBlockedByClipProMode ? 0.5 : 1.0)

            if ctl.eqWire == 6 && !ctl.isEQBlockedByClipProMode {
                HStack(spacing: 8) {
                    Text("B: \(ctl.customEQ.bass >= 0 ? "+" : "")\(ctl.customEQ.bass) dB  ·  M: \(ctl.customEQ.mid >= 0 ? "+" : "")\(ctl.customEQ.mid) dB  ·  T: \(ctl.customEQ.treble >= 0 ? "+" : "")\(ctl.customEQ.treble) dB")
                        .font(.system(size: 10.5, weight: .medium, design: .monospaced))
                        .foregroundStyle(NothingTheme.textSecondary)
                    Spacer()
                    Button {
                        showCustomModal = true
                    } label: {
                        Text("Tune")
                            .font(.system(size: 10.5, weight: .semibold))
                            .foregroundStyle(.black)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(NothingTheme.boneWhite, in: Capsule())
                    }
                    .buttonStyle(PressScaleButtonStyle())
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: ctl.eqWire)

        Group {
            if embedded {
                inner
            } else {
                Card(
                    title: "Equaliser",
                    badge: ctl.isEQBlockedByClipProMode ? "DISABLED" : (ctl.isDiracBlockedByLDAC ? "DIRAC LOCKED" : nil),
                    badgeColor: ctl.isEQBlockedByClipProMode ? NothingTheme.amber : NothingTheme.textSecondary
                ) {
                    inner
                }
            }
        }
        .sheet(isPresented: $showCustomModal) {
            CustomEQSheet(isPresented: $showCustomModal)
                .environmentObject(ctl)
        }
    }
}


// MARK: - Spatial Audio Section

struct SpatialAudioSection: View {
    var compactDesktop: Bool = false
    var equalHeight: Bool = false
    @Environment(\.uiScale) private var uiScale
    @EnvironmentObject var ctl: EarbudsController
    @State private var showDetails = false

    private var modes: [SpatialAudioMode] {
        ctl.model?.supportedSpatialModes ?? [.off, .fixed]
    }

    private func displayName(for mode: SpatialAudioMode) -> String {
        switch mode {
        case .concert: return "Concert mode"
        case .theatre: return "Cinema mode"
        case .headTracked: return "Head tracked"
        case .fixed: return "Fixed"
        case .off: return "Off"
        }
    }

    private func iconForMode(_ mode: SpatialAudioMode) -> String {
        switch mode {
        case .off: return "speaker.slash"
        case .fixed: return "speaker.wave.2"
        case .headTracked: return "person.crop.circle"
        case .concert: return "music.note.house"
        case .theatre: return "film"
        }
    }

    private func subtitleForMode(_ mode: SpatialAudioMode) -> String {
        switch mode {
        case .off: return "Standard stereo audio without spatialisation"
        case .fixed: return "3D spatial immersion anchored to soundstage"
        case .headTracked: return "Dynamic soundstage matching head rotation"
        case .concert: return "Simulated wide concert hall acoustics"
        case .theatre: return "Surround cinematic immersion with enhanced width"
        }
    }

    var body: some View {
        let circleSize: CGFloat = compactDesktop ? 50 : 60
        VStack(alignment: .leading, spacing: compactDesktop ? 14 : 18) {
            HStack {
                Text("Spatial Audio")
                    .font(.system(size: (compactDesktop ? 15 : 15.5) * uiScale, weight: .regular))
                    .foregroundStyle(NothingTheme.boneWhite)
                Spacer()
                Button {
                    withAnimation(.spring(response: 0.30, dampingFraction: 0.80)) {
                        showDetails.toggle()
                    }
                } label: {
                    HStack(spacing: 3) {
                        Circle().fill(Color.white.opacity(0.75)).frame(width: 3.5, height: 3.5)
                        Circle().fill(Color.white.opacity(0.75)).frame(width: 3.5, height: 3.5)
                        Circle().fill(Color.white.opacity(0.75)).frame(width: 3.5, height: 3.5)
                    }
                    .padding(.vertical, 6)
                    .padding(.horizontal, 4)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help("Show mode details")
            }

            // Large circular buttons verbatim from Screenshot 1!
            HStack(spacing: 12) {
                ForEach(modes) { mode in
                    let isSelected = ctl.spatialAudio == mode
                    Button {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
                            ctl.setSpatialAudio(mode)
                        }
                    } label: {
                        VStack(spacing: compactDesktop ? 7 : 9) {
                            ZStack {
                                Circle()
                                    .fill(isSelected ? NothingTheme.boneWhite : NothingTheme.circleSurface)
                                    .frame(width: circleSize, height: circleSize)
                                Image(systemName: iconForMode(mode))
                                    .font(.system(size: compactDesktop ? 17 : 20, weight: .medium))
                                    .foregroundStyle(isSelected ? Color.black : NothingTheme.boneWhite)
                            }
                            Text(displayName(for: mode))
                                .font(.system(size: (compactDesktop ? 10.5 : 11.5) * uiScale, weight: isSelected ? .medium : .regular))
                                .foregroundStyle(isSelected ? NothingTheme.boneWhite : NothingTheme.textSecondary)
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PressScaleButtonStyle(scale: 0.94))
                    .disabled(ctl.isSpatialBlockedByBass)
                }
            }
            .opacity(ctl.isSpatialBlockedByBass ? 0.5 : 1.0)

            if showDetails || ctl.isSpatialBlockedByBass {
                HStack(spacing: 7) {
                    Image(systemName: ctl.isSpatialBlockedByBass ? "exclamationmark.triangle.fill" : iconForMode(ctl.spatialAudio))
                        .font(.system(size: 10.5))
                        .foregroundStyle(ctl.isSpatialBlockedByBass ? NothingTheme.amber : NothingTheme.textSecondary)
                    Text(ctl.isSpatialBlockedByBass ? "Turn off Ultra Bass to enable Spatial Audio on this model." : subtitleForMode(ctl.spatialAudio))
                        .font(.system(size: 11))
                        .foregroundStyle(ctl.isSpatialBlockedByBass ? NothingTheme.amber : NothingTheme.textSecondary)
                }
                .padding(.top, 2)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }

            if equalHeight {
                Spacer(minLength: 0)
            }
        }
        .padding(compactDesktop ? 15 : 18)
        .frame(maxWidth: .infinity, maxHeight: equalHeight ? .infinity : nil, alignment: .topLeading)
        .background(NothingTheme.surface, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(NothingTheme.border, lineWidth: 1)
        )
    }
}

struct BassSection: View {
    @EnvironmentObject var ctl: EarbudsController
    var embedded: Bool = false

    private var isReadOnly: Bool {
        !(ctl.model?.canWriteBassEnhance ?? true)
    }

    private var isBlocked: Bool {
        ctl.isBassBlockedBySpatial
    }

    private func levelLabel(for level: Int, threeStage: Bool) -> String {
        if threeStage {
            switch level {
            case 0: return "LOW"
            case 1: return "MID"
            default: return "HIGH"
            }
        }
        return "LVL \(level)"
    }

    var body: some View {
        let threeStage = ctl.model?.threeStageBass ?? false
        let inner = VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("ULTRA BASS")
                            .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                            .tracking(1.2)
                            .foregroundStyle(NothingTheme.boneWhite)
                        Text(
                            isReadOnly
                                ? "Status reported read-only on this model"
                                : (isBlocked ? "Turn off Spatial Audio to enable Ultra Bass" : "Adaptive low-frequency boost")
                        )
                        .font(.system(size: 10))
                        .foregroundStyle(isBlocked ? NothingTheme.amber.opacity(0.9) : NothingTheme.textTertiary)
                    }
                    Spacer()
                    Toggle("", isOn: Binding(
                        get: { ctl.bassEnabled },
                        set: { ctl.setBass(enabled: $0, level: ctl.bassLevel) }
                    ))
                    .toggleStyle(NothingToggleStyle())
                    .labelsHidden()
                    .disabled(isReadOnly || isBlocked)
                    .opacity((isReadOnly || isBlocked) ? 0.45 : 1.0)
                }

                let maxLevel = threeStage ? 2 : 5

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("LEVEL")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .tracking(1.5)
                            .foregroundStyle(NothingTheme.textSecondary)
                        Spacer()
                        Text(levelLabel(for: ctl.bassLevel, threeStage: threeStage))
                            .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                            .foregroundStyle(ctl.bassEnabled ? NothingTheme.boneWhite : NothingTheme.textTertiary)
                    }

                    // Capsule LED intensity bar
                    HStack(spacing: 6) {
                        ForEach(0...maxLevel, id: \.self) { lvl in
                            let isLit = ctl.bassEnabled && lvl <= ctl.bassLevel
                            let isPeak = ctl.bassEnabled && lvl == ctl.bassLevel
                            Button {
                                if ctl.bassEnabled && !isReadOnly && !isBlocked {
                                    withAnimation(.spring(response: 0.26, dampingFraction: 0.72)) {
                                        ctl.setBass(enabled: true, level: lvl)
                                    }
                                }
                            } label: {
                                Capsule()
                                    .fill(
                                        !ctl.bassEnabled ? Color.white.opacity(0.08) :
                                        isPeak ? NothingTheme.red :
                                        isLit ? NothingTheme.boneWhite :
                                        Color.white.opacity(0.12)
                                    )
                                    .frame(height: isPeak ? 12 : 9)
                                    .shadow(color: isPeak ? NothingTheme.red.opacity(0.42) : .clear, radius: 5, x: 0, y: 0)
                            }
                            .buttonStyle(PressScaleButtonStyle(scale: 0.94))
                            .disabled(!ctl.bassEnabled || isReadOnly || isBlocked)
                        }
                    }
                    .frame(height: 14)
                }
                .opacity((ctl.bassEnabled && !isReadOnly && !isBlocked) ? 1.0 : 0.4)
                .animation(.spring(response: 0.28, dampingFraction: 0.78), value: ctl.bassEnabled)
                .animation(.spring(response: 0.28, dampingFraction: 0.78), value: ctl.bassLevel)
            }

        if embedded {
            inner
        } else {
            Card(
                title: "Ultra Bass",
                icon: "waveform.path",
                badge: isReadOnly ? "READ-ONLY" : (isBlocked ? "SPATIAL ACTIVE" : (ctl.bassEnabled ? levelLabel(for: ctl.bassLevel, threeStage: threeStage) : nil)),
                badgeColor: isBlocked ? NothingTheme.amber : (ctl.bassEnabled ? NothingTheme.red : NothingTheme.textSecondary)
            ) {
                inner
            }
        }
    }
}

// MARK: - Quick Settings

struct QuickSettings: View {
    @EnvironmentObject var ctl: EarbudsController
    var embedded: Bool = false

    var body: some View {
        let inner = VStack(spacing: 12) {
                if ctl.model?.supportsInEar ?? true {
                    settingRow(
                        title: "IN-EAR DETECTION",
                        subtitle: "Auto-pause when earbuds are removed",
                        icon: "ear",
                        isOn: Binding(get: { ctl.inEarDetection }, set: ctl.setInEar)
                    )
                }

                if !embedded {
                    settingRow(
                        title: "LOW LAG MODE",
                        subtitle: "Minimizes audio delay for gaming and video",
                        icon: "bolt.horizontal",
                        isOn: Binding(get: { ctl.lowLatency }, set: ctl.setLowLatency)
                    )
                }

                if ctl.model?.supportsPersonalizedANC ?? false {
                    settingRow(
                        title: "PERSONALISED ANC",
                        subtitle: "Adapts noise cancellation to your ear canal profile",
                        icon: "waveform.badge.magnifyingglass",
                        isOn: Binding(get: { ctl.personalizedANC }, set: ctl.setPersonalizedANC)
                    )
                }

                if !embedded, let backend = ctl.model?.personalSoundBackend {
                    let blocked = ctl.isMimiBlockedByLDAC
                    settingRow(
                        title: "PERSONAL SOUND PROFILE",
                        subtitle: blocked
                            ? "Unavailable while High-Quality Audio (LDAC) is active"
                            : "Applies your \(backend.title) hearing profile",
                        icon: "hearingdevice.ear",
                        badge: blocked ? "LDAC LOCKED" : backend.title.uppercased(),
                        badgeColor: blocked ? NothingTheme.amber : NothingTheme.textSecondary,
                        isOn: Binding(get: { ctl.personalSoundEnabled }, set: ctl.setPersonalSound)
                    )
                    .disabled(blocked)
                    .opacity(blocked ? 0.55 : 1.0)
                }

                if let codecs = ctl.model?.supportedAudioCodecs, !codecs.isEmpty {
                    DotDivider()
                        .padding(.vertical, 2)

                    if codecs.count > 2 || codecs.contains(.lhdc) {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(ctl.audioCodec != .aac ? NothingTheme.red.opacity(0.16) : NothingTheme.surfaceElevated)
                                        .frame(width: 34, height: 34)
                                    Image(systemName: "hifispeaker")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundStyle(ctl.audioCodec != .aac ? NothingTheme.red : NothingTheme.boneWhite)
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack(spacing: 6) {
                                        Text("HIGH-QUALITY AUDIO")
                                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                                            .tracking(1.1)
                                            .foregroundStyle(NothingTheme.boneWhite)
                                        StatusChip(text: "REBOOTS", color: NothingTheme.textTertiary)
                                    }
                                    Text(
                                        ctl.isAwaitingReboot
                                            ? "Rebooting earbuds and reconnecting…"
                                            : "Select Bluetooth audio codec (reboots earbuds to apply)"
                                    )
                                    .font(.system(size: 10))
                                    .foregroundStyle(NothingTheme.textTertiary)
                                }
                                Spacer()
                            }

                            SlidingPillPicker(
                                options: codecs,
                                selection: ctl.audioCodec,
                                label: { $0.title },
                                activeColor: ctl.audioCodec == .aac ? NothingTheme.boneWhite : NothingTheme.red,
                                activeTextColor: ctl.audioCodec == .aac ? .black : .white
                            ) { codec in
                                ctl.setAudioCodec(codec)
                            }
                            .disabled(ctl.isAwaitingReboot)
                        }
                    } else {
                        settingRow(
                            title: "HIGH-QUALITY AUDIO (LDAC)",
                            subtitle: ctl.isAwaitingReboot
                                ? "Rebooting earbuds and reconnecting…"
                                : "Stream high-resolution audio (reboots earbuds to apply)",
                            icon: "hifispeaker",
                            badge: "REBOOTS",
                            isOn: Binding(get: { ctl.isLDACEnabled }, set: ctl.setLDAC)
                        )
                        .disabled(ctl.isAwaitingReboot)
                    }
                }
            }
        if embedded {
            inner
        } else {
            Card(title: "Device Settings", icon: "gearshape") {
                inner
            }
        }
    }

    private func settingRow(
        title: String,
        subtitle: String,
        icon: String,
        badge: String? = nil,
        badgeColor: Color = NothingTheme.textTertiary,
        isOn: Binding<Bool>
    ) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(isOn.wrappedValue ? NothingTheme.red.opacity(0.16) : NothingTheme.surfaceElevated)
                    .frame(width: 34, height: 34)
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(isOn.wrappedValue ? NothingTheme.red : NothingTheme.boneWhite)
            }
            .animation(.easeOut(duration: 0.2), value: isOn.wrappedValue)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(title)
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .tracking(1.1)
                        .foregroundStyle(.white)
                    if let badge {
                        StatusChip(text: badge, color: badgeColor)
                    }
                }
                Text(subtitle)
                    .font(.system(size: 10))
                    .foregroundStyle(NothingTheme.textTertiary)
            }

            Spacer()

            Toggle("", isOn: isOn)
                .toggleStyle(NothingToggleStyle())
                .labelsHidden()
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Ear (3) Super Mic Suite Section

struct SuperMicSection: View {
    @EnvironmentObject var ctl: EarbudsController
    var embedded: Bool = false

    var body: some View {
        let inner = VStack(spacing: 12) {
                inlineToggle(
                    title: "SUPER MIC",
                    subtitle: "Use the charging case microphone for clearer voice capture",
                    icon: "mic.circle",
                    isOn: Binding(get: { ctl.superMicEnabled }, set: ctl.setSuperMic)
                )

                VStack(alignment: .leading, spacing: 6) {
                    Text("MIC MODE")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .tracking(1.2)
                        .foregroundStyle(NothingTheme.textSecondary)

                    SlidingPillPicker(
                        options: MicMode.allCases,
                        selection: ctl.micMode,
                        label: { $0.title.uppercased() },
                        icon: { $0 == .natural ? "waveform" : "person.wave.2" }
                    ) { mode in
                        ctl.setMicMode(mode)
                    }
                }

                DotDivider()

                inlineToggle(
                    title: "CALL TRANSPARENCY",
                    subtitle: "Blend ambient sound so your voice feels natural during calls",
                    icon: "phone.arrow.up.right",
                    isOn: Binding(get: { ctl.callTransparencyEnabled }, set: ctl.setCallTransparency)
                )

                inlineToggle(
                    title: "WALKIE-TALKIE",
                    subtitle: "Push-to-talk voice mode via the case button",
                    icon: "radio",
                    isOn: Binding(get: { ctl.walkieTalkieEnabled }, set: ctl.setWalkieTalkie)
                )
            }

        if embedded {
            inner
        } else {
            Card(title: "Super Mic", icon: "mic.fill", badge: ctl.superMicEnabled ? "ACTIVE" : nil, badgeColor: NothingTheme.red) {
                inner
            }
        }
    }

    private func inlineToggle(title: String, subtitle: String, icon: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(isOn.wrappedValue ? NothingTheme.red.opacity(0.16) : NothingTheme.surfaceElevated)
                    .frame(width: 32, height: 32)
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(isOn.wrappedValue ? NothingTheme.red : NothingTheme.boneWhite)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                    .tracking(1.0)
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.system(size: 9.5))
                    .foregroundStyle(NothingTheme.textTertiary)
            }
            Spacer()
            Toggle("", isOn: isOn)
                .toggleStyle(NothingToggleStyle())
                .labelsHidden()
        }
    }
}

// MARK: - CMF Clip Pro (B189) Section

struct ClipProSection: View {
    @EnvironmentObject var ctl: EarbudsController
    var embedded: Bool = false

    var body: some View {
        let inner = VStack(alignment: .leading, spacing: 14) {
                if ctl.model?.supportsAntiLeakage ?? false {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("ANTI-LEAKAGE")
                                .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                                .tracking(1.1)
                                .foregroundStyle(NothingTheme.boneWhite)
                            Spacer()
                            StatusChip(text: ctl.antiLeakageMode.shortTitle, color: ctl.antiLeakageMode == .off ? NothingTheme.textSecondary : NothingTheme.red)
                        }

                        SlidingPillPicker(
                            options: AntiLeakageMode.allCases,
                            selection: ctl.antiLeakageMode,
                            label: { $0.title.uppercased() }
                        ) { mode in
                            ctl.setAntiLeakage(mode)
                        }

                        Text(
                            ctl.antiLeakageMode == .audioAndCalls
                                ? "Reduces outward sound leakage for audio & calls (disables EQ)."
                                : "Directional acoustic phase tuning to reduce nearby sound leakage."
                        )
                        .font(.system(size: 9.5))
                        .foregroundStyle(ctl.antiLeakageMode == .audioAndCalls ? NothingTheme.amber.opacity(0.9) : NothingTheme.textTertiary)
                    }
                }

                if (ctl.model?.supportsAntiLeakage ?? false) && (ctl.model?.supportsLongBatteryMode ?? false) {
                    DotDivider()
                }

                if ctl.model?.supportsLongBatteryMode ?? false {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
                                Text("LONG BATTERY MODE")
                                    .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                                    .tracking(1.1)
                                    .foregroundStyle(.white)
                                StatusChip(text: "REBOOTS", color: NothingTheme.textTertiary)
                            }
                            Text("Extends runtime by lowering audio processing overhead (disables EQ).")
                                .font(.system(size: 9.5))
                                .foregroundStyle(NothingTheme.textTertiary)
                        }
                        Spacer()
                        Toggle("", isOn: Binding(get: { ctl.longBatteryModeEnabled }, set: ctl.setLongBatteryMode))
                            .toggleStyle(NothingToggleStyle())
                            .labelsHidden()
                            .disabled(ctl.isAwaitingReboot)
                    }
                }
            }

        if embedded {
            inner
        } else {
            Card(title: "Audio & Power", icon: "ear.badge.waveform") {
                inner
            }
        }
    }
}

// MARK: - Ear Tip Fit Test Section

struct EarFitTestSection: View {
    @EnvironmentObject var ctl: EarbudsController
    var embedded: Bool = false
    @State private var scanPulse = false

    private func colorFor(_ res: EarFitResult) -> Color {
        switch res {
        case .good: return NothingTheme.green
        case .adjust: return NothingTheme.amber
        case .notDetected: return NothingTheme.red
        }
    }

    var body: some View {
        let inner = VStack(alignment: .leading, spacing: 12) {
                Text("Plays a brief acoustic sweep to verify the seal of both ear tips.")
                    .font(.system(size: 10.5))
                    .foregroundStyle(NothingTheme.textTertiary)

                if let result = ctl.earFitResult {
                    HStack(spacing: 10) {
                        fitResultCard(side: "LEFT", result: result.left)
                        fitResultCard(side: "RIGHT", result: result.right)
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
                }

                Button {
                    ctl.startEarFitTest()
                } label: {
                    HStack(spacing: 8) {
                        if ctl.isTestingEarFit {
                            Circle()
                                .fill(NothingTheme.red)
                                .frame(width: 7, height: 7)
                                .scaleEffect(scanPulse ? 1.4 : 0.7)
                                .opacity(scanPulse ? 0.5 : 1.0)
                                .onAppear {
                                    withAnimation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true)) {
                                        scanPulse = true
                                    }
                                }
                                .onDisappear { scanPulse = false }
                            Text("LISTENING FOR SEAL...")
                        } else {
                            Image(systemName: "waveform.path.ecg")
                                .font(.system(size: 11, weight: .semibold))
                            Text(ctl.earFitResult == nil ? "RUN FIT TEST" : "RETEST SEAL")
                        }
                    }
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .tracking(1.3)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .foregroundStyle(ctl.isTestingEarFit ? .white : .black)
                    .background(ctl.isTestingEarFit ? NothingTheme.red.opacity(0.25) : NothingTheme.boneWhite, in: Capsule())
                    .overlay(
                        Capsule()
                            .strokeBorder(ctl.isTestingEarFit ? NothingTheme.red.opacity(0.55) : Color.clear, lineWidth: 1)
                    )
                }
                .buttonStyle(PressScaleButtonStyle())
                .disabled(ctl.isTestingEarFit)
            }
            .animation(.spring(response: 0.34, dampingFraction: 0.8), value: ctl.isTestingEarFit)
            .animation(.spring(response: 0.34, dampingFraction: 0.8), value: ctl.earFitResult != nil)

        if embedded {
            inner
        } else {
            Card(title: "Ear Tip Fit Test", icon: "ear.and.waveform", badge: ctl.isTestingEarFit ? "TESTING" : nil, badgeColor: NothingTheme.red) {
                inner
            }
        }
    }

    private func fitResultCard(side: String, result: EarFitResult) -> some View {
        let tint = colorFor(result)
        return VStack(spacing: 4) {
            Text(side)
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .tracking(1.2)
                .foregroundStyle(NothingTheme.textSecondary)
            Text(result.title.uppercased())
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundStyle(tint)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(tint.opacity(0.10), in: Capsule())
        .overlay(
            Capsule()
                .strokeBorder(tint.opacity(0.30), lineWidth: 1)
        )
    }
}

// MARK: - Gesture Controls Section

struct GesturesSection: View {
    @EnvironmentObject var ctl: EarbudsController
    @Environment(\.uiScale) private var uiScale
    var embedded: Bool = false
    @State private var hoveredRowID: String? = nil
    @State private var expandedRowID: String? = nil

    private var groupedSides: [(side: String, records: [GestureRecord])] {
        let order = ["Left", "Right", "Device"]
        let dict = Dictionary(grouping: ctl.gestures, by: { $0.sideLabel })
        let orderedKeys = dict.keys.sorted { lhs, rhs in
            let li = order.firstIndex(of: lhs) ?? 99
            let ri = order.firstIndex(of: rhs) ?? 99
            return li == ri ? lhs < rhs : li < ri
        }
        return orderedKeys.map { ($0, dict[$0] ?? []) }
    }

    private func buttonLabel(for rec: GestureRecord) -> String {
        switch rec.button {
        case 1: return "Main Button"
        case 5: return "Roller / Slider"
        case 10: return "Action Button"
        default: return "Control #\(rec.button)"
        }
    }

    var body: some View {
        let inner = VStack(alignment: .leading, spacing: 14) {
            // Compact live headphone/earbuds preview (Nothing X Controls)
            ProductHeroView(
                image: ProductAssets.image(for: ctl.model?.base),
                fallbackIcon: ctl.model?.systemIconName ?? "headphones",
                ancMode: ctl.anc,
                spatialMode: ctl.spatialAudio,
                bassActive: ctl.bassEnabled && !ctl.isBassBlockedBySpatial,
                isRinging: ctl.ringing.left || ctl.ringing.right,
                compact: true
            )
            .padding(.top, -4)

            HStack {
                Text("Customise pinch and hold actions.")
                    .font(.system(size: 12 * uiScale))
                    .foregroundStyle(NothingTheme.textSecondary)
                Spacer()
                Button {
                    ctl.refreshGestures()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 10 * uiScale, weight: .medium))
                        Text("Sync")
                            .font(.system(size: 11 * uiScale, weight: .medium))
                    }
                    .foregroundStyle(NothingTheme.boneWhite)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 5.5)
                    .background(NothingTheme.circleSurface, in: Capsule())
                    .overlay(Capsule().strokeBorder(NothingTheme.borderSubtle, lineWidth: 0.8))
                }
                .buttonStyle(PressScaleButtonStyle())
            }

            if groupedSides.isEmpty {
                VStack(spacing: 6) {
                    Image(systemName: "hand.tap")
                        .font(.system(size: 20, weight: .light))
                        .foregroundStyle(NothingTheme.textTertiary)
                    Text("No customisable controls reported yet.")
                        .font(.system(size: 12 * uiScale))
                        .foregroundStyle(NothingTheme.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
                .background(
                    embedded ? Color(red: 28/255, green: 28/255, blue: 31/255) : NothingTheme.surface,
                    in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                )
            } else {
                ForEach(groupedSides, id: \.side) { group in
                    let titleCounts = Dictionary(grouping: group.records, by: { $0.gestureTitle }).mapValues(\.count)

                    VStack(alignment: .leading, spacing: 8) {
                        Text(group.side)
                            .font(.system(size: 12 * uiScale, weight: .semibold))
                            .foregroundStyle(NothingTheme.boneWhite.opacity(0.9))
                            .padding(.horizontal, 4)

                        VStack(spacing: 0) {
                            ForEach(Array(group.records.enumerated()), id: \.element.id) { idx, rec in
                                let showButtonTag = (titleCounts[rec.gestureTitle] ?? 0) > 1
                                gestureRow(rec, showButtonTag: showButtonTag)
                                if idx < group.records.count - 1 {
                                    Rectangle()
                                        .fill(Color.white.opacity(0.065))
                                        .frame(height: 1)
                                        .padding(.horizontal, 16)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .background(
                            embedded ? Color(red: 28/255, green: 28/255, blue: 31/255) : NothingTheme.surface,
                            in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.06), lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                }
            }
        }

        if embedded {
            inner
        } else {
            Card(title: "Controls", icon: "hand.tap") {
                inner
            }
        }
    }

    private func gestureRow(_ rec: GestureRecord, showButtonTag: Bool) -> some View {
        let isANC = GestureRecord.ancCycleFlags(for: rec.action) != nil
        let pickerSelection: UInt8 = isANC ? 10 : rec.action
        let currentLabel = rec.availableActions.first(where: { $0.code == pickerSelection })?.label
            ?? GestureRecord.actionTitle(for: pickerSelection)
        let rowID = rec.id
        let isHovered = hoveredRowID == rowID
        let isExpanded = expandedRowID == rowID

        return VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.spring(response: 0.26, dampingFraction: 0.82)) {
                    expandedRowID = isExpanded ? nil : rowID
                }
            } label: {
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(isExpanded ? Color.white.opacity(0.14) : Color.white.opacity(0.06))
                            .frame(width: 34, height: 34)
                        GestureGlyphView(type: rec.type)
                    }

                    HStack(spacing: 8) {
                        Text(rec.gestureTitle)
                            .font(.system(size: 13.5 * uiScale, weight: .medium))
                            .foregroundStyle(NothingTheme.boneWhite)
                            .lineLimit(1)

                        if showButtonTag {
                            Text(buttonLabel(for: rec))
                                .font(.system(size: 10 * uiScale, weight: .medium))
                                .foregroundStyle(NothingTheme.textSecondary)
                                .padding(.horizontal, 7.5)
                                .padding(.vertical, 2.5)
                                .background(Color.white.opacity(0.07), in: Capsule())
                        }
                    }

                    Spacer(minLength: 10)

                    HStack(spacing: 8) {
                        Text(currentLabel)
                            .font(.system(size: 11 * uiScale, weight: .medium))
                            .foregroundStyle(isExpanded ? Color.black : NothingTheme.boneWhite.opacity(0.92))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(
                                isExpanded ? NothingTheme.boneWhite : Color.white.opacity(0.08),
                                in: Capsule()
                            )
                            .lineLimit(1)

                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                            .font(.system(size: 10.5, weight: .semibold))
                            .foregroundStyle(NothingTheme.textSecondary)
                            .frame(width: 16)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 13)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background((isHovered || isExpanded) ? Color.white.opacity(isExpanded ? 0.055 : 0.04) : Color.clear)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .onHover { hovering in
                withAnimation(.easeOut(duration: 0.14)) {
                    hoveredRowID = hovering ? rowID : (hoveredRowID == rowID ? nil : hoveredRowID)
                }
            }

            if isExpanded {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Action")
                        .font(.system(size: 10.5 * uiScale, weight: .medium))
                        .foregroundStyle(NothingTheme.textSecondary)

                    LazyVGrid(
                        columns: [GridItem(.adaptive(minimum: 122), spacing: 7)],
                        alignment: .leading,
                        spacing: 7
                    ) {
                        ForEach(rec.availableActions, id: \.code) { opt in
                            let selected = pickerSelection == opt.code
                            Button {
                                withAnimation(.spring(response: 0.22, dampingFraction: 0.82)) {
                                    ctl.setGesture(record: rec, newAction: opt.code)
                                    if opt.code != 10 {
                                        expandedRowID = nil
                                    }
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Text(opt.label)
                                        .font(.system(size: 11.5 * uiScale, weight: selected ? .semibold : .regular))
                                        .lineLimit(1)
                                    Spacer(minLength: 0)
                                    if selected {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 9.5, weight: .bold))
                                    }
                                }
                                .foregroundStyle(selected ? Color.black : NothingTheme.boneWhite.opacity(0.9))
                                .padding(.horizontal, 11)
                                .padding(.vertical, 8)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    selected ? NothingTheme.boneWhite : Color.white.opacity(0.065),
                                    in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .strokeBorder(selected ? Color.clear : Color.white.opacity(0.08), lineWidth: 0.8)
                                )
                            }
                            .buttonStyle(PressScaleButtonStyle(scale: 0.96))
                        }
                    }
                }
                .padding(.leading, 64)
                .padding(.trailing, 16)
                .padding(.top, 2)
                .padding(.bottom, 14)
                .background(Color.black.opacity(0.18))
                .transition(.opacity.combined(with: .move(edge: .top)))
            }

            if let flags = GestureRecord.ancCycleFlags(for: rec.action) {
                HStack(spacing: 7) {
                    Text("Cycle")
                        .font(.system(size: 11 * uiScale, weight: .medium))
                        .foregroundStyle(NothingTheme.textSecondary)
                        .padding(.leading, 48)
                    cycleToggleChip("Noise Cancellation", short: "NC", isOn: flags.nc) {
                        let next = !flags.nc
                        if [next, flags.transparency, flags.off].filter({ $0 }).count >= 2 {
                            ctl.setGesture(record: rec, newAction: GestureRecord.ancCycleAction(transparency: flags.transparency, nc: next, off: flags.off))
                        }
                    }
                    cycleToggleChip("Transparency", short: "Transp", isOn: flags.transparency) {
                        let next = !flags.transparency
                        if [flags.nc, next, flags.off].filter({ $0 }).count >= 2 {
                            ctl.setGesture(record: rec, newAction: GestureRecord.ancCycleAction(transparency: next, nc: flags.nc, off: flags.off))
                        }
                    }
                    cycleToggleChip("Off", short: "Off", isOn: flags.off) {
                        let next = !flags.off
                        if [flags.nc, flags.transparency, next].filter({ $0 }).count >= 2 {
                            ctl.setGesture(record: rec, newAction: GestureRecord.ancCycleAction(transparency: flags.transparency, nc: flags.nc, off: next))
                        }
                    }
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 16)
                .padding(.top, isExpanded ? 10 : 0)
                .padding(.bottom, 13)
            }
        }
    }

    private func cycleToggleChip(_ accessibilityLabel: String, short: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(short)
                .font(.system(size: 11 * uiScale, weight: .medium))
                .foregroundStyle(isOn ? Color.black : NothingTheme.boneWhite.opacity(0.75))
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(isOn ? NothingTheme.boneWhite : Color.white.opacity(0.08), in: Capsule())
        }
        .buttonStyle(PressScaleButtonStyle(scale: 0.94))
        .accessibilityLabel(accessibilityLabel)
    }
}

// MARK: - Find Section

struct FindSection: View {
    @EnvironmentObject var ctl: EarbudsController
    var embedded: Bool = false
    @State private var ringPulse = false

    private var isRinging: Bool {
        ctl.ringing.left || ctl.ringing.right
    }

    var body: some View {
        let inner = VStack(alignment: .leading, spacing: 10) {
            if embedded {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(isRinging ? NothingTheme.red.opacity(0.22) : NothingTheme.circleSurface)
                            .frame(width: 34, height: 34)
                        Image(systemName: isRinging ? "speaker.wave.3.fill" : "speaker.wave.2")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(isRinging ? NothingTheme.red : NothingTheme.boneWhite)
                            .scaleEffect(isRinging && ringPulse ? 1.15 : 1.0)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Find my earbuds")
                            .font(.system(size: 13.5, weight: .regular))
                            .foregroundStyle(NothingTheme.boneWhite)
                        Text("Play a loud tone — remove earbuds first")
                            .font(.system(size: 11))
                            .foregroundStyle(NothingTheme.textTertiary)
                    }

                    Spacer()

                    Button {
                        toggleRing()
                    } label: {
                        Text(isRinging ? "Stop" : "Ring")
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundStyle(isRinging ? Color.white : Color.black)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 7)
                            .background(isRinging ? NothingTheme.red : NothingTheme.boneWhite, in: Capsule())
                            .shadow(color: isRinging ? NothingTheme.red.opacity(ringPulse ? 0.5 : 0.2) : .clear, radius: 8)
                    }
                    .buttonStyle(PressScaleButtonStyle())
                }
                .padding(.vertical, 6)
            } else {
                Text("Plays a loud acoustic tone. Remove the earbuds from your ears first.")
                    .font(.system(size: 12))
                    .foregroundStyle(NothingTheme.textSecondary)

                Button {
                    toggleRing()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: isRinging ? "speaker.wave.3.fill" : "speaker.wave.2")
                            .font(.system(size: 12, weight: .semibold))
                            .scaleEffect(isRinging && ringPulse ? 1.18 : 1.0)
                        Text(isRinging ? "Stop Ringing" : "Ring Earbuds")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                    .foregroundStyle(isRinging ? Color.white : Color.black)
                    .background(isRinging ? NothingTheme.red : NothingTheme.boneWhite, in: Capsule())
                    .shadow(color: isRinging ? NothingTheme.red.opacity(ringPulse ? 0.5 : 0.2) : .clear, radius: 10)
                }
                .buttonStyle(PressScaleButtonStyle())
            }
        }
        .animation(.spring(response: 0.28, dampingFraction: 0.78), value: isRinging)
        .onChange(of: isRinging) { active in
            if active {
                withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                    ringPulse = true
                }
            } else {
                ringPulse = false
            }
        }

        if embedded {
            inner
        } else {
            Card(title: "Find my earbuds", icon: "speaker.wave.3", badge: isRinging ? "RINGING" : nil, badgeColor: NothingTheme.red) {
                inner
            }
        }
    }

    private func toggleRing() {
        let next = !isRinging
        ctl.ring(left: true, on: next)
        if ctl.model?.ringStyle == .perBud || ctl.model == nil {
            ctl.ring(left: false, on: next)
        }
    }
}


// MARK: - Dual Connection Section

struct DualConnectionSection: View {
    @EnvironmentObject var ctl: EarbudsController
    var embedded: Bool = false

    private var connectedCount: Int {
        ctl.dualDevices.filter(\.isConnected).count
    }

    var body: some View {
        let inner = VStack(alignment: .leading, spacing: 14) {
            // Top Dual Connection toggle row matching Nothing X Screenshot 3
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Dual Connection")
                        .font(.system(size: 14.5, weight: .regular))
                        .foregroundStyle(NothingTheme.boneWhite)
                    if ctl.model?.dualConnectionReboots ?? false {
                        Text("Reboots device when toggled")
                            .font(.system(size: 11))
                            .foregroundStyle(NothingTheme.textTertiary)
                    }
                }
                Spacer()
                Toggle("", isOn: Binding(
                    get: { ctl.dualConnectionEnabled },
                    set: { ctl.setDualConnection($0) }
                ))
                .toggleStyle(NothingToggleStyle())
                .labelsHidden()
                .disabled(ctl.isAwaitingReboot)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                embedded ? Color(red: 28/255, green: 28/255, blue: 31/255) : NothingTheme.surface,
                in: RoundedRectangle(cornerRadius: 18, style: .continuous)
            )

            // My devices (X/2) header + Refresh
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("My devices (\(connectedCount)/2)")
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundStyle(NothingTheme.boneWhite.opacity(0.88))
                        .padding(.horizontal, 4)
                    Spacer()
                    Button {
                        ctl.refreshDualConnectionList()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 9.5, weight: .medium))
                            Text("Refresh")
                                .font(.system(size: 11, weight: .medium))
                        }
                        .foregroundStyle(NothingTheme.boneWhite)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(NothingTheme.circleSurface, in: Capsule())
                    }
                    .buttonStyle(PressScaleButtonStyle())
                }

                if !ctl.dualConnectionEnabled {
                    Text("Turn on Dual Connection to stay connected to two devices at once.")
                        .font(.system(size: 12))
                        .foregroundStyle(NothingTheme.textTertiary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 18)
                        .padding(.horizontal, 14)
                        .background(
                            embedded ? Color(red: 28/255, green: 28/255, blue: 31/255) : NothingTheme.surface,
                            in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                        )
                } else if ctl.dualDevices.isEmpty {
                    VStack(spacing: 4) {
                        Text("No secondary hosts paired.")
                            .font(.system(size: 12.5))
                            .foregroundStyle(NothingTheme.boneWhite.opacity(0.82))
                        Text("Pair a phone, tablet, or another laptop to switch seamlessly.")
                            .font(.system(size: 11))
                            .foregroundStyle(NothingTheme.textTertiary)
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 18)
                    .padding(.horizontal, 14)
                    .background(
                        embedded ? Color(red: 28/255, green: 28/255, blue: 31/255) : NothingTheme.surface,
                        in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                    )
                } else {
                    VStack(spacing: 0) {
                        ForEach(Array(ctl.dualDevices.enumerated()), id: \.element.id) { idx, dev in
                            deviceRow(dev)
                            if idx < ctl.dualDevices.count - 1 {
                                Rectangle()
                                    .fill(Color.black.opacity(0.85))
                                    .frame(height: 1)
                            }
                        }
                    }
                    .background(
                        embedded ? Color(red: 28/255, green: 28/255, blue: 31/255) : NothingTheme.surface,
                        in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
        }

        if embedded {
            inner
        } else {
            Card(
                title: "Dual Connection",
                icon: "link",
                badge: (ctl.model?.dualConnectionReboots ?? false) ? "REBOOTS" : nil
            ) {
                inner
            }
        }
    }

    private func deviceRow(_ dev: DualDeviceItem) -> some View {
        Button {
            if !dev.isCurrentHost {
                ctl.setDualDeviceConnected(mac: dev.mac, connect: !dev.isConnected)
            }
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(dev.name)
                        .font(.system(size: 13.5, weight: .regular))
                        .foregroundStyle(NothingTheme.boneWhite)
                    if dev.isCurrentHost {
                        Text("Current")
                            .font(.system(size: 11.5))
                            .foregroundStyle(NothingTheme.textSecondary)
                    } else if !dev.mac.isEmpty {
                        Text(dev.mac)
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundStyle(NothingTheme.textTertiary)
                    }
                }

                Spacer()

                NothingCheckbox(isChecked: dev.isConnected)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 13)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(dev.isCurrentHost)
    }
}

// MARK: - What's New Modal (Post-Update Experience)

struct WhatsNewItem: Identifiable {
    let id = UUID()
    let icon: String
    let tag: String
    let title: String
    let description: String
}

struct WhatsNewModal: View {
    let version: String
    let onDismiss: () -> Void

    @ObservedObject private var typoManager = TypographyManager.shared

    private let changes: [WhatsNewItem] = [
        WhatsNewItem(
            icon: "macwindow",
            tag: "Studio Layout",
            title: "Full-Screen Workspace",
            description: "Two-pane desktop studio with a sticky hardware showcase, side-by-side ANC & Spatial cards, and a 3-column Bento grid."
        ),
        WhatsNewItem(
            icon: "arrow.triangle.2.circlepath",
            tag: "Nothing X UI",
            title: "Reconnect & Hero Redesign",
            description: "Pure black studio look, slim battery bar, coral-red Reconnect capsule, and thin red arc connecting spinner."
        ),
        WhatsNewItem(
            icon: "cube",
            tag: "Interactive",
            title: "Live 3D Hardware View",
            description: "Product renders tilt with your cursor and react live to ANC, Transparency, Spatial Audio, Ultra Bass, and ringing."
        ),
        WhatsNewItem(
            icon: "sparkles",
            tag: "Desktop & Menu Bar",
            title: "Focused Companion Experience",
            description: "Opens as a normal desktop window with a quick menu bar popover alongside the Dock, redesigned panels, and inline device switching."
        )
    ]

    private var pairedRows: [[WhatsNewItem]] {
        var rows: [[WhatsNewItem]] = []
        var idx = 0
        while idx < changes.count {
            rows.append(Array(changes[idx..<min(idx + 2, changes.count)]))
            idx += 2
        }
        return rows
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            // Top Header matching v2.0 Nothing X UI
            HStack(alignment: .center, spacing: 14) {
                ZStack {
                    Circle()
                        .fill(NothingTheme.boneWhite)
                        .frame(width: 44, height: 44)
                    Image(systemName: "sparkles")
                        .font(.system(size: 19, weight: .medium))
                        .foregroundStyle(Color.black)
                }

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        Text("What's new")
                            .font(typoManager.dotFont(size: typoManager.useDotMatrix ? 24 : 25, weight: .regular))
                            .foregroundStyle(NothingTheme.boneWhite)

                        Text("v\(version)")
                            .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                            .foregroundStyle(Color.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(NothingTheme.red, in: Capsule())
                    }

                    Text("Ear-Desk desktop redesign and visual refresh")
                        .font(.system(size: 12.5))
                        .foregroundStyle(NothingTheme.textSecondary)
                }

                Spacer(minLength: 8)

                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(NothingTheme.boneWhite)
                        .frame(width: 34, height: 34)
                        .background(NothingTheme.surface, in: Circle())
                }
                .buttonStyle(PressScaleButtonStyle(scale: 0.92))
                .help("Dismiss")
            }

            // 2×2 Nothing X Bento Feature Grid
            VStack(spacing: 12) {
                ForEach(Array(pairedRows.enumerated()), id: \.offset) { _, row in
                    HStack(spacing: 12) {
                        ForEach(row) { item in
                            VStack(alignment: .leading, spacing: 10) {
                                HStack(alignment: .center, spacing: 10) {
                                    ZStack {
                                        Circle()
                                            .fill(NothingTheme.circleSurface)
                                            .frame(width: 38, height: 38)
                                        Image(systemName: item.icon)
                                            .font(.system(size: 16, weight: .medium))
                                            .foregroundStyle(NothingTheme.boneWhite)
                                    }

                                    Text(item.tag)
                                        .font(.system(size: 11, weight: .medium))
                                        .foregroundStyle(NothingTheme.textTertiary)
                                        .lineLimit(1)
                                }

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(item.title)
                                        .font(.system(size: 15, weight: .medium))
                                        .foregroundStyle(NothingTheme.boneWhite)

                                    Text(item.description)
                                        .font(.system(size: 12))
                                        .lineSpacing(2)
                                        .foregroundStyle(NothingTheme.textSecondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }

                                Spacer(minLength: 0)
                            }
                            .padding(18)
                            .frame(maxWidth: .infinity, minHeight: 142, alignment: .topLeading)
                            .background(NothingTheme.surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .strokeBorder(NothingTheme.border, lineWidth: 1)
                            )
                        }
                    }
                }
            }

            // Bottom Coral-Red Continue Capsule (matches Reconnect CTA)
            Button(action: onDismiss) {
                Text("Continue")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(NothingTheme.red, in: Capsule())
            }
            .buttonStyle(PressScaleButtonStyle(scale: 0.97))
            .keyboardShortcut(.defaultAction)
        }
        .padding(28)
        .frame(width: 580)
        .background(NothingTheme.bg)
        .preferredColorScheme(.dark)
    }
}

// MARK: - Reactive Animated Installer Modal for Self-Updating

struct UpdateProgressModal: View {
    @EnvironmentObject var updater: AppUpdater
    @State private var rotatePhase: Double = 0
    @State private var pulse: Bool = false

    private var progressValue: Double {
        updater.downloadProgress
    }

    var body: some View {
        VStack(spacing: 20) {
            Spacer(minLength: 4)

            // Animated Glyph-Style Installer Graphic with Reactive Progress Ring
            ZStack {
                // Background Track
                Circle()
                    .strokeBorder(Color.white.opacity(0.08), lineWidth: 3)
                    .frame(width: 96, height: 96)

                // Reactive Progress Arc (Reacts directly to real download progress)
                if progressValue > 0 {
                    Circle()
                        .trim(from: 0.0, to: CGFloat(min(max(progressValue, 0.02), 1.0)))
                        .stroke(
                            NothingTheme.red,
                            style: StrokeStyle(lineWidth: 3, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .frame(width: 96, height: 96)
                        .animation(.easeOut(duration: 0.25), value: progressValue)
                }

                // Rotating ambient dotted ring
                Circle()
                    .strokeBorder(Color.white.opacity(0.18), style: StrokeStyle(lineWidth: 1, lineCap: .round, dash: [4, 8]))
                    .frame(width: 80, height: 80)
                    .rotationEffect(.degrees(rotatePhase))

                // Reactive Inner Center
                Circle()
                    .fill(Color.white.opacity(0.04))
                    .frame(width: 62, height: 62)
                    .scaleEffect(pulse ? 1.04 : 0.96)
                    .overlay(
                        Circle().strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                    )

                if case .readyToRestart = updater.status {
                    Image(systemName: "checkmark")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Color.green)
                        .transition(.scale.combined(with: .opacity))
                } else if case .installing = updater.status {
                    Image(systemName: "gearshape.2.fill")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundStyle(NothingTheme.red)
                        .rotationEffect(.degrees(rotatePhase * 1.5))
                } else {
                    Image(systemName: "arrow.down.app.fill")
                        .font(.system(size: 24, weight: .light))
                        .foregroundStyle(.white)
                }
            }
            .onAppear {
                withAnimation(.linear(duration: 4.0).repeatForever(autoreverses: false)) {
                    rotatePhase = 360
                }
                withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) {
                    pulse = true
                }
            }

            // Status Text Reactive Switcher
            VStack(spacing: 6) {
                switch updater.status {
                case .downloading:
                    HStack(spacing: 6) {
                        Text("DOWNLOADING")
                            .font(.system(size: 13, weight: .bold, design: .monospaced))
                            .tracking(2.0)
                            .foregroundStyle(.white)
                        if progressValue > 0 {
                            Text("\(Int(progressValue * 100))%")
                                .font(.system(size: 13, weight: .bold, design: .monospaced))
                                .foregroundStyle(NothingTheme.red)
                        }
                    }
                    Text("Streaming latest release package from GitHub…")
                        .font(.system(size: 11))
                        .foregroundStyle(NothingTheme.textSecondary)

                case .installing(let step):
                    Text("INSTALLING")
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .tracking(2.0)
                        .foregroundStyle(.white)
                    Text(step)
                        .font(.system(size: 11))
                        .foregroundStyle(NothingTheme.textSecondary)

                case .readyToRestart:
                    Text("RESTARTING")
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .tracking(2.0)
                        .foregroundStyle(Color.green)
                    Text("Ear-Desk is relaunching with the latest version.")
                        .font(.system(size: 11))
                        .foregroundStyle(NothingTheme.textSecondary)

                default:
                    EmptyView()
                }
            }

            // Reactive Horizontal Progress Bar
            VStack(spacing: 6) {
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.08))
                        .frame(width: 260, height: 4)

                    if case .downloading = updater.status {
                        Capsule()
                            .fill(NothingTheme.red)
                            .frame(width: max(4, 260 * CGFloat(min(progressValue, 1.0))), height: 4)
                            .animation(.easeOut(duration: 0.2), value: progressValue)
                    } else if case .installing = updater.status {
                        Capsule()
                            .fill(Color.white)
                            .frame(width: 260, height: 4)
                            .overlay(
                                Capsule()
                                    .fill(NothingTheme.red)
                                    .scaleEffect(x: pulse ? 1.0 : 0.6, y: 1.0)
                                    .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: pulse)
                            )
                    } else {
                        Capsule()
                            .fill(Color.green)
                            .frame(width: 260, height: 4)
                    }
                }

                // Dot matrix indicator lights
                HStack(spacing: 8) {
                    ForEach(0..<9) { idx in
                        let active = (Double(idx) / 8.0) <= progressValue
                        Circle()
                            .fill(active ? NothingTheme.red : Color.white.opacity(0.12))
                            .frame(width: 4, height: 4)
                            .animation(.easeOut(duration: 0.2), value: progressValue)
                    }
                }
                .padding(.top, 4)
            }

            Spacer(minLength: 4)
        }
        .padding(24)
        .frame(width: 380, height: 280)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(NothingTheme.bg)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(NothingTheme.border, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.6), radius: 25, x: 0, y: 10)
        .preferredColorScheme(.dark)
    }
}
