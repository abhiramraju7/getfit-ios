import SwiftUI

struct GymToksView: View {
    @State private var selectedCategory: GymTokCategory = .form

    private var topics: [GymTokTopic] {
        GymTokTopic.all.filter { $0.category == selectedCategory }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(GymTokCategory.allCases) { category in
                            Text(category.title).tag(category)
                        }
                    }
                    .pickerStyle(.segmented)

                    GymTokHero(category: selectedCategory)

                    LazyVStack(spacing: 12) {
                        ForEach(topics) { topic in
                            GymTokCard(topic: topic)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("GymToks")
            .background(Color(.systemGroupedBackground))
        }
    }
}

private enum GymTokCategory: String, CaseIterable, Identifiable {
    case form
    case diet
    case recovery

    var id: String { rawValue }

    var title: String {
        switch self {
        case .form: "Form"
        case .diet: "Diet"
        case .recovery: "Recovery"
        }
    }

    var icon: String {
        switch self {
        case .form: "figure.strengthtraining.traditional"
        case .diet: "fork.knife"
        case .recovery: "bed.double.fill"
        }
    }
}

private struct GymTokTopic: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let query: String
    let category: GymTokCategory
    let tags: [String]

    static let all: [GymTokTopic] = [
        GymTokTopic(title: "Bench Press Form", subtitle: "Bar path, shoulder position, setup", query: "bench press form short", category: .form, tags: ["Chest", "Press"]),
        GymTokTopic(title: "Pull-Up Form", subtitle: "Scap control, lats, full range", query: "pull up form lats short", category: .form, tags: ["Back", "Lats"]),
        GymTokTopic(title: "Squat Depth", subtitle: "Bracing, knees, depth checks", query: "squat form depth short", category: .form, tags: ["Legs", "Squat"]),
        GymTokTopic(title: "RDL Hinge", subtitle: "Hip hinge and hamstring loading", query: "romanian deadlift form short", category: .form, tags: ["Hinge", "Hamstrings"]),
        GymTokTopic(title: "Lateral Raises", subtitle: "Delt bias without trap takeover", query: "lateral raise form short", category: .form, tags: ["Shoulders"]),
        GymTokTopic(title: "Triceps Pushdown", subtitle: "Elbows locked, clean finish", query: "tricep pushdown form short", category: .form, tags: ["Arms"]),

        GymTokTopic(title: "High-Protein Meals", subtitle: "Simple meals for hitting protein", query: "high protein meal prep fitness short", category: .diet, tags: ["Protein", "Meals"]),
        GymTokTopic(title: "Cutting Snacks", subtitle: "Lower-calorie swaps that do not feel sad", query: "low calorie high protein snacks fitness short", category: .diet, tags: ["Cut", "Snacks"]),
        GymTokTopic(title: "Bulking Meals", subtitle: "Easy calories without junk overload", query: "lean bulk meal ideas fitness short", category: .diet, tags: ["Bulk", "Calories"]),
        GymTokTopic(title: "Macro Tracking", subtitle: "Weighing, logging, and consistency", query: "how to track macros fitness short", category: .diet, tags: ["Macros"]),

        GymTokTopic(title: "Mobility Warmup", subtitle: "Quick prep before lifting", query: "gym mobility warmup short", category: .recovery, tags: ["Warmup"]),
        GymTokTopic(title: "Shoulder Health", subtitle: "Pressing prep and rotator cuff care", query: "shoulder mobility gym short", category: .recovery, tags: ["Shoulders"]),
        GymTokTopic(title: "Rest Day Walks", subtitle: "Easy recovery without losing momentum", query: "active recovery rest day fitness short", category: .recovery, tags: ["Rest"]),
        GymTokTopic(title: "Stretching After Legs", subtitle: "Quads, hips, hamstrings", query: "post leg day stretches short", category: .recovery, tags: ["Legs"])
    ]
}

private struct GymTokHero: View {
    let category: GymTokCategory

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: category.icon)
                .font(.title.bold())
                .foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(.orange, in: RoundedRectangle(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 5) {
                Text("\(category.title) Shorts")
                    .font(.title2.bold())
                Text("Fast clips for form checks, food ideas, and recovery habits.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }
}

private struct GymTokCard: View {
    let topic: GymTokTopic

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.black)
                    Image(systemName: "play.fill")
                        .font(.title2.bold())
                        .foregroundStyle(.orange)
                }
                .frame(width: 64, height: 88)

                VStack(alignment: .leading, spacing: 6) {
                    Text(topic.title)
                        .font(.headline)
                    Text(topic.subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    FlowLayout(spacing: 6) {
                        ForEach(topic.tags, id: \.self) { tag in
                            Text(tag)
                                .font(.caption2.bold())
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(.orange.opacity(0.14), in: Capsule())
                        }
                    }
                }
                Spacer(minLength: 0)
            }

            HStack(spacing: 10) {
                Link(destination: youtubeURL(for: topic.query)) {
                    Label("YouTube", systemImage: "play.rectangle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)

                Link(destination: instagramURL(for: topic.query)) {
                    Label("Instagram", systemImage: "camera.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
            .font(.caption.bold())
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private func youtubeURL(for query: String) -> URL {
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        return URL(string: "https://www.youtube.com/results?search_query=\(encoded)")!
    }

    private func instagramURL(for query: String) -> URL {
        let tag = query
            .lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
            .joined()
        return URL(string: "https://www.instagram.com/explore/tags/\(tag)/")!
    }
}
