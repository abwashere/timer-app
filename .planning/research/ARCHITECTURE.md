# Architecture

**Project:** iOS Timer App
**Researched:** 2026-02-19
**Confidence:** HIGH

## System Overview

```
┌─────────────────────────────────────────────────────────────┐
│                      iOS Timer App                          │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  ┌─────────────┐    ┌─────────────┐    ┌─────────────┐     │
│  │   Timer     │    │   UI        │    │   System    │     │
│  │   Engine    │───▶│   Layer     │◀───│   Services  │     │
│  └─────────────┘    └─────────────┘    └─────────────┘     │
│        │                   │                  │             │
│        │                   │                  │             │
│        ▼                   ▼                  ▼             │
│  ┌─────────────┐    ┌─────────────┐    ┌─────────────┐     │
│  │ Foundation  │    │  SwiftUI    │    │ User        │     │
│  │ .Timer      │    │  Views      │    │ Notifications│    │
│  │ + Combine   │    │             │    │             │     │
│  └─────────────┘    └─────────────┘    └─────────────┘     │
│                                                             │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
                    ┌─────────────────┐
                    │    iOS System   │
                    │  (Background,   │
                    │   Audio, etc.)  │
                    └─────────────────┘
```

## Components

### 1. Timer Engine
**Responsibility:** Countdown logic, time calculations, state management

| Component | Technology | Purpose |
|-----------|------------|---------|
| TimerManager | ObservableObject | Central timer state and logic |
| Time Calculator | Foundation.Date | End-date-based countdown (not decrementing integers) |
| State Publisher | Combine | Reactive updates to UI |

**Key design decision:** Calculate remaining time from `endDate - Date.now` rather than decrementing a counter. This ensures accuracy after app backgrounding and avoids drift.

### 2. UI Layer
**Responsibility:** Display, user interaction, visual feedback

| Component | Technology | Purpose |
|-----------|------------|---------|
| TimerView | SwiftUI View | Main countdown display |
| ControlsView | SwiftUI View | Start/pause/stop buttons |
| TimeInputView | SwiftUI View | Preset buttons + custom picker |
| AlarmPickerView | SwiftUI View | Sound selection |
| SettingsView | SwiftUI View | Alarm preferences |

**State flow:** TimerManager (@StateObject) → SwiftUI Views (@Published properties)

### 3. System Services
**Responsibility:** iOS integration, background support, audio

| Component | Technology | Purpose |
|-----------|------------|---------|
| NotificationService | UserNotifications | Schedule/cancel completion alerts |
| ScreenWakeService | UIApplication | Prevent screen lock during countdown |
| SoundService | UNNotificationSound | Alarm sound selection |

**Critical:** Notifications must be scheduled when timer starts, not at completion. iOS handles background delivery.

## Data Flow

```
User Input → TimerManager → UI Updates
     │              │
     │              ├──▶ NotificationService (schedule alarm)
     │              └──▶ ScreenWakeService (enable wake lock)
     │
     └── Timer Complete → Notification fires → User hears alarm
```

### State Management

```swift
@StateObject TimerManager:
  - remainingTime: TimeInterval (computed from endDate)
  - endDate: Date? (when timer will complete)
  - state: TimerState (idle, running, paused)
  - selectedPreset: Duration?
  - selectedAlarmSound: AlarmSound
```

### Background Execution Flow

```
Timer Started:
  1. Calculate endDate = Date.now + duration
  2. Schedule UNNotification for endDate
  3. Enable screen wake lock (foreground only)
  4. Start UI update timer (Foundation.Timer)

App Backgrounded:
  1. UI timer stops (iOS suspends app)
  2. Notification still scheduled in iOS
  3. Screen wake lock has no effect

App Foregrounded:
  1. Recalculate remainingTime from endDate
  2. Resume UI updates
  3. Re-enable screen wake lock

Timer Completes (backgrounded):
  1. iOS delivers notification
  2. User sees alert, hears sound
  3. App state updated when reopened

Timer Stopped Early:
  1. Cancel scheduled notification
  2. Disable screen wake lock
  3. Reset state to idle
```

## File Structure

```
timer-app/
├── TimerApp.swift              # App entry point
├── ContentView.swift           # Root view
├── Models/
│   ├── TimerState.swift        # Timer state enum
│   └── AlarmSound.swift        # Sound options
├── ViewModels/
│   └── TimerManager.swift      # Observable timer logic
├── Views/
│   ├── TimerView.swift         # Countdown display
│   ├── ControlsView.swift      # Buttons
│   ├── TimeInputView.swift     # Preset + custom input
│   └── AlarmPickerView.swift   # Sound selection
├── Services/
│   ├── NotificationService.swift  # UNUserNotificationCenter
│   └── ScreenWakeService.swift    # isIdleTimerDisabled
└── Extensions/
    └── TimeInterval+Format.swift  # Display formatting
```

## Build Order

| Phase | Components | Reason |
|-------|------------|--------|
| 1 | TimerManager, TimerView, ControlsView | Core countdown logic must work first |
| 2 | TimeInputView (presets + custom) | Users need to set durations |
| 3 | NotificationService, background handling | Core value: alarm must fire |
| 4 | ScreenWakeService | Prevents screen lock |
| 5 | AlarmPickerView, SoundService | Sound selection |
| 6 | UI polish, dark theme | Aesthetic refinement |

**Rationale:** Build vertically first (working timer) before horizontal features (sounds, presets). Notification integration is critical path and should be validated early.

## Integration Points

### iOS System Integration

| Feature | iOS API | Notes |
|---------|---------|-------|
| Background alarm | UNUserNotificationCenter | Request permission early |
| Screen wake | UIApplication.isIdleTimerDisabled | Set/unset on timer state change |
| System sounds | UNNotificationSound | Predefined iOS sounds |
| App lifecycle | ScenePhase | Handle foreground/background transitions |

### Notification Permission Flow

```
App Launch:
  1. Check authorization status
  2. If not determined: request permission
  3. If denied: show settings prompt when user tries to start timer

Timer Start (if not authorized):
  1. Alert user that alarm won't work in background
  2. Offer to open Settings
  3. Timer works in foreground only
```

## Constraints

- **No server:** Pure client-side app, all state local
- **No database:** In-memory state sufficient, notifications persist via iOS
- **Single timer:** No concurrent timer management needed
- **iOS 17+:** Modern SwiftUI features, simpler compatibility

## Anti-Patterns to Avoid

| Anti-Pattern | Why Problematic | Correct Approach |
|--------------|-----------------|------------------|
| Decrementing counter | Drifts over time, wrong after background | Calculate from endDate |
| Background audio session | Battery drain, App Store rejection | Use notifications |
| AppDelegate lifecycle | Deprecated in SwiftUI apps | Use ScenePhase |
| Polling for completion | Wasteful, inaccurate | Timer.publish() + Combine |

---
*Architecture research for: iOS Timer App*
*Researched: 2026-02-19*
*Research mode: Ecosystem (Architecture dimension)*
