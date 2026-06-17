import SwiftUI

struct AppRootView: View {
    @EnvironmentObject private var auth: AuthManager
    @EnvironmentObject private var store: WorkoutStore

    var body: some View {
        Group {
            if let user = auth.currentUser {
                ContentView()
                    .onAppear {
                        store.activateUser(user.id)
                    }
                    .onChange(of: user.id) { _, newUserID in
                        store.activateUser(newUserID)
                    }
            } else {
                AuthView()
                    .onAppear {
                        store.clearActiveUser()
                    }
            }
        }
    }
}
