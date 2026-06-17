import Foundation

struct AppUser: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var email: String
    var passwordSalt: String
    var passwordHash: String
    var createdAt: Date
    var lastLoginAt: Date
}

struct UserDatabase: Codable {
    var workouts: [WorkoutSession]
    var macroEntries: [MacroEntry]
    var splits: [WorkoutSplit]
    var macroGoal: MacroGoal
    var progressPhotos: [ProgressPhoto]

    init(
        workouts: [WorkoutSession] = [],
        macroEntries: [MacroEntry] = [],
        splits: [WorkoutSplit] = ExerciseLibrary.splits,
        macroGoal: MacroGoal = MacroGoal(),
        progressPhotos: [ProgressPhoto] = []
    ) {
        self.workouts = workouts
        self.macroEntries = macroEntries
        self.splits = splits
        self.macroGoal = macroGoal
        self.progressPhotos = progressPhotos
    }
}

@MainActor
final class DatabaseManager {
    static let shared = DatabaseManager()

    private let fileManager = FileManager.default
    private let baseURL: URL
    private let usersURL: URL

    init() {
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory
        baseURL = appSupport.appendingPathComponent("GetFitDatabase", isDirectory: true)
        usersURL = baseURL.appendingPathComponent("users.json")
        try? fileManager.createDirectory(at: baseURL, withIntermediateDirectories: true)
    }

    func loadUsers() -> [AppUser] {
        guard let data = try? Data(contentsOf: usersURL) else { return [] }
        return (try? JSONDecoder.getfit.decode([AppUser].self, from: data)) ?? []
    }

    func saveUsers(_ users: [AppUser]) {
        guard let data = try? JSONEncoder.getfit.encode(users) else { return }
        try? data.write(to: usersURL, options: [.atomic])
    }

    func loadDatabase(for userID: String) -> UserDatabase {
        let url = databaseURL(for: userID)
        guard let data = try? Data(contentsOf: url),
              let database = try? JSONDecoder.getfit.decode(UserDatabase.self, from: data) else {
            return UserDatabase()
        }
        return database
    }

    func saveDatabase(_ database: UserDatabase, for userID: String) {
        guard let data = try? JSONEncoder.getfit.encode(database) else { return }
        try? data.write(to: databaseURL(for: userID), options: [.atomic])
    }

    private func databaseURL(for userID: String) -> URL {
        baseURL.appendingPathComponent("user-\(safeFileComponent(userID)).json")
    }

    private func safeFileComponent(_ value: String) -> String {
        value
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .joined(separator: "-")
    }
}

extension JSONEncoder {
    static var getfit: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }
}

extension JSONDecoder {
    static var getfit: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
