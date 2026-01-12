import Cocoa

class SnapOverlayWindow: NSWindow {
  init() {
    super.init(
      contentRect: .zero,
      styleMask: [.borderless],
      backing: .buffered,
      defer: false
    )

    self.backgroundColor = NSColor.gray.withAlphaComponent(0.3)
    self.isOpaque = false
    self.level = .floating
    self.ignoresMouseEvents = true
    self.collectionBehavior = [.canJoinAllSpaces, .transient]
  }

  func show(for action: WindowAction, on screen: NSScreen) {
    let screenFrame = screen.visibleFrame
    var targetFrame: CGRect = .zero

    switch action {
    case .maximize:
      targetFrame = screenFrame
    case .leftHalf:
      targetFrame = CGRect(
        x: screenFrame.minX,
        y: screenFrame.minY,
        width: screenFrame.width / 2,
        height: screenFrame.height
      )
    case .rightHalf:
      targetFrame = CGRect(
        x: screenFrame.minX + screenFrame.width / 2,
        y: screenFrame.minY,
        width: screenFrame.width / 2,
        height: screenFrame.height
      )
    case .topHalf:
      targetFrame = CGRect(
        x: screenFrame.minX,
        y: screenFrame.maxY - screenFrame.height / 2,
        width: screenFrame.width,
        height: screenFrame.height / 2
      )
    case .bottomHalf:
      targetFrame = CGRect(
        x: screenFrame.minX,
        y: screenFrame.minY,
        width: screenFrame.width,
        height: screenFrame.height / 2
      )
    case .topLeftQuarter:
      targetFrame = CGRect(
        x: screenFrame.minX,
        y: screenFrame.maxY - screenFrame.height / 2,
        width: screenFrame.width / 2,
        height: screenFrame.height / 2
      )
    case .topRightQuarter:
      targetFrame = CGRect(
        x: screenFrame.minX + screenFrame.width / 2,
        y: screenFrame.maxY - screenFrame.height / 2,
        width: screenFrame.width / 2,
        height: screenFrame.height / 2
      )
    case .bottomLeftQuarter:
      targetFrame = CGRect(
        x: screenFrame.minX,
        y: screenFrame.minY,
        width: screenFrame.width / 2,
        height: screenFrame.height / 2
      )
    case .bottomRightQuarter:
      targetFrame = CGRect(
        x: screenFrame.minX + screenFrame.width / 2,
        y: screenFrame.minY,
        width: screenFrame.width / 2,
        height: screenFrame.height / 2
      )
    case .center:
      let width = screenFrame.width * 2 / 3
      let height = screenFrame.height * 2 / 3
      targetFrame = CGRect(
        x: screenFrame.midX - width / 2,
        y: screenFrame.midY - height / 2,
        width: width,
        height: height
      )
    case .leftThird:
      targetFrame = CGRect(
        x: screenFrame.minX,
        y: screenFrame.minY,
        width: screenFrame.width / 3,
        height: screenFrame.height
      )
    case .centerThird:
      targetFrame = CGRect(
        x: screenFrame.minX + screenFrame.width / 3,
        y: screenFrame.minY,
        width: screenFrame.width / 3,
        height: screenFrame.height
      )
    case .rightThird:
      targetFrame = CGRect(
        x: screenFrame.minX + (screenFrame.width / 3 * 2),
        y: screenFrame.minY,
        width: screenFrame.width / 3,
        height: screenFrame.height
      )
    case .leftTwoThirds:
      targetFrame = CGRect(
        x: screenFrame.minX,
        y: screenFrame.minY,
        width: screenFrame.width * 2 / 3,
        height: screenFrame.height
      )
    case .rightTwoThirds:
      targetFrame = CGRect(
        x: screenFrame.minX + screenFrame.width / 3,
        y: screenFrame.minY,
        width: screenFrame.width * 2 / 3,
        height: screenFrame.height
      )
    }
    self.setFrame(targetFrame, display: true)
    self.makeKeyAndOrderFront(nil)
  }

  func hide() {
    self.orderOut(nil)
  }
}
