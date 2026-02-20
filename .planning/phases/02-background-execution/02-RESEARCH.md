# Phase 2: Background Execution - Research

**Researched:** 2026-02-20
**Domain:** iOS Background Execution & Local Notifications (SwiftUI)
**Confidence:** HIGH

## Summary

iOS timer apps cannot rely on Timer.publish() continuing to fire when backgrounded or terminated. The standard solution is to **schedule a local notification at timer start time** using `UNUserNotificationCenter`. When the user starts a timer, immediately schedule a notification for the completion time. The notification will fire at the scheduled time regardless of app state (backgrounded, terminated, or active).

The existing TimerManager already uses date-based calculation (`endDate.timeIntervalSinceNow`), which is ideal for background execution. When the app returns to foreground, it simply recalculates remaining time from the stored endDate. No background modes are needed for a simple timer - the notification handles the alarm, and the date-based approach handles UI updates on resume.

**Primary recommendation:** Schedule UNTimeIntervalNotificationTrigger when timer starts, cancel on stop/pause, reschedule on resume. Use `UNNotificationSound.default` for the alarm sound.

<phase_requirements>

## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| BG-01 | Timer continues counting when app is backgrounded or screen is off | Date-based calculation pattern (already implemented) + scenePhase for foreground resume |
| BG-02 | User hears alarm notification when timer completes, even if app is closed | UNUserNotificationCenter with UNTimeIntervalNotificationTrigger scheduled at timer start |

</phase_requirements>

## Standard Stack

### Core

| Framework | Version | Purpose | Why Standard |
|-----------|---------|---------|--------------|
| UserNotifications | iOS 10+ | Schedule and manage local notifications | Apple's official notification framework, no third-party needed |
| UNUserNotificationCenter | iOS 10+ | Central notification management | Handles permissions, scheduling, cancellation |
| SwiftUI Environment | iOS 14+ | Detect app state changes via scenePhase | Native SwiftUI pattern for lifecycle events |

### Supporting

| Framework | Purpose | When to Use |
|-----------|---------|-------------|
| AudioToolbox | Play immediate system sounds | Only if needed for in-app alarm (not required for notifications) |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| UNTimeIntervalNotificationTrigger | UNCalendarNotificationTrigger | Calendar is for specific dates; TimeInterval is simpler for "X seconds from now" |
| Local Notifications | Background Modes + Audio | Requires special entitlements, App Store review scrutiny, unnecessary complexity |
| Default notification sound | Custom sound file | Custom requires bundling audio files, managing 30-second limit; default is immediate |

**No installation required** - UserNotifications is a system framework included with iOS.

## Architecture Patterns

### Recommended Project Structure

```
TimerApp/
├── Models/
│   └── TimerState.swift           # Existing
├── ViewModels/
│   └── TimerManager.swift         # Add notification scheduling
├── Services/
│   └── NotificationService.swift  # NEW: Encapsulate notification logic
└── Views/
    └── ...                        # Existing
```

### Pattern 1: Notification Service Encapsulation

**What:** Separate notification logic into a dedicated service class
**When to use:** Always - keeps TimerManager focused on timer logic

```swift
// Source: Apple UserNotifications documentation pattern
import UserNotifications

class NotificationService {
    static let shared = NotificationService()
    private let notificationCenter = UNUserNotificationCenter.current()
    private let timerNotificationId = "timer-completion"

    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        notificationCenter.requestAuthorization(options: [.alert, .sound]) { granted, error in
            DispatchQueue.main.async {
                completion(granted)
            }
        }
    }

    func scheduleTimerNotification(fireIn seconds: TimeInterval) {
        let content = UNMutableNotificationContent()
        content.title = "Timer Complete"
        content.body = "Your timer has finished"
        content.sound = .default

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

    func cancelTimerNotification() {
        notificationCenter.removePendingNotificationRequests(
            withIdentifiers: [timerNotificationId]
        )
    }
}
```

### Pattern 2: ScenePhase for Foreground Resume

**What:** Use SwiftUI's scenePhase to detect app returning to foreground
**When to use:** To refresh UI when app becomes active after backgrounding

```swift
// Source: SwiftUI Environment documentation
@main
struct TimerApp: App {
    @Environment(\.scenePhase) var scenePhase
    @StateObject private var timerManager = TimerManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(timerManager)
        }
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .active {
                // App returned to foreground - timer will auto-update
                // via date-based calculation (already implemented)
            }
        }
    }
}
```

### Pattern 3: Permission Request Timing

**What:** Request notification permissions at the right moment
**When to use:** When user first tries to start a timer, not at app launch

```swift
// Best practice: Request permission in context
func startTimer(duration: TimeInterval) {
    NotificationService.shared.requestAuthorization { granted in
        if granted {
            NotificationService.shared.scheduleTimerNotification(fireIn: duration)
        }
        // Start timer regardless - it still works, just no notification
        self.timerManager.start(duration: duration)
    }
}
```

### Anti-Patterns to Avoid

- **Background modes for simple timers:** Don't enable "Audio, AirPlay, and Picture in Picture" or "Background fetch" - these require justification for App Store review and are unnecessary
- **Continuous timer in background:** Don't try to keep Timer.publish() running - iOS suspends it. Trust the date-based calculation
- **Requesting permissions at launch:** Users decline more often when asked without context. Request when they first start a timer
- **Storing remaining seconds instead of end date:** Causes drift and complexity when resuming. EndDate approach (already implemented) is correct

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Background alarm | Custom background task scheduler | UNTimeIntervalNotificationTrigger | iOS manages timing, survives termination |
| Permission flow | Custom permission state machine | UNUserNotificationCenter.requestAuthorization | Framework handles all states, settings app deep link |
| Notification sounds | AudioToolbox + manual playback | UNNotificationSound.default | System handles volume, silent mode, focus mode |
| Timer persistence across background | UserDefaults + manual state restore | Date-based calculation (endDate) | Already implemented, no persistence needed |

**Key insight:** iOS local notifications are designed exactly for this use case. They fire at the scheduled time regardless of app state, handle sound playback, and respect system settings (Do Not Disturb, silent mode). Any custom solution would be worse.

## Common Pitfalls

### Pitfall 1: Forgetting to Cancel Notifications

**What goes wrong:** User stops timer manually, but notification still fires at original time
**Why it happens:** Timer stop logic doesn't call removePendingNotificationRequests
**How to avoid:** Cancel notification in TimerManager.stop() and pause()
**Warning signs:** Phantom notifications appearing after stopping timer

### Pitfall 2: Not Handling Permission Denial Gracefully

**What goes wrong:** App crashes or shows blank state when notifications denied
**Why it happens:** Code assumes granted permission without checking
**How to avoid:** Always start timer regardless of permission. Optionally show subtle hint that alarm won't sound
**Warning signs:** Users complain timer "doesn't work" when they've denied permissions

### Pitfall 3: Scheduling Notification Before Checking Remaining Time

**What goes wrong:** Immediate notification fires when timer has <1 second remaining
**Why it happens:** UNTimeIntervalNotificationTrigger requires timeInterval > 0
**How to avoid:** Guard against scheduling if remainingTime <= 0
**Warning signs:** Crash with "time interval must be at least 1" error

### Pitfall 4: Not Rescheduling After Resume

**What goes wrong:** User pauses timer, resumes later, notification never fires (still scheduled for original time)
**Why it happens:** Resume restarts Timer.publish() but doesn't reschedule notification
**How to avoid:** Cancel old notification, schedule new one with current remainingTime on resume
**Warning signs:** Resumed timers complete without notification

### Pitfall 5: Notification Appears While App is Active

**What goes wrong:** Redundant notification banner appears even though user is looking at completed timer
**Why it happens:** Notification fires regardless of app state
**How to avoid:** Set UNUserNotificationCenterDelegate, implement userNotificationCenter(_:willPresent:) to suppress or show custom UI when app is foreground
**Warning signs:** Double feedback (UI completion + notification banner)

## Code Examples

### Complete Notification Scheduling Flow

```swift
// Source: Apple UserNotifications documentation + community patterns

// 1. Request permission (call once, at appropriate time)
func requestNotificationPermission() async -> Bool {
    do {
        return try await UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound])
    } catch {
        return false
    }
}

// 2. Schedule notification when timer starts
func scheduleAlarm(in seconds: TimeInterval) {
    guard seconds > 0 else { return }

    let content = UNMutableNotificationContent()
    content.title = "Timer Complete"
    content.body = "Your timer has finished"
    content.sound = UNNotificationSound.default

    let trigger = UNTimeIntervalNotificationTrigger(
        timeInterval: seconds,
        repeats: false
    )

    let request = UNNotificationRequest(
        identifier: "timer-alarm",
        content: content,
        trigger: trigger
    )

    UNUserNotificationCenter.current().add(request)
}

// 3. Cancel notification when timer stopped/paused
func cancelAlarm() {
    UNUserNotificationCenter.current()
        .removePendingNotificationRequests(withIdentifiers: ["timer-alarm"])
}

// 4. Check current permission status
func checkNotificationStatus() async -> UNAuthorizationStatus {
    let settings = await UNUserNotificationCenter.current().notificationSettings()
    return settings.authorizationStatus
}
```

### Handling Foreground Notifications

```swift
// Source: UNUserNotificationCenterDelegate documentation

class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    // Called when notification arrives while app is in foreground
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // Option 1: Show banner even in foreground
        completionHandler([.banner, .sound])

        // Option 2: Suppress notification, handle in-app
        // completionHandler([])
    }
}

// Set delegate at app launch
UNUserNotificationCenter.current().delegate = notificationDelegate
```

### Permission Status Enum Reference

```swift
// UNAuthorizationStatus values to handle:
enum UNAuthorizationStatus {
    case notDetermined  // User hasn't been asked yet
    case denied         // User explicitly denied
    case authorized     // User granted permission
    case provisional    // iOS 12+ quiet notifications (not recommended for alarms)
    case ephemeral      // iOS 14+ App Clips only
}
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| UILocalNotification | UNUserNotificationCenter | iOS 10 (2016) | Old API deprecated, new API is standard |
| Checking authorizationStatus synchronously | async/await getNotificationSettings() | iOS 15 (2021) | Cleaner async code |
| AppDelegate for lifecycle | SwiftUI scenePhase | iOS 14 (2020) | Native SwiftUI pattern |

**Deprecated/outdated:**
- UILocalNotification: Deprecated since iOS 10, removed in iOS 14
- UIApplication.shared.scheduleLocalNotification: Use UNUserNotificationCenter.add() instead
- Synchronous permission checks: Use async/await pattern

## Open Questions

1. **Custom alarm sounds (Phase 3 concern)**
   - What we know: UNNotificationSound can use custom .caf/.wav files up to 30 seconds
   - What's unclear: Exact iOS system sound file paths for built-in sounds
   - Recommendation: Use .default for Phase 2, research custom sounds in Phase 3 (AUDIO-01)

2. **Notification when timer completes while app is active**
   - What we know: Can suppress notification banner via delegate
   - What's unclear: Best UX - show banner anyway, or custom in-app completion state?
   - Recommendation: Show banner even when active (consistent experience, user expects alarm)

## Sources

### Primary (HIGH confidence)
- Apple UserNotifications Framework - UNUserNotificationCenter, UNTimeIntervalNotificationTrigger APIs
- Kodeco Tutorial (https://www.kodeco.com/21458686-local-notifications-getting-started) - Implementation patterns
- Hacking with Swift - scenePhase documentation

### Secondary (MEDIUM confidence)
- GitHub repository patterns - MVVM + Combine + Local Notifications standard approach
- Use Your Loaf (https://useyourloaf.com/blog/local-notifications-with-ios-10/) - Trigger types and cancellation

### Tertiary (LOW confidence)
- Community patterns for timer apps - verified against official documentation

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH - UserNotifications is the only correct approach for iOS
- Architecture: HIGH - Patterns verified against Apple documentation
- Pitfalls: MEDIUM - Based on common issues in timer app implementations

**Research date:** 2026-02-20
**Valid until:** 2026-04-20 (UserNotifications API is stable, unlikely to change)
