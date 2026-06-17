import PhotosUI
import SwiftUI
import UIKit

struct ProgressDashboardView: View {
    @EnvironmentObject private var store: WorkoutStore
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var showingCamera = false
    @State private var photoCaption = ""

    private var completedExercises: [Exercise] {
        store.exercises.filter { !store.prPoints(for: $0.id).isEmpty }
    }

    private var topPRExercises: [Exercise] {
        Array(completedExercises.prefix(3))
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ProgressHero(streak: store.loggedDayStreak(), workouts: store.workouts.count, photos: store.progressPhotos.count)
                }
                .listRowInsets(EdgeInsets(top: 10, leading: 14, bottom: 10, trailing: 14))
                .listRowBackground(Color.clear)

                Section("This Week") {
                    WeeklyActivityView(workouts: store.workouts, macros: store.macroEntries)
                        .padding(.vertical, 6)
                }

                if !topPRExercises.isEmpty {
                    Section("PR Highlights") {
                        ForEach(topPRExercises) { exercise in
                            if let pr = store.bestPR(for: exercise.id) {
                                NavigationLink(value: exercise) {
                                    PRHighlightRow(exercise: exercise, pr: pr)
                                }
                            }
                        }
                    }
                }

                Section("PR Graphs") {
                    if completedExercises.isEmpty {
                        Text("Complete a workout to start tracking PRs.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(completedExercises) { exercise in
                            NavigationLink(value: exercise) {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(exercise.name)
                                        .font(.headline)
                                    if let pr = store.bestPR(for: exercise.id) {
                                        Text("Best: \(pr.weight.formatted(.number.precision(.fractionLength(0)))) \(pr.unit.label) x \(pr.reps)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }
                }

                Section("Progress Photos") {
                    TextField("Caption", text: $photoCaption)
                    HStack {
                        PhotosPicker(selection: $selectedPhoto, matching: .images) {
                            Label("Library", systemImage: "photo.on.rectangle")
                        }
                        .buttonStyle(.bordered)

                        Button {
                            showingCamera = true
                        } label: {
                            Label("Camera", systemImage: "camera")
                        }
                        .buttonStyle(.bordered)
                        .disabled(!UIImagePickerController.isSourceTypeAvailable(.camera))
                    }

                    if store.progressPhotos.isEmpty {
                        Text("Add photos to compare physique changes over time.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(store.progressPhotos) { photo in
                            ProgressPhotoRow(photo: photo)
                        }
                        .onDelete(perform: store.deleteProgressPhotos)
                    }
                }
            }
            .navigationTitle("Progress")
            .navigationDestination(for: Exercise.self) { exercise in
                PRDetailView(exercise: exercise)
            }
            .onChange(of: selectedPhoto) { _, newItem in
                Task { await importPhoto(newItem) }
            }
            .sheet(isPresented: $showingCamera) {
                CameraPicker { image in
                    save(image)
                }
            }
        }
    }

    private func importPhoto(_ item: PhotosPickerItem?) async {
        guard let data = try? await item?.loadTransferable(type: Data.self),
              let image = UIImage(data: data) else { return }
        save(image)
        selectedPhoto = nil
    }

    private func save(_ image: UIImage) {
        guard let data = image.jpegData(compressionQuality: 0.75) else { return }
        store.saveProgressPhoto(ProgressPhoto(caption: photoCaption.trimmingCharacters(in: .whitespacesAndNewlines), imageData: data))
        photoCaption = ""
    }
}

private struct ProgressHero: View {
    let streak: Int
    let workouts: Int
    let photos: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Progress stack")
                        .font(.largeTitle.bold())
                    Text("Your proof is getting harder to ignore.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chart.line.uptrend.xyaxis.circle.fill")
                    .font(.system(size: 38, weight: .bold))
                    .foregroundStyle(.orange)
            }

            HStack(spacing: 10) {
                HeroMetric(title: "Streak", value: "\(streak)", suffix: "days", color: .orange)
                HeroMetric(title: "Workouts", value: "\(workouts)", suffix: "done", color: .blue)
                HeroMetric(title: "Photos", value: "\(photos)", suffix: "logged", color: .pink)
            }
        }
        .padding(18)
        .background(
            LinearGradient(colors: [Color.blue.opacity(0.14), Color.orange.opacity(0.16)], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 8)
        )
    }
}

private struct HeroMetric: View {
    let title: String
    let value: String
    let suffix: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value)
                    .font(.title3.bold())
                    .monospacedDigit()
                Text(suffix)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct WeeklyActivityView: View {
    let workouts: [WorkoutSession]
    let macros: [MacroEntry]

    private var days: [Date] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: -6 + $0, to: today) }
    }

    var body: some View {
        HStack(spacing: 8) {
            ForEach(days, id: \.self) { day in
                VStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(isLogged(day) ? Color.orange : Color.secondary.opacity(0.16))
                        .frame(height: isWorkout(day) ? 48 : (isLogged(day) ? 34 : 20))
                    Text(day.formatted(.dateTime.weekday(.narrow)))
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(height: 78)
    }

    private func isWorkout(_ day: Date) -> Bool {
        workouts.contains { Calendar.current.isDate($0.date, inSameDayAs: day) }
    }

    private func isLogged(_ day: Date) -> Bool {
        isWorkout(day) || macros.contains { Calendar.current.isDate($0.date, inSameDayAs: day) }
    }
}

private struct PRHighlightRow: View {
    let exercise: Exercise
    let pr: PRPoint

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "sparkles")
                .font(.title3.bold())
                .foregroundStyle(.yellow)
                .frame(width: 38, height: 38)
                .background(.yellow.opacity(0.16), in: RoundedRectangle(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 4) {
                Text(exercise.name)
                    .font(.headline)
                Text("\(pr.weight.formatted(.number.precision(.fractionLength(0)))) \(pr.unit.label) x \(pr.reps) • \(Int(pr.volume.rounded())) lb-vol")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

private struct PRDetailView: View {
    @EnvironmentObject private var store: WorkoutStore
    let exercise: Exercise

    private var points: [PRPoint] {
        store.prPoints(for: exercise.id)
    }

    var body: some View {
        List {
            Section {
                PRGraph(points: points)
                    .frame(height: 180)
                    .padding(.vertical, 8)
                if let best = store.bestPR(for: exercise.id) {
                    LabeledContent("Best set", value: "\(best.weight.formatted(.number.precision(.fractionLength(0)))) \(best.unit.label) x \(best.reps)")
                    LabeledContent("Best volume", value: "\(Int(best.volume.rounded())) lb-vol")
                }
            }

            Section("Completed Sets") {
                ForEach(points.reversed()) { point in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(point.date.formatted(date: .abbreviated, time: .omitted))
                            .font(.headline)
                        Text("\(point.weight.formatted(.number.precision(.fractionLength(0)))) \(point.unit.label) x \(point.reps) • \(Int(point.volume.rounded())) lb-vol")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 3)
                }
            }
        }
        .navigationTitle(exercise.name)
    }
}

private struct PRGraph: View {
    let points: [PRPoint]

    var body: some View {
        GeometryReader { proxy in
            let values = points.map(\.volume)
            let maxValue = max(values.max() ?? 1, 1)
            let minValue = min(values.min() ?? 0, maxValue)
            let span = max(maxValue - minValue, 1)

            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(.orange.opacity(0.08))
                Path { path in
                    for index in points.indices {
                        let x = CGFloat(index) / CGFloat(max(points.count - 1, 1)) * proxy.size.width
                        let normalized = (points[index].volume - minValue) / span
                        let y = proxy.size.height - CGFloat(normalized) * proxy.size.height
                        if index == points.startIndex {
                            path.move(to: CGPoint(x: x, y: y))
                        } else {
                            path.addLine(to: CGPoint(x: x, y: y))
                        }
                    }
                }
                .stroke(.orange, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))

                ForEach(Array(points.enumerated()), id: \.element.id) { index, point in
                    let x = CGFloat(index) / CGFloat(max(points.count - 1, 1)) * proxy.size.width
                    let normalized = (point.volume - minValue) / span
                    let y = proxy.size.height - CGFloat(normalized) * proxy.size.height
                    Circle()
                        .fill(.orange)
                        .frame(width: 8, height: 8)
                        .position(x: x, y: y)
                }
            }
        }
    }
}

private struct ProgressPhotoRow: View {
    let photo: ProgressPhoto

    var body: some View {
        HStack(spacing: 12) {
            if let image = UIImage(data: photo.imageData) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 72, height: 72)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(photo.caption.isEmpty ? "Progress photo" : photo.caption)
                    .font(.headline)
                Text(photo.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

private struct CameraPicker: UIViewControllerRepresentable {
    let onImage: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onImage: onImage, dismiss: dismiss)
    }

    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let onImage: (UIImage) -> Void
        let dismiss: DismissAction

        init(onImage: @escaping (UIImage) -> Void, dismiss: DismissAction) {
            self.onImage = onImage
            self.dismiss = dismiss
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage {
                onImage(image)
            }
            dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            dismiss()
        }
    }
}
