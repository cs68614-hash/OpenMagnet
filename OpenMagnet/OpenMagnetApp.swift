import SwiftUI

@main
struct OpenMagnetApp: App {
  @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

  var body: some Scene {
    MenuBarExtra("OpenMagnet", systemImage: "rectangle.grid.2x2") {

      Group {
        Button("Maximize") { WindowManager.shared.moveFocusedWindow(to: .maximize) }
          .keyboardShortcut(.return, modifiers: [.control, .option])
        Button("Center") { WindowManager.shared.moveFocusedWindow(to: .center) }
          .keyboardShortcut("c", modifiers: [.control, .option])
      }

      Divider()

      Group {
        Button("Left Half") { WindowManager.shared.moveFocusedWindow(to: .leftHalf) }
          .keyboardShortcut(.leftArrow, modifiers: [.control, .option])
        Button("Right Half") { WindowManager.shared.moveFocusedWindow(to: .rightHalf) }
          .keyboardShortcut(.rightArrow, modifiers: [.control, .option])
        Button("Top Half") { WindowManager.shared.moveFocusedWindow(to: .topHalf) }
          .keyboardShortcut(.upArrow, modifiers: [.control, .option])
        Button("Bottom Half") { WindowManager.shared.moveFocusedWindow(to: .bottomHalf) }
          .keyboardShortcut(.downArrow, modifiers: [.control, .option])
      }

      Divider()

      Group {
        Button("Left Third") { WindowManager.shared.moveFocusedWindow(to: .leftThird) }
          .keyboardShortcut("d", modifiers: [.control, .option])
        Button("Center Third") { WindowManager.shared.moveFocusedWindow(to: .centerThird) }
          .keyboardShortcut("f", modifiers: [.control, .option])
        Button("Right Third") { WindowManager.shared.moveFocusedWindow(to: .rightThird) }
          .keyboardShortcut("g", modifiers: [.control, .option])
        Button("Left Two Thirds") { WindowManager.shared.moveFocusedWindow(to: .leftTwoThirds) }
          .keyboardShortcut("e", modifiers: [.control, .option])
        Button("Right Two Thirds") { WindowManager.shared.moveFocusedWindow(to: .rightTwoThirds) }
          .keyboardShortcut("t", modifiers: [.control, .option])
      }

      Divider()

      Group {
        Button("Top Left Quarter") { WindowManager.shared.moveFocusedWindow(to: .topLeftQuarter) }
          .keyboardShortcut("u", modifiers: [.control, .option])
        Button("Top Right Quarter") { WindowManager.shared.moveFocusedWindow(to: .topRightQuarter) }
          .keyboardShortcut("i", modifiers: [.control, .option])
        Button("Bottom Left Quarter") {
          WindowManager.shared.moveFocusedWindow(to: .bottomLeftQuarter)
        }
        .keyboardShortcut("j", modifiers: [.control, .option])
        Button("Bottom Right Quarter") {
          WindowManager.shared.moveFocusedWindow(to: .bottomRightQuarter)
        }
        .keyboardShortcut("k", modifiers: [.control, .option])
      }

      Divider()

      Button("Quit") {
        NSApplication.shared.terminate(nil)
      }
      .keyboardShortcut("q")
    }

    Settings {
      SettingsView()
    }
  }
}
