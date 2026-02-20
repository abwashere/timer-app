# Phase 1 Research: Core Timer & UI

**Phase:** 1 - Core Timer & UI
**Researched:** 2026-02-19
**Source:** Synthesized from project research (.planning/research/)

## Implementation Approach

### Timer Architecture (Critical)

**Date-based countdown, NOT counter-based:**
```swift
// CORRECT: Calculate remaining from end date
let remainingTime = endDate.timeIntervalSinceNow

// WRONG: Decrement counter (causes drift, breaks on background)
remainingSeconds -= 1
```

**Why:** Counter-based countdown drifts over time and breaks when app backgrounds. Date math is always accurate.

### Core Components

| Component | Technology | Purpose |
|-----------|------------|---------|
| TimerManager | ObservableObject | Central state: endDate, remainingTime, timerState |
| Timer.publish() | Combine + Foundation | UI update ticks (display only, not source of truth) |
| @State/@StateObject | SwiftUI | View binding to timer state |

### Timer States

```swift
enum TimerState {
    case idle       // No timer set, showing input
    case running    // Countdown active
    case paused     // Countdown frozen
}
```

**State transitions:**
- idle → running (start)
- running → paused (pause)
- paused → running (resume)
- running/paused → idle (stop)

### Time Input Approaches

**Preset buttons (TIMER-05):**
- Simple Button views with fixed TimeInterval values
- Presets: 60, 300, 600, 1800, 3600 seconds (1, 5, 10, 30, 60 min)

**Custom picker (TIMER-06):**
- DatePicker with `.countDownTimer` style
- OR custom wheel pickers for hours:minutes:seconds
- DatePicker is simpler but less customizable

### Screen Wake Lock (SCREEN-01)

```swift
// Enable when timer starts
UIApplication.shared.isIdleTimerDisabled = true

// Disable when timer stops/completes
UIApplication.shared.isIdleTimerDisabled = false
```

**Lifecycle:** Enable in `.onAppear` when running, disable in `.onDisappear` and when timer stops.

### Dark Minimal UI (UI-01)

**SwiftUI approach:**
- `.preferredColorScheme(.dark)` on root view
- System colors adapt automatically (Color.primary, Color.secondary)
- Custom colors: dark backgrounds (#000000 or near-black), high contrast text

**Typography:**
- Large countdown: SF Pro Display or system font at 60-80pt
- Use `.monospacedDigit()` to prevent layout shifts during countdown

### File Structure for Phase 1

```
TimerApp/
├── TimerApp.swift              # @main entry
├── ContentView.swift           # Root view
├── Models/
│   └── TimerState.swift        # enum TimerState
├── ViewModels/
│   └── TimerManager.swift      # ObservableObject
└── Views/
    ├── TimerDisplayView.swift  # Large countdown digits
    ├── ControlsView.swift      # Start/pause/stop buttons
    └── TimeInputView.swift     # Presets + custom picker
```

## Requirement Coverage

| Req ID | Implementation |
|--------|----------------|
| TIMER-01 | TimerDisplayView with large Text, .monospacedDigit() |
| TIMER-02 | TimerManager.start() → sets endDate, starts Timer.publish() |
| TIMER-03 | TimerManager.pause() → stores remainingTime, stops timer |
| TIMER-04 | TimerManager.stop() → clears endDate, resets state to idle |
| TIMER-05 | TimeInputView with preset Button array |
| TIMER-06 | TimeInputView with DatePicker(.countDownTimer) |
| UI-01 | .preferredColorScheme(.dark), dark backgrounds, high contrast |
| SCREEN-01 | UIApplication.shared.isIdleTimerDisabled in timer lifecycle |

## Risks & Mitigations

| Risk | Mitigation |
|------|------------|
| Timer drift | Use Date math, not counter decrement |
| Layout jumps during countdown | Use .monospacedDigit() modifier |
| Screen wake battery drain | Only enable during active countdown |
| Pause state loss | Store remainingTime when pausing |

## Open Questions (Resolved)

- **Time picker style:** DatePicker with .countDownTimer is simplest, use custom wheels only if more control needed
- **Timer precision:** Second-level updates sufficient, milliseconds not needed
- **Pause implementation:** Store remaining seconds, recalculate endDate on resume

---
*Phase 1 Research — synthesized from project research*
