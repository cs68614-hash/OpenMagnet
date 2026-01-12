import Carbon
import SwiftUI

class HotKeyManager {
  static let shared = HotKeyManager()

  private var eventHandler: EventHandlerRef?
  private var hotKeys: [EventHotKeyRef] = []

  // IDs for our actions
  private enum HotKeyID: UInt32 {
    case leftHalf = 1
    case rightHalf = 2
    case maximize = 3
    case topHalf = 4
    case bottomHalf = 5
    case topLeftQuarter = 6
    case topRightQuarter = 7
    case bottomLeftQuarter = 8
    case bottomRightQuarter = 9
    case center = 10
    case leftThird = 11
    case centerThird = 12
    case rightThird = 13
    case leftTwoThirds = 14
    case rightTwoThirds = 15
  }

  private init() {}

  func setup() {
    installEventHandler()
    registerDefaultHotKeys()
  }

  private func installEventHandler() {
    var eventType = EventTypeSpec(
      eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))

    // We need a C function pointer. Swift closures can be passed if they allow context,
    // but InstallEventHandler expects a specific signature.
    // It's cleaner to use a global function or a closure cast to EventHandlerUPP.

    let status = InstallEventHandler(
      GetApplicationEventTarget(),
      { _, event, _ -> OSStatus in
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

        // Route back to the singleton
        HotKeyManager.shared.handleHotKey(id: hotKeyID.id)
        return noErr
      },
      1,
      &eventType,
      nil,
      &eventHandler
    )

    if status != noErr {
      print("Failed to install event handler: \(status)")
    }
  }

  private func registerDefaultHotKeys() {
    // Control + Option + Left Arrow
    register(
      id: HotKeyID.leftHalf.rawValue, keyCode: kVK_LeftArrow, modifiers: controlKey | optionKey)

    // Control + Option + Right Arrow
    register(
      id: HotKeyID.rightHalf.rawValue, keyCode: kVK_RightArrow, modifiers: controlKey | optionKey)

    // Control + Option + Enter (Return)
    register(id: HotKeyID.maximize.rawValue, keyCode: kVK_Return, modifiers: controlKey | optionKey)

    // Control + Option + Up Arrow -> Top Half
    register(id: HotKeyID.topHalf.rawValue, keyCode: kVK_UpArrow, modifiers: controlKey | optionKey)

    // Control + Option + Down Arrow -> Bottom Half
    register(
      id: HotKeyID.bottomHalf.rawValue, keyCode: kVK_DownArrow, modifiers: controlKey | optionKey)

    // Control + Option + U -> Top Left
    register(
      id: HotKeyID.topLeftQuarter.rawValue, keyCode: kVK_ANSI_U, modifiers: controlKey | optionKey)

    // Control + Option + I -> Top Right
    register(
      id: HotKeyID.topRightQuarter.rawValue, keyCode: kVK_ANSI_I, modifiers: controlKey | optionKey)

    // Control + Option + J -> Bottom Left
    register(
      id: HotKeyID.bottomLeftQuarter.rawValue, keyCode: kVK_ANSI_J,
      modifiers: controlKey | optionKey)

    // Control + Option + K -> Bottom Right
    register(
      id: HotKeyID.bottomRightQuarter.rawValue, keyCode: kVK_ANSI_K,
      modifiers: controlKey | optionKey)

    // Control + Option + C -> Center
    register(id: HotKeyID.center.rawValue, keyCode: kVK_ANSI_C, modifiers: controlKey | optionKey)

    // Control + Option + D -> Left Third
    register(
      id: HotKeyID.leftThird.rawValue, keyCode: kVK_ANSI_D, modifiers: controlKey | optionKey)

    // Control + Option + F -> Center Third
    register(
      id: HotKeyID.centerThird.rawValue, keyCode: kVK_ANSI_F, modifiers: controlKey | optionKey)

    // Control + Option + G -> Right Third
    register(
      id: HotKeyID.rightThird.rawValue, keyCode: kVK_ANSI_G, modifiers: controlKey | optionKey)

    // Control + Option + E -> Left Two Thirds
    register(
      id: HotKeyID.leftTwoThirds.rawValue, keyCode: kVK_ANSI_E, modifiers: controlKey | optionKey)

    // Control + Option + T -> Right Two Thirds
    register(
      id: HotKeyID.rightTwoThirds.rawValue, keyCode: kVK_ANSI_T, modifiers: controlKey | optionKey)
  }

  private func register(id: UInt32, keyCode: Int, modifiers: Int) {
    let hotKeyID = EventHotKeyID(signature: OSType(0x4D41_474E), id: id)  // Signature 'MAGN'
    var ref: EventHotKeyRef?

    let status = RegisterEventHotKey(
      UInt32(keyCode),
      UInt32(modifiers),
      hotKeyID,
      GetApplicationEventTarget(),
      0,
      &ref
    )

    if status == noErr, let ref = ref {
      hotKeys.append(ref)
      print("Registered hotkey ID: \(id)")
    } else {
      print("Failed to register hotkey ID: \(id), status: \(status)")
    }
  }

  func handleHotKey(id: UInt32) {
    guard let actionID = HotKeyID(rawValue: id) else { return }

    DispatchQueue.main.async {
      switch actionID {
      case .leftHalf:
        WindowManager.shared.moveFocusedWindow(to: .leftHalf)
      case .rightHalf:
        WindowManager.shared.moveFocusedWindow(to: .rightHalf)
      case .maximize:
        WindowManager.shared.moveFocusedWindow(to: .maximize)
      case .topHalf:
        WindowManager.shared.moveFocusedWindow(to: .topHalf)
      case .bottomHalf:
        WindowManager.shared.moveFocusedWindow(to: .bottomHalf)
      case .topLeftQuarter:
        WindowManager.shared.moveFocusedWindow(to: .topLeftQuarter)
      case .topRightQuarter:
        WindowManager.shared.moveFocusedWindow(to: .topRightQuarter)
      case .bottomLeftQuarter:
        WindowManager.shared.moveFocusedWindow(to: .bottomLeftQuarter)
      case .bottomRightQuarter:
        WindowManager.shared.moveFocusedWindow(to: .bottomRightQuarter)
      case .center:
        WindowManager.shared.moveFocusedWindow(to: .center)
      case .leftThird:
        WindowManager.shared.moveFocusedWindow(to: .leftThird)
      case .centerThird:
        WindowManager.shared.moveFocusedWindow(to: .centerThird)
      case .rightThird:
        WindowManager.shared.moveFocusedWindow(to: .rightThird)
      case .leftTwoThirds:
        WindowManager.shared.moveFocusedWindow(to: .leftTwoThirds)
      case .rightTwoThirds:
        WindowManager.shared.moveFocusedWindow(to: .rightTwoThirds)
      }
    }
  }
}
