import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {
  var window: NSWindow?

  func applicationDidFinishLaunching(_ notification: Notification) {
    // Initializes HotKeys and Interactions
    HotKeyManager.shared.setup()
    InteractionController.shared.start()

    // Check permissions
    let accessibilityService = AccessibilityService()
    // We need to force a check or rely on the initial state
    // accessiblityService.checkPermissions() is async on main queue

    // Let's use the static check for immediate decision
    let trusted = AXIsProcessTrusted()

    if !trusted {
      openPermissionWindow()
    }
  }

  func openPermissionWindow() {
    let window = NSWindow(
      contentRect: NSRect(x: 0, y: 0, width: 400, height: 300),
      styleMask: [.titled, .closable, .miniaturizable, .fullSizeContentView],
      backing: .buffered,
      defer: false
    )
    window.center()
    window.setFrameAutosaveName("PermissionsWindow")
    window.contentView = NSHostingView(rootView: ContentView())
    window.makeKeyAndOrderFront(nil)
    window.isReleasedWhenClosed = false
    self.window = window

    // Ensure app is active so window is visible
    NSApplication.shared.activate(ignoringOtherApps: true)
  }
}
