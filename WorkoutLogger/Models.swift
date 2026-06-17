import Foundation
import SwiftUI

enum WeightUnit: String, Codable, CaseIterable, Identifiable {
    case lbs
    case kg

    var id: String { rawValue }
    var label: String { rawValue.uppercased() }
}

enum SideMode: String, Codable, CaseIterable, Identifiable {
    case bilateral
    case left
    case right

    var id: String { rawValue }

    var label: String {
        switch self {
        case .bilateral: "Both"
        case .left: "Left"
        case .right: "Right"
        }
    }
}

enum MuscleGroup: String, Codable, CaseIterable, Identifiable {
    case chest, shoulders, biceps, triceps, forearms
    case abs, upperBack, lats, traps, lowerBack
    case glutes, quads, hamstrings, calves

    var id: String { rawValue }

    var name: String {
        switch self {
        case .upperBack: "Upper Back"
        case .lowerBack: "Lower Back"
        case .traps: "Traps"
        default: rawValue.prefix(1).uppercased() + rawValue.dropFirst()
        }
    }

    var color: Color {
        switch self {
        case .chest: .red
        case .shoulders: .orange
        case .biceps: .mint
        case .triceps: .cyan
        case .forearms: .teal
        case .abs: .yellow
        case .upperBack: .indigo
        case .lats: .blue
        case .traps: .purple
        case .lowerBack: .purple
        case .glutes: .pink
        case .quads: .green
        case .hamstrings: .brown
        case .calves: .gray
        }
    }
}

struct Exercise: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let category: String
    let equipment: String
    let isUnilateralFriendly: Bool
    let primaryMuscles: [MuscleGroup]
    let secondaryMuscles: [MuscleGroup]
    let formCues: [String]
    let details: String
    let videoQueries: [String]
}

struct LoggedSet: Identifiable, Codable, Hashable {
    var id = UUID()
    var weight: Double
    var reps: Int
    var unit: WeightUnit
    var side: SideMode = .bilateral
    var isDropSet = false

    init(id: UUID = UUID(), weight: Double, reps: Int, unit: WeightUnit, side: SideMode = .bilateral, isDropSet: Bool = false) {
        self.id = id
        self.weight = weight
        self.reps = reps
        self.unit = unit
        self.side = side
        self.isDropSet = isDropSet
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        weight = try container.decode(Double.self, forKey: .weight)
        reps = try container.decode(Int.self, forKey: .reps)
        unit = try container.decode(WeightUnit.self, forKey: .unit)
        side = try container.decodeIfPresent(SideMode.self, forKey: .side) ?? .bilateral
        isDropSet = try container.decodeIfPresent(Bool.self, forKey: .isDropSet) ?? false
    }

    var estimatedVolumeInPounds: Double {
        let pounds = unit == .lbs ? weight : weight * 2.20462
        let sideMultiplier = side == .bilateral ? 1.0 : 0.5
        return pounds * Double(reps) * sideMultiplier
    }

    var displayWeight: String {
        weight.formatted(.number.precision(.fractionLength(weight.truncatingRemainder(dividingBy: 1) == 0 ? 0 : 1)))
    }
}

struct WorkoutEntry: Identifiable, Codable, Hashable {
    var id = UUID()
    var exerciseID: String
    var sets: [LoggedSet]
    var isUnilateral = false
    var isCompleted = false

    init(id: UUID = UUID(), exerciseID: String, sets: [LoggedSet], isUnilateral: Bool = false, isCompleted: Bool = false) {
        self.id = id
        self.exerciseID = exerciseID
        self.sets = sets
        self.isUnilateral = isUnilateral
        self.isCompleted = isCompleted
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        exerciseID = try container.decode(String.self, forKey: .exerciseID)
        sets = try container.decode([LoggedSet].self, forKey: .sets)
        isUnilateral = try container.decodeIfPresent(Bool.self, forKey: .isUnilateral) ?? false
        isCompleted = try container.decodeIfPresent(Bool.self, forKey: .isCompleted) ?? false
    }
}

struct WorkoutSession: Identifiable, Codable, Hashable {
    var id = UUID()
    var date = Date()
    var entries: [WorkoutEntry] = []
    var cardioEntries: [CardioEntry] = []
    var isRestDay = false
    var isCompleted = false

    init(id: UUID = UUID(), date: Date = Date(), entries: [WorkoutEntry] = [], cardioEntries: [CardioEntry] = [], isRestDay: Bool = false, isCompleted: Bool = false) {
        self.id = id
        self.date = date
        self.entries = entries
        self.cardioEntries = cardioEntries
        self.isRestDay = isRestDay
        self.isCompleted = isCompleted
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        date = try container.decodeIfPresent(Date.self, forKey: .date) ?? Date()
        entries = try container.decodeIfPresent([WorkoutEntry].self, forKey: .entries) ?? []
        cardioEntries = try container.decodeIfPresent([CardioEntry].self, forKey: .cardioEntries) ?? []
        isRestDay = try container.decodeIfPresent(Bool.self, forKey: .isRestDay) ?? false
        isCompleted = try container.decodeIfPresent(Bool.self, forKey: .isCompleted) ?? false
    }

    var totalSets: Int { entries.reduce(0) { $0 + $1.sets.count } }
    var totalVolume: Double { entries.flatMap(\.sets).reduce(0) { $0 + $1.estimatedVolumeInPounds } }
    var caloriesBurned: Int { cardioEntries.reduce(0) { $0 + $1.caloriesBurned } }
}

struct PreviousPerformance {
    let lastSet: LoggedSet?
    let bestVolume: Double
    let lastWorkoutDate: Date?
}

struct WorkoutSplit: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var focus: String
    var exerciseIDs: [String]
}

struct MacroEntry: Identifiable, Codable, Hashable {
    var id = UUID()
    var date = Date()
    var mealName: String
    var calories: Int
    var protein: Int
    var carbs: Int
    var fat: Int
    var isCheatDay = false
    var isDietDayComplete = false

    init(id: UUID = UUID(), date: Date = Date(), mealName: String, calories: Int, protein: Int, carbs: Int, fat: Int, isCheatDay: Bool = false, isDietDayComplete: Bool = false) {
        self.id = id
        self.date = date
        self.mealName = mealName
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.isCheatDay = isCheatDay
        self.isDietDayComplete = isDietDayComplete
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        date = try container.decodeIfPresent(Date.self, forKey: .date) ?? Date()
        mealName = try container.decode(String.self, forKey: .mealName)
        calories = try container.decode(Int.self, forKey: .calories)
        protein = try container.decode(Int.self, forKey: .protein)
        carbs = try container.decode(Int.self, forKey: .carbs)
        fat = try container.decode(Int.self, forKey: .fat)
        isCheatDay = try container.decodeIfPresent(Bool.self, forKey: .isCheatDay) ?? false
        isDietDayComplete = try container.decodeIfPresent(Bool.self, forKey: .isDietDayComplete) ?? false
    }
}

struct CardioEntry: Identifiable, Codable, Hashable {
    var id = UUID()
    var activity: String
    var minutes: Int
    var caloriesBurned: Int
}

struct MacroGoal: Codable, Hashable {
    var calories: Int = 2200
}

struct PRPoint: Identifiable, Hashable {
    let id = UUID()
    let date: Date
    let weight: Double
    let reps: Int
    let volume: Double
    let unit: WeightUnit
}

struct ProgressPhoto: Identifiable, Codable, Hashable {
    var id = UUID()
    var date = Date()
    var caption: String
    var imageData: Data
}
