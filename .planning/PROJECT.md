# Custom Shell

## What This Is

This project is a personal Quickshell-based desktop shell built on top of the existing Illogical Impulse shell codebase. The goal is to keep Illogical Impulse as the upstream foundation, selectively port the best launcher and overlay ideas from Caelestia, and shape the result into a daily-driver shell that remains practical to rebase as upstream evolves.

The shell is for one machine and one user for now. Ported features should feel native inside the Illogical Impulse architecture instead of introducing a second parallel shell system.

## Core Value

Keep a highly customized personal shell that can still pull upstream Illogical Impulse changes with merge conflicts isolated to clearly owned custom modules.

## Requirements

### Validated

- ✓ Quickshell-based shell runtime boots and composes panel families on top of shared singleton services — existing
- ✓ Illogical Impulse configuration, service, and module structure already supports a daily-use Hyprland shell with bars, overlays, widgets, and settings surfaces — existing
- ✓ Existing shell services already integrate core desktop capabilities such as launcher search, media control, notifications, networking, weather, audio, and system state through the Illogical Impulse architecture — existing

### Active

- [ ] Keep Illogical Impulse as the authoritative upstream base for this repository
- [ ] Restructure custom work so upstream syncs and rebases keep conflicts localized to custom-owned modules and integration seams
- [ ] Port the Caelestia launcher UI and behavior into this shell while adapting its underlying logic to Illogical Impulse services and patterns
- [ ] Add a top hover overlay inspired by Caelestia with v1 content for media controls, system stats, and calendar
- [ ] Prefer service and module adaptation over wholesale subsystem copying so imported features feel native to the Illogical Impulse system
- [ ] Reach a v1 daily-driver state where the shell is comfortable for personal use and upstream Illogical Impulse changes remain manageable

### Out of Scope

- Publishing a polished multi-user or distro-ready shell package — personal use comes first and portability can be addressed later
- Preserving Caelestia internals exactly as-is — easier rebases matter more than maintaining one-to-one implementation parity
- Broad feature imports from Caelestia beyond the launcher and top hover overlay in v1 — keep the first milestone disciplined

## Context

The current repository is a brownfield Hyprland/Quickshell shell centered on Illogical Impulse patterns: singleton-backed shared services, file-backed config, panel-family composition, and extensive desktop integration through QML services and shell helpers. A codebase map already exists under `.planning/codebase/` and shows the shell is tightly coupled to the Illogical Impulse runtime shape rather than being a clean plugin system.

The desired direction is not to maintain two equal upstreams. Illogical Impulse should remain the base, while Caelestia acts as a donor for selected UX surfaces. Initial inspection of `/home/kolby/caelestia-shell` shows the launcher is not a drop-in component and depends on broader Caelestia config, component, and service conventions, so porting will likely require selective UI import plus service adaptation rather than direct folder copying.

Maintainability is central to the project. The user wants to keep pulling upstream Illogical Impulse changes and avoid turning this repository into an unmergeable fork. That implies clear ownership boundaries, explicit integration seams, and restraint about editing high-churn upstream files unless necessary.

## Constraints

- **Upstream Strategy**: Illogical Impulse must remain the primary upstream base — the repo should stay structurally compatible with pulling future upstream changes
- **Architecture**: Ported Caelestia features must be adapted onto Illogical Impulse services and composition patterns — importing a second shell architecture would increase merge and maintenance cost
- **Scope**: v1 only needs the Caelestia launcher and a top hover overlay with media controls, system stats, and calendar — narrower scope keeps the first roadmap realistic
- **Audience**: The shell is personal-only for now — no need to optimize early for broad installability
- **Rebase Priority**: Easier rebases are more important than exact Caelestia parity — this drives tradeoffs in structure and implementation
- **Platform**: Linux + Hyprland + Quickshell environment — the shell remains tied to the current desktop stack

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| Keep Illogical Impulse as the upstream base | The user wants to continue pulling upstream changes into this repo | — Pending |
| Treat Caelestia as a selective donor, not a second upstream | Two active upstream architectures would make maintenance and merging harder | — Pending |
| Port the actual Caelestia launcher UX, but adapt underlying logic to Illogical Impulse patterns | The user wants the Caelestia launcher specifically, but long-term maintainability matters more than a raw copy | — Pending |
| Build the top hover overlay as a focused v1 surface with media controls, system stats, and calendar | This captures the desired user-facing value without widening scope too early | — Pending |
| Optimize the repo for isolated custom-module conflicts during upstream sync | This is the explicit definition of success for v1 daily-driver use | — Pending |

## Evolution

This document evolves at phase transitions and milestone boundaries.

**After each phase transition** (via `$gsd-transition`):
1. Requirements invalidated? → Move to Out of Scope with reason
2. Requirements validated? → Move to Validated with phase reference
3. New requirements emerged? → Add to Active
4. Decisions to log? → Add to Key Decisions
5. "What This Is" still accurate? → Update if drifted

**After each milestone** (via `$gsd-complete-milestone`):
1. Full review of all sections
2. Core Value check — still the right priority?
3. Audit Out of Scope — reasons still valid?
4. Update Context with current state

---
*Last updated: 2026-05-04 after initialization*
