# GetFit

GetFit is a SwiftUI iOS workout and progress tracker with a gamified gym flow. It supports logging lifting workouts, cardio, macro tracking, progress photos, PR history, suggested workout splits, local profiles, mascot unlocks, and GymToks reference links.

## Current Status

This is ready to clone and run as a local-first prototype app in Xcode. It is not yet a production App Store release.

The app currently uses an on-device JSON database under Application Support. Sign up and login are local to the device and are meant for profile separation, not cloud authentication. There is no backend sync, password reset, server account management, or multi-device sharing yet.

## Requirements

- macOS with Xcode 26 or newer
- iOS 17.0 or newer target
- An Apple Developer account/team for installing on a physical iPhone

## Run Locally

1. Open `WorkoutLogger.xcodeproj` in Xcode.
2. Select the `WorkoutLogger` scheme.
3. Select an iPhone simulator or a connected iPhone as the run destination.
4. If using a real iPhone, update the signing team and bundle identifier if needed.
5. Press Run.

Command-line build:

```sh
xcodebuild -project WorkoutLogger.xcodeproj -scheme WorkoutLogger -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

## Features

- Local sign up/login with separate user profiles
- Suggested workout splits and editable custom plans
- Workout logging with sets, reps, lbs/kg, unilateral tracking, drop sets, rest timers, and exercise completion
- One completed lifting workout per day
- Cardio calorie burn logging
- Macro logging with calorie goal, direct macro input, cheat/rest-style diet completion, and diet streak logic
- Progress photos from camera or photo library
- PR history and graphs per exercise
- Gamified home screen, streaks, mascot unlock progression, and animated unlock celebration
- Muscle target diagrams and exercise muscle mapping
- GymToks reference links for short form/diet videos
- Dark mode support

## Data Storage

GetFit stores data locally on the device:

- Users: local profile records with salted SHA256 password hashes
- Workouts: completed workout sessions, sets, cardio, rest days
- Diet: macro entries, calorie goal, diet-day completion
- Progress: photos stored as local image data
- Plans: editable workout splits

For production, replace local auth with a backend identity provider and move shared/synced data to a real database service.

## Release Notes / Known Gaps

- No cloud sync yet
- No password reset or verified email flow
- No App Store-ready app icon/art set yet
- No XCTest/UI test target yet
- GymToks opens external search links instead of embedding social feeds
- Food photo "AI" is currently a local placeholder estimate, not a real nutrition model

## Verification

Latest local checks:

```sh
xcodebuild -project WorkoutLogger.xcodeproj -scheme WorkoutLogger -configuration Debug -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
xcodebuild -project WorkoutLogger.xcodeproj -scheme WorkoutLogger -configuration Release -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
xcodebuild -project WorkoutLogger.xcodeproj -scheme WorkoutLogger -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO analyze
```

All three checks passed in the current workspace.
