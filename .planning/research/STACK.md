# Stack Research

**Domain:** Personal upstream-tracking Quickshell shell fork
**Researched:** 2026-05-04
**Confidence:** HIGH

## Recommended Stack

### Core Technologies

| Technology | Version | Purpose | Why Recommended |
|------------|---------|---------|-----------------|
| Quickshell + Qt Quick | Existing repo stack | Shell runtime and UI layer | The current codebase already uses this everywhere, so staying on the existing runtime preserves upstream compatibility and avoids a rewrite |
| Git fork + upstream remote workflow | Git 2.x | Keep a personal fork synced with Illogical Impulse while retaining custom history | Official GitHub docs explicitly support configuring an `upstream` remote and syncing a fork, which matches the desired maintenance model |
| Rebase-driven integration with conflict reuse | Git 2.x with `rerere` enabled | Reapply local shell customizations on top of upstream changes with less repeated manual conflict work | Official Git rerere docs describe recording and reusing conflict resolutions, which is exactly what a long-lived personal fork needs |

### Supporting Libraries

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| Existing Illogical Impulse service singletons | Current repo state | Provide launcher search, media, weather, notifications, wallpapers, and state | Reuse first whenever a Caelestia feature needs data or actions that already exist in this repo |
| Selective Caelestia QML components | Current donor repo state | Provide the desired launcher and overlay UI patterns | Use only when the UI is the real value and the dependency surface can be adapted behind Illogical Impulse-facing seams |
| Git worktrees | Git 2.x | Maintain a clean upstream-sync workspace or staging branch beside active customization work | Use when testing rebases or resolving larger upstream updates without destabilizing the main working tree |

### Development Tools

| Tool | Purpose | Notes |
|------|---------|-------|
| `git rerere` | Reuse recorded conflict resolutions | Especially valuable when the same upstream files conflict repeatedly during pulls or rebases |
| `git worktree` | Keep multiple checked-out branches safely | Good for separate upstream-sync and feature-port work without branch thrash |
| Existing codebase map under `.planning/codebase/` | Local architecture reference | Use as the source of truth for where to integrate without broadening the change surface |

## Installation

```bash
# Git fork hygiene
git remote add upstream <illogical-impulse-url>
git config rerere.enabled true

# Optional parallel workspace for sync testing
git worktree add ../kshell-upstream-sync main
```

## Alternatives Considered

| Recommended | Alternative | When to Use Alternative |
|-------------|-------------|-------------------------|
| Keep Illogical Impulse as the base and port features selectively | Merge large Caelestia subsystems wholesale | Only if a target feature is proven impossible to adapt onto Illogical Impulse services without an unreasonable rewrite |
| Rebase or replay custom commits over upstream updates | Permanent divergence on `main` with ad hoc manual merges | Only for one-off emergencies; this gets harder to reason about over time |
| Adapt Caelestia UI to Illogical Impulse seams | Maintain parallel service/config systems from both shells | Never recommended for this project; it multiplies merge pain and mental load |

## What NOT to Use

| Avoid | Why | Use Instead |
|-------|-----|-------------|
| Whole-directory copy of Caelestia modules plus all supporting services/config | It imports a second architecture and widens future conflict surface dramatically | Port UI pieces and adapt them to existing Illogical Impulse services and config |
| Editing upstream hot spots without boundaries | Conflicts accumulate in shared files like family loaders, services, and common widgets | Add thin integration points once, then keep most custom logic in clearly owned modules |
| Treating `origin` as both your fork and the upstream source | It blocks the standard fork-sync workflow | Keep `origin` as your repo and add the real Illogical Impulse repo as `upstream` |

## Stack Patterns by Variant

**If the target feature is already partially ported locally:**
- Extend or stabilize the current implementation
- Because the repo already contains `modules/ii/launcher/*` and `modules/ii/topDrawer/TopDrawer.qml`, which reduces net-new divergence

**If the target feature depends on Caelestia-only data plumbing:**
- Recreate the smallest needed adapter on top of Illogical Impulse services
- Because service adaptation is cheaper to maintain than importing Caelestia internals wholesale

## Version Compatibility

| Package A | Compatible With | Notes |
|-----------|-----------------|-------|
| Git fork workflow | GitHub fork/upstream model | Official GitHub docs describe adding `upstream` and syncing from it |
| `git rerere` | Rebase / merge workflows | Works best when the project resolves similar conflicts repeatedly over time |
| Quickshell-based shell modules | Existing Illogical Impulse repo structure | Must respect current singleton/service conventions to avoid architectural drift |

## Sources

- https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/configuring-a-remote-repository-for-a-fork — verified fork/upstream remote setup
- https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/syncing-a-fork — verified supported sync flow
- https://git-scm.com/docs/git-pull — verified upstream branch behavior
- https://git-scm.com/docs/git-rerere — verified conflict resolution reuse workflow
- https://git-scm.com/docs/git-worktree — verified multi-worktree workflow
- Local codebase evidence: `.planning/codebase/STACK.md`, `.planning/codebase/ARCHITECTURE.md`, `modules/ii/launcher/*`, `modules/ii/topDrawer/TopDrawer.qml`, `/home/kolby/caelestia-shell/modules/launcher/*`

---
*Stack research for: personal upstream-tracking shell fork*
*Researched: 2026-05-04*
