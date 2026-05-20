import SwiftUI

struct SettingsView: View {
    @Environment(AuthManager.self) private var authManager
    @AppStorage("appTheme") private var appTheme: AppTheme = .system
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Appearance")) {
                    Picker("Theme", selection: $appTheme) {
                        ForEach(AppTheme.allCases, id: \.self) { theme in
                            Text(theme.rawValue).tag(theme)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                Section(header: Text("Security"), footer: Text("If Face ID is disabled, you must use your PIN (4575) to unlock the app.")) {
                    Toggle(isOn: Bindable(authManager).faceIDEnabled) {
                        Label("Face ID", systemImage: "faceid")
                    }
                    .onChange(of: authManager.faceIDEnabled) { _, newValue in
                        Haptics.play(style: .medium)
                    }
                }
                
                Section {
                    Button(role: .destructive, action: {
                        // Delete all data logic will go here
                        Haptics.notify(type: .warning)
                    }) {
                        Label("Delete All Data", systemImage: "trash")
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}
