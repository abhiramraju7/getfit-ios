import CryptoKit
import Foundation

@MainActor
final class AuthManager: ObservableObject {
    @Published private(set) var currentUser: AppUser?
    @Published var authError: String?

    private let database: DatabaseManager
    private let activeUserKey = "getfit-active-user-id"

    init(database: DatabaseManager = .shared) {
        self.database = database
        restoreSession()
    }

    func signUp(name: String, email: String, password: String) {
        let normalizedEmail = cleanEmail(email)
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedName.isEmpty else {
            authError = "Add your name to create a profile."
            return
        }
        guard isValidEmail(normalizedEmail) else {
            authError = "Enter a valid email."
            return
        }
        guard password.count >= 6 else {
            authError = "Use at least 6 characters for your password."
            return
        }

        var users = database.loadUsers()
        guard !users.contains(where: { cleanEmail($0.email) == normalizedEmail }) else {
            authError = "That email already has a GetFit account."
            return
        }

        let salt = UUID().uuidString
        let user = AppUser(
            id: UUID().uuidString,
            name: trimmedName,
            email: normalizedEmail,
            passwordSalt: salt,
            passwordHash: hash(password: password, salt: salt),
            createdAt: Date(),
            lastLoginAt: Date()
        )

        users.append(user)
        database.saveUsers(users)
        database.saveDatabase(UserDatabase(), for: user.id)
        setActiveUser(user)
    }

    func logIn(email: String, password: String) {
        let normalizedEmail = cleanEmail(email)
        var users = database.loadUsers()

        guard let index = users.firstIndex(where: { cleanEmail($0.email) == normalizedEmail }) else {
            authError = "No account found for that email."
            return
        }

        let user = users[index]
        guard user.passwordHash == hash(password: password, salt: user.passwordSalt) else {
            authError = "Password does not match."
            return
        }

        users[index].lastLoginAt = Date()
        database.saveUsers(users)
        setActiveUser(users[index])
    }

    func updateName(_ name: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty, var user = currentUser else { return }

        var users = database.loadUsers()
        guard let index = users.firstIndex(where: { $0.id == user.id }) else { return }
        user.name = trimmedName
        users[index] = user
        database.saveUsers(users)
        currentUser = user
    }

    func signOut() {
        currentUser = nil
        authError = nil
        UserDefaults.standard.removeObject(forKey: activeUserKey)
    }

    private func restoreSession() {
        guard let userID = UserDefaults.standard.string(forKey: activeUserKey),
              let user = database.loadUsers().first(where: { $0.id == userID }) else {
            return
        }
        currentUser = user
    }

    private func setActiveUser(_ user: AppUser) {
        authError = nil
        currentUser = user
        UserDefaults.standard.set(user.id, forKey: activeUserKey)
    }

    private func cleanEmail(_ email: String) -> String {
        email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private func isValidEmail(_ email: String) -> Bool {
        email.contains("@") && email.contains(".")
    }

    private func hash(password: String, salt: String) -> String {
        let input = "\(salt):\(password)"
        let digest = SHA256.hash(data: Data(input.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}
