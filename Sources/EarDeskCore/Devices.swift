import Foundation

/// ANC capability bits from `ancLevel` in ear_config_file.json (see device_common.js).
public struct ANCCapabilities: OptionSet {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static let strengthBase = ANCCapabilities(rawValue: 0x04)      // High + Low
    public static let strengthMid = ANCCapabilities(rawValue: 0x02)       // + Mid
    public static let strengthAdaptive = ANCCapabilities(rawValue: 0x08)  // + Adaptive
    public static let transparency = ANCCapabilities(rawValue: 0x10)
}

public enum SpatialAudioMode: String, CaseIterable, Identifiable {
    case off
    case fixed
    case headTracked
    case concert
    case theatre

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .off: return "Off"
        case .fixed: return "Fixed"
        case .headTracked: return "Head Tracked"
        case .concert: return "Concert"
        case .theatre: return "Theatre"
        }
    }

    public var wirePayload: (mode: UInt8, head: UInt8) {
        switch self {
        case .off: return (0x00, 0x00)
        case .fixed: return (0x01, 0x00)
        case .headTracked: return (0x01, 0x01)
        case .concert: return (0x02, 0x00)
        case .theatre: return (0x03, 0x00)
        }
    }

    public static func from(modeByte: UInt8, headByte: UInt8) -> SpatialAudioMode {
        if modeByte == 0 { return .off }
        if modeByte == 1 {
            return headByte == 1 ? .headTracked : .fixed
        }
        if modeByte == 2 { return .concert }
        if modeByte == 3 { return .theatre }
        return .off
    }
}

public enum AudioCodec: UInt8, CaseIterable, Identifiable, Equatable {
    case aac = 0x00
    case lhdc = 0x01
    case ldac = 0x02

    public var id: UInt8 { rawValue }

    public var title: String {
        switch self {
        case .aac: return "AAC"
        case .lhdc: return "LHDC"
        case .ldac: return "LDAC"
        }
    }
}

public enum PersonalSoundBackend: String, Equatable {
    case mimi
    case audiodo

    public var title: String {
        switch self {
        case .mimi: return "Mimi"
        case .audiodo: return "Audiodo"
        }
    }
}

public enum AntiLeakageMode: UInt8, CaseIterable, Identifiable, Equatable {
    case off = 0x00
    case callsOnly = 0x01
    case audioAndCalls = 0x02

    public var id: UInt8 { rawValue }

    public var title: String {
        switch self {
        case .off: return "Off"
        case .callsOnly: return "Calls Only"
        case .audioAndCalls: return "Audio & Calls"
        }
    }

    public var shortTitle: String {
        switch self {
        case .off: return "OFF"
        case .callsOnly: return "CALLS"
        case .audioAndCalls: return "ALL"
        }
    }
}

public enum MicMode: UInt8, CaseIterable, Identifiable, Equatable {
    case natural = 0x00
    case voiceFocus = 0x01

    public var id: UInt8 { rawValue }

    public var title: String {
        switch self {
        case .natural: return "Natural"
        case .voiceFocus: return "Voice Focus"
        }
    }
}

public enum EarFitResult: UInt8, Equatable {
    case good = 0x00
    case adjust = 0x01
    case notDetected = 0x02

    public var title: String {
        switch self {
        case .good: return "Good Seal"
        case .adjust: return "Adjust Fit"
        case .notDetected: return "Not Detected"
        }
    }
}

public struct GestureRecord: Equatable, Identifiable {
    public let device: UInt8   // 2 = Left, 3 = Right, 6 = Single / Headphone
    public let button: UInt8   // 1 = Stem/Touch, 5 = Slider, 10 = Magic Button, etc.
    public let type: UInt8     // 2 = Double, 3 = Triple, 7 = Pinch/Tap & Hold, 9 = Double Pinch & Hold, etc.
    public var action: UInt8

    public var id: String { "\(device)-\(button)-\(type)" }

    public init(device: UInt8, button: UInt8, type: UInt8, action: UInt8) {
        self.device = device
        self.button = button
        self.type = type
        self.action = action
    }

    public var sideLabel: String {
        switch device {
        case 2: return "Left"
        case 3: return "Right"
        case 6: return "Device"
        default: return "Side \(device)"
        }
    }

    public var gestureTitle: String {
        switch type {
        case 1: return "Single Press"
        case 2: return "Double Pinch"
        case 3: return "Triple Pinch"
        case 7: return "Pinch & Hold"
        case 9: return "Double Pinch & Hold"
        default: return "Gesture #\(type)"
        }
    }

    public var isHoldGesture: Bool {
        type == 7 || type == 9
    }

    public static func actionTitle(for code: UInt8) -> String {
        switch code {
        case 1: return "No Action"
        case 2, 35: return "Play / Pause"
        case 8: return "Skip Back"
        case 9: return "Skip Forward"
        case 10, 20, 21, 22: return "Noise Control"
        case 11: return "Voice Assistant"
        case 18: return "Volume Up"
        case 19: return "Volume Down"
        case 29: return "Mic On / Off"
        default: return "Custom (\(code))"
        }
    }

    public static func ancCycleFlags(for action: UInt8) -> (transparency: Bool, nc: Bool, off: Bool)? {
        switch action {
        case 10: return (true, true, true)
        case 20: return (false, true, true)
        case 21: return (true, false, true)
        case 22: return (true, true, false)
        default: return nil
        }
    }

    public static func ancCycleAction(transparency: Bool, nc: Bool, off: Bool) -> UInt8 {
        if !transparency && nc && off { return 20 }
        if transparency && !nc && off { return 21 }
        if transparency && nc && !off { return 22 }
        return 10
    }

    public var availableActions: [(code: UInt8, label: String)] {
        var options: [(code: UInt8, label: String)]
        if isHoldGesture {
            options = [
                (10, "Noise Control"),
                (18, "Volume Up"),
                (19, "Volume Down"),
                (11, "Voice Assistant"),
                (1, "No Action"),
            ]
        } else {
            options = [
                (8, "Skip Back"),
                (9, "Skip Forward"),
                (11, "Voice Assistant"),
                (1, "No Action"),
            ]
        }
        if action == 29 && !options.contains(where: { $0.code == 29 }) {
            options.insert((29, "Mic On / Off"), at: 0)
        } else if action == 35 && !options.contains(where: { $0.code == 35 }) {
            options.insert((35, "Play / Pause"), at: 0)
        }
        return options
    }
}

public enum EQStyle {
    /// Classic EQ command (0xF010): Balanced / More Voice / More Treble / More Bass / Custom.
    case classic
    /// "Listening mode" command (0xF01D) with genre presets (CMF Buds line, Pro 2, headphones).
    case listeningMode(presets: [(name: String, wire: UInt8)])
}

public struct DeviceModel {
    public let base: String
    public let displayName: String
    public let ancLevel: Int            // -1 = no ANC
    public let eqStyle: EQStyle
    public let supportsBassEnhance: Bool
    public let canWriteBassEnhance: Bool
    public let threeStageBass: Bool
    public let supportsInEar: Bool
    public let supportsDualConnection: Bool
    public let dualConnectionReboots: Bool
    public let ringStyle: RingStyle
    public let customEQHighShelfFreq: Float
    public let supportedSpatialModes: [SpatialAudioMode]
    public let supportedAudioCodecs: [AudioCodec]
    public let supportsPersonalizedANC: Bool
    public let personalSoundBackend: PersonalSoundBackend?
    public let supportsEarFitTest: Bool
    public let supportsSuperMicSuite: Bool
    public let supportsAntiLeakage: Bool
    public let supportsLongBatteryMode: Bool
    public let diracLDACExclusive: Bool
    public let spatialBassExclusive: Bool
    public let ignoresSpatialHeadByte: Bool

    public enum RingStyle { case single, perBud, headphone }

    public init(base: String,
                displayName: String,
                ancLevel: Int,
                eqStyle: EQStyle,
                supportsBassEnhance: Bool,
                canWriteBassEnhance: Bool = true,
                threeStageBass: Bool,
                supportsInEar: Bool,
                supportsDualConnection: Bool = true,
                dualConnectionReboots: Bool = false,
                ringStyle: RingStyle,
                customEQHighShelfFreq: Float = 3500.0,
                supportedSpatialModes: [SpatialAudioMode] = [],
                supportedAudioCodecs: [AudioCodec] = [],
                supportsPersonalizedANC: Bool = false,
                personalSoundBackend: PersonalSoundBackend? = nil,
                supportsEarFitTest: Bool = false,
                supportsSuperMicSuite: Bool = false,
                supportsAntiLeakage: Bool = false,
                supportsLongBatteryMode: Bool = false,
                diracLDACExclusive: Bool = false,
                spatialBassExclusive: Bool = false,
                ignoresSpatialHeadByte: Bool = false) {
        self.base = base
        self.displayName = displayName
        self.ancLevel = ancLevel
        self.eqStyle = eqStyle
        self.supportsBassEnhance = supportsBassEnhance
        self.canWriteBassEnhance = canWriteBassEnhance
        self.threeStageBass = threeStageBass
        self.supportsInEar = supportsInEar
        self.supportsDualConnection = supportsDualConnection
        self.dualConnectionReboots = dualConnectionReboots
        self.ringStyle = ringStyle
        self.customEQHighShelfFreq = customEQHighShelfFreq
        self.supportedSpatialModes = supportedSpatialModes
        self.supportedAudioCodecs = supportedAudioCodecs
        self.supportsPersonalizedANC = supportsPersonalizedANC
        self.personalSoundBackend = personalSoundBackend
        self.supportsEarFitTest = supportsEarFitTest
        self.supportsSuperMicSuite = supportsSuperMicSuite
        self.supportsAntiLeakage = supportsAntiLeakage
        self.supportsLongBatteryMode = supportsLongBatteryMode
        self.diracLDACExclusive = diracLDACExclusive
        self.spatialBassExclusive = spatialBassExclusive
        self.ignoresSpatialHeadByte = ignoresSpatialHeadByte
    }

    public var anc: ANCCapabilities? { ancLevel < 0 ? nil : ANCCapabilities(rawValue: ancLevel) }
    public var hasANC: Bool { ancLevel >= 0 }
    public var supportsLDAC: Bool { supportedAudioCodecs.contains(.ldac) }
    public var supportsLHDC: Bool { supportedAudioCodecs.contains(.lhdc) }
    public var supportsAudioCodec: Bool { !supportedAudioCodecs.isEmpty }
    public var supportsPersonalSound: Bool { personalSoundBackend != nil }
    public var mimiLDACExclusive: Bool { personalSoundBackend == .mimi && supportsLDAC }

    /// SF Symbol name representing this device type
    public var systemIconName: String {
        let name = displayName.lowercased()
        if ringStyle == .headphone || name.contains("headphone") {
            return "headphones"
        } else if name.contains("neckband") {
            return "beats.earphones"
        } else if name.contains("ear (open)") || name.contains("clip") {
            return "earbuds.case"
        } else {
            return "earbuds"
        }
    }
}

public enum DeviceCatalog {
    // Sets taken from bluetooth_socket.js & nothingctl/docs/protocol.md.
    static let listeningModeBases: Set<String> = ["B172", "B195", "B168", "B179", "B197", "B184", "B185", "B175", "B189"]
    static let bassBases: Set<String> = ["B171", "B172", "B195", "B168", "B162", "B184", "B179", "B197", "B170", "B185", "B164", "B173", "B189", "B186"]
    static let bassReadOnlyBases: Set<String> = ["B185"]
    static let threeStageBassBases: Set<String> = ["B189", "B186", "B195", "B197"]
    static let noInEarBases: Set<String> = ["B164", "B174", "B185", "B175", "B189", "B186"]
    static let noDualConnectionBases: Set<String> = ["B181", "B157"] // ear (1) and ear (stick) lack multipoint
    static let dualConnectionRebootBases: Set<String> = ["B155", "B164", "B168", "B172"]
    static let headphoneRingBases: Set<String> = ["B170", "B164", "B175", "B186", "B192"]

    static let diracPresets: [(name: String, wire: UInt8)] =
        [("Dirac OPTEO", 0), ("Pop", 3), ("Rock", 1), ("Classical", 5), ("Custom", 6), ("Electronic", 2), ("Enhance Vocals", 4)]
    static let genrePresets: [(name: String, wire: UInt8)] =
        [("Pop", 3), ("Rock", 1), ("Electronic", 2), ("Classical", 5), ("Custom", 6), ("Enhance Vocals", 4)]
    static let diracBases: Set<String> = ["B172", "B195"]
    static let diracLDACExclusiveBases: Set<String> = ["B172"]
    static let spatialBassExclusiveBases: Set<String> = ["B170"]

    static let highShelf6900Bases: Set<String> = ["B163", "B179", "B184", "B197", "B190"]
    static let highShelf3400Bases: Set<String> = ["B155", "B162", "B168", "B171", "B174", "B185", "B189", "B192"]
    static let concertTheatreSpatialBases: Set<String> = ["B175", "B186"]
    static let headTrackedSpatialBases: Set<String> = ["B170", "B173"]
    static let fixedSpatialBases: Set<String> = ["B179", "B181", "B184", "B185", "B189", "B190", "B197", "B172", "B195"]
    static let ignoresSpatialHeadByteBases: Set<String> = ["B189"]
    static let ldacBases: Set<String> = ["B162", "B170", "B171", "B172", "B173", "B175", "B184", "B186", "B189", "B190", "B192", "B195"]
    static let lhdcBases: Set<String> = ["B155", "B171"]

    static let personalizedANCBases: Set<String> = ["B155"]
    static let mimiPersonalSoundBases: Set<String> = ["B155", "B171"]
    static let audiodoPersonalSoundBases: Set<String> = ["B170", "B173", "B175", "B184", "B192"]
    static let earFitTestBases: Set<String> = ["B155", "B171", "B172", "B195", "B162", "B184", "B179", "B197", "B173"]
    static let superMicBases: Set<String> = ["B173"]
    static let antiLeakageBases: Set<String> = ["B189"]
    static let longBatteryBases: Set<String> = ["B189"]


    // (base, marketing name, ancLevel from ear_config_file.json)
    static let rows: [(String, String, Int)] = [
        ("B181", "Nothing ear (1)", 53), ("B157", "Ear (Stick)", 33), ("B155", "Nothing Ear (2)", 63),
        ("B171", "Nothing Ear", 63), ("B162", "Nothing Ear (a)", 63), ("B174", "Nothing Ear (open)", -1),
        ("B163", "Buds Pro", 55), ("B164", "Neckband Pro", 63), ("B168", "CMF Buds", 49),
        ("B172", "CMF Buds Pro 2", 63), ("B179", "CMF Buds 2", 63), ("B197", "CMF Buds 2", 63),
        ("B184", "CMF Buds 2 Plus", 63), ("B185", "CMF Buds 2a", 49), ("B195", "CMF Buds Pro 2", 63),
        ("B170", "Nothing Headphone (1)", 63), ("B173", "Nothing Ear (3)", 63),
        ("B175", "CMF Headphone Pro", 63), ("B186", "Nothing Headphone (a)", 63),
        ("B190", "Nothing Ear (3a)", 63), ("B189", "CMF Clip Pro", -1),
        ("B192", "Nothing Headphone (1) Pro", 63),
    ]

    public static let all: [DeviceModel] = rows.map { base, name, anc in
        let style: EQStyle
        if listeningModeBases.contains(base) {
            style = .listeningMode(presets: diracBases.contains(base) ? diracPresets : genrePresets)
        } else {
            style = .classic
        }
        let highShelfFreq: Float = {
            if highShelf6900Bases.contains(base) { return 6900.0 }
            if highShelf3400Bases.contains(base) { return 3400.0 }
            return 3500.0
        }()
        let spatialModes: [SpatialAudioMode] = {
            if concertTheatreSpatialBases.contains(base) {
                return [.off, .concert, .theatre]
            } else if headTrackedSpatialBases.contains(base) {
                return [.off, .fixed, .headTracked]
            } else if fixedSpatialBases.contains(base) {
                return [.off, .fixed]
            }
            return []
        }()
        let audioCodecs: [AudioCodec] = {
            let hasLHDC = lhdcBases.contains(base)
            let hasLDAC = ldacBases.contains(base)
            guard hasLHDC || hasLDAC else { return [] }
            var codecs: [AudioCodec] = [.aac]
            if hasLHDC { codecs.append(.lhdc) }
            if hasLDAC { codecs.append(.ldac) }
            return codecs
        }()
        let personalSound: PersonalSoundBackend? = {
            if mimiPersonalSoundBases.contains(base) { return .mimi }
            if audiodoPersonalSoundBases.contains(base) { return .audiodo }
            return nil
        }()
        return DeviceModel(
            base: base, displayName: name, ancLevel: anc, eqStyle: style,
            supportsBassEnhance: bassBases.contains(base),
            canWriteBassEnhance: !bassReadOnlyBases.contains(base),
            threeStageBass: threeStageBassBases.contains(base),
            supportsInEar: !noInEarBases.contains(base),
            supportsDualConnection: !noDualConnectionBases.contains(base),
            dualConnectionReboots: dualConnectionRebootBases.contains(base),
            ringStyle: base == "B181" ? .single : (headphoneRingBases.contains(base) ? .headphone : .perBud),
            customEQHighShelfFreq: highShelfFreq,
            supportedSpatialModes: spatialModes,
            supportedAudioCodecs: audioCodecs,
            supportsPersonalizedANC: personalizedANCBases.contains(base),
            personalSoundBackend: personalSound,
            supportsEarFitTest: earFitTestBases.contains(base),
            supportsSuperMicSuite: superMicBases.contains(base),
            supportsAntiLeakage: antiLeakageBases.contains(base),
            supportsLongBatteryMode: longBatteryBases.contains(base),
            diracLDACExclusive: diracLDACExclusiveBases.contains(base),
            spatialBassExclusive: spatialBassExclusiveBases.contains(base),
            ignoresSpatialHeadByte: ignoresSpatialHeadByteBases.contains(base)
        )
    }

    /// Best-effort match from the Bluetooth device name (macOS does not expose Fast Pair model IDs).
    public static func match(name: String) -> DeviceModel? {
        let n = name.lowercased()
        // Longest marketing name that is contained in the BT name wins.
        return all
            .filter { n.contains($0.displayName.lowercased()) }
            .max { $0.displayName.count < $1.displayName.count }
    }

    public static func looksLikeSupportedDevice(name: String) -> Bool {
        let n = name.lowercased()
        return n.contains("nothing") || n.contains("cmf") || n.hasPrefix("ear")
    }
}
