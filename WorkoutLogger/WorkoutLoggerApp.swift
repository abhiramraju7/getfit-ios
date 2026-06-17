import SwiftUI

@main
struct WorkoutLoggerApp: App {
    @StateObject private var auth = AuthManager()
    @StateObject private var store = WorkoutStore()

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environmentObject(auth)
                .environmentObject(store)
        }
    }
}
