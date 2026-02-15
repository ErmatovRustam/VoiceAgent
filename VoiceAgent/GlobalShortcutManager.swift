import Cocoa
import Carbon

class GlobalShortcutManager {
    
    static let shared = GlobalShortcutManager()
    
    var onStart: (() -> Void)?
    var onStop: (() -> Void)?
    
    private var startHotKeyRef: EventHotKeyRef?
    private var stopHotKeyRef: EventHotKeyRef?
    private var eventHandlerRef: EventHandlerRef?
    
    func registerHotKeys() {
        
        var eventSpec = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )
        
        InstallEventHandler(
            GetApplicationEventTarget(),
            { (_, event, _) -> OSStatus in
                
                var hotKeyID = EventHotKeyID()
                
                GetEventParameter(
                    event,
                    EventParamName(kEventParamDirectObject),
                    EventParamType(typeEventHotKeyID),
                    nil,
                    MemoryLayout<EventHotKeyID>.size,
                    nil,
                    &hotKeyID
                )
                
                DispatchQueue.main.async {
                    switch hotKeyID.id {
                    case 1:
                        GlobalShortcutManager.shared.onStart?()
                    case 2:
                        GlobalShortcutManager.shared.onStop?()
                    default:
                        break
                    }
                }
                
                return noErr
            },
            1,
            &eventSpec,
            nil,
            &eventHandlerRef
        )
        
        // ⌘⇧R
        var startID = EventHotKeyID(signature: OSType(1), id: 1)
        RegisterEventHotKey(
            UInt32(kVK_ANSI_R),
            UInt32(cmdKey | shiftKey),
            startID,
            GetApplicationEventTarget(),
            0,
            &startHotKeyRef
        )
        
        // ⌘⇧S
        var stopID = EventHotKeyID(signature: OSType(2), id: 2)
        RegisterEventHotKey(
            UInt32(kVK_ANSI_S),
            UInt32(cmdKey | shiftKey),
            stopID,
            GetApplicationEventTarget(),
            0,
            &stopHotKeyRef
        )
    }
}
