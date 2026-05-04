# Requirements: Custom Shell

**Defined:** 2026-05-04
**Core Value:** Keep a highly customized personal shell that can still pull upstream Illogical Impulse changes with merge conflicts isolated to clearly owned custom modules.

## v1 Requirements

### Upstream Strategy

- [ ] **UPST-01**: Repository can track the real Illogical Impulse repository as an `upstream` remote while keeping this repository as `origin`
- [ ] **UPST-02**: Project has a documented update workflow for fetching and integrating upstream Illogical Impulse changes
- [ ] **UPST-03**: Custom shell changes are organized so upstream sync conflicts are concentrated in a small, explicit set of custom integration files

### Architecture

- [ ] **ARCH-01**: Imported Caelestia features use Illogical Impulse services and configuration patterns instead of introducing a second parallel shell architecture
- [ ] **ARCH-02**: Shared upstream files such as shell roots, family loaders, and common services stay limited to thin wiring or adapter changes for custom features
- [ ] **ARCH-03**: Launcher and top overlay customizations live in clearly owned module boundaries that are easy to identify during rebases

### Launcher

- [ ] **LAUN-01**: User can open the launcher from the shell and interact with it as a daily-driver app launcher
- [ ] **LAUN-02**: Launcher presents the Caelestia-style UI and interaction model chosen for this project
- [ ] **LAUN-03**: Launcher can search and launch installed applications through the Illogical Impulse system
- [ ] **LAUN-04**: Launcher command, action, and wallpaper behaviors are adapted to work through the Illogical Impulse service model
- [ ] **LAUN-05**: Launcher closes and returns focus cleanly after launch, dismissal, or action execution

### Overlay

- [ ] **OVER-01**: User can reveal a top hover or top-triggered overlay within the Illogical Impulse shell
- [ ] **OVER-02**: Overlay includes media controls that reflect and control the current player through the existing shell service layer
- [ ] **OVER-03**: Overlay includes system stats sourced from the existing shell service layer
- [ ] **OVER-04**: Overlay includes calendar or date context suitable for quick daily use
- [ ] **OVER-05**: Overlay opens, dismisses, and yields focus consistently enough for daily-driver use

### Validation

- [ ] **VALD-01**: Existing local launcher and top-drawer implementations are audited against the desired Caelestia-inspired behavior and any gaps are resolved or explicitly deferred
- [ ] **VALD-02**: Project verifies that upstream integration remains practical after the v1 customization work

## v2 Requirements

### Expansion

- **EXPN-01**: Overlay includes additional dashboard widgets beyond media, system stats, and calendar
- **EXPN-02**: More Caelestia surfaces are ported after the maintenance model proves stable
- **EXPN-03**: Shell is packaged or documented for reuse by other users

## Out of Scope

| Feature | Reason |
|---------|--------|
| Full Caelestia architecture import | Conflicts with the requirement to keep Illogical Impulse as the maintainable upstream base |
| Broad Caelestia feature sweep beyond launcher and top overlay | Too much scope for the first milestone |
| Public packaging and multi-user install support | Personal-use shell first, reusable distribution later |
| Exact one-to-one parity with every Caelestia internal implementation detail | Easier rebases matter more than internal parity |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| UPST-01 | Unmapped | Pending |
| UPST-02 | Unmapped | Pending |
| UPST-03 | Unmapped | Pending |
| ARCH-01 | Unmapped | Pending |
| ARCH-02 | Unmapped | Pending |
| ARCH-03 | Unmapped | Pending |
| LAUN-01 | Unmapped | Pending |
| LAUN-02 | Unmapped | Pending |
| LAUN-03 | Unmapped | Pending |
| LAUN-04 | Unmapped | Pending |
| LAUN-05 | Unmapped | Pending |
| OVER-01 | Unmapped | Pending |
| OVER-02 | Unmapped | Pending |
| OVER-03 | Unmapped | Pending |
| OVER-04 | Unmapped | Pending |
| OVER-05 | Unmapped | Pending |
| VALD-01 | Unmapped | Pending |
| VALD-02 | Unmapped | Pending |

**Coverage:**
- v1 requirements: 18 total
- Mapped to phases: 0
- Unmapped: 18 ⚠️

---
*Requirements defined: 2026-05-04*
*Last updated: 2026-05-04 after initialization*
