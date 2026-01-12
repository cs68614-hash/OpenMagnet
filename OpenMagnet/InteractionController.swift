import Cocoa

class InteractionController: DragDetectorDelegate {
  static let shared = InteractionController()

  private let overlayWindow = SnapOverlayWindow()
  private let detector = DragDetector.shared

  private init() {}

  func start() {
    detector.delegate = self
    detector.startMonitoring()
  }

  func stop() {
    detector.stopMonitoring()
  }

  // MARK: - DragDetectorDelegate

  func didDragToEdge(_ edge: WindowAction) {
    // Show overlay on the screen where the mouse is
    // Currently DragDetector logic implies screen checking,
    // but we need to pass the screen to the overlay.

    // For now, let's find the screen containing the mouse again or update DragDetector to pass it.
    // Or simply use:
    guard
      let screen = NSScreen.screens.first(where: {
        NSMouseInRect(NSEvent.mouseLocation, $0.frame, false)
      })
    else { return }

    DispatchQueue.main.async {
      self.overlayWindow.show(for: edge, on: screen)
    }
  }

  func didEndDrag(at edge: WindowAction) {
    DispatchQueue.main.async {
      self.overlayWindow.hide()
      WindowManager.shared.moveFocusedWindow(to: edge)
    }
  }

  func didExitEdge() {
    DispatchQueue.main.async {
      self.overlayWindow.hide()
    }
  }
}
