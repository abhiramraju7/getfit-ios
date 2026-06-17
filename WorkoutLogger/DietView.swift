import PhotosUI
import SwiftUI
import UIKit

struct DietView: View {
    @EnvironmentObject private var store: WorkoutStore
    @State private var selectedFoodPhoto: PhotosPickerItem?
    @State private var showingFoodCamera = false
    @State private var foodImage: UIImage?
    @State private var aiEstimateNote: String?
    @State private var mealName = ""
    @State private var calories = 0
    @State private var protein = 0
    @State private var carbs = 0
    @State private var fat = 0
    @State private var calorieGoal = 2200

    private var totals: (calories: Int, protein: Int, carbs: Int, fat: Int) {
        store.macroTotals()
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Today") {
                    MacroSummary(
                        totals: totals,
                        goal: store.macroGoal.calories,
                        burned: store.caloriesBurned(),
                        macroStreak: store.macroStreak(),
                        isCheatDay: store.isCheatDay(),
                        isDietComplete: store.isDietDayComplete()
                    )
                }

                Section("Calorie Goal") {
                    MacroNumberField(title: "Goal", value: $calorieGoal, range: 800...6000, suffix: "kcal")
                    Button {
                        store.updateMacroGoal(calories: clamped(calorieGoal, in: 800...6000))
                    } label: {
                        Label("Save Goal", systemImage: "target")
                    }
                }

                Section("Log Food") {
                    TextField("Meal or food name", text: $mealName)
                    MacroNumberField(title: "Calories", value: $calories, range: 0...3000, suffix: "kcal")
                    MacroNumberField(title: "Protein", value: $protein, range: 0...300, suffix: "g")
                    MacroNumberField(title: "Carbs", value: $carbs, range: 0...500, suffix: "g")
                    MacroNumberField(title: "Fat", value: $fat, range: 0...250, suffix: "g")

                    HStack {
                        PhotosPicker(selection: $selectedFoodPhoto, matching: .images) {
                            Label("AI Photo", systemImage: "sparkles")
                        }
                        .buttonStyle(.bordered)

                        Button {
                            showingFoodCamera = true
                        } label: {
                            Label("Camera", systemImage: "camera.fill")
                        }
                        .buttonStyle(.bordered)
                        .disabled(!UIImagePickerController.isSourceTypeAvailable(.camera))
                    }

                    if let foodImage {
                        HStack(spacing: 12) {
                            Image(uiImage: foodImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 68, height: 68)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Photo estimate drafted")
                                    .font(.headline)
                                Text(aiEstimateNote ?? "Review and edit before saving.")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }

                    Button {
                        saveEntry()
                    } label: {
                        Label("Add Macro Entry", systemImage: "plus.circle.fill")
                    }
                    .disabled(mealName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                    Button {
                        markCheatDay()
                    } label: {
                        Label(store.isCheatDay() ? "Cheat Day Logged" : "Mark Today as Cheat Day", systemImage: "birthday.cake.fill")
                    }
                    .disabled(store.isCheatDay())

                    Button {
                        endDietDay()
                    } label: {
                        Label(store.isDietDayComplete() ? "Diet Day Complete" : "End Diet Day", systemImage: "checkmark.seal.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                    .disabled(store.isDietDayComplete())
                }

                Section("Recent") {
                    if store.macroEntries.isEmpty {
                        Text("No macro entries yet")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(store.macroEntries) { entry in
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    Text(entry.mealName)
                                        .font(.headline)
                                    Spacer()
                                    Text(entry.isCheatDay ? "Cheat" : "\(entry.calories) kcal")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.orange)
                                }
                                Text(entry.isCheatDay ? "Diet streak pass" : "P \(entry.protein)g • C \(entry.carbs)g • F \(entry.fat)g")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                        .onDelete(perform: store.deleteMacroEntries)
                    }
                }
            }
            .navigationTitle("Diet")
            .onAppear {
                calorieGoal = store.macroGoal.calories
            }
            .onChange(of: selectedFoodPhoto) { _, item in
                Task { await importFoodPhoto(item) }
            }
            .sheet(isPresented: $showingFoodCamera) {
                FoodCameraPicker { image in
                    applyFoodImage(image)
                }
            }
        }
    }

    private func saveEntry() {
        store.saveMacroEntry(
            MacroEntry(
                date: Date(),
                mealName: mealName.trimmingCharacters(in: .whitespacesAndNewlines),
                calories: clamped(calories, in: 0...3000),
                protein: clamped(protein, in: 0...300),
                carbs: clamped(carbs, in: 0...500),
                fat: clamped(fat, in: 0...250)
            )
        )
        mealName = ""
        calories = 0
        protein = 0
        carbs = 0
        fat = 0
        foodImage = nil
        aiEstimateNote = nil
    }

    private func markCheatDay() {
        store.saveMacroEntry(MacroEntry(mealName: "Cheat Day", calories: 0, protein: 0, carbs: 0, fat: 0, isCheatDay: true))
    }

    private func endDietDay() {
        store.completeDietDay()
    }

    private func importFoodPhoto(_ item: PhotosPickerItem?) async {
        guard let data = try? await item?.loadTransferable(type: Data.self),
              let image = UIImage(data: data) else { return }
        applyFoodImage(image)
        selectedFoodPhoto = nil
    }

    private func applyFoodImage(_ image: UIImage) {
        foodImage = image
        let estimate = FoodPhotoEstimator.estimate(from: image)
        mealName = mealName.isEmpty ? estimate.name : mealName
        calories = estimate.calories
        protein = estimate.protein
        carbs = estimate.carbs
        fat = estimate.fat
        aiEstimateNote = "Local placeholder estimate. Edit macros before saving."
    }

    private func clamped(_ value: Int, in range: ClosedRange<Int>) -> Int {
        min(max(value, range.lowerBound), range.upperBound)
    }
}

private struct MacroSummary: View {
    let totals: (calories: Int, protein: Int, carbs: Int, fat: Int)
    let goal: Int
    let burned: Int
    let macroStreak: Int
    let isCheatDay: Bool
    let isDietComplete: Bool

    private var netCalories: Int {
        totals.calories - burned
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text("Net Calories")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(max(goal - netCalories, 0)) kcal left")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.orange)
                }
                ProgressView(value: Double(min(max(netCalories, 0), goal)), total: Double(max(goal, 1)))
                    .tint(.orange)
                Text("\(totals.calories) eaten - \(burned) burned = \(netCalories) net / \(goal) goal")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 10) {
                Label("\(macroStreak) day macro streak", systemImage: "flame.fill")
                    .foregroundStyle(.orange)
                Spacer()
                if isCheatDay {
                    Label("Cheat day", systemImage: "birthday.cake.fill")
                        .foregroundStyle(.pink)
                } else if isDietComplete {
                    Label("Diet complete", systemImage: "checkmark.seal.fill")
                        .foregroundStyle(.green)
                } else {
                    Label(netCalories <= goal ? "Under goal" : "Over goal", systemImage: netCalories <= goal ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                        .foregroundStyle(netCalories <= goal ? .green : .red)
                }
            }
            .font(.caption.weight(.bold))

        Grid(horizontalSpacing: 12, verticalSpacing: 12) {
            GridRow {
                MacroTile(title: "Calories", value: "\(totals.calories)", suffix: "kcal", color: .orange)
                MacroTile(title: "Protein", value: "\(totals.protein)", suffix: "g", color: .blue)
            }
            GridRow {
                MacroTile(title: "Carbs", value: "\(totals.carbs)", suffix: "g", color: .green)
                MacroTile(title: "Fat", value: "\(totals.fat)", suffix: "g", color: .pink)
            }
        }
        }
        .padding(.vertical, 6)
    }
}

private struct MacroTile: View {
    let title: String
    let value: String
    let suffix: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value)
                    .font(.title2.bold())
                    .monospacedDigit()
                Text(suffix)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct MacroNumberField: View {
    let title: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    let suffix: String

    var body: some View {
        HStack {
            Text(title)
            Spacer()
            TextField("0", value: clampedBinding, format: .number)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .monospacedDigit()
                .frame(minWidth: 72)
            Text(suffix)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .frame(width: suffix == "kcal" ? 34 : 18, alignment: .leading)
        }
    }

    private var clampedBinding: Binding<Int> {
        Binding(
            get: { value },
            set: { value = min(max($0, range.lowerBound), range.upperBound) }
        )
    }
}

private enum FoodPhotoEstimator {
    static func estimate(from image: UIImage) -> (name: String, calories: Int, protein: Int, carbs: Int, fat: Int) {
        let sizeSignal = Int((image.size.width + image.size.height).rounded()) % 4
        switch sizeSignal {
        case 0:
            return ("Photo meal estimate", 550, 35, 55, 18)
        case 1:
            return ("Photo meal estimate", 700, 45, 70, 22)
        case 2:
            return ("Photo meal estimate", 420, 28, 38, 14)
        default:
            return ("Photo meal estimate", 620, 40, 60, 20)
        }
    }
}

private struct FoodCameraPicker: UIViewControllerRepresentable {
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
