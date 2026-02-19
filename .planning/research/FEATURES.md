# Feature Research

**Domain:** iOS Countdown Timer Apps
**Researched:** 2026-02-19
**Confidence:** MEDIUM

## Feature Landscape

### Table Stakes (Users Expect These)

Features users assume exist. Missing these = product feels incomplete.

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Visual countdown display | All timer apps show remaining time prominently | LOW | Large, readable digits showing MM:SS or HH:MM:SS |
| Start/Pause control | Standard playback pattern users know | LOW | Single button that toggles state |
| Stop/Reset control | Users need to cancel or start over | LOW | Separate from pause - returns to initial time |
| Completion notification | Users expect alert when time expires | MEDIUM | Local notification + sound, must work in background |
| Custom time input | Users need flexibility beyond presets | MEDIUM | Number pad or picker wheel input |
| Sound selection | Users want control over alarm sound | MEDIUM | System sounds + silent option, iOS provides built-in sounds |
| Background execution | Timer must work when app not visible | HIGH | Requires background modes, notification scheduling, state preservation |
| Screen wake lock | During active countdown, screen stays on | LOW | iOS UIApplication.shared.isIdleTimerDisabled |
| Time presets/quick buttons | Faster than typing for common durations | LOW | 1min, 5min, 10min, 30min, 1hr typical |
| Resume on app reopen | If paused and user returns, state preserved | MEDIUM | State persistence in UserDefaults or similar |

### Differentiators (Competitive Advantage)

Features that set the product apart. Not required, but valued.

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| Minimal/dark aesthetic | Reduces visual clutter, focus-friendly | LOW | Aligns with stated UI goal - simple color palette, clean typography |
| Haptic feedback on controls | Tactile confirmation improves UX | LOW | Use UIFeedbackGenerator for button taps |
| Live Activity (lock screen) | See timer without unlocking phone | HIGH | iOS 16+ Live Activities API, requires dynamic island support |
| Custom preset management | Save frequently-used durations | MEDIUM | Persistent storage + UI for managing presets |
| Percentage/progress ring | Alternative visualization to digits | MEDIUM | Circular progress indicator shows completion percentage |
| Interval alerts | Notify at milestones (halfway, 5min left) | MEDIUM | Multiple notification scheduling, cancellation on stop |
| Timer history log | Review past sessions for tracking | MEDIUM | CoreData or SwiftData storage, list view |
| Gesture controls | Swipe to reset, long-press to edit | LOW | Natural interaction but requires discoverability |
| Sound volume control | Independent from system volume | MEDIUM | AVAudioPlayer with custom volume, requires audio session management |
| Vibration patterns | Custom vibration on completion | LOW | AudioServicesPlaySystemSound with vibration patterns |
| Widget support | Start timer from home screen | HIGH | WidgetKit, requires widget target, limits on interactivity |
| Apple Watch companion | Control timer from wrist | HIGH | WatchKit app, WatchConnectivity framework for sync |

### Anti-Features (Commonly Requested, Often Problematic)

Features that seem good but create problems.

| Feature | Why Requested | Why Problematic | Alternative |
|---------|---------------|-----------------|-------------|
| Multiple simultaneous timers | "I need to track multiple things" | Confusing UI, notification chaos, defeats single-purpose focus | Single timer only - users can use Clock app for multiple needs |
| Complex scheduling (recurring timers) | "I want it to auto-start daily" | Scope creep into calendar/reminder territory | Keep simple - users tap to start. Notifications can remind to start. |
| Social features (sharing, leaderboards) | "Compete with friends on focus time" | Privacy concerns, engagement pressure, backend complexity | Pure utility - timer is a tool, not a social network |
| Heavy customization (themes, fonts) | "Let me personalize everything" | Dilutes focused aesthetic, maintenance burden | One well-designed theme (dark minimal) - consistency is the feature |
| Timer templates with names/categories | "Label this 'Workout' vs 'Cooking'" | Database complexity, forces organization when users want quick start | Quick presets by duration only - labels add cognitive overhead |
| Subscription model for basic features | "Monetization opportunity" | Timer is commodity feature, users expect free or one-time purchase | Single-purpose utility should be free or paid-upfront, not recurring revenue |
| Cloud sync | "Sync across devices" | Backend infrastructure, accounts, privacy | Local-only for MVP - timer state is transient, not document-like |
| Elaborate animations | "Make it fun and engaging" | Distracts from core purpose (focus/timing), battery drain | Subtle animations only - timer should disappear into background |

## Feature Dependencies

```
[Background Execution]
    └──requires──> [Completion Notification] (notification triggers when timer expires in background)
    └──requires──> [State Persistence] (must restore timer state if app terminated)

[Custom Time Input]
    └──enables──> [Preset Management] (save custom times as presets)

[Screen Wake Lock]
    └──requires──> [Active Timer Detection] (only keep awake during countdown, not when paused/stopped)

[Live Activity]
    └──requires──> [Background Execution] (must update lock screen while backgrounded)
    └──requires──> [State Persistence] (survives app termination)

[Timer History]
    └──requires──> [Completion Notification] (log entry created on timer completion)
    └──requires──> [State Persistence] (store completed sessions)

[Widget Support]
    └──requires──> [Background Execution] (widget launches timer that runs independently)
    └──requires──> [State Persistence] (widget reads current timer state)
```

### Dependency Notes

- **Background Execution is foundational:** Most advanced features depend on the timer continuing when app is not visible. This is technically complex (requires notification scheduling, not true continuous background execution for countdown timers).
- **State Persistence enables reliability:** Users expect timer to survive app termination, device lock, interruptions. Store: remaining time, start time, pause state, selected sound.
- **Live Activity enhances Background Execution:** Only valuable if timer already works in background. High implementation cost - prioritize after core works.
- **Notification is the completion mechanism:** In iOS, countdown timers typically use scheduled local notifications (UNTimeIntervalNotificationTrigger) rather than continuous background tasks.

## MVP Definition

### Launch With (v1)

Minimum viable product - what's needed to validate the concept.

- [x] **Visual countdown display** - Large, readable time remaining (MM:SS format)
- [x] **Start/Pause button** - Single toggle for controlling countdown
- [x] **Stop/Reset button** - Cancel and return to initial time
- [x] **Custom time input** - Number pad entry for any duration
- [x] **Preset time buttons** - 1min, 5min, 10min, 30min, 1hr quick access
- [x] **Completion notification** - Local notification with sound when timer expires
- [x] **Background execution** - Timer continues when app not visible
- [x] **Screen wake lock** - Screen stays on during active countdown
- [x] **Sound selection** - Choose from iOS system sounds + silent mode
- [x] **Dark minimal UI** - Clean, distraction-free interface as specified
- [x] **State persistence** - Timer survives app termination/reopen

**Rationale:** These features deliver the core use cases (cooking, workouts, focus sessions) with no compromises. All are table stakes except dark UI, which is the stated differentiator. This is enough to be competitive with built-in iOS Clock timer.

### Add After Validation (v1.x)

Features to add once core is working and users provide feedback.

- [ ] **Haptic feedback** - Add when polishing interaction details (low effort, nice-to-have)
- [ ] **Progress ring visualization** - Alternative to digits, add if users request visual progress
- [ ] **Gesture controls** - Swipe-to-reset, long-press shortcuts for power users
- [ ] **Custom preset management** - If users report wanting more than 5 default presets
- [ ] **Vibration patterns** - Custom vibration on completion for silent environments
- [ ] **Sound volume control** - If users report iOS system volume isn't flexible enough

**Trigger:** User feedback indicates these would improve daily use. None are required for core functionality.

### Future Consideration (v2+)

Features to defer until product-market fit is established.

- [ ] **Live Activity/Dynamic Island** - High complexity, iOS 16+ only, nice-to-have
- [ ] **Widget support** - Requires separate widget target, adds maintenance burden
- [ ] **Timer history log** - Only if users want to track/review past sessions
- [ ] **Interval alerts** - Niche use case, adds notification complexity
- [ ] **Apple Watch companion** - Separate platform, 2x development effort

**Why defer:** High implementation cost relative to user value at MVP stage. Live Activity and Widgets require iOS 16+ and have complex APIs. Watch app doubles platform maintenance. History/logs suggest feature creep into productivity territory.

## Feature Prioritization Matrix

| Feature | User Value | Implementation Cost | Priority |
|---------|------------|---------------------|----------|
| Visual countdown display | HIGH | LOW | P1 |
| Start/Pause control | HIGH | LOW | P1 |
| Stop/Reset control | HIGH | LOW | P1 |
| Custom time input | HIGH | MEDIUM | P1 |
| Preset buttons | HIGH | LOW | P1 |
| Completion notification | HIGH | MEDIUM | P1 |
| Background execution | HIGH | HIGH | P1 |
| Screen wake lock | HIGH | LOW | P1 |
| Sound selection | HIGH | MEDIUM | P1 |
| Dark minimal UI | MEDIUM | LOW | P1 |
| State persistence | HIGH | MEDIUM | P1 |
| Haptic feedback | MEDIUM | LOW | P2 |
| Progress ring | MEDIUM | MEDIUM | P2 |
| Gesture controls | MEDIUM | LOW | P2 |
| Custom preset management | MEDIUM | MEDIUM | P2 |
| Vibration patterns | LOW | LOW | P2 |
| Sound volume control | MEDIUM | MEDIUM | P2 |
| Live Activity | LOW | HIGH | P3 |
| Widget support | MEDIUM | HIGH | P3 |
| Timer history | LOW | MEDIUM | P3 |
| Interval alerts | LOW | MEDIUM | P3 |
| Apple Watch app | LOW | HIGH | P3 |

**Priority key:**
- P1: Must have for launch - table stakes features
- P2: Should have, add when polishing - low-effort enhancements
- P3: Nice to have, future consideration - high effort or niche value

## Competitor Feature Analysis

| Feature | iOS Clock | Focus Timer | Be Focused | Our Approach |
|---------|-----------|-------------|------------|--------------|
| Visual countdown | Standard digits | Large circular progress | Split screen (ring + digits) | Large digits (MM:SS), minimal |
| Presets | Recents only | Customizable favorites | Pomodoro presets | 5 fixed presets (1/5/10/30/60min) |
| Background execution | Yes (notifications) | Yes | Yes | Yes (scheduled notifications) |
| Sound selection | Extensive library | System sounds | Custom sounds + music | iOS system sounds (keep simple) |
| Dark mode | System preference | In-app toggle | In-app toggle | Dark only (consistent aesthetic) |
| Multiple timers | Yes | No (single focus timer) | Yes (task list) | No (single timer, aligned with focus) |
| History/logging | No | Yes (session tracking) | Yes (productivity stats) | No (defer to avoid feature creep) |
| Widgets | Yes | Yes | Yes | Defer (v2+ feature) |
| Watch app | Yes | Yes | Yes | Defer (v2+ feature) |
| Monetization | Free (built-in) | Free + Pro ($5 one-time) | Free + Premium (subscription) | Free initially, one-time purchase later |

**Competitive positioning:** Most like "Focus Timer" - single-purpose, minimal UI, one timer at a time. Differentiate through ultra-clean dark aesthetic and simplicity (no productivity tracking, no categories, no friction).

**Market gap:** Existing timers either try to do too much (task management, statistics, social features) or have cluttered UI. Opportunity: beautifully minimal countdown timer that gets out of the user's way.

## Sources

- **Domain knowledge:** Analysis based on common patterns in iOS timer apps (Clock, Focus Timer, Timers, Be Focused, Structured)
- **iOS capabilities:** UIKit UIApplication.isIdleTimerDisabled, UserNotifications framework (UNTimeIntervalNotificationTrigger), AVFoundation for sounds
- **Project context:** Requirements specified (single timer, pause/restart/stop, preset + custom, screen wake, background, alarm, dark minimal)
- **Confidence level:** MEDIUM - Based on ecosystem knowledge and iOS development patterns, but specific competitor feature verification limited to memory/training data. Would increase confidence with app store analysis and user reviews.

**Note:** Background execution on iOS uses scheduled notifications (UNTimeIntervalNotificationTrigger), not continuous background tasks. Timer doesn't literally "run" in background - app schedules notification for completion time, updates UI when foregrounded. This is standard pattern for countdown timers and works reliably.

---
*Feature research for: iOS Countdown Timer App*
*Researched: 2026-02-19*
