# Roadmap: Timer App

## Overview

This roadmap delivers an iOS countdown timer app with dark minimal UI in 3 phases. Phase 1 establishes core timer functionality with date-based countdown architecture, ensuring accuracy and handling all input methods. Phase 2 adds critical background execution via local notifications, enabling the timer to complete and fire alarms even when the app is terminated. Phase 3 completes the experience with sound selection and visual polish (progress ring, animations). The architecture prioritizes correctness over features—date math instead of counter-based countdown prevents drift and ensures reliability across app states.

## Phases

**Phase Numbering:**
- Integer phases (1, 2, 3): Planned milestone work
- Decimal phases (2.1, 2.2): Urgent insertions (marked with INSERTED)

Decimal phases appear between their surrounding integers in numeric order.

- [x] **Phase 1: Core Timer & UI** - Working countdown with controls, presets, custom input, and dark aesthetic
- [x] **Phase 2: Background Execution** - Timer continues and fires alarm when backgrounded or terminated
- [ ] **Phase 3: Audio & Visual Polish** - Sound selection, progress ring, and smooth animations

## Phase Details

### Phase 1: Core Timer & UI
**Goal**: Users can set, start, pause, stop, and monitor a countdown timer with accurate time display
**Depends on**: Nothing (first phase)
**Requirements**: TIMER-01, TIMER-02, TIMER-03, TIMER-04, TIMER-05, TIMER-06, UI-01, SCREEN-01
**Success Criteria** (what must be TRUE):
  1. User sees countdown display with large readable digits showing remaining time in MM:SS format
  2. User can start timer and see countdown progress in real-time without drift
  3. User can pause timer, and countdown freezes at current time
  4. User can stop timer, and countdown resets to zero
  5. User can quickly set duration using preset buttons (1, 5, 10, 30, 60 min)
  6. User can enter custom time using time picker for any duration
  7. Screen stays awake during active countdown and does not auto-lock
  8. App displays dark minimal aesthetic with clean layout
**Plans**: 3 plans in 2 waves

Plans:
- [x] 01-01-PLAN.md — Project setup and core timer logic with date-based countdown
- [x] 01-02-PLAN.md — Timer display and control UI with screen wake lock
- [x] 01-03-PLAN.md — Time input UI with presets and custom picker

### Phase 2: Background Execution
**Goal**: Timer completes and fires alarm notification even when app is backgrounded or force-quit
**Depends on**: Phase 1
**Requirements**: BG-01, BG-02
**Success Criteria** (what must be TRUE):
  1. Timer continues counting down when app is sent to background
  2. Timer continues counting down when screen is locked
  3. User receives notification with alarm sound when timer completes, even if app is terminated
  4. User can grant/deny notification permissions with graceful degradation when denied
  5. Notification is cancelled if user stops timer before completion
**Plans**: 1 plan in 1 wave

Plans:
- [x] 02-01-PLAN.md — NotificationService, TimerManager integration, and scenePhase handling

### Phase 3: Audio & Visual Polish
**Goal**: Users can customize alarm sound and see polished visual feedback during countdown
**Depends on**: Phase 2
**Requirements**: AUDIO-01, UI-02, UI-03
**Success Criteria** (what must be TRUE):
  1. User can choose from 6 iOS system sounds for alarm notification
  2. User can select silent mode (notification without sound)
  3. User sees progress ring visualization that shrinks as time decreases
  4. App has smooth animations when starting, pausing, and stopping timer
  5. Transitions between states (idle, running, paused, complete) feel polished
**Plans**: 2 plans in 2 waves

Plans:
- [ ] 03-01-PLAN.md — Alarm sound selection (AlarmSound enum, NotificationService update, SoundPickerView)
- [ ] 03-02-PLAN.md — Progress ring visualization and state transition animations

## Progress

**Execution Order:**
Phases execute in numeric order: 1 → 2 → 3

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 1. Core Timer & UI | 3/3 | Complete | 2026-02-20 |
| 2. Background Execution | 1/1 | Complete | 2026-02-20 |
| 3. Audio & Visual Polish | 0/2 | Not started | - |
