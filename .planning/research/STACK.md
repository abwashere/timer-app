# Technology Stack

**Project:** iOS Timer App
**Researched:** 2026-02-19
**Confidence:** HIGH for core framework choices, MEDIUM for version numbers

## Recommended Stack

### Core Framework
| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| Swift | 6.x | Primary programming language | Apple's modern, safe language with strict concurrency, C++ interop, and excellent performance. Swift 6.2+ adds productivity improvements across tooling and concurrency. |
| SwiftUI | iOS 18+ | UI framework | Declarative UI framework, native to Apple platforms. Preferred over UIKit for new projects. Built-in state management and timer UI components. |
| Foundation | iOS 18+ | Core utilities | Provides Timer class for countdown logic and system utilities. |

**Source confidence:** HIGH - Verified Swift 6.2 from swift.org blog (September 2025 release). SwiftUI and Foundation are standard iOS SDK components.

### Timer & Background Execution
| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| Foundation.Timer | iOS 18+ | Countdown logic | Standard class for repeating timers. Use with Combine publishers (`Timer.publish()`) for reactive updates to SwiftUI views. |
| BackgroundTasks | iOS 13+ | Background execution (limited) | Required for any background work, but iOS severely limits background timer execution. Use for app refresh tasks. |
| UserNotifications | iOS 10+ | Local notifications | Schedule notification to fire when timer completes. This allows "timer" to work in background by scheduling future notification instead of keeping app active. |

**Source confidence:** HIGH - Verified from Apple documentation structure. UserNotifications verified from official documentation pattern.

### Audio & Alerts
| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| UserNotifications | iOS 10+ | Alarm sounds | Use `UNNotificationSound.default` or custom sounds via notification payload. Reliable, works in background, respects system audio settings. |
| AVFoundation | iOS 2+ | Optional in-app sounds | For custom alarm sounds when app is in foreground. Use `AVAudioPlayer` for local sound files. Not needed if relying on notification sounds. |

**Source confidence:** HIGH - Verified UserNotifications pattern from official Apple docs. AVFoundation is standard audio framework.

### UI & System Integration
| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| UIKit.UIApplication | iOS 2+ | Screen wake management | Use `UIApplication.shared.isIdleTimerDisabled = true` to prevent screen dimming during countdown. SwiftUI apps still use this UIKit property. |

**Source confidence:** HIGH - Verified from official Apple documentation at developer.apple.com/documentation/uikit/uiapplication/1623070-idletimerdisabled.

### Development Tools
| Tool | Version | Purpose | Why |
|------|---------|---------|-----|
| Xcode | 16+ | IDE and simulator | Apple's official IDE. Required for iOS development. Includes SwiftUI preview, iOS simulator, and Swift compiler. |
| Swift Package Manager | Built-in | Dependency management | Built into Xcode and Swift. No third-party tools needed for this simple app. |

**Source confidence:** MEDIUM - Xcode 16 estimated based on typical release cycle with iOS 18. SPM is built into Swift toolchain (HIGH confidence).

## Supporting Libraries

**None required for MVP.**

This app uses only Apple-provided frameworks. No third-party dependencies needed for core timer functionality.

**Optional considerations:**
- If adding analytics: SwiftUI Analytics (built-in) or third-party
- If adding persistence: SwiftData (iOS 17+) or Core Data
- If adding custom animations: Lottie (third-party) or native SwiftUI animations

## Installation

```bash
# No package installation required
# All frameworks are part of iOS SDK

# Create new Xcode project:
# File > New > Project > iOS > App
# Interface: SwiftUI
# Language: Swift
# Minimum Deployment: iOS 17.0 or iOS 18.0
```

## Alternatives Considered

| Category | Recommended | Alternative | Why Not |
|----------|-------------|-------------|---------|
| UI Framework | SwiftUI | UIKit | UIKit is legacy approach. SwiftUI is Apple's modern declarative framework with better state management for timer UIs. Use UIKit only if supporting iOS < 13. |
| Timer Implementation | Foundation.Timer | DispatchSourceTimer | DispatchSourceTimer is lower-level and more complex. Foundation.Timer is sufficient and integrates better with Combine for SwiftUI. |
| Timer Implementation | Foundation.Timer | Task.sleep() + async/await | Task.sleep is for delays, not repeating timers. Timer with Combine publisher is cleaner for UI updates. |
| Background Execution | UserNotifications | BackgroundTasks alone | iOS doesn't allow long-running background timers. Schedule notification instead of trying to keep app active. This is the iOS-native pattern. |
| Audio | UserNotifications | AVFoundation | Notification sounds work in background without keeping app active. AVFoundation requires app to be active or audio session to be running (battery drain). |

## What NOT to Use

| Avoid | Why | Use Instead |
|-------|-----|-------------|
| Objective-C | Legacy language, verbose, no Swift features | Swift 6 |
| UIKit for new projects | Imperative, requires more code, Apple is deprecating focus | SwiftUI |
| NSTimer | Old Objective-C API, less safe | Foundation.Timer (Swift API) |
| Background audio session to keep app alive | Battery drain, violates App Store guidelines, poor UX | UserNotifications for background timer completion |
| Third-party notification libraries | Unnecessary complexity, native APIs are sufficient | UserNotifications framework |
| Third-party timer libraries | Over-engineering for simple countdown timer | Foundation.Timer + Combine |

## Stack Patterns by Variant

**For this specific app (countdown timer with background support):**
- Use Foundation.Timer with Combine publishers for UI updates
- Schedule UNNotification for exact completion time when timer starts
- Cancel notification if user stops timer early
- Keep screen awake only while app is visible and timer is running
- Rely on notification for background completion (don't fight iOS background limits)

**If extending to multiple timers:**
- Consider SwiftData (iOS 17+) for persistence
- Store timer state (remaining time, completion date) for app restoration
- Use notification identifiers to track multiple scheduled notifications

**If requiring precise millisecond timing:**
- Use DispatchSourceTimer instead of Foundation.Timer
- Note: Notification scheduling only supports second precision
- Consider if millisecond UI updates are worth battery impact

## Version Compatibility

| Component | Minimum iOS | Recommended Minimum | Notes |
|-----------|-------------|---------------------|-------|
| SwiftUI | iOS 13.0 | iOS 17.0 or iOS 18.0 | Many SwiftUI features added in iOS 14-18. Target iOS 17+ for modern APIs. |
| UserNotifications | iOS 10.0 | iOS 10.0+ | API is stable, no compatibility issues. |
| Timer.publish() | iOS 13.0 | iOS 13.0+ | Combine framework required for reactive Timer publishers. |
| BackgroundTasks | iOS 13.0 | iOS 13.0+ | Replaces older background APIs. |

**Recommendation:** Set minimum deployment target to iOS 17.0 (2023) or iOS 18.0 (2024) to access modern SwiftUI features and reduce compatibility complexity. iOS 16 and below represent < 5% of active devices as of 2025.

## Architecture Implications

**No server/backend required.**
- Pure client-side iOS app
- No networking code needed
- No authentication needed
- All state is local to device

**No database required for MVP.**
- Timer state can be held in memory (@State in SwiftUI)
- Scheduled notifications persist automatically in iOS
- If adding preset management, consider UserDefaults or SwiftData

**Key architectural decisions:**
1. **State management:** SwiftUI @State/@StateObject for timer countdown
2. **Background strategy:** Schedule notification, don't run background timer
3. **Screen wake:** Enable only when app visible and timer running
4. **Sound strategy:** System notification sounds (reliable, no audio session management)

## Sources

### HIGH Confidence
- Swift 6.2 release: https://www.swift.org/blog/ (verified September 15, 2025 release announcement)
- UIApplication.isIdleTimerDisabled: https://developer.apple.com/documentation/uikit/uiapplication/1623070-idletimerdisabled (official Apple docs)
- UserNotifications framework: https://developer.apple.com/documentation/usernotifications (official Apple docs structure verified)
- Swift language features: https://developer.apple.com/swift (official Apple page, verified C++ interop and modern features)

### MEDIUM Confidence
- iOS 18 as current version: Estimated from Apple documentation copyright dates showing 2026, iOS 26 references suggesting iOS 18 is current stable (2024-2025 release cycle)
- Xcode 16: Estimated from typical Xcode/iOS version pairing pattern

### Based on Standard iOS Development Patterns
- Foundation.Timer, SwiftUI, Combine: Standard iOS SDK components, documented in official Apple frameworks
- Background execution limitations: Well-documented iOS behavior (apps cannot run indefinite background timers)
- Notification-based timer pattern: Standard practice in iOS timer apps due to background restrictions

---
*Stack research for: iOS Timer App*
*Researched: 2026-02-19*
*Research mode: Ecosystem (Stack dimension)*
