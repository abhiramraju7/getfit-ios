import SwiftUI

struct ContentView: View {
    @AppStorage("use-dark-mode") private var useDarkMode = false

    var body: some View {
        TabView {
            GamifiedHomeView()
                .tabItem { Label("Home", systemImage: "gamecontroller.fill") }

            LogWorkoutView()
                .tabItem { Label("Train", systemImage: "plus.circle.fill") }

            SplitsView()
                .tabItem { Label("Plans", systemImage: "list.bullet.clipboard") }

            ProgressDashboardView()
                .tabItem { Label("Progress", systemImage: "chart.xyaxis.line") }

            GymToksView()
                .tabItem { Label("GymToks", systemImage: "play.rectangle.fill") }

            HistoryView()
                .tabItem { Label("History", systemImage: "clock.arrow.circlepath") }

            ExerciseListView()
                .tabItem { Label("Exercises", systemImage: "figure.strengthtraining.traditional") }

            DietView()
                .tabItem { Label("Diet", systemImage: "fork.knife") }

            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.crop.circle.fill") }

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
        .tint(.orange)
        .preferredColorScheme(useDarkMode ? .dark : .light)
    }
}
