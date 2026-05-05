# Roadmap: Custom Shell

## Overview

This roadmap delivers a maintainable personal shell by locking in the Illogical Impulse upstream model first, then stabilizing the two Caelestia-inspired surfaces that matter for v1, and finally proving the result can still absorb upstream changes without broad conflict fallout.

## Phases

**Phase Numbering:**
- Integer phases (1, 2, 3): Planned milestone work
- Decimal phases (2.1, 2.2): Urgent insertions (marked with INSERTED)

Decimal phases appear between their surrounding integers in numeric order.

- [ ] **Phase 1: Upstream-Safe Foundation** - Establish the fork workflow and confine custom seams to explicit ownership boundaries.
- [ ] **Phase 2: Launcher Completion** - Deliver a daily-driver Caelestia-style launcher on Illogical Impulse services.
- [ ] **Phase 3: Top Overlay V1** - Deliver the top hover overlay with media, stats, and calendar.
- [ ] **Phase 4: Native-Fit Validation** - Audit the imported surfaces against the target behavior and keep them native to Illogical Impulse patterns.
- [ ] **Phase 5: Upstream Sync Rehearsal** - Prove the customized shell can still integrate upstream changes practically.

## Phase Details

### Phase 1: Upstream-Safe Foundation
**Goal**: The repository can follow the real Illogical Impulse upstream while keeping custom shell work isolated to thin, clearly owned seams.
**Depends on**: Nothing (first phase)
**Requirements**: UPST-01, UPST-02, UPST-03, ARCH-02, ARCH-03
**Success Criteria** (what must be TRUE):
  1. Maintainer can track the real Illogical Impulse repository as `upstream` while keeping this fork as `origin`.
  2. Maintainer can follow a documented update workflow to fetch and integrate upstream changes without guesswork.
  3. Custom launcher and overlay code live in explicit module boundaries, and shared upstream files stay limited to thin wiring or adapter edits.
**Plans**:
  - 01-01: Upstream-Safe Foundation — Wave 1, covers UPST-01, UPST-02, UPST-03, ARCH-02, ARCH-03

### Phase 2: Launcher Completion
**Goal**: Users can rely on a Caelestia-inspired launcher that feels native inside the Illogical Impulse shell.
**Depends on**: Phase 1
**Requirements**: LAUN-01, LAUN-02, LAUN-03, LAUN-04, LAUN-05
**Success Criteria** (what must be TRUE):
  1. User can open the launcher from the shell and use it as a primary app launcher.
  2. User sees the Caelestia-style launcher layout and interaction model selected for this project.
  3. User can search for installed applications and launch them through the existing Illogical Impulse service layer.
  4. Launcher-driven commands, actions, wallpaper behaviors, and dismissal all execute cleanly and return focus predictably.
**Plans**: TBD
**UI hint**: yes

### Phase 3: Top Overlay V1
**Goal**: Users can access a stable top-triggered overlay for quick daily shell interactions.
**Depends on**: Phase 2
**Requirements**: OVER-01, OVER-02, OVER-03, OVER-04, OVER-05
**Success Criteria** (what must be TRUE):
  1. User can reveal and dismiss the top hover or top-triggered overlay consistently from the shell.
  2. User can view and control current media playback from the overlay through the existing shell service layer.
  3. User can view system stats in the overlay sourced from the existing shell service layer.
  4. User can view calendar or date context in the overlay, and focus returns cleanly after closing it.
**Plans**: TBD
**UI hint**: yes

### Phase 4: Native-Fit Validation
**Goal**: The imported launcher and overlay behave like first-class Illogical Impulse features rather than a parallel Caelestia subsystem.
**Depends on**: Phase 3
**Requirements**: ARCH-01, VALD-01
**Success Criteria** (what must be TRUE):
  1. User experiences both imported surfaces through Illogical Impulse services and configuration patterns rather than separate donor-side subsystems.
  2. Maintainer has an explicit audit of the current launcher and top-drawer behavior against the Caelestia-inspired target, with remaining gaps either resolved or deliberately deferred.
  3. User-facing interactions across launcher and overlay feel consistent enough with the rest of the shell for daily-driver use.
**Plans**: TBD
**UI hint**: yes

### Phase 5: Upstream Sync Rehearsal
**Goal**: The customized shell proves it can still absorb Illogical Impulse upstream updates without losing maintainability.
**Depends on**: Phase 4
**Requirements**: VALD-02
**Success Criteria** (what must be TRUE):
  1. Maintainer can rehearse an upstream integration against the customized repo and confirm the sync path remains practical.
  2. Maintainer can identify that any resulting conflicts stay concentrated in the expected custom-owned integration zones.
**Plans**: TBD

## Progress

**Execution Order:**
Phases execute in numeric order: 1 → 1.1 → 2 → 2.1 → 3 → 4 → 5

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 1. Upstream-Safe Foundation | 0/1 | Planned | - |
| 2. Launcher Completion | 0/TBD | Not started | - |
| 3. Top Overlay V1 | 0/TBD | Not started | - |
| 4. Native-Fit Validation | 0/TBD | Not started | - |
| 5. Upstream Sync Rehearsal | 0/TBD | Not started | - |
