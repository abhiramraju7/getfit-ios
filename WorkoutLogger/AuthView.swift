import SwiftUI

struct AuthView: View {
    @EnvironmentObject private var auth: AuthManager
    @State private var isSignUp = true
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("GetFit")
                            .font(.largeTitle.bold())
                        Text(isSignUp ? "Create your training profile." : "Welcome back. Your streak is waiting.")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 30)

                    MascotView(kind: .coachGorilla, size: 130)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)

                    VStack(spacing: 14) {
                        if isSignUp {
                            TextField("Name", text: $name)
                                .textContentType(.name)
                                .textInputAutocapitalization(.words)
                                .authFieldStyle()
                        }

                        TextField("Email", text: $email)
                            .keyboardType(.emailAddress)
                            .textContentType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .authFieldStyle()

                        SecureField("Password", text: $password)
                            .textContentType(isSignUp ? .newPassword : .password)
                            .authFieldStyle()
                    }

                    if let error = auth.authError {
                        Text(error)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.red)
                            .accessibilityLabel("Authentication error: \(error)")
                    }

                    Button(action: submit) {
                        Label(isSignUp ? "Create Account" : "Log In", systemImage: isSignUp ? "person.badge.plus.fill" : "arrow.right.circle.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)

                    Button {
                        auth.authError = nil
                        isSignUp.toggle()
                    } label: {
                        Text(isSignUp ? "Already have an account? Log in" : "Need an account? Sign up")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)

                    VStack(alignment: .leading, spacing: 10) {
                        AuthBenefit(icon: "lock.shield.fill", title: "Private local records", detail: "Workouts, macros, plans, PRs, and photos are saved under your profile.")
                        AuthBenefit(icon: "person.2.fill", title: "Multiple profiles ready", detail: "Each account gets separate progress and streaks on this device.")
                        AuthBenefit(icon: "externaldrive.fill", title: "Database layer", detail: "Records now use a structured app database file instead of loose app-wide defaults.")
                    }
                    .padding(.top, 8)
                }
                .padding(22)
            }
            .background(Color(.systemGroupedBackground))
        }
    }

    private func submit() {
        if isSignUp {
            auth.signUp(name: name, email: email, password: password)
        } else {
            auth.logIn(email: email, password: password)
        }
    }
}

private struct AuthBenefit: View {
    let icon: String
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.orange)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.bold())
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private extension View {
    func authFieldStyle() -> some View {
        self
            .padding(14)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
    }
}
