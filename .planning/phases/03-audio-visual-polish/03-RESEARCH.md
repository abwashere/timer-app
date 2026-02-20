# Phase 3: Audio & Visual Polish - Research

**Researched:** 2026-02-20
**Domain:** iOS notification sounds, SwiftUI circular progress animations, state transitions
**Confidence:** HIGH

## Summary

Phase 3 adds audio customization and visual polish to the timer app. The three main technical areas are: (1) iOS system notification sounds, (2) circular progress ring visualization, and (3) smooth state transition animations.

For notification sounds, iOS provides `UNNotificationSound` which supports `.default`, `.defaultCritical`, and custom named sounds. Custom sounds must be bundled with the app in specific formats (.caf, .wav, .aiff) under 30 seconds. The recommended approach for "6 iOS system sounds" is to bundle 6 pre-converted system sounds from `/System/Library/Sounds/` as .caf files.

For the progress ring, SwiftUI's `Circle` with `.trim(from:to:)` modifier is the standard pattern. Combined with `.rotationEffect()` to start at 12 o'clock and `.animation()` for smooth updates, this creates a polished countdown visualization.

For state transitions, SwiftUI's `withAnimation()` wrapper and `.transition()` modifier handle view insertion/removal animations. Spring animations (`.spring()`) provide the most polished feel for button interactions and state changes.

**Primary recommendation:** Use bundled .caf sound files for notification sounds, Circle.trim() for progress ring, and withAnimation with spring curves for all state transitions.

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| AUDIO-01 | User can choose from 6 alarm sounds (iOS system sounds) | UNNotificationSound supports custom named sounds; bundle 6 .caf files from iOS system sounds |
| UI-02 | User sees progress ring visualization showing time remaining | Circle.trim(from:to:) pattern with animated progress value |
| UI-03 | App has smooth animations and polished transitions | withAnimation(), .transition(), .spring() animations |
</phase_requirements>

## Standard Stack

### Core
| Component | Version | Purpose | Why Standard |
|-----------|---------|---------|--------------|
| UNNotificationSound | iOS 10+ | Notification audio | Apple's notification framework, already in use |
| SwiftUI Circle | iOS 13+ | Progress ring shape | Native SwiftUI shape with trim support |
| SwiftUI Animation | iOS 13+ | State transitions | Built-in animation system, no dependencies |

### Supporting
| Component | Version | Purpose | When to Use |
|-----------|---------|---------|-------------|
| @AppStorage | iOS 14+ | Persist sound selection | Store user's preferred alarm sound |
| AudioServicesPlaySystemSound | iOS 2+ | Preview sounds in-app | Play sound samples when user selects |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Bundled .caf files | AudioToolbox system sounds | System sounds can't be used with UNNotificationSound directly |
| Circle.trim() | Custom Shape | Circle.trim is simpler, built-in, well-documented |
| SwiftUI animations | UIKit animations | SwiftUI animations integrate better with state management |

**No additional installation required** - all components are part of iOS SDK.

## Architecture Patterns

### Recommended Project Structure
```
TimerApp/
├── Models/
│   ├── TimerState.swift         # Existing
│   └── AlarmSound.swift         # NEW: Sound enum with filenames
├── Views/
│   ├── TimerDisplayView.swift   # MODIFY: Add progress ring
│   ├── ProgressRingView.swift   # NEW: Circular progress component
│   └── SoundPickerView.swift    # NEW: Sound selection UI
├── ViewModels/
│   └── TimerManager.swift       # MODIFY: Add selectedSound property
├── Services/
│   └── NotificationService.swift # MODIFY: Accept sound parameter
└── Resources/
    └── Sounds/                   # NEW: Bundled .caf sound files
```

### Pattern 1: Alarm Sound Enum
**What:** Type-safe enum representing available alarm sounds
**When to use:** Whenever referencing or storing sound selection

```swift
// Models/AlarmSound.swift
enum AlarmSound: String, CaseIterable, Identifiable {
    case chime = "alarm-chime"
    case bell = "alarm-bell"
    case beacon = "alarm-beacon"
    case radar = "alarm-radar"
    case signal = "alarm-signal"
    case silent = "silent"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .chime: return "Chime"
        case .bell: return "Bell"
        case .beacon: return "Beacon"
        case .radar: return "Radar"
        case .signal: return "Signal"
        case .silent: return "Silent"
        }
    }

    var notificationSound: UNNotificationSound? {
        guard self != .silent else { return nil }
        return UNNotificationSound(named: UNNotificationSoundName(rawValue + ".caf"))
    }
}
```

### Pattern 2: Circular Progress Ring
**What:** SwiftUI view showing countdown progress as shrinking circle
**When to use:** Timer display during countdown

```swift
// Views/ProgressRingView.swift
struct ProgressRingView: View {
    let progress: Double  // 0.0 to 1.0
    let lineWidth: CGFloat = 8

    var body: some View {
        ZStack {
            // Background track
            Circle()
                .stroke(Color.gray.opacity(0.3), lineWidth: lineWidth)

            // Progress arc
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    Color.green,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))  // Start at 12 o'clock
                .animation(.linear(duration: 0.1), value: progress)
        }
    }
}
```

### Pattern 3: Animated State Transitions
**What:** Smooth animations when switching between idle/running/paused states
**When to use:** All state changes in ContentView

```swift
// In ContentView
var body: some View {
    VStack {
        if timerManager.state == .idle {
            TimeInputView(...)
                .transition(.opacity.combined(with: .scale))
        } else {
            TimerDisplayView(...)
                .transition(.opacity.combined(with: .scale))
        }

        // Controls with animated appearance
        ControlsView(...)
    }
    .animation(.spring(response: 0.4, dampingFraction: 0.8), value: timerManager.state)
}
```

### Anti-Patterns to Avoid
- **Hardcoded sound filenames:** Always use the AlarmSound enum to ensure type safety
- **Animation on every frame:** Don't animate the progress ring on every 0.1s update; use `.linear` animation that matches update interval
- **Blocking sound preview:** Use AudioServicesPlaySystemSound for instant preview, not AVAudioPlayer
- **Storing sound as String:** Use @AppStorage with RawRepresentable enum for type safety

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Circular progress | Custom CGPath drawing | Circle.trim() | Built-in, animatable, optimized |
| Sound playback preview | AVAudioPlayer setup | AudioServicesPlaySystemSound | Simpler API, instant playback |
| State animations | Manual property animators | withAnimation + .transition | SwiftUI handles interpolation |
| Persisting preferences | UserDefaults manually | @AppStorage | Property wrapper is cleaner |

**Key insight:** SwiftUI's animation system handles interpolation automatically. Don't try to manually calculate intermediate values or create custom animation loops.

## Common Pitfalls

### Pitfall 1: Sound Files Not Found at Runtime
**What goes wrong:** App crashes or plays no sound because .caf files aren't in bundle
**Why it happens:** Xcode doesn't automatically include resource files; must add to target
**How to avoid:**
1. Create Sounds folder in Xcode project navigator
2. Add .caf files to folder
3. Ensure "Copy items if needed" is checked
4. Verify files appear in Build Phases > Copy Bundle Resources
**Warning signs:** Notification plays with no sound on device

### Pitfall 2: Progress Ring Animates Backwards
**What goes wrong:** Ring appears to grow instead of shrink as time decreases
**Why it happens:** Using remaining time directly without calculating progress fraction
**How to avoid:** Calculate progress as `remainingTime / totalDuration`, then pass to ring
**Warning signs:** Visual shows 75% when timer is at 25% remaining

### Pitfall 3: Silent Mode Crashes
**What goes wrong:** Passing nil to UNNotificationSound causes unexpected behavior
**Why it happens:** Not handling silent mode case separately
**How to avoid:** Check for silent mode and set `content.sound = nil` explicitly
**Warning signs:** Notifications fail to appear or app crashes

### Pitfall 4: Jarring State Transitions
**What goes wrong:** Views appear/disappear instantly without animation
**Why it happens:** State changes not wrapped in withAnimation, or animation modifier in wrong place
**How to avoid:** Apply `.animation()` modifier to parent container, not individual views
**Warning signs:** Visual "jumps" when starting/stopping timer

### Pitfall 5: Progress Ring Starts at 3 O'clock
**What goes wrong:** Progress ring begins drawing from right side instead of top
**Why it happens:** SwiftUI Circle starts at 0 degrees (3 o'clock position)
**How to avoid:** Apply `.rotationEffect(.degrees(-90))` to start at 12 o'clock
**Warning signs:** Progress ring looks wrong compared to standard clock metaphor

## Code Examples

### Notification with Custom Sound
```swift
// NotificationService.swift modification
func scheduleTimerNotification(fireIn seconds: TimeInterval, sound: AlarmSound) {
    guard seconds > 0 else { return }

    let content = UNMutableNotificationContent()
    content.title = "Timer Complete"
    content.body = "Your timer has finished"

    // Handle silent mode vs custom sound
    if sound == .silent {
        content.sound = nil  // No sound, but notification still appears
    } else {
        content.sound = sound.notificationSound
    }

    let trigger = UNTimeIntervalNotificationTrigger(
        timeInterval: seconds,
        repeats: false
    )

    let request = UNNotificationRequest(
        identifier: timerNotificationId,
        content: content,
        trigger: trigger
    )

    notificationCenter.add(request)
}
```

### Progress Ring with Timer Display
```swift
// TimerDisplayView.swift modification
struct TimerDisplayView: View {
    @ObservedObject var timerManager: TimerManager

    var body: some View {
        ZStack {
            // Progress ring behind the time
            ProgressRingView(progress: timerManager.progress)
                .frame(width: 280, height: 280)

            // Time display centered
            VStack(spacing: 8) {
                Text("TIME REMAINING")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.gray)

                Text(formattedTime)
                    .font(.system(size: 72, weight: .light))
                    .monospacedDigit()
                    .foregroundColor(.white)
            }
        }
    }

    private var formattedTime: String {
        let totalSeconds = Int(timerManager.remainingTime)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
```

### Sound Picker View
```swift
// Views/SoundPickerView.swift
struct SoundPickerView: View {
    @Binding var selectedSound: AlarmSound

    var body: some View {
        List {
            ForEach(AlarmSound.allCases) { sound in
                HStack {
                    Text(sound.displayName)
                        .foregroundColor(.white)

                    Spacer()

                    if sound == selectedSound {
                        Image(systemName: "checkmark")
                            .foregroundColor(.green)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedSound = sound
                    // Preview the sound
                    if sound != .silent {
                        previewSound(sound)
                    }
                }
            }
        }
        .listStyle(.plain)
    }

    private func previewSound(_ sound: AlarmSound) {
        // Use AudioToolbox for instant preview
        // Note: Requires importing AudioToolbox
        // AudioServicesPlaySystemSound with custom sound ID
    }
}
```

### Spring Animation for State Changes
```swift
// ContentView.swift pattern
.animation(
    .spring(response: 0.4, dampingFraction: 0.8),
    value: timerManager.state
)
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| UIView.animate | SwiftUI withAnimation | iOS 13 | Declarative, automatic |
| CAShapeLayer for rings | Circle.trim() | iOS 13 | Much simpler code |
| .interpolatingSpring() | .spring(duration:bounce:) | iOS 17 | Simpler API |
| Manual UserDefaults | @AppStorage | iOS 14 | Property wrapper pattern |

**Deprecated/outdated:**
- UILocalNotification: Replaced by UNNotificationRequest in iOS 10
- .animation() without value parameter: Deprecated, causes warnings in Xcode 15+

## iOS System Sounds for Bundling

The following sounds from `/System/Library/Sounds/` are recommended for conversion to .caf format:

| Sound Name | Original File | Character |
|------------|---------------|-----------|
| Chime | Tink.aiff | Gentle, short |
| Bell | Glass.aiff | Clear, medium |
| Beacon | Ping.aiff | Attention-getting |
| Radar | Submarine.aiff | Distinctive, longer |
| Signal | Purr.aiff | Soft, repeating feel |

**Conversion command:**
```bash
afconvert /System/Library/Sounds/Tink.aiff ./alarm-chime.caf -d ima4 -f caff -v
```

**Requirements for notification sounds:**
- Format: Linear PCM, MA4, uLaw, or aLaw
- Container: .aiff, .wav, or .caf
- Duration: Under 30 seconds
- Location: App bundle or Library/Sounds directory

## Open Questions

1. **Sound preview mechanism**
   - What we know: AudioServicesPlaySystemSound works for system sounds
   - What's unclear: Best way to preview bundled .caf files in-app
   - Recommendation: Use AVAudioPlayer for previewing bundled sounds, it's more flexible than AudioServices for custom files

2. **Progress ring thickness**
   - What we know: 8pt lineWidth is common in Apple apps
   - What's unclear: Exact sizing relative to display area
   - Recommendation: Start with 8pt, adjust based on visual testing with actual time display

## Sources

### Primary (HIGH confidence)
- Apple Developer Documentation - UNNotificationSound (verified via existing NotificationService implementation)
- Hacking with Swift - SwiftUI animations and transitions tutorials
- Apple Archive - Remote Notifications Programming Guide (sound format requirements)

### Secondary (MEDIUM confidence)
- iOSSystemSoundsLibrary GitHub repo - System sound IDs and locations
- Hacking with Swift - Spring animation parameters

### Tertiary (LOW confidence)
- Sound file selection recommendations - Based on general iOS conventions, needs validation on device

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH - Using built-in iOS frameworks already in project
- Architecture: HIGH - Patterns verified from official SwiftUI documentation
- Pitfalls: HIGH - Based on common issues documented in multiple sources
- Sound files: MEDIUM - Sound names are recommendations, actual bundling needs testing

**Research date:** 2026-02-20
**Valid until:** 2026-03-20 (stable iOS APIs, unlikely to change)
