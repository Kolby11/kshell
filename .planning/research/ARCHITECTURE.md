# Architecture Research

**Domain:** Personal upstream-tracking Quickshell shell fork
**Researched:** 2026-05-04
**Confidence:** HIGH

## Standard Architecture

### System Overview

```text
┌─────────────────────────────────────────────────────────────┐
│                  Illogical Impulse Upstream Base            │
│ shell root, panel families, common widgets, shared services │
├─────────────────────────────────────────────────────────────┤
│                Integration Seams / Adapter Layer            │
│ launcher adapters, overlay adapters, config bridges, IPC    │
├─────────────────────────────────────────────────────────────┤
│                  Custom-Owned Feature Modules               │
│ caelestia-style launcher UI, top hover overlay surfaces     │
├─────────────────────────────────────────────────────────────┤
│                External Processes / Desktop APIs            │
│ Hyprland, Quickshell, app launching, media, system stats    │
└─────────────────────────────────────────────────────────────┘
```

### Component Responsibilities

| Component | Responsibility | Typical Implementation |
|-----------|----------------|------------------------|
| Upstream base | Own the core shell runtime and common platform behavior | Existing `shell.qml`, `panelFamilies/IllogicalImpulseFamily.qml`, `modules/common/**`, `services/**` |
| Integration seams | Translate imported UI needs onto Illogical Impulse services/config | Thin QML adapters, helper singletons, and narrowly edited family wiring |
| Custom launcher module | Own Caelestia-derived launcher visuals and interaction behavior | `modules/ii/launcher/**` or a similarly isolated custom subtree |
| Custom top hover overlay | Own media/stats/calendar dashboard behavior | Extend `modules/ii/topDrawer/**` or adjacent overlay modules with dedicated widgets |

## Recommended Project Structure

```text
modules/
├── ii/
│   ├── launcher/          # custom-owned launcher surface
│   ├── topDrawer/         # custom-owned top hover overlay
│   └── overlay/           # existing overlay helpers reused where possible
├── common/
│   ├── panels/            # upstream/shared panel primitives
│   └── widgets/           # shared reusable UI pieces
services/
├── LauncherSearch.qml     # upstream-facing launcher data/search integration
├── SystemInfo.qml         # candidate source for stats
├── MprisController.qml    # candidate source for media state
└── DateTime.qml           # candidate source for calendar/date glue
panelFamilies/
└── IllogicalImpulseFamily.qml  # minimal registration point, keep edits small
```

### Structure Rationale

- **`modules/ii/launcher/`:** already exists and is the natural place to keep launcher-specific UI ownership localized
- **`modules/ii/topDrawer/`:** already exists and can evolve into the requested hover overlay without inventing a new global surface
- **`services/*.qml`:** should remain the source of data/actions, with adapter additions preferred over Caelestia service imports
- **`panelFamilies/IllogicalImpulseFamily.qml`:** should stay a thin wiring file, because it is an upstream hot spot

## Architectural Patterns

### Pattern 1: Thin Wiring, Thick Feature Module

**What:** Keep shared family/root files small and push most behavior into dedicated feature modules.
**When to use:** Any feature that is likely to keep changing locally while upstream continues moving.
**Trade-offs:** Slightly more indirection, but dramatically lower merge pressure.

### Pattern 2: Service Adaptation Instead of Service Duplication

**What:** Translate Caelestia UI expectations onto existing Illogical Impulse services instead of importing Caelestia’s service stack.
**When to use:** When a donor UI needs app lists, media state, wallpaper actions, or config values.
**Trade-offs:** Requires adapter work up front, but avoids parallel state systems.

### Pattern 3: Replayable Custom Commit Stack

**What:** Organize custom work as understandable, mostly feature-scoped commits that can be replayed or rebased over upstream updates.
**When to use:** Any long-lived fork where upstream pullability is a product requirement.
**Trade-offs:** Requires discipline in commit structure and boundary definition.

## Data Flow

### Request Flow

```text
[User hover / hotkey]
    ↓
[TopDrawer or Launcher UI]
    ↓
[Adapter / existing visibility model]
    ↓
[Illogical Impulse service singleton]
    ↓
[Desktop API / process / data source]
```

### State Management

```text
[Illogical Impulse Config / GlobalStates / services]
    ↓
[Adapters expose the subset the imported UI needs]
    ↓
[Custom launcher / overlay modules render and react]
```

### Key Data Flows

1. **Launcher flow:** search input → existing launcher/app services → filtered results/actions → launch or shell action
2. **Overlay flow:** hover/toggle trigger → top-drawer visibility state → media/stats/calendar widgets → existing services and cached state

## Scaling Considerations

| Scale | Architecture Adjustments |
|-------|--------------------------|
| Personal single-machine use | Current monolithic shell structure is fine; prioritize maintainability over abstraction purity |
| More custom surfaces over time | Add more adapters and isolate surfaces instead of growing direct edits in shared files |
| Public/projectized shell later | Only then consider formal plugin boundaries, install packaging, and stricter config contracts |

### Scaling Priorities

1. **First bottleneck:** merge/conflict surface in upstream-shared files — fix by reducing direct edits there
2. **Second bottleneck:** duplicated service logic between donor and base shell — fix by consolidating onto Illogical Impulse services

## Anti-Patterns

### Anti-Pattern 1: Parallel Shell Architecture

**What people do:** copy Caelestia services, configs, and module wiring wholesale into an Illogical Impulse fork
**Why it's wrong:** the project ends up maintaining two shell architectures at once
**Do this instead:** keep only the UX you want and adapt it through local seams

### Anti-Pattern 2: Shared-File Customization Sprawl

**What people do:** spread feature logic across `shell.qml`, family loaders, common widgets, and services
**Why it's wrong:** every upstream sync becomes a wide manual merge
**Do this instead:** restrict shared-file edits to narrow registration and adapter hooks

## Integration Points

### External Services

| Service | Integration Pattern | Notes |
|---------|---------------------|-------|
| App launching / search | Reuse existing launcher services | Prefer adapting result shapes over new search pipelines |
| Media state | Reuse existing media/MPRIS services | Good match for top overlay media widget |
| System stats | Reuse existing system info/resource services | Avoid parallel polling loops |
| Calendar / date | Reuse existing date-time service plus local calendar UI | UI port is acceptable; date source should stay local |

### Internal Boundaries

| Boundary | Communication | Notes |
|----------|---------------|-------|
| `panelFamilies` ↔ feature modules | Component registration | Keep minimal; upstream hot spot |
| feature modules ↔ services | Singleton properties/functions | Preferred pattern in this repo |
| imported UI ↔ adapters | Local helper API | Main seam for keeping donor code manageable |

## Sources

- Local codebase map: `.planning/codebase/ARCHITECTURE.md`, `.planning/codebase/STRUCTURE.md`
- Local repo files: `panelFamilies/IllogicalImpulseFamily.qml`, `modules/ii/launcher/**`, `modules/ii/topDrawer/TopDrawer.qml`, `services/*.qml`
- Donor repo files: `/home/kolby/caelestia-shell/modules/launcher/**`, `/home/kolby/caelestia-shell/modules/dashboard/**`

---
*Architecture research for: personal upstream-tracking shell fork*
*Researched: 2026-05-04*
