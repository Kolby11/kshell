# Project Research Summary

**Project:** Custom Shell
**Domain:** Personal upstream-tracking Quickshell shell fork
**Researched:** 2026-05-04
**Confidence:** HIGH

## Executive Summary

This is not a greenfield shell build. It is a brownfield Illogical Impulse fork that should stay close enough to upstream to keep pulling updates, while selectively importing Caelestia UX where it adds real value. Research strongly favors a fork-and-upstream workflow with explicit boundary discipline over any strategy that imports Caelestia wholesale.

The recommended approach is to treat Illogical Impulse as the only architectural base and treat Caelestia as a donor for UI and interaction patterns. The highest-risk failure mode is architectural drift: if launcher and overlay work spread through shared upstream files or bring in parallel services/config, the repo will become expensive to rebase and stop satisfying the project’s core value.

A key local finding changes the roadmap shape: this repo already contains a prior launcher and top-drawer import in commit `d537d67`. That means the early work should audit, stabilize, and boundary-harden existing ported surfaces before expanding them, rather than assuming v1 starts from zero.

## Key Findings

### Recommended Stack

The current Quickshell + Qt Quick + Illogical Impulse service architecture should remain the stack. The strategic additions are process and repo hygiene, not a new runtime: configure the real Illogical Impulse repo as `upstream`, use a rebase-oriented sync flow, and enable `git rerere` so repeated conflict resolutions can be reused.

**Core technologies:**
- Quickshell + Qt Quick: existing shell runtime — preserve for compatibility with the current repo
- Git fork/upstream workflow: repo maintenance model — matches official GitHub fork guidance
- `git rerere` and optional `git worktree`: sync tooling — reduces repeated merge pain and makes upstream rehearsals safer

### Expected Features

The must-have v1 set is disciplined and narrow: upstream-safe repo structure, a stable Caelestia-style launcher integrated with Illogical Impulse services, and a top hover overlay with media controls, system stats, and calendar.

**Must have (table stakes):**
- Upstream sync path to Illogical Impulse — users of this repo expect maintainability
- Stable launcher integrated with local services — needed for daily-driver use
- Native-feeling top overlay — needed for the requested shell UX
- Service adaptation instead of dual architecture — needed to keep the shell maintainable

**Should have (competitive):**
- Caelestia launcher UX ported onto Illogical Impulse
- Focused dashboard-like overlay surface
- Rebase-friendly ownership boundaries

**Defer (v2+):**
- Broad additional Caelestia imports
- Public packaging and installability
- Large cleanup/refactor programs unrelated to the initial seams

### Architecture Approach

The architecture should be layered as: upstream Illogical Impulse base, thin integration seams, then custom-owned launcher/overlay modules. Shared root files such as `panelFamilies/IllogicalImpulseFamily.qml` should remain thin registration points, while most feature logic should live in dedicated modules and adapters. This keeps future upstream merges understandable.

**Major components:**
1. Upstream base — shell root, family loader, shared services, shared widgets
2. Adapter layer — bridges donor UI expectations onto Illogical Impulse config and services
3. Custom modules — launcher and top hover overlay owned locally

### Critical Pitfalls

1. **Importing Caelestia as a second architecture** — avoid by porting surfaces, not whole subsystems
2. **Letting upstream hot spots accumulate custom logic** — avoid by keeping root/family/shared file edits narrow
3. **Treating the existing partial port as finished** — avoid by auditing current launcher/top drawer behavior explicitly
4. **Re-solving the same merge conflicts forever** — avoid by enabling `rerere` and validating the sync workflow early
5. **Building hover UX without defined visibility rules** — avoid by specifying open/close/focus behavior before polish

## Implications for Roadmap

Based on research, suggested phase structure:

### Phase 1: Upstream-Safe Foundation
**Rationale:** Maintenance strategy is the project’s core value and should constrain all later feature work
**Delivers:** Upstream remote plan, ownership boundaries, and structural seams for custom modules
**Addresses:** Sync strategy, service adaptation rules
**Avoids:** architecture drift and merge-sprawl pitfalls

### Phase 2: Launcher Audit And Completion
**Rationale:** The repo already contains launcher work, so audit and completion should come before major new imports
**Delivers:** Confirmed launcher behavior, cleaned integration, and gap list closed
**Uses:** existing local launcher files and Illogical Impulse services
**Implements:** first custom-owned feature surface

### Phase 3: Top Hover Overlay V1
**Rationale:** Overlay UX depends on the boundary and interaction rules established earlier
**Delivers:** media, system stats, and calendar in a stable top hover/toggle surface
**Uses:** existing top drawer seam plus current shell services
**Implements:** second custom-owned feature surface

### Phase 4: Integration Polish And Config Fit
**Rationale:** After both surfaces exist, align them with the rest of the shell’s behavior and settings model
**Delivers:** native-feeling shortcuts, dismissal, styling, and config behavior

### Phase 5: Upstream Sync Rehearsal
**Rationale:** The project is not truly successful until the update path is proven on the real repo
**Delivers:** documented and tested upstream sync workflow with isolated conflict zones

### Phase Ordering Rationale

- Phase 1 comes first because boundary discipline controls future merge cost
- Phase 2 precedes Phase 3 because launcher work already exists locally and should be audited before expanding scope
- Phase 5 must exist because the core value is not “feature complete”; it is “feature complete and still maintainable against upstream”

### Research Flags

Phases likely needing deeper research during planning:
- **Phase 1:** exact remote/branch strategy for this repo and how much structure change is acceptable
- **Phase 3:** the best trigger and visibility model for hover behavior inside the existing shell
- **Phase 5:** real upstream sync rehearsal once the true Illogical Impulse remote is configured

Phases with standard patterns (skip research-phase):
- **Phase 4:** mostly local polish/integration work once boundaries and features are already defined

## Confidence Assessment

| Area | Confidence | Notes |
|------|------------|-------|
| Stack | HIGH | Based on official Git/GitHub docs plus the local repo’s actual architecture |
| Features | HIGH | Directly grounded in user goals and local code evidence |
| Architecture | HIGH | Strong local evidence from codebase map and current module layout |
| Pitfalls | HIGH | Supported by both official fork tooling docs and the current repo’s structure/history |

**Overall confidence:** HIGH

### Gaps to Address

- Exact Illogical Impulse upstream URL still needs to be configured in this repo
- The existing launcher/top drawer implementation needs runtime-level gap validation against the desired behavior
- The final hover interaction contract is still implied rather than written down in detail

## Sources

### Primary (HIGH confidence)
- https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/configuring-a-remote-repository-for-a-fork — upstream remote setup
- https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/syncing-a-fork — supported sync flow
- https://git-scm.com/docs/git-pull — upstream tracking behavior
- https://git-scm.com/docs/git-rerere — recorded conflict reuse
- https://git-scm.com/docs/git-worktree — parallel worktree workflow

### Secondary (MEDIUM confidence)
- Local codebase map and current repo history — architecture, current partial port, and likely conflict hot spots

### Tertiary (LOW confidence)
- None

---
*Research completed: 2026-05-04*
*Ready for roadmap: yes*
