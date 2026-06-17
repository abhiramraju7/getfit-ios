import SwiftUI

struct ExerciseListView: View {
    @EnvironmentObject private var store: WorkoutStore
    @State private var searchText = ""

    private var filteredExercises: [Exercise] {
        guard !searchText.isEmpty else { return store.exercises }
        return store.exercises.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.category.localizedCaseInsensitiveContains(searchText) ||
            $0.primaryMuscles.map(\.name).joined(separator: " ").localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            List(filteredExercises) { exercise in
                NavigationLink(value: exercise) {
                    ExerciseRow(exercise: exercise)
                }
            }
            .navigationDestination(for: Exercise.self) { exercise in
                ExerciseDetailView(exercise: exercise)
            }
            .searchable(text: $searchText, prompt: "Search exercise or muscle")
            .navigationTitle("Exercises")
        }
    }
}

struct ExerciseRow: View {
    let exercise: Exercise

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: iconName)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.orange)
                .frame(width: 34, height: 34)
                .background(.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 3) {
                Text(exercise.name)
                    .font(.headline)
                Text(exercise.category)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(exercise.equipment)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.orange)
            }
            Spacer()
        }
        .padding(.vertical, 4)
    }

    private var iconName: String {
        switch exercise.category {
        case "Legs", "Posterior Chain": "figure.strengthtraining.functional"
        case "Back": "figure.pullup"
        case "Arms": "dumbbell"
        case "Core": "figure.core.training"
        default: "figure.strengthtraining.traditional"
        }
    }
}

struct ExerciseDetailView: View {
    let exercise: Exercise

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                MuscleDiagramView(primary: Set(exercise.primaryMuscles), secondary: Set(exercise.secondaryMuscles))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)

                VStack(alignment: .leading, spacing: 8) {
                    Text(exercise.details)
                        .font(.body)
                    Label(exercise.isUnilateralFriendly ? "Unilateral tracking recommended" : "Best tracked as a bilateral lift", systemImage: exercise.isUnilateralFriendly ? "rectangle.split.2x1.fill" : "arrow.left.and.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Muscles")
                        .font(.title3.bold())
                    MuscleChips(title: "Primary", muscles: exercise.primaryMuscles)
                    MuscleChips(title: "Assists", muscles: exercise.secondaryMuscles)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Form Cues")
                        .font(.title3.bold())
                    ForEach(exercise.formCues, id: \.self) { cue in
                        Label(cue, systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.primary)
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Reference Videos")
                        .font(.title3.bold())
                    ForEach(exercise.videoQueries, id: \.self) { query in
                        Link(destination: videoURL(for: query)) {
                            Label("Watch \(exercise.name) form", systemImage: "play.rectangle.fill")
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.orange)
                    }
                }
            }
            .padding()
        }
        .navigationTitle(exercise.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func videoURL(for query: String) -> URL {
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        return URL(string: "https://www.youtube.com/results?search_query=\(encoded)")!
    }
}

private struct MuscleChips: View {
    let title: String
    let muscles: [MuscleGroup]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            FlowLayout(alignment: .leading, spacing: 8) {
                ForEach(muscles) { muscle in
                    Text(muscle.name)
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(muscle.color.opacity(0.16), in: Capsule())
                        .foregroundStyle(muscle.color)
                }
            }
        }
    }
}
