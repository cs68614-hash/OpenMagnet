import ServiceManagement
import SwiftUI

struct SettingsView: View {
  @AppStorage("launchAtLogin") private var launchAtLogin = false

  var body: some View {
    Form {
      Section {
        Toggle("Launch at Login", isOn: $launchAtLogin)
          .onChange(of: launchAtLogin) { newValue in
            toggleLaunchAtLogin(enabled: newValue)
          }
      }

      Section("Global Shortcuts") {
        HStack {
          Text("Snap Left")
          Spacer()
          Text("⌃ ⌥ ←")
            .foregroundStyle(.secondary)
        }
        HStack {
          Text("Snap Right")
          Spacer()
          Text("⌃ ⌥ →")
            .foregroundStyle(.secondary)
        }
        HStack {
          Text("Maximize")
          Spacer()
          Text("⌃ ⌥ ⏎")
            .foregroundStyle(.secondary)
        }
      }
    }
    .formStyle(.grouped)
    .frame(width: 350, height: 250)
    .onAppear {
      // Sync state with actual system status
      if SMAppService.mainApp.status == .enabled {
        launchAtLogin = true
      } else {
        launchAtLogin = false
      }
    }
  }

  private func toggleLaunchAtLogin(enabled: Bool) {
    do {
      if enabled {
        if SMAppService.mainApp.status == .enabled { return }
        try SMAppService.mainApp.register()
      } else {
        if SMAppService.mainApp.status == .notRegistered { return }
        try SMAppService.mainApp.unregister()
      }
    } catch {
      print("Failed to toggle launch at login: \(error)")
      // Revert finding if failed
      launchAtLogin = !enabled
    }
  }
}

#Preview {
  SettingsView()
}
