# Timer App

## What This Is

A countdown timer app for iPhone that provides a simple, focused timing experience. Single timer with pause, restart, and stop controls, preset time buttons plus custom entry, and alarm sounds when complete. Built for general-purpose timing — cooking, workouts, focus sessions.

## Core Value

The timer must count down reliably and fire its alarm when complete, even if the app is in the background.

## Requirements

### Validated

(None yet — ship to validate)

### Active

- [ ] Countdown timer with visual display
- [ ] Pause, restart, and stop controls
- [ ] Preset time buttons (quick selection)
- [ ] Custom time entry (manual input)
- [ ] Screen stays awake during active countdown
- [ ] Background execution (timer continues when app not visible)
- [ ] Alarm fires when timer completes
- [ ] 6 alarm sound options (iOS system sounds)
- [ ] Dark, minimal UI aesthetic

### Out of Scope

- Multiple simultaneous timers — keeping it simple with single timer
- Custom alarm sounds — using built-in iOS system sounds only
- Timer history/logging — no need to track past timers
- Widgets — v1 focuses on main app experience

## Context

- Target platform: iPhone (iOS)
- Use cases: cooking, workouts, focus/productivity sessions
- User wants the app for personal use
- Screen wake lock needed during active countdown
- Background notifications required for alarm when app not visible

## Constraints

- **Platform**: iOS only — iPhone app
- **Tech**: Must support background execution and local notifications
- **Design**: Dark mode, minimal aesthetic

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| Single timer only | Simplicity over feature bloat | — Pending |
| iOS system sounds | No need to source/license custom audio | — Pending |
| Dark mode default | User preference for minimal dark aesthetic | — Pending |

---
*Last updated: 2026-02-19 after initialization*
