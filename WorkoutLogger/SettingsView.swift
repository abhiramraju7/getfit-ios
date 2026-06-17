import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var auth: AuthManager
    @AppStorage("use-dark-mode") private var useDarkMode = false

    var body: some View {
        NavigationStack {
            List {
                Section("Appearance") {
                    Toggle(isOn: $useDarkMode) {
                        Label("Dark Mode", systemImage: useDarkMode ? "moon.fill" : "sun.max.fill")
                    }
                }

                Section("Account") {
                    if let user = auth.currentUser {
                        Label(user.email, systemImage: "person.crop.circle.fill")
                            .foregroundStyle(.secondary)
                    }

                    Button(role: .destructive) {
                        auth.signOut()
                    } label: {
                        Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}
