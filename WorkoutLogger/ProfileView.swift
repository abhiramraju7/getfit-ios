import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var store: WorkoutStore
    @EnvironmentObject private var auth: AuthManager
    @State private var profileName = ""

    private var unlockedCoach: Bool {
        store.workouts.count >= 8 && store.macroStreak() >= 7
    }

    private var activeMascot: MascotKind {
        if unlockedCoach { return .coachGorilla }
        if store.workouts.count >= 5 && store.macroStreak() >= 4 { return .hypertrophyGorilla }
        if store.workouts.count >= 3 && store.macroStreak() >= 2 { return .strengthGorilla }
        if store.workouts.count >= 1 && store.macroStreak() >= 1 { return .egoElephant }
        return .starterChicken
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 16) {
                        MascotView(kind: activeMascot, size: 92)
                        VStack(alignment: .leading, spacing: 8) {
                            TextField("Profile name", text: $profileName)
                                .font(.title2.bold())
                                .textInputAutocapitalization(.words)
                                .onSubmit {
                                    auth.updateName(profileName)
                                }
                            Text(auth.currentUser?.email ?? "Signed in")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 8)
                }

                Section("Progress") {
                    ProfileStatRow(title: "Diet-aware streak", value: "\(store.loggedDayStreak())", icon: "flame.fill", color: .orange)
                    ProfileStatRow(title: "Macro streak", value: "\(store.macroStreak())", icon: "fork.knife", color: .green)
                    ProfileStatRow(title: "Workout streak", value: "\(store.workoutStreak())", icon: "dumbbell.fill", color: .blue)
                    ProfileStatRow(title: "Workouts logged", value: "\(store.workouts.count)", icon: "checkmark.seal.fill", color: .purple)
                    ProfileStatRow(title: "Progress photos", value: "\(store.progressPhotos.count)", icon: "camera.fill", color: .pink)
                }

                Section("Mascot Gates") {
                    ProfileUnlockRow(title: "Chud Chicken", requirement: "Default starter", unlocked: true)
                    ProfileUnlockRow(title: "Egolift Elephant", requirement: "1 workout + 1 macro day", unlocked: store.workouts.count >= 1 && store.macroStreak() >= 1)
                    ProfileUnlockRow(title: "Strength Silverback", requirement: "3 workouts + 2 macro streak", unlocked: store.workouts.count >= 3 && store.macroStreak() >= 2)
                    ProfileUnlockRow(title: "Hypertrophy Hypebeast", requirement: "5 workouts + 4 macro streak", unlocked: store.workouts.count >= 5 && store.macroStreak() >= 4)
                    ProfileUnlockRow(title: "Coach Kong", requirement: "8 workouts + 7 macro streak", unlocked: unlockedCoach)
                }
            }
            .navigationTitle("Profile")
            .onAppear {
                profileName = auth.currentUser?.name ?? "GetFit Athlete"
            }
            .onChange(of: auth.currentUser?.name) { _, newName in
                profileName = newName ?? "GetFit Athlete"
            }
        }
    }
}

private struct ProfileStatRow: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        HStack {
            Label(title, systemImage: icon)
                .foregroundStyle(color)
            Spacer()
            Text(value)
                .font(.headline.bold())
                .monospacedDigit()
        }
    }
}

private struct ProfileUnlockRow: View {
    let title: String
    let requirement: String
    let unlocked: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: unlocked ? "checkmark.seal.fill" : "lock.fill")
                .foregroundStyle(unlocked ? .green : .secondary)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.headline)
                Text(unlocked ? "Unlocked" : requirement)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 3)
    }
}
