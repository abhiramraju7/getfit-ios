import SwiftUI

struct MuscleDiagramView: View {
    let primary: Set<MuscleGroup>
    let secondary: Set<MuscleGroup>

    private var workedPercentage: Int {
        let worked = primary.union(secondary).intersection(Set(MuscleGroup.mappableGroups)).count
        return Int((Double(worked) / Double(MuscleGroup.mappableGroups.count) * 100).rounded())
    }

    var body: some View {
        VStack(spacing: 12) {
            VStack(spacing: 3) {
                Text("Muscles Worked This Week")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                Text("\(workedPercentage)%")
                    .font(.subheadline.weight(.heavy))
                    .foregroundStyle(.white)
                    .monospacedDigit()
                    .accessibilityLabel("\(workedPercentage) percent of tracked muscles active")
            }
            .frame(maxWidth: .infinity)

            HStack(alignment: .top, spacing: 18) {
                AnatomyMap(title: "Front", side: .front, primary: primary, secondary: secondary)
                AnatomyMap(title: "Back", side: .back, primary: primary, secondary: secondary)
            }
            .frame(maxWidth: .infinity)

            HStack(spacing: 14) {
                LegendDot(color: MuscleMapPalette.primary, label: "Primary")
                LegendDot(color: MuscleMapPalette.assist, label: "Assists")
                LegendDot(color: MuscleMapPalette.inactive, label: "Inactive")
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(MuscleMapPalette.label)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 13)
        .background(MuscleMapPalette.card, in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(MuscleMapPalette.separator, lineWidth: 1))
    }
}

private extension MuscleGroup {
    static let mappableGroups: [MuscleGroup] = [
        .chest, .abs, .shoulders, .biceps, .triceps, .forearms,
        .quads, .hamstrings, .calves, .upperBack, .lats, .traps,
        .lowerBack, .glutes
    ]
}

private enum MuscleMapPalette {
    static let card = Color(red: 0.015, green: 0.015, blue: 0.015)
    static let primary = Color(red: 0.0, green: 1.0, blue: 0.235)
    static let assist = Color(red: 0.06, green: 0.75, blue: 0.23)
    static let inactive = Color(red: 0.20, green: 0.20, blue: 0.20)
    static let inactiveAlt = Color(red: 0.27, green: 0.27, blue: 0.27)
    static let joint = Color(red: 0.13, green: 0.13, blue: 0.13)
    static let separator = Color(red: 0.01, green: 0.01, blue: 0.01)
    static let label = Color(red: 0.63, green: 0.63, blue: 0.63)
}

private enum BodySide {
    case front
    case back
}

private struct AnatomyMap: View {
    let title: String
    let side: BodySide
    let primary: Set<MuscleGroup>
    let secondary: Set<MuscleGroup>

    var body: some View {
        VStack(spacing: 7) {
            Text(title)
                .font(.caption.weight(.bold))
                .foregroundStyle(MuscleMapPalette.label)

            ZStack {
                BodyFrame(side: side)
                    .fill(MuscleMapPalette.inactive.opacity(0.45))
                    .overlay(BodyFrame(side: side).stroke(MuscleMapPalette.separator.opacity(0.75), lineWidth: 0.9))

                ForEach(parts) { part in
                    part.path
                        .fill(color(for: part.group))
                        .overlay(part.path.stroke(MuscleMapPalette.separator.opacity(0.82), lineWidth: 0.9))
                }

                joints
            }
            .frame(width: 126, height: 238)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(accessibilityLabel)
        }
    }

    private var parts: [AnatomyPart] {
        side == .front ? frontParts : backParts
    }

    private var frontParts: [AnatomyPart] {
        [
            AnatomyPart("front-neck-traps", .traps, neckTraps()),
            AnatomyPart("front-left-delt", .shoulders, delt(left: true, y: 43)),
            AnatomyPart("front-right-delt", .shoulders, delt(left: false, y: 43)),
            AnatomyPart("front-left-pec", .chest, pec(left: true)),
            AnatomyPart("front-right-pec", .chest, pec(left: false)),
            AnatomyPart("front-left-oblique", .abs, oblique(left: true)),
            AnatomyPart("front-right-oblique", .abs, oblique(left: false)),
            AnatomyPart("front-abs-upper-left", .abs, abSegment(row: 0, left: true)),
            AnatomyPart("front-abs-upper-right", .abs, abSegment(row: 0, left: false)),
            AnatomyPart("front-abs-mid-left", .abs, abSegment(row: 1, left: true)),
            AnatomyPart("front-abs-mid-right", .abs, abSegment(row: 1, left: false)),
            AnatomyPart("front-abs-lower-left", .abs, abSegment(row: 2, left: true)),
            AnatomyPart("front-abs-lower-right", .abs, abSegment(row: 2, left: false)),
            AnatomyPart("front-left-biceps", .biceps, upperArm(left: true, frontMuscle: true)),
            AnatomyPart("front-right-biceps", .biceps, upperArm(left: false, frontMuscle: true)),
            AnatomyPart("front-left-triceps-side", .triceps, upperArmSide(left: true)),
            AnatomyPart("front-right-triceps-side", .triceps, upperArmSide(left: false)),
            AnatomyPart("front-left-forearm", .forearms, forearm(left: true)),
            AnatomyPart("front-right-forearm", .forearms, forearm(left: false)),
            AnatomyPart("front-pelvis", .glutes, pelvis()),
            AnatomyPart("front-left-outer-quad", .quads, quad(left: true, section: .outer)),
            AnatomyPart("front-left-center-quad", .quads, quad(left: true, section: .center)),
            AnatomyPart("front-left-inner-quad", .quads, quad(left: true, section: .inner)),
            AnatomyPart("front-right-inner-quad", .quads, quad(left: false, section: .inner)),
            AnatomyPart("front-right-center-quad", .quads, quad(left: false, section: .center)),
            AnatomyPart("front-right-outer-quad", .quads, quad(left: false, section: .outer)),
            AnatomyPart("front-left-calf", .calves, calf(left: true)),
            AnatomyPart("front-right-calf", .calves, calf(left: false))
        ]
    }

    private var backParts: [AnatomyPart] {
        [
            AnatomyPart("back-left-upper-trap", .traps, upperTrap(left: true)),
            AnatomyPart("back-right-upper-trap", .traps, upperTrap(left: false)),
            AnatomyPart("back-mid-trap", .traps, midTrap()),
            AnatomyPart("back-left-rear-delt", .shoulders, delt(left: true, y: 44)),
            AnatomyPart("back-right-rear-delt", .shoulders, delt(left: false, y: 44)),
            AnatomyPart("back-left-rhomboid", .upperBack, upperBackPanel(left: true)),
            AnatomyPart("back-right-rhomboid", .upperBack, upperBackPanel(left: false)),
            AnatomyPart("back-left-lat", .lats, latWing(left: true)),
            AnatomyPart("back-right-lat", .lats, latWing(left: false)),
            AnatomyPart("back-left-erector", .lowerBack, erector(left: true)),
            AnatomyPart("back-right-erector", .lowerBack, erector(left: false)),
            AnatomyPart("back-left-triceps", .triceps, upperArm(left: true, frontMuscle: false)),
            AnatomyPart("back-right-triceps", .triceps, upperArm(left: false, frontMuscle: false)),
            AnatomyPart("back-left-forearm", .forearms, forearm(left: true)),
            AnatomyPart("back-right-forearm", .forearms, forearm(left: false)),
            AnatomyPart("back-left-glute", .glutes, glute(left: true)),
            AnatomyPart("back-right-glute", .glutes, glute(left: false)),
            AnatomyPart("back-left-outer-ham", .hamstrings, hamstring(left: true, outer: true)),
            AnatomyPart("back-left-inner-ham", .hamstrings, hamstring(left: true, outer: false)),
            AnatomyPart("back-right-inner-ham", .hamstrings, hamstring(left: false, outer: false)),
            AnatomyPart("back-right-outer-ham", .hamstrings, hamstring(left: false, outer: true)),
            AnatomyPart("back-left-calf", .calves, calf(left: true)),
            AnatomyPart("back-right-calf", .calves, calf(left: false))
        ]
    }

    private var joints: some View {
        EmptyView()
    }

    private func color(for group: MuscleGroup) -> Color {
        if primary.contains(group) { return MuscleMapPalette.primary }
        if secondary.contains(group) { return MuscleMapPalette.assist }
        return side == .front ? MuscleMapPalette.inactive : MuscleMapPalette.inactiveAlt
    }

    private var accessibilityLabel: String {
        let active = primary.union(secondary).map(\.name).sorted().joined(separator: ", ")
        return "\(title) muscle diagram. Active muscles: \(active.isEmpty ? "none" : active)."
    }

    private enum QuadSection {
        case outer, center, inner
    }

    private func mirrorX(_ x: CGFloat) -> CGFloat { 126 - x }
    private func point(_ x: CGFloat, _ y: CGFloat, left: Bool) -> CGPoint {
        CGPoint(x: left ? x : mirrorX(x), y: y)
    }

    private func neckTraps() -> Path {
        Path { path in
            path.move(to: CGPoint(x: 55, y: 34))
            path.addCurve(to: CGPoint(x: 71, y: 34), control1: CGPoint(x: 60, y: 37), control2: CGPoint(x: 66, y: 37))
            path.addLine(to: CGPoint(x: 79, y: 50))
            path.addCurve(to: CGPoint(x: 47, y: 50), control1: CGPoint(x: 70, y: 54), control2: CGPoint(x: 56, y: 54))
            path.closeSubpath()
        }
    }

    private func delt(left: Bool, y: CGFloat) -> Path {
        Path { path in
            path.move(to: point(45, y + 3, left: left))
            path.addCurve(to: point(29, y + 5, left: left), control1: point(39, y - 1, left: left), control2: point(33, y, left: left))
            path.addCurve(to: point(22, y + 18, left: left), control1: point(24, y + 8, left: left), control2: point(21, y + 13, left: left))
            path.addCurve(to: point(36, y + 26, left: left), control1: point(24, y + 24, left: left), control2: point(30, y + 28, left: left))
            path.addCurve(to: point(45, y + 3, left: left), control1: point(42, y + 22, left: left), control2: point(46, y + 12, left: left))
            path.closeSubpath()
        }
    }

    private func pec(left: Bool) -> Path {
        Path { path in
            path.move(to: point(47, 51, left: left))
            path.addCurve(to: point(36, 57, left: left), control1: point(43, 51, left: left), control2: point(39, 53, left: left))
            path.addCurve(to: point(40, 80, left: left), control1: point(34, 67, left: left), control2: point(35, 75, left: left))
            path.addCurve(to: point(62, 76, left: left), control1: point(47, 83, left: left), control2: point(56, 81, left: left))
            path.addLine(to: point(62, 54, left: left))
            path.addCurve(to: point(47, 51, left: left), control1: point(57, 52, left: left), control2: point(52, 51, left: left))
            path.closeSubpath()
        }
    }

    private func abSegment(row: Int, left: Bool) -> Path {
        let y = CGFloat(81 + row * 18)
        return Path { path in
            path.move(to: point(52, y, left: left))
            path.addCurve(to: point(63, y + 2, left: left), control1: point(55, y - 1, left: left), control2: point(60, y, left: left))
            path.addLine(to: point(63, y + 15, left: left))
            path.addCurve(to: point(51, y + 14, left: left), control1: point(60, y + 17, left: left), control2: point(55, y + 17, left: left))
            path.addCurve(to: point(52, y, left: left), control1: point(48, y + 10, left: left), control2: point(49, y + 4, left: left))
            path.closeSubpath()
        }
    }

    private func oblique(left: Bool) -> Path {
        Path { path in
            path.move(to: point(42, 80, left: left))
            path.addLine(to: point(50, 82, left: left))
            path.addLine(to: point(49, 132, left: left))
            path.addLine(to: point(39, 127, left: left))
            path.addCurve(to: point(42, 80, left: left), control1: point(36, 109, left: left), control2: point(37, 91, left: left))
            path.closeSubpath()
        }
    }

    private func upperArm(left: Bool, frontMuscle: Bool) -> Path {
        Path { path in
            path.move(to: point(26, 70, left: left))
            path.addCurve(to: point(37, 73, left: left), control1: point(30, 68, left: left), control2: point(34, 69, left: left))
            path.addCurve(to: point(34, 108, left: left), control1: point(37, 84, left: left), control2: point(36, 97, left: left))
            path.addCurve(to: point(25, 116, left: left), control1: point(32, 113, left: left), control2: point(29, 116, left: left))
            path.addCurve(to: point(19, 107, left: left), control1: point(21, 114, left: left), control2: point(20, 111, left: left))
            path.addCurve(to: point(20, 82, left: left), control1: point(18, 98, left: left), control2: point(18, 89, left: left))
            path.addCurve(to: point(26, 70, left: left), control1: point(21, 77, left: left), control2: point(23, 73, left: left))
            path.closeSubpath()
            if frontMuscle {
                path.move(to: point(30, 73, left: left))
                path.addCurve(to: point(28, 110, left: left), control1: point(29, 84, left: left), control2: point(28, 98, left: left))
            }
        }
    }

    private func upperArmSide(left: Bool) -> Path {
        Path { path in
            path.move(to: point(19, 79, left: left))
            path.addCurve(to: point(25, 73, left: left), control1: point(20, 76, left: left), control2: point(22, 74, left: left))
            path.addCurve(to: point(23, 109, left: left), control1: point(24, 86, left: left), control2: point(24, 99, left: left))
            path.addCurve(to: point(16, 110, left: left), control1: point(20, 112, left: left), control2: point(17, 112, left: left))
            path.addCurve(to: point(19, 79, left: left), control1: point(14, 98, left: left), control2: point(15, 87, left: left))
            path.closeSubpath()
        }
    }

    private func forearm(left: Bool) -> Path {
        Path { path in
            path.move(to: point(20, 112, left: left))
            path.addCurve(to: point(33, 116, left: left), control1: point(24, 112, left: left), control2: point(30, 113, left: left))
            path.addCurve(to: point(28, 158, left: left), control1: point(32, 129, left: left), control2: point(31, 146, left: left))
            path.addCurve(to: point(23, 168, left: left), control1: point(27, 164, left: left), control2: point(26, 167, left: left))
            path.addCurve(to: point(16, 163, left: left), control1: point(19, 168, left: left), control2: point(17, 166, left: left))
            path.addCurve(to: point(17, 124, left: left), control1: point(15, 150, left: left), control2: point(15, 135, left: left))
            path.addCurve(to: point(20, 112, left: left), control1: point(17, 119, left: left), control2: point(18, 115, left: left))
            path.closeSubpath()
        }
    }

    private func pelvis() -> Path {
        Path { path in
            path.move(to: CGPoint(x: 43, y: 132))
            path.addLine(to: CGPoint(x: 83, y: 132))
            path.addCurve(to: CGPoint(x: 76, y: 153), control1: CGPoint(x: 84, y: 143), control2: CGPoint(x: 81, y: 150))
            path.addLine(to: CGPoint(x: 50, y: 153))
            path.addCurve(to: CGPoint(x: 43, y: 132), control1: CGPoint(x: 45, y: 150), control2: CGPoint(x: 42, y: 143))
            path.closeSubpath()
            path.move(to: CGPoint(x: 63, y: 133))
            path.addLine(to: CGPoint(x: 63, y: 153))
        }
    }

    private func quad(left: Bool, section: QuadSection) -> Path {
        let xOffset: CGFloat
        switch section {
        case .outer: xOffset = 36
        case .center: xOffset = 44
        case .inner: xOffset = 51
        }
        return Path { path in
            path.move(to: point(xOffset, 154, left: left))
            path.addCurve(to: point(xOffset + 9, 155, left: left), control1: point(xOffset + 3, 153, left: left), control2: point(xOffset + 7, 153, left: left))
            path.addCurve(to: point(xOffset + 7, 201, left: left), control1: point(xOffset + 10, 170, left: left), control2: point(xOffset + 10, 187, left: left))
            path.addCurve(to: point(xOffset + 1, 205, left: left), control1: point(xOffset + 5, 205, left: left), control2: point(xOffset + 3, 207, left: left))
            path.addCurve(to: point(xOffset - 2, 167, left: left), control1: point(xOffset - 1, 192, left: left), control2: point(xOffset - 3, 178, left: left))
            path.addCurve(to: point(xOffset, 154, left: left), control1: point(xOffset - 2, 160, left: left), control2: point(xOffset - 1, 156, left: left))
            path.closeSubpath()
        }
    }

    private func calf(left: Bool) -> Path {
        Path { path in
            path.move(to: point(35, 202, left: left))
            path.addCurve(to: point(44, 198, left: left), control1: point(37, 199, left: left), control2: point(41, 198, left: left))
            path.addCurve(to: point(53, 202, left: left), control1: point(48, 198, left: left), control2: point(51, 199, left: left))
            path.addCurve(to: point(55, 216, left: left), control1: point(56, 207, left: left), control2: point(56, 212, left: left))
            path.addCurve(to: point(49, 230, left: left), control1: point(53, 223, left: left), control2: point(52, 228, left: left))
            path.addLine(to: point(39, 230, left: left))
            path.addCurve(to: point(33, 216, left: left), control1: point(36, 228, left: left), control2: point(34, 223, left: left))
            path.addCurve(to: point(35, 202, left: left), control1: point(32, 211, left: left), control2: point(32, 206, left: left))
            path.closeSubpath()

            path.move(to: point(44, 201, left: left))
            path.addCurve(to: point(44, 228, left: left), control1: point(43, 210, left: left), control2: point(43, 219, left: left))
        }
    }

    private func jointBand(x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat, lean: CGFloat) -> Path {
        Path { path in
            path.move(to: CGPoint(x: x, y: y))
            path.addLine(to: CGPoint(x: x + w, y: y + lean))
            path.addLine(to: CGPoint(x: x + w - 2, y: y + h + lean))
            path.addLine(to: CGPoint(x: x + 2, y: y + h))
            path.closeSubpath()
        }
    }

    private func upperTrap(left: Bool) -> Path {
        Path { path in
            path.move(to: point(62, 34, left: left))
            path.addLine(to: point(44, 49, left: left))
            path.addLine(to: point(50, 66, left: left))
            path.addLine(to: point(63, 84, left: left))
            path.closeSubpath()
        }
    }

    private func midTrap() -> Path {
        Path { path in
            path.move(to: CGPoint(x: 63, y: 55))
            path.addLine(to: CGPoint(x: 77, y: 85))
            path.addLine(to: CGPoint(x: 63, y: 111))
            path.addLine(to: CGPoint(x: 49, y: 85))
            path.closeSubpath()
            path.move(to: CGPoint(x: 63, y: 55))
            path.addLine(to: CGPoint(x: 63, y: 111))
        }
    }

    private func upperBackPanel(left: Bool) -> Path {
        Path { path in
            path.move(to: point(45, 62, left: left))
            path.addLine(to: point(63, 85, left: left))
            path.addLine(to: point(63, 113, left: left))
            path.addLine(to: point(40, 94, left: left))
            path.addCurve(to: point(45, 62, left: left), control1: point(37, 82, left: left), control2: point(39, 70, left: left))
            path.closeSubpath()
        }
    }

    private func latWing(left: Bool) -> Path {
        Path { path in
            path.move(to: point(38, 70, left: left))
            path.addLine(to: point(27, 90, left: left))
            path.addLine(to: point(31, 119, left: left))
            path.addLine(to: point(40, 138, left: left))
            path.addLine(to: point(52, 126, left: left))
            path.addLine(to: point(61, 92, left: left))
            path.addLine(to: point(52, 73, left: left))
            path.closeSubpath()
        }
    }

    private func erector(left: Bool) -> Path {
        Path { path in
            path.move(to: point(58, 112, left: left))
            path.addLine(to: point(63, 112, left: left))
            path.addLine(to: point(63, 142, left: left))
            path.addLine(to: point(55, 142, left: left))
            path.addCurve(to: point(58, 112, left: left), control1: point(55, 132, left: left), control2: point(56, 121, left: left))
            path.closeSubpath()
        }
    }

    private func glute(left: Bool) -> Path {
        Path { path in
            path.move(to: point(43, 137, left: left))
            path.addCurve(to: point(63, 137, left: left), control1: point(50, 131, left: left), control2: point(58, 132, left: left))
            path.addLine(to: point(63, 157, left: left))
            path.addCurve(to: point(42, 154, left: left), control1: point(56, 161, left: left), control2: point(46, 160, left: left))
            path.addCurve(to: point(43, 137, left: left), control1: point(38, 149, left: left), control2: point(38, 143, left: left))
            path.closeSubpath()
        }
    }

    private func hamstring(left: Bool, outer: Bool) -> Path {
        let x: CGFloat = outer ? 35 : 47
        return Path { path in
            path.move(to: point(x, 158, left: left))
            path.addCurve(to: point(x + 10, 159, left: left), control1: point(x + 3, 157, left: left), control2: point(x + 7, 157, left: left))
            path.addCurve(to: point(x + 8, 203, left: left), control1: point(x + 11, 175, left: left), control2: point(x + 10, 191, left: left))
            path.addCurve(to: point(x + 1, 205, left: left), control1: point(x + 6, 207, left: left), control2: point(x + 3, 207, left: left))
            path.addCurve(to: point(x - 2, 172, left: left), control1: point(x - 1, 194, left: left), control2: point(x - 2, 181, left: left))
            path.closeSubpath()
        }
    }
}

private struct JointBand: View {
    let path: Path

    var body: some View {
        path
            .fill(MuscleMapPalette.joint)
            .overlay(path.stroke(MuscleMapPalette.separator, lineWidth: 1))
    }
}

private struct AnatomyPart: Identifiable {
    let id: String
    let group: MuscleGroup
    let path: Path

    init(_ id: String, _ group: MuscleGroup, _ path: Path) {
        self.id = id
        self.group = group
        self.path = path
    }
}

private struct BodyFrame: Shape {
    let side: BodySide

    func path(in rect: CGRect) -> Path {
        let sx = rect.width / 126
        let sy = rect.height / 230

        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * sx, y: rect.minY + y * sy)
        }

        var path = Path()

        // Natural head and athletic outline, kept as one dark backing silhouette.
        path.move(to: p(58, 7))
        path.addCurve(to: p(68, 7), control1: p(61, 4), control2: p(65, 4))
        path.addCurve(to: p(72, 17), control1: p(72, 10), control2: p(73, 14))
        path.addCurve(to: p(69, 28), control1: p(72, 22), control2: p(71, 26))
        path.addCurve(to: p(64, 33), control1: p(68, 31), control2: p(66, 33))
        path.addLine(to: p(62, 33))
        path.addCurve(to: p(57, 28), control1: p(60, 33), control2: p(58, 31))
        path.addCurve(to: p(54, 17), control1: p(55, 26), control2: p(54, 22))
        path.addCurve(to: p(58, 7), control1: p(53, 14), control2: p(54, 10))
        path.closeSubpath()

        path.move(to: p(55, 34))
        path.addCurve(to: p(71, 34), control1: p(60, 37), control2: p(66, 37))
        path.addCurve(to: p(82, 44), control1: p(74, 39), control2: p(77, 43))
        path.addCurve(to: p(99, 55), control1: p(90, 44), control2: p(96, 48))
        path.addCurve(to: p(104, 111), control1: p(101, 74), control2: p(102, 94))
        path.addCurve(to: p(111, 160), control1: p(106, 129), control2: p(110, 145))
        path.addCurve(to: p(103, 170), control1: p(113, 166), control2: p(109, 170))
        path.addCurve(to: p(96, 164), control1: p(100, 170), control2: p(97, 168))
        path.addCurve(to: p(89, 122), control1: p(93, 149), control2: p(91, 134))
        path.addCurve(to: p(84, 92), control1: p(88, 109), control2: p(86, 99))
        path.addCurve(to: p(82, 138), control1: p(86, 107), control2: p(86, 124))
        path.addCurve(to: p(86, 202), control1: p(86, 158), control2: p(88, 184))
        path.addCurve(to: p(89, 221), control1: p(90, 211), control2: p(91, 217))
        path.addCurve(to: p(82, 228), control1: p(88, 226), control2: p(86, 229))
        path.addCurve(to: p(73, 224), control1: p(78, 229), control2: p(75, 227))
        path.addCurve(to: p(66, 176), control1: p(70, 210), control2: p(68, 190))
        path.addCurve(to: p(63, 150), control1: p(65, 164), control2: p(64, 156))
        path.addCurve(to: p(60, 176), control1: p(62, 156), control2: p(61, 164))
        path.addCurve(to: p(53, 224), control1: p(58, 190), control2: p(56, 210))
        path.addCurve(to: p(44, 228), control1: p(51, 227), control2: p(48, 229))
        path.addCurve(to: p(37, 221), control1: p(40, 229), control2: p(38, 226))
        path.addCurve(to: p(40, 202), control1: p(35, 217), control2: p(36, 211))
        path.addCurve(to: p(44, 138), control1: p(37, 184), control2: p(40, 158))
        path.addCurve(to: p(42, 92), control1: p(40, 124), control2: p(40, 107))
        path.addCurve(to: p(36, 122), control1: p(40, 99), control2: p(38, 109))
        path.addCurve(to: p(30, 164), control1: p(35, 134), control2: p(33, 149))
        path.addCurve(to: p(23, 170), control1: p(29, 168), control2: p(26, 170))
        path.addCurve(to: p(15, 160), control1: p(17, 170), control2: p(13, 166))
        path.addCurve(to: p(22, 111), control1: p(16, 145), control2: p(20, 129))
        path.addCurve(to: p(27, 55), control1: p(24, 94), control2: p(25, 74))
        path.addCurve(to: p(44, 44), control1: p(30, 48), control2: p(36, 44))
        path.addCurve(to: p(55, 34), control1: p(49, 43), control2: p(52, 39))
        path.closeSubpath()

        if side == .back {
            path.move(to: p(63, 36))
            path.addLine(to: p(63, 143))
        }

        return path
    }
}

private struct LegendDot: View {
    let color: Color
    let label: String

    var body: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(label)
        }
    }
}
