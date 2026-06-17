import SwiftUI

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 42, weight: .semibold))
                .foregroundStyle(.orange)
            Text(title)
                .font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
    }
}

struct ProgressArrow: View {
    let currentVolume: Double
    let previousVolume: Double

    var body: some View {
        let delta = currentVolume - previousVolume
        Label {
            Text(deltaLabel(delta))
        } icon: {
            Image(systemName: iconName(delta))
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(color(delta))
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(color(delta).opacity(0.12), in: Capsule())
    }

    private func iconName(_ delta: Double) -> String {
        if delta > 0 { return "arrow.up.right" }
        if delta < 0 { return "arrow.down.right" }
        return "minus"
    }

    private func color(_ delta: Double) -> Color {
        if delta > 0 { return .green }
        if delta < 0 { return .red }
        return .secondary
    }

    private func deltaLabel(_ delta: Double) -> String {
        if previousVolume == 0 { return "New" }
        let sign = delta > 0 ? "+" : ""
        return "\(sign)\(Int(delta.rounded())) lb-vol"
    }
}
