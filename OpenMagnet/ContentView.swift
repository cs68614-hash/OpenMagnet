import SwiftUI

struct ContentView: View {
  @StateObject private var accessibilityService = AccessibilityService()

  var body: some View {
    VStack(spacing: 20) {
      Image(systemName: accessibilityService.isTrusted ? "lock.open.fill" : "lock.fill")
        .imageScale(.large)
        .foregroundStyle(accessibilityService.isTrusted ? .green : .red)
        .font(.system(size: 40))

      Text("OpenMagnet")
        .font(.title)
        .bold()

      if accessibilityService.isTrusted {
        Text("Accessibility Permissions Granted")
          .font(.headline)
          .foregroundStyle(.secondary)
      } else {
        Text("Accessibility Permissions Needed")
          .font(.headline)
          .foregroundStyle(.secondary)

        Text("OpenMagnet needs to control your windows to snap them.")
          .multilineTextAlignment(.center)
          .font(.caption)
          .padding(.horizontal)

        Button("Grant Permissions") {
          accessibilityService.promptForPermissions()
        }
        .buttonStyle(.borderedProminent)
      }

      Spacer()

      if accessibilityService.isTrusted {
        HStack {
          Button(action: { WindowManager.shared.moveFocusedWindow(to: .leftHalf) }) {
            Label("Left", systemImage: "arrow.left.to.line")
          }

          Button(action: { WindowManager.shared.moveFocusedWindow(to: .maximize) }) {
            Label("Maximize", systemImage: "arrow.up.left.and.arrow.down.right")
          }

          Button(action: { WindowManager.shared.moveFocusedWindow(to: .rightHalf) }) {
            Label("Right", systemImage: "arrow.right.to.line")
          }
        }
        .padding()
        Text("Clicking these will snap the ACTIVE window (this app).")
          .font(.caption2)
          .foregroundStyle(.secondary)
      }
    }
    .padding()
    .frame(minWidth: 300, minHeight: 250)
    .onAppear {
      accessibilityService.checkPermissions()
    }
  }
}

#Preview {
  ContentView()
}
