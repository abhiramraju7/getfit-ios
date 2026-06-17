import Foundation

enum ExerciseLibrary {
    static let exercises: [Exercise] = [
        exercise("barbell-bench-press", "Barbell Bench Press", "Push", "Barbell", false, [.chest], [.shoulders, .triceps], "Heavy horizontal press for chest strength.", ["Set shoulder blades down and back.", "Touch the bar to lower chest with wrists stacked.", "Drive feet into the floor as you press."]),
        exercise("incline-dumbbell-press", "Incline Dumbbell Chest Press", "Push", "Dumbbells", true, [.chest], [.shoulders, .triceps], "Incline angle biases upper chest while dumbbells let each side move naturally.", ["Set bench around 30 degrees.", "Lower dumbbells beside upper chest.", "Press up and slightly inward without clanking."]),
        exercise("pec-deck", "Pec Deck", "Push", "Machine", false, [.chest], [.shoulders], "Stable chest isolation that is easy to take close to failure.", ["Keep chest tall against the pad.", "Lead with elbows, not hands.", "Pause when elbows meet in front."]),
        exercise("overhead-press", "Overhead Press", "Push", "Barbell", false, [.shoulders], [.triceps, .abs, .upperBack], "Strict vertical press for shoulders, triceps, and bracing.", ["Squeeze glutes and brace ribs down.", "Move your head back as the bar passes.", "Lock out with biceps near ears."]),
        exercise("lateral-raise", "Lateral Raise", "Push", "Dumbbells", true, [.shoulders], [.traps], "Side-delt isolation for shoulder width.", ["Use a slight elbow bend.", "Raise to shoulder height.", "Control the lowering phase."]),
        exercise("overhead-triceps-extension", "Overhead Triceps Extension", "Push", "Cable or Dumbbell", true, [.triceps], [.abs], "Long-head triceps movement with a deep overhead stretch.", ["Keep elbows pointing forward.", "Let the weight stretch behind your head.", "Extend without flaring wide."]),
        exercise("triceps-pushdown", "Triceps Pushdown", "Push", "Cable", false, [.triceps], [.forearms], "Cable triceps finisher that keeps tension through the full range.", ["Pin elbows by your sides.", "Press until elbows fully extend.", "Let the rope return under control."]),
        exercise("push-up", "Push-Up", "Push", "Bodyweight", false, [.chest], [.shoulders, .triceps, .abs], "Scalable bodyweight press for chest and trunk control.", ["Keep ribs tucked.", "Lower chest between hands.", "Press the floor away."]),

        exercise("pull-up", "Pull-Up", "Pull", "Bodyweight", false, [.lats, .upperBack], [.biceps, .forearms, .abs], "Vertical pull for lats and upper back.", ["Start from a dead hang.", "Pull chest toward bar.", "Lower until arms are straight."]),
        exercise("lat-pulldown", "Lat Pulldown", "Pull", "Cable", false, [.lats], [.biceps, .upperBack], "Machine-friendly vertical pull with adjustable loading.", ["Lean slightly back with chest proud.", "Drive elbows down.", "Control the cable back up."]),
        exercise("bent-over-row", "Bent-Over Row", "Pull", "Barbell", false, [.upperBack, .lats], [.biceps, .forearms, .lowerBack], "Hip-hinged row for upper-back thickness.", ["Hinge until torso is stable.", "Pull elbows toward hips.", "Pause briefly without shrugging."]),
        exercise("seated-cable-row", "Seated Cable Row", "Pull", "Cable", false, [.upperBack, .lats], [.biceps, .forearms], "Controlled row with strong mid-back feedback.", ["Sit tall with soft knees.", "Pull handle to lower ribs.", "Reach forward without rounding hard."]),
        exercise("face-pull", "Face Pull", "Pull", "Cable", false, [.upperBack, .shoulders], [.traps], "Rear-delt and upper-back health movement.", ["Pull rope toward eyebrows.", "Rotate thumbs behind you.", "Keep neck relaxed."]),
        exercise("dumbbell-curl", "Dumbbell Curl", "Pull", "Dumbbells", true, [.biceps], [.forearms], "Classic curl with easy left/right tracking.", ["Keep elbows close to ribs.", "Curl without swinging.", "Lower slowly to full extension."]),
        exercise("hammer-curl", "Hammer Curl", "Pull", "Dumbbells", true, [.biceps, .forearms], [], "Neutral-grip curl for brachialis and forearms.", ["Keep palms facing each other.", "Do not lean back.", "Squeeze at the top."]),
        exercise("rear-delt-fly", "Rear Delt Fly", "Pull", "Dumbbells", true, [.shoulders, .upperBack], [.traps], "Rear-delt isolation for shoulder balance.", ["Hinge with a flat back.", "Sweep arms wide.", "Stop before traps take over."]),

        exercise("back-squat", "Back Squat", "Legs", "Barbell", false, [.quads, .glutes], [.hamstrings, .abs, .lowerBack], "Main lower-body strength lift.", ["Brace before every rep.", "Keep knees tracking over toes.", "Stand tall by driving through mid-foot."]),
        exercise("front-squat", "Front Squat", "Legs", "Barbell", false, [.quads], [.glutes, .abs, .upperBack], "Quad-focused squat with upright posture.", ["Keep elbows high.", "Sit between your hips.", "Drive straight up from mid-foot."]),
        exercise("deadlift", "Deadlift", "Legs", "Barbell", false, [.hamstrings, .glutes, .lowerBack], [.upperBack, .forearms, .abs], "Heavy hip hinge for posterior-chain strength.", ["Pull slack from the bar before it leaves the floor.", "Keep lats tight and bar close.", "Hinge back down with control."]),
        exercise("romanian-deadlift", "Romanian Deadlift", "Legs", "Barbell or Dumbbells", false, [.hamstrings, .glutes], [.lowerBack, .forearms], "Hamstring-biased hinge with constant tension.", ["Push hips back.", "Keep shins mostly vertical.", "Stop when hamstrings are loaded."]),
        exercise("walking-lunge", "Walking Lunge", "Legs", "Dumbbells", true, [.quads, .glutes], [.hamstrings, .calves, .abs], "Unilateral leg builder for balance and glutes.", ["Take a long, balanced step.", "Drop back knee toward floor.", "Push through the front heel."]),
        exercise("bulgarian-split-squat", "Bulgarian Split Squat", "Legs", "Dumbbells", true, [.quads, .glutes], [.hamstrings, .calves], "Single-leg squat variation with a big range of motion.", ["Set front foot far enough forward.", "Lower under control.", "Drive through the whole front foot."]),
        exercise("leg-press", "Leg Press", "Legs", "Machine", false, [.quads, .glutes], [.hamstrings, .calves], "Stable lower-body press for high-effort leg work.", ["Keep lower back on the pad.", "Lower until hips stay controlled.", "Do not lock knees aggressively."]),
        exercise("leg-curl", "Leg Curl", "Legs", "Machine", false, [.hamstrings], [.calves], "Hamstring isolation for knee flexion strength.", ["Line knees with machine pivot.", "Curl smoothly.", "Control the stretch."]),
        exercise("calf-raise", "Calf Raise", "Legs", "Machine or Dumbbells", true, [.calves], [], "Calf isolation with full stretch and peak contraction.", ["Pause at the bottom stretch.", "Rise onto big toe and second toe.", "Hold the top briefly."]),

        exercise("weighted-plank", "Weighted Plank", "Core", "Plate", false, [.abs], [.shoulders, .glutes], "Anti-extension core work that carries over to heavy lifts.", ["Stack elbows under shoulders.", "Squeeze glutes and brace.", "Keep head, ribs, and hips aligned."]),
        exercise("cable-crunch", "Cable Crunch", "Core", "Cable", false, [.abs], [], "Loaded spinal flexion for direct ab training.", ["Lock hips mostly still.", "Curl ribs toward pelvis.", "Reset slowly."]),
        exercise("pallof-press", "Pallof Press", "Core", "Cable or Band", true, [.abs], [.shoulders], "Anti-rotation core drill for side-to-side control.", ["Stand tall beside cable.", "Press hands straight out.", "Resist twisting."])
    ]

    static let splits: [WorkoutSplit] = [
        WorkoutSplit(id: "push-day", name: "Push Day", focus: "Chest, shoulders, triceps", exerciseIDs: ["incline-dumbbell-press", "pec-deck", "overhead-press", "lateral-raise", "overhead-triceps-extension", "triceps-pushdown"]),
        WorkoutSplit(id: "pull-day", name: "Pull Day", focus: "Back, biceps, rear delts", exerciseIDs: ["pull-up", "lat-pulldown", "bent-over-row", "seated-cable-row", "face-pull", "dumbbell-curl", "hammer-curl"]),
        WorkoutSplit(id: "leg-day", name: "Leg Day", focus: "Quads, glutes, hamstrings, calves", exerciseIDs: ["back-squat", "romanian-deadlift", "leg-press", "bulgarian-split-squat", "leg-curl", "calf-raise"]),
        WorkoutSplit(id: "upper-day", name: "Upper Day", focus: "Balanced upper body", exerciseIDs: ["barbell-bench-press", "lat-pulldown", "overhead-press", "seated-cable-row", "lateral-raise", "triceps-pushdown", "dumbbell-curl"]),
        WorkoutSplit(id: "full-body", name: "Full Body", focus: "Efficient strength session", exerciseIDs: ["back-squat", "barbell-bench-press", "bent-over-row", "romanian-deadlift", "overhead-press", "weighted-plank"])
    ]

    static var byID: [String: Exercise] {
        Dictionary(uniqueKeysWithValues: exercises.map { ($0.id, $0) })
    }

    private static func exercise(_ id: String, _ name: String, _ category: String, _ equipment: String, _ unilateral: Bool, _ primary: [MuscleGroup], _ secondary: [MuscleGroup], _ details: String, _ cues: [String]) -> Exercise {
        Exercise(
            id: id,
            name: name,
            category: category,
            equipment: equipment,
            isUnilateralFriendly: unilateral,
            primaryMuscles: primary,
            secondaryMuscles: secondary,
            formCues: cues,
            details: details,
            videoQueries: ["\(name) proper form"]
        )
    }
}
