import Cocoa
import CoreGraphics

protocol DragDetectorDelegate: AnyObject {
  func didDragToEdge(_ edge: WindowAction)
  func didEndDrag(at edge: WindowAction)
  func didExitEdge()
}

class DragDetector {
  static let shared = DragDetector()
  weak var delegate: DragDetectorDelegate?

  private var eventTap: CFMachPort?
  private var runLoopSource: CFRunLoopSource?

  private var isDragging = false
  private var currentEdge: WindowAction?

  // Sensitivity for edge detection (pixels from edge)
  private let edgeThreshold: CGFloat = 20.0

  private init() {}

  func startMonitoring() {
    guard eventTap == nil else { return }

    let eventMask =
      (1 << CGEventType.leftMouseDragged.rawValue) | (1 << CGEventType.leftMouseUp.rawValue)

    guard
      let tap = CGEvent.tapCreate(
        tap: .cghidEventTap,
        place: .headInsertEventTap,
        options: .defaultTap,
        eventsOfInterest: CGEventMask(eventMask),
        callback: { (proxy, type, event, refcon) -> Unmanaged<CGEvent>? in
          // Pass the event to the Swift handler
          DragDetector.shared.handle(type: type, event: event)
          return Unmanaged.passUnretained(event)
        },
        userInfo: nil
      )
    else {
      print("Failed to create event tap. Check permissions.")
      return
    }

    eventTap = tap
    runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
    CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
    CGEvent.tapEnable(tap: tap, enable: true)

    print("Drag monitoring started.")
  }

  func stopMonitoring() {
    if let runLoopSource = runLoopSource {
      CFRunLoopRemoveSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
    }
    eventTap = nil
    runLoopSource = nil
  }

  private func handle(type: CGEventType, event: CGEvent) {
    if type == .leftMouseDragged {
      isDragging = true
      checkCursorPosition(event.location)
    } else if type == .leftMouseUp {
      if let edge = currentEdge {
        delegate?.didEndDrag(at: edge)
        currentEdge = nil
        delegate?.didExitEdge()  // Hide overlay
      }
      isDragging = false
    }
  }

  private func checkCursorPosition(_ point: CGPoint) {
    guard let screen = NSScreen.screens.first(where: { NSMouseInRect(point, $0.frame, false) })
    else { return }

    // Convert point/rect if necessary? CGEvent location is usually global display coords (top-left origin).
    // NSScreen frame is bottom-left origin.
    // We need to be careful with coordinate spaces.
    // Let's assume standard Global Display Coords for logic, but use screen.frame to get dimensions.
    // Actually, CGEvent location is standard Global (Top-Left 0,0).
    // specificScreenFrame needs to be converted or we just use screens list from CGDisplay.

    // Simple heuristic for main screen (often primary) for MVP, or getting bounds from CGDisplay
    // Let's use `NSScreen.main?.frame` but flip coordinates for comparison if needed.
    // Or better: use `visibleFrame` which accounts for Menu Bar / Dock.

    // For simplicity: Let's assume the user is on the screen where the cursor is.
    // We need to find *that* screen's bounds in global CG coords.

    // Frame of screen in global Cocoa coords
    let screenFrameCocoa = screen.frame
    let primaryScreenHeight = NSScreen.screens.first?.frame.height ?? 0

    // Convert Cocoa Rect to Global CG Rect (Top-Left)
    // Y = PrimaryHeight - (CocoaY + Height)
    let globalY = primaryScreenHeight - (screenFrameCocoa.origin.y + screenFrameCocoa.height)
    let screenRectGlobal = CGRect(
      x: screenFrameCocoa.origin.x,
      y: globalY,
      width: screenFrameCocoa.width,
      height: screenFrameCocoa.height
    )

    var detectedAction: WindowAction?

    // Check Corners first
    if point.y <= screenRectGlobal.minY + edgeThreshold {
      if point.x <= screenRectGlobal.minX + edgeThreshold {
        detectedAction = .topLeftQuarter
      } else if point.x >= screenRectGlobal.maxX - edgeThreshold {
        detectedAction = .topRightQuarter
      } else {
        detectedAction = .maximize  // Top Edge Center
      }
    } else if point.y >= screenRectGlobal.maxY - edgeThreshold {
      if point.x <= screenRectGlobal.minX + edgeThreshold {
        detectedAction = .bottomLeftQuarter
      } else if point.x >= screenRectGlobal.maxX - edgeThreshold {
        detectedAction = .bottomRightQuarter
      } else {
        // Bottom Edge usually center or maybe bottom half
        detectedAction = .bottomHalf
      }
    }
    // Check Sides (not corners)
    else if point.x <= screenRectGlobal.minX + edgeThreshold {
      detectedAction = .leftHalf
    } else if point.x >= screenRectGlobal.maxX - edgeThreshold {
      detectedAction = .rightHalf
    }

    if detectedAction != currentEdge {
      currentEdge = detectedAction
      if let action = detectedAction {
        delegate?.didDragToEdge(action)
      } else {
        delegate?.didExitEdge()
      }
    }
  }
}
