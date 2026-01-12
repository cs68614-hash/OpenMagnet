import ApplicationServices
import Combine
import SwiftUI

class AccessibilityService: ObservableObject {
  @Published var isTrusted: Bool = AXIsProcessTrusted()

  init() {
    // Observe application activation to re-check permissions (user might have just granted them in Settings)
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(checkPermissions),
      name: NSApplication.didBecomeActiveNotification,
      object: nil
    )
  }

  @objc func checkPermissions() {
    let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: false]
    let trusted = AXIsProcessTrustedWithOptions(options as CFDictionary)
    DispatchQueue.main.async {
      self.isTrusted = trusted
    }
  }

  func promptForPermissions() {
    let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
    AXIsProcessTrustedWithOptions(options as CFDictionary)
  }
}
