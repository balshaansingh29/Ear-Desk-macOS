import AppKit
import Carbon

@MainActor
final class GlobalHotkeyManager: ObservableObject {
    static let shared = GlobalHotkeyManager()

    @Published var isANCShortcutEnabled: Bool = UserDefaults.standard.object(forKey: "globalHotkeyEnabled") != nil ? UserDefaults.standard.bool(forKey: "globalHotkeyEnabled") : true {
        didSet {
            UserDefaults.standard.set(isANCShortcutEnabled, forKey: "globalHotkeyEnabled")
            updateRegistration()
        }
    }

    @Published var isGameModeShortcutEnabled: Bool = UserDefaults.standard.object(forKey: "globalHotkeyGameModeEnabled") != nil ? UserDefaults.standard.bool(forKey: "globalHotkeyGameModeEnabled") : false {
        didSet {
            UserDefaults.standard.set(isGameModeShortcutEnabled, forKey: "globalHotkeyGameModeEnabled")
            updateRegistration()
        }
    }

    @Published var isSpatialAudioShortcutEnabled: Bool = UserDefaults.standard.object(forKey: "globalHotkeySpatialEnabled") != nil ? UserDefaults.standard.bool(forKey: "globalHotkeySpatialEnabled") : false {
        didSet {
            UserDefaults.standard.set(isSpatialAudioShortcutEnabled, forKey: "globalHotkeySpatialEnabled")
            updateRegistration()
        }
    }

    @Published var isBassEnhanceShortcutEnabled: Bool = UserDefaults.standard.object(forKey: "globalHotkeyBassEnabled") != nil ? UserDefaults.standard.bool(forKey: "globalHotkeyBassEnabled") : false {
        didSet {
            UserDefaults.standard.set(isBassEnhanceShortcutEnabled, forKey: "globalHotkeyBassEnabled")
            updateRegistration()
        }
    }

    // Backwards compatibility property
    var isEnabled: Bool {
        get { isANCShortcutEnabled }
        set { isANCShortcutEnabled = newValue }
    }

    private var ancHotKeyRef: EventHotKeyRef?
    private var gameModeHotKeyRef: EventHotKeyRef?
    private var spatialHotKeyRef: EventHotKeyRef?
    private var bassHotKeyRef: EventHotKeyRef?
    private var isHandlerInstalled = false
    var onCycleANC: (() -> Void)?
    var onToggleLowLatency: (() -> Void)?
    var onCycleSpatialAudio: (() -> Void)?
    var onToggleBassEnhance: (() -> Void)?

    init() {
        setupHandler()
        updateRegistration()
    }

    private func setupHandler() {
        guard !isHandlerInstalled else { return }
        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { (_, theEvent, _) -> OSStatus in
            var hotKeyID = EventHotKeyID()
            let status = GetEventParameter(theEvent, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID), nil, MemoryLayout<EventHotKeyID>.size, nil, &hotKeyID)
            if status == noErr && hotKeyID.signature == OSType(0x45415244) {
                Task { @MainActor in
                    switch hotKeyID.id {
                    case 1: GlobalHotkeyManager.shared.onCycleANC?()
                    case 2: GlobalHotkeyManager.shared.onToggleLowLatency?()
                    case 3: GlobalHotkeyManager.shared.onCycleSpatialAudio?()
                    case 4: GlobalHotkeyManager.shared.onToggleBassEnhance?()
                    default: break
                    }
                }
            }
            return noErr
        }, 1, &eventType, nil, nil)
        isHandlerInstalled = true
    }

    func updateRegistration() {
        for ref in [ancHotKeyRef, gameModeHotKeyRef, spatialHotKeyRef, bassHotKeyRef] {
            if let ref { UnregisterEventHotKey(ref) }
        }
        ancHotKeyRef = nil
        gameModeHotKeyRef = nil
        spatialHotKeyRef = nil
        bassHotKeyRef = nil

        // Shortcut 1: Control + Option + A -> Cycle ANC
        if isANCShortcutEnabled {
            register(id: 1, keyCode: UInt32(kVK_ANSI_A), label: "ANC", into: &ancHotKeyRef)
        }

        // Shortcut 2: Control + Option + L -> Toggle Low Latency
        if isGameModeShortcutEnabled {
            register(id: 2, keyCode: UInt32(kVK_ANSI_L), label: "Low Latency", into: &gameModeHotKeyRef)
        }

        // Shortcut 3: Control + Option + S -> Cycle Spatial Audio
        if isSpatialAudioShortcutEnabled {
            register(id: 3, keyCode: UInt32(kVK_ANSI_S), label: "Spatial Audio", into: &spatialHotKeyRef)
        }

        // Shortcut 4: Control + Option + B -> Toggle Bass Enhance
        if isBassEnhanceShortcutEnabled {
            register(id: 4, keyCode: UInt32(kVK_ANSI_B), label: "Bass Enhance", into: &bassHotKeyRef)
        }
    }

    private func register(id: UInt32, keyCode: UInt32, label: String, into ref: inout EventHotKeyRef?) {
        let hotKeyID = EventHotKeyID(signature: OSType(0x45415244), id: id)
        let status = RegisterEventHotKey(
            keyCode,
            UInt32(controlKey | optionKey),
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &ref
        )
        if status != noErr {
            NSLog("Failed to register %@ global hotkey (status: %d)", label, status)
        }
    }
}
