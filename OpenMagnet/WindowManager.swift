import ApplicationServices
import Cocoa

enum WindowAction {
  case maximize
  case leftHalf
  case rightHalf
  case topHalf
  case bottomHalf
  case topLeftQuarter
  case topRightQuarter
  case bottomLeftQuarter
  case bottomRightQuarter
  case center
  case leftThird
  case centerThird
  case rightThird
  case leftTwoThirds
  case rightTwoThirds
}

class WindowManager {
  static let shared = WindowManager()

  // Safety timeout to prevent infinite loops when setting accessibility values
  private let timeout: Float = 0.5

  func moveFocusedWindow(to action: WindowAction) {
    guard let focusedWindow = getFocusedWindow() else {
      print("No focused window found")
      return
    }

    // Use the screen where the mouse cursor is, or the main screen as fallback
    // Ideally we should check which screen the window is currently on
    guard let screen = getScreenForWindow(focusedWindow) ?? NSScreen.main else {
      print("No screen found")
      return
    }

    let visibleFrame = screen.visibleFrame
    var newFrame: CGRect = .zero

    switch action {
    case .maximize:
      newFrame = visibleFrame
    case .leftHalf:
      newFrame = CGRect(
        x: visibleFrame.minX,
        y: visibleFrame.minY,
        width: visibleFrame.width / 2,
        height: visibleFrame.height
      )
    case .rightHalf:
      newFrame = CGRect(
        x: visibleFrame.minX + visibleFrame.width / 2,
        y: visibleFrame.minY,
        width: visibleFrame.width / 2,
        height: visibleFrame.height
      )
    case .topHalf:
      newFrame = CGRect(
        x: visibleFrame.minX,
        y: visibleFrame.maxY - visibleFrame.height / 2,
        width: visibleFrame.width,
        height: visibleFrame.height / 2
      )
    case .bottomHalf:
      newFrame = CGRect(
        x: visibleFrame.minX,
        y: visibleFrame.minY,
        width: visibleFrame.width,
        height: visibleFrame.height / 2
      )
    case .topLeftQuarter:
      newFrame = CGRect(
        x: visibleFrame.minX,
        y: visibleFrame.maxY - visibleFrame.height / 2,
        width: visibleFrame.width / 2,
        height: visibleFrame.height / 2
      )
    case .topRightQuarter:
      newFrame = CGRect(
        x: visibleFrame.minX + visibleFrame.width / 2,
        y: visibleFrame.maxY - visibleFrame.height / 2,
        width: visibleFrame.width / 2,
        height: visibleFrame.height / 2
      )
    case .bottomLeftQuarter:
      newFrame = CGRect(
        x: visibleFrame.minX,
        y: visibleFrame.minY,
        width: visibleFrame.width / 2,
        height: visibleFrame.height / 2
      )
    case .bottomRightQuarter:
      newFrame = CGRect(
        x: visibleFrame.minX + visibleFrame.width / 2,
        y: visibleFrame.minY,
        width: visibleFrame.width / 2,
        height: visibleFrame.height / 2
      )
    case .center:
      let width = visibleFrame.width * 2 / 3
      let height = visibleFrame.height * 2 / 3
      newFrame = CGRect(
        x: visibleFrame.midX - width / 2,
        y: visibleFrame.midY - height / 2,
        width: width,
        height: height
      )
    case .leftThird:
      newFrame = CGRect(
        x: visibleFrame.minX,
        y: visibleFrame.minY,
        width: visibleFrame.width / 3,
        height: visibleFrame.height
      )
    case .centerThird:
      newFrame = CGRect(
        x: visibleFrame.minX + visibleFrame.width / 3,
        y: visibleFrame.minY,
        width: visibleFrame.width / 3,
        height: visibleFrame.height
      )
    case .rightThird:
      newFrame = CGRect(
        x: visibleFrame.minX + (visibleFrame.width / 3 * 2),
        y: visibleFrame.minY,
        width: visibleFrame.width / 3,
        height: visibleFrame.height
      )
    case .leftTwoThirds:
      newFrame = CGRect(
        x: visibleFrame.minX,
        y: visibleFrame.minY,
        width: visibleFrame.width * 2 / 3,
        height: visibleFrame.height
      )
    case .rightTwoThirds:
      newFrame = CGRect(
        x: visibleFrame.minX + visibleFrame.width / 3,
        y: visibleFrame.minY,
        width: visibleFrame.width * 2 / 3,
        height: visibleFrame.height
      )
    }

    setWindowFrame(focusedWindow, frame: newFrame)
  }

  private func getFocusedWindow() -> AXUIElement? {
    // Method 1: Try NSWorkspace first (Best for "Active" App)
    if let frontApp = NSWorkspace.shared.frontmostApplication {
      let appElement = AXUIElementCreateApplication(frontApp.processIdentifier)

      var focusedWindowValue: AnyObject?
      let result = AXUIElementCopyAttributeValue(
        appElement,
        kAXFocusedWindowAttribute as CFString,
        &focusedWindowValue
      )

      if result == .success, let focusedWindow = focusedWindowValue {
        return (focusedWindow as! AXUIElement)
      }
    }

    // Method 2: Fallback to System Wide (original method)
    let systemWideElement = AXUIElementCreateSystemWide()

    var focusedAppValue: AnyObject?
    let result = AXUIElementCopyAttributeValue(
      systemWideElement,
      kAXFocusedApplicationAttribute as CFString,
      &focusedAppValue
    )

    guard result == .success, let focusedApp = focusedAppValue else {
      return nil
    }

    let focusedAppElement = focusedApp as! AXUIElement

    var focusedWindowValue: AnyObject?
    let windowResult = AXUIElementCopyAttributeValue(
      focusedAppElement,
      kAXFocusedWindowAttribute as CFString,
      &focusedWindowValue
    )

    if windowResult == .success, let focusedWindow = focusedWindowValue {
      return (focusedWindow as! AXUIElement)
    }

    return nil
  }

  private func getScreenForWindow(_ window: AXUIElement) -> NSScreen? {
    // A simple heuristic: check which screen contains the center of the window
    // For now, returning NSScreen.main is a reasonable starting point if complex logic fails
    // In a real app, we'd read kAXPositionAttribute and kAXSizeAttribute to find the frame
    // and intersect with available screens.
    return NSScreen.main
  }

  private func setWindowFrame(_ window: AXUIElement, frame: CGRect) {
    // Accessibility API coordinates have (0,0) at top-left of primary screen.
    // Cocoa coordinates (NSScreen) have (0,0) at bottom-left.
    // We need to convert.
    // HOWEVER, kAXPositionAttribute expects coordinates relative to top-left of the primary screen,
    // which matches the structure of global screen coordinates usually, but Y is flipped relative to Cocoa.

    // Wait, NSScreen.visibleFrame is in Cocoa coordinates (bottom-left origin).
    // We need to convert this rect to global display coordinates (top-left origin).

    guard let primaryScreen = NSScreen.screens.first else { return }

    // Converting Y: GlobalY = PrimaryScreenHeight - (CocoaY + Height)
    let globalY = primaryScreen.frame.height - (frame.origin.y + frame.height)
    let globalPoint = CGPoint(x: frame.origin.x, y: globalY)

    // Set Position
    var position = globalPoint
    if let positionRef = AXValueCreate(AXValueType.cgPoint, &position) {
      AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, positionRef)
    }

    // Set Size
    var size = frame.size
    if let sizeRef = AXValueCreate(AXValueType.cgSize, &size) {
      AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, sizeRef)
    }

    // Sometimes setting size moves the origin, or setting origin changes size constraints.
    // It's often good practice to set them twice or check values.
    // Re-setting position to be sure
    if let positionRef = AXValueCreate(AXValueType.cgPoint, &position) {
      AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, positionRef)
    }
  }
}
