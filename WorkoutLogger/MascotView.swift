import SwiftUI

enum MascotKind: String, Identifiable {
    case starterChicken
    case egoElephant
    case egoGorilla
    case strengthGorilla
    case hypertrophyGorilla
    case coachGorilla
    case angryGorilla
    case championGorilla
    case chicken
    case locked

    var id: String { rawValue }
}

struct MascotView: View {
    let kind: MascotKind
    let size: CGFloat

    var body: some View {
        ZStack {
            switch kind {
            case .starterChicken:
                ChickenMascot(size: size, mood: .starter)
            case .egoElephant:
                ElephantMascot(size: size)
            case .egoGorilla:
                GorillaMascot(size: size, mood: .ego)
            case .strengthGorilla:
                GorillaMascot(size: size, mood: .strength)
            case .hypertrophyGorilla:
                GorillaMascot(size: size, mood: .hypertrophy)
            case .coachGorilla:
                GorillaMascot(size: size, mood: .coach)
            case .angryGorilla:
                GorillaMascot(size: size, mood: .angry)
            case .championGorilla:
                GorillaMascot(size: size, mood: .champion)
            case .chicken:
                ChickenMascot(size: size)
            case .locked:
                LockedMascot(size: size)
            }
        }
        .frame(width: size, height: size)
    }
}

private struct ElephantMascot: View {
    let size: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .fill(.blue.opacity(0.16))
                .frame(width: size * 0.98, height: size * 0.98)
            Circle()
                .fill(.gray.opacity(0.82))
                .frame(width: size * 0.66, height: size * 0.58)
                .offset(y: -size * 0.02)
            Circle()
                .fill(.gray.opacity(0.78))
                .frame(width: size * 0.32, height: size * 0.42)
                .offset(x: -size * 0.31, y: -size * 0.02)
            Circle()
                .fill(.gray.opacity(0.78))
                .frame(width: size * 0.32, height: size * 0.42)
                .offset(x: size * 0.31, y: -size * 0.02)
            Capsule()
                .fill(.gray.opacity(0.88))
                .frame(width: size * 0.18, height: size * 0.42)
                .offset(y: size * 0.23)
            Circle()
                .fill(.black.opacity(0.78))
                .frame(width: size * 0.06, height: size * 0.06)
                .offset(x: -size * 0.12, y: -size * 0.11)
            Circle()
                .fill(.black.opacity(0.78))
                .frame(width: size * 0.06, height: size * 0.06)
                .offset(x: size * 0.12, y: -size * 0.11)
            Image(systemName: "sparkles")
                .font(.system(size: size * 0.21, weight: .black))
                .foregroundStyle(.yellow)
                .offset(x: -size * 0.32, y: -size * 0.38)
            Image(systemName: "arrow.up.forward")
                .font(.system(size: size * 0.17, weight: .heavy))
                .foregroundStyle(.white)
                .padding(size * 0.06)
                .background(.orange, in: Circle())
                .offset(x: size * 0.31, y: size * 0.33)
        }
    }
}

private enum GorillaMood {
    case ego
    case strength
    case hypertrophy
    case coach
    case angry
    case champion
}

private struct GorillaMascot: View {
    let size: CGFloat
    let mood: GorillaMood

    var body: some View {
        ZStack {
            Circle()
                .fill(bodyColor.opacity(0.18))
                .frame(width: size * 0.98, height: size * 0.98)
            Circle()
                .fill(bodyColor)
                .frame(width: torsoWidth, height: torsoHeight)
                .offset(y: size * 0.10)
            armPair
            Circle()
                .fill(bodyColor)
                .frame(width: size * 0.27, height: size * 0.27)
                .offset(x: -size * 0.28, y: -size * 0.20)
            Circle()
                .fill(bodyColor)
                .frame(width: size * 0.27, height: size * 0.27)
                .offset(x: size * 0.28, y: -size * 0.20)
            Circle()
                .fill(bodyColor)
                .frame(width: size * 0.62, height: size * 0.58)
                .offset(y: -size * 0.10)
            RoundedRectangle(cornerRadius: size * 0.15)
                .fill(.white.opacity(0.82))
                .frame(width: size * 0.36, height: size * 0.26)
                .offset(y: size * 0.03)
            Circle()
                .fill(.black.opacity(0.75))
                .frame(width: size * 0.07, height: size * 0.07)
                .offset(x: -size * 0.12, y: -size * 0.13)
            Circle()
                .fill(.black.opacity(0.75))
                .frame(width: size * 0.07, height: size * 0.07)
                .offset(x: size * 0.12, y: -size * 0.13)
            Capsule()
                .fill(.black.opacity(0.78))
                .frame(width: size * 0.12, height: size * 0.06)
                .offset(y: -size * 0.01)
            mouth
            if mood == .champion {
                Image(systemName: "crown.fill")
                    .font(.system(size: size * 0.22, weight: .bold))
                    .foregroundStyle(.yellow)
                    .offset(y: -size * 0.43)
            }
            if mood == .coach {
                Image(systemName: "whistle.fill")
                    .font(.system(size: size * 0.18, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(size * 0.07)
                    .background(.black.opacity(0.72), in: Circle())
                    .offset(x: size * 0.34, y: size * 0.22)
            }
            if mood == .ego {
                Image(systemName: "sparkles")
                    .font(.system(size: size * 0.22, weight: .bold))
                    .foregroundStyle(.yellow)
                    .offset(x: -size * 0.28, y: -size * 0.37)
            }
            if mood == .strength {
                Image(systemName: "dumbbell.fill")
                    .font(.system(size: size * 0.18, weight: .heavy))
                    .foregroundStyle(.white)
                    .padding(size * 0.06)
                    .background(.black.opacity(0.70), in: Capsule())
                    .offset(y: size * 0.37)
            }
            if mood == .hypertrophy {
                Image(systemName: "bolt.heart.fill")
                    .font(.system(size: size * 0.18, weight: .bold))
                    .foregroundStyle(.pink)
                    .offset(x: size * 0.28, y: -size * 0.36)
            }
            if mood == .angry {
                angryBrows
            }
        }
    }

    private var bodyColor: Color {
        switch mood {
        case .ego: .brown.opacity(0.86)
        case .strength: .gray.opacity(0.92)
        case .hypertrophy: .orange.opacity(0.88)
        case .coach: .red.opacity(0.78)
        case .angry: .red
        case .champion: .orange
        }
    }

    private var torsoWidth: CGFloat {
        switch mood {
        case .strength: size * 0.80
        case .hypertrophy, .ego: size * 0.76
        default: size * 0.72
        }
    }

    private var torsoHeight: CGFloat {
        switch mood {
        case .strength: size * 0.70
        case .hypertrophy: size * 0.68
        default: size * 0.64
        }
    }

    private var armPair: some View {
        ZStack {
            Capsule()
                .fill(bodyColor)
                .frame(width: size * 0.20, height: size * 0.52)
                .rotationEffect(.degrees(mood == .strength ? -28 : -16))
                .offset(x: -size * 0.42, y: size * 0.07)
            Capsule()
                .fill(bodyColor)
                .frame(width: size * 0.20, height: size * 0.52)
                .rotationEffect(.degrees(mood == .strength ? 28 : 16))
                .offset(x: size * 0.42, y: size * 0.07)
        }
    }

    private var mouth: some View {
        Group {
            if mood == .angry {
                Capsule()
                    .fill(.black.opacity(0.82))
                    .frame(width: size * 0.18, height: size * 0.035)
                    .rotationEffect(.degrees(180))
                    .offset(y: size * 0.12)
            } else {
                Capsule()
                    .stroke(.black.opacity(0.72), lineWidth: max(size * 0.018, 1.5))
                    .frame(width: size * 0.20, height: size * 0.09)
                    .offset(y: size * 0.10)
            }
        }
    }

    private var angryBrows: some View {
        ZStack {
            Capsule()
                .fill(.black.opacity(0.75))
                .frame(width: size * 0.16, height: size * 0.035)
                .rotationEffect(.degrees(22))
                .offset(x: -size * 0.12, y: -size * 0.21)
            Capsule()
                .fill(.black.opacity(0.75))
                .frame(width: size * 0.16, height: size * 0.035)
                .rotationEffect(.degrees(-22))
                .offset(x: size * 0.12, y: -size * 0.21)
        }
    }
}

private enum ChickenMood {
    case starter
    case alarm
}

private struct ChickenMascot: View {
    let size: CGFloat
    var mood: ChickenMood = .alarm

    var body: some View {
        ZStack {
            Circle()
                .fill(.yellow.opacity(0.18))
                .frame(width: size * 0.96, height: size * 0.96)
            Circle()
                .fill(.yellow)
                .frame(width: mood == .starter ? size * 0.68 : size * 0.58, height: mood == .starter ? size * 0.58 : size * 0.58)
                .offset(y: size * 0.08)
            Circle()
                .fill(.yellow)
                .frame(width: size * 0.42, height: size * 0.42)
                .offset(y: -size * 0.18)
            comb
            Path { path in
                path.move(to: CGPoint(x: size * 0.57, y: size * 0.47))
                path.addLine(to: CGPoint(x: size * 0.74, y: size * 0.52))
                path.addLine(to: CGPoint(x: size * 0.57, y: size * 0.59))
                path.closeSubpath()
            }
            .fill(.orange)
            Circle()
                .fill(.black)
                .frame(width: size * 0.055, height: size * 0.055)
                .offset(x: size * 0.06, y: -size * 0.20)
            Image(systemName: "exclamationmark")
                .font(.system(size: size * 0.22, weight: .black))
                .foregroundStyle(.red)
                .offset(x: -size * 0.18, y: -size * 0.38)
                .opacity(mood == .alarm ? 1 : 0)
        }
    }

    private var comb: some View {
        HStack(spacing: -size * 0.02) {
            Circle().fill(.red).frame(width: size * 0.09, height: size * 0.12)
            Circle().fill(.red).frame(width: size * 0.10, height: size * 0.14)
            Circle().fill(.red).frame(width: size * 0.09, height: size * 0.12)
        }
        .offset(x: -size * 0.03, y: -size * 0.42)
    }
}

private struct LockedMascot: View {
    let size: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .fill(.secondary.opacity(0.16))
                .frame(width: size * 0.86, height: size * 0.86)
            Image(systemName: "lock.fill")
                .font(.system(size: size * 0.34, weight: .bold))
                .foregroundStyle(.secondary)
        }
    }
}
