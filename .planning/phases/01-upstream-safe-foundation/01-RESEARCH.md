# Phase 1: Upstream-Safe Foundation - Research

**Researched:** 2026-05-05
**Domain:** Git upstream strategy and repo-local architectural seam isolation for a Quickshell fork
**Confidence:** MEDIUM

## Summary

This repo is already in the shape that Phase 1 needs to protect: `shell.qml` is still thin, while `panelFamilies/IllogicalImpulseFamily.qml` is the family registration seam and the launcher/top-drawer code already exists as custom feature trees under `modules/ii/launcher/`, `modules/ii/bottomDrawer/`, `modules/ii/topDrawer/`, and `modules/ii/drawers/`. The biggest local risk is not “how to add a remote,” but letting future custom work leak back out of those owned trees into high-churn shared files such as family loaders, shared services, and global state. [VERIFIED: local code scan] [VERIFIED: git history] [VERIFIED: .planning/ROADMAP.md]

The Git side is straightforward in principle: keep `origin` pointed at this fork, add the real Illogical Impulse repo as `upstream`, and use a Git-native fetch + inspect + integrate workflow rather than relying on GitHub UI or `gh`, which is not installed here. Official GitHub guidance supports exactly that `origin` + `upstream` model, and this repo currently has only `origin` configured on `main`, with no uncommitted changes and the branch 6 commits ahead of `origin/main`. [CITED: https://docs.github.com/en/enterprise-cloud@latest/pull-requests/collaborating-with-pull-requests/working-with-forks/configuring-a-remote-repository-for-a-fork] [CITED: https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/syncing-a-fork] [VERIFIED: git remote -v] [VERIFIED: git status --short --branch] [VERIFIED: git branch -vv]

The one material planning uncertainty is repository compatibility. The real upstream repository is publicly documented as `end-4/dots-hyprland`, and its current public landing page shows a broader dotfiles repo than this shell-focused checkout. That means Phase 1 should treat “clean upstream sync” as something to verify, not assume: after adding `upstream`, the planner should schedule an ancestry/layout check before normalizing the long-term workflow around merge or rebase mechanics. [CITED: https://github.com/end-4/dots-hyprland] [VERIFIED: local structure scan]

**Primary recommendation:** Phase 1 should execute in this order: verify upstream ancestry and remote wiring first, then freeze a seam map for custom-owned files, then document and rehearse the update workflow against those seams. [VERIFIED: local planning docs] [VERIFIED: local code scan]

## Project Constraints (from AGENTS.md)

- Illogical Impulse must remain the primary upstream base; recommendations must preserve future pulls from upstream. [VERIFIED: AGENTS.md]
- Ported Caelestia features must adapt to Illogical Impulse services and composition patterns instead of introducing a second shell architecture. [VERIFIED: AGENTS.md]
- v1 scope is limited to the launcher and a top hover overlay with media controls, stats, and calendar. [VERIFIED: AGENTS.md]
- Rebase friendliness matters more than exact Caelestia parity. [VERIFIED: AGENTS.md]
- The platform target is Linux + Hyprland + Quickshell. [VERIFIED: AGENTS.md]
- Family registration is explicit: new surfaces must be imported and mounted in `panelFamilies/IllogicalImpulseFamily.qml` or `panelFamilies/WaffleFamily.qml`. [VERIFIED: AGENTS.md]
- Shared state is singleton-heavy; changes to `GlobalStates.qml`, `modules/common/*.qml`, and `services/*.qml` are higher-risk than family-local modules. [VERIFIED: AGENTS.md]
- Use repo-local QML namespace imports (`qs`, `qs.modules.*`, `qs.services.*`) and preserve existing QML conventions such as `id: root` and 4-space indentation. [VERIFIED: AGENTS.md]
- No repo-wide automated test framework is present, so validation must be planned explicitly rather than assumed. [VERIFIED: AGENTS.md] [VERIFIED: .planning/codebase/TESTING.md]

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| UPST-01 | Repository can track the real Illogical Impulse repository as an `upstream` remote while keeping this repository as `origin` | Use the standard `origin` + `upstream` fork remote model and verify local divergence before integration. [CITED: https://docs.github.com/en/enterprise-cloud@latest/pull-requests/collaborating-with-pull-requests/working-with-forks/configuring-a-remote-repository-for-a-fork] [VERIFIED: git remote -v] |
| UPST-02 | Project has a documented update workflow for fetching and integrating upstream Illogical Impulse changes | Use GitHub’s command-line fork sync flow, adapted to a Git-only local environment with `rerere` enabled and an explicit preflight checklist. [CITED: https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/syncing-a-fork] [CITED: https://git-scm.com/docs/rerere] [VERIFIED: gh --version] |
| UPST-03 | Custom shell changes are organized so upstream sync conflicts are concentrated in a small, explicit set of custom integration files | Keep custom logic in `modules/ii/launcher/**`, `modules/ii/topDrawer/**`, `modules/ii/bottomDrawer/**`, and any new adapter files; keep `panelFamilies/IllogicalImpulseFamily.qml`, `shell.qml`, shared services, and global state wiring-only. [VERIFIED: local code scan] [VERIFIED: git show --stat d537d67] |
| ARCH-02 | Shared upstream files such as shell roots, family loaders, and common services stay limited to thin wiring or adapter changes for custom features | The current `shell.qml` is already thin; the family loader is the smallest viable registration seam and should stay that way. [VERIFIED: shell.qml] [VERIFIED: panelFamilies/IllogicalImpulseFamily.qml] |
| ARCH-03 | Launcher and top overlay customizations live in clearly owned module boundaries that are easy to identify during rebases | The existing launcher and drawer modules are already clustered in owned directories; Phase 1 should formalize those directories as custom-owned and prevent feature drift into shared files. [VERIFIED: local code scan] [VERIFIED: git diff --stat 5f093bd..d537d67] |
</phase_requirements>

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Remote and branch strategy | Local Git repository | GitHub remotes | Remote naming, fetch, merge-base inspection, and conflict reuse are repository concerns first; GitHub only hosts `origin` and `upstream`. [CITED: https://docs.github.com/en/enterprise-cloud@latest/pull-requests/collaborating-with-pull-requests/working-with-forks/configuring-a-remote-repository-for-a-fork] [VERIFIED: git remote -v] |
| Upstream sync workflow | Local Git repository | Documentation | The operative behavior is `git fetch` plus local integration; docs exist to remove guesswork for future runs. [CITED: https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/syncing-a-fork] |
| Conflict concentration | Family-local QML modules | Thin integration files | Most custom logic belongs in owned `modules/ii/**` trees; shared roots should only mount or toggle those modules. [VERIFIED: panelFamilies/IllogicalImpulseFamily.qml] [VERIFIED: shell.qml] |
| Launcher behavior ownership | `modules/ii/launcher/**` and `modules/ii/bottomDrawer/**` | `services/LauncherSearch.qml` | UI, layout, and interaction belong to feature-local modules; search service integration is a narrow dependency seam. [VERIFIED: local code scan] |
| Top overlay behavior ownership | `modules/ii/topDrawer/**` | shared services such as `MprisController` | The overlay surface should stay family-local and consume existing services rather than extending shared roots. [VERIFIED: modules/ii/topDrawer/TopDrawer.qml] |
| Rebase risk review | Git history and diff inspection | Phase docs | Rebase safety is evaluated by which files change across syncs, not by runtime behavior alone. [VERIFIED: git log --oneline --graph] [VERIFIED: git diff --stat 5f093bd..d537d67] |

## Standard Stack

### Core
| Library / Tool | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Git CLI | 2.53.0 [VERIFIED: git --version] | Remote configuration, fetch, merge-base inspection, integration, and conflict reuse | Required for the actual sync workflow and already installed locally. [VERIFIED: git --version] |
| GitHub fork remote model (`origin` + `upstream`) | Current docs [CITED: https://docs.github.com/en/enterprise-cloud@latest/pull-requests/collaborating-with-pull-requests/working-with-forks/configuring-a-remote-repository-for-a-fork] | Keep this repo as writable fork while tracking the authoritative upstream | Matches the requirement exactly and avoids repointing `origin`. [CITED: https://docs.github.com/en/enterprise-cloud@latest/pull-requests/collaborating-with-pull-requests/working-with-forks/configuring-a-remote-repository-for-a-fork] |
| Existing family registration seam | Current repo shape [VERIFIED: panelFamilies/IllogicalImpulseFamily.qml] | Explicitly mount custom surfaces from one small shared file | This is already the narrowest practical integration boundary in the codebase. [VERIFIED: panelFamilies/IllogicalImpulseFamily.qml] |

### Supporting
| Library / Tool | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| `git rerere` | Built into Git 2.53.0 [CITED: https://git-scm.com/docs/rerere] [VERIFIED: git --version] | Reuse previously recorded conflict resolutions | Enable before the first real upstream rehearsal so repeated seam conflicts stay cheaper. [CITED: https://git-scm.com/docs/rerere] |
| `git worktree` | Built into Git 2.53.0 [CITED: https://git-scm.com/docs/git-worktree.html] [VERIFIED: git --version] | Create a disposable sync rehearsal checkout without disturbing daily work | Use when testing an upstream integration or comparing trees side by side. [CITED: https://git-scm.com/docs/git-worktree.html] |
| Repo-local seam documentation | New phase artifact [VERIFIED: .planning/phases/01-upstream-safe-foundation] | Declare which files are custom-owned vs shared-hotspot | Use immediately after the ancestry check so later phases do not reopen boundary questions. [VERIFIED: local planning docs] |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Keep `origin` for this fork and add `upstream` for Illogical Impulse | Repoint `origin` to the upstream repo and invent another remote for the fork | Rejected because it fights the standard fork model and violates `UPST-01` intent. [CITED: https://docs.github.com/en/enterprise-cloud@latest/pull-requests/collaborating-with-pull-requests/working-with-forks/configuring-a-remote-repository-for-a-fork] |
| Keep custom feature logic in owned module trees | Put launcher/overlay behavior directly into `panelFamilies/IllogicalImpulseFamily.qml` | Rejected because it would turn the family loader into a merge hotspot. [VERIFIED: panelFamilies/IllogicalImpulseFamily.qml] |
| Use Git-only sync commands | Depend on `gh repo sync` | Rejected for this repo because `gh` is not installed. [CITED: https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/syncing-a-fork] [VERIFIED: gh --version] |

**Setup commands:**
```bash
git remote add upstream https://github.com/end-4/dots-hyprland.git
git config rerere.enabled true
git fetch upstream
```

**Version verification:** `git --version` returns `2.53.0` locally. [VERIFIED: git --version]

## Architecture Patterns

### System Architecture Diagram

```text
GitHub fork (origin)            Official upstream (upstream)
        |                                |
        | git push / fetch               | git fetch
        v                                v
                Local repo main branch
                          |
                          v
            Upstream ancestry + divergence check
                          |
              +-----------+-----------+
              |                       |
              v                       v
   Thin shared integration files    Custom-owned module trees
   - shell.qml                      - modules/ii/launcher/**
   - panelFamilies/                 - modules/ii/bottomDrawer/**
     IllogicalImpulseFamily.qml     - modules/ii/topDrawer/**
   - minimal service adapters       - modules/ii/drawers/**
              |                       |
              +-----------+-----------+
                          |
                          v
              Documented sync workflow + conflict checklist
```

### Recommended Project Structure
```text
shell.qml                               # Keep thin; startup and family switching only
panelFamilies/
├── IllogicalImpulseFamily.qml          # Shared registration seam only
└── WaffleFamily.qml                    # Unrelated family; avoid cross-contamination
modules/ii/
├── launcher/                           # Custom-owned launcher UI and local helpers
├── bottomDrawer/                       # Launcher container / focus behavior
├── topDrawer/                          # Overlay surface
└── drawers/                            # Shared local drawer mechanics for owned surfaces
services/
├── LauncherSearch.qml                  # Narrow adapter seam; avoid broad custom growth
└── *.qml                               # Treat other shared services as upstream-hotspot files
```

### Pattern 1: Thin Family Registration Seam
**What:** Keep `panelFamilies/IllogicalImpulseFamily.qml` limited to imports plus `PanelLoader` mount points for owned modules. [VERIFIED: panelFamilies/IllogicalImpulseFamily.qml]
**When to use:** Any time a custom surface needs to exist in the Illogical Impulse family without rewriting shared boot logic. [VERIFIED: panelFamilies/IllogicalImpulseFamily.qml]
**Example:**
```qml
// Source: panelFamilies/IllogicalImpulseFamily.qml [VERIFIED: local code scan]
Scope {
    PanelLoader { component: BottomDrawer {} }
    PanelLoader { component: TopDrawer {} }
    PanelLoader { component: Overview {} }
}
```

### Pattern 2: Owned Feature Trees Consume Shared Services
**What:** Keep feature UI and interaction logic inside family-local modules while consuming shared services such as `LauncherSearch`, `MprisController`, and `GlobalStates`. [VERIFIED: modules/ii/topDrawer/TopDrawer.qml] [VERIFIED: services/LauncherSearch.qml]
**When to use:** Launcher and overlay work in later phases. [VERIFIED: .planning/ROADMAP.md]
**Example:**
```qml
// Source: modules/ii/topDrawer/TopDrawer.qml [VERIFIED: local code scan]
Media {
    visible: MprisController.activePlayer !== null
}
```

### Pattern 3: Git-Only Upstream Sync Preflight
**What:** Use Git commands to fetch upstream, inspect divergence, integrate locally, and push back to `origin`. [CITED: https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/syncing-a-fork]
**When to use:** Every upstream update rehearsal and every real upstream sync. [CITED: https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/syncing-a-fork]
**Example:**
```bash
# Source: adapted from GitHub Docs + repo-local constraints
git fetch upstream
git checkout main
git log --oneline --left-right HEAD...upstream/main
git merge upstream/main
git push origin main
```

### Anti-Patterns to Avoid
- **Growing `shell.qml`:** It is currently startup/family-switching glue; adding feature logic there creates an avoidable upstream hotspot. [VERIFIED: shell.qml]
- **Hiding ownership across shared services:** `services/*.qml` are broadly consumed singletons; custom behavior added there is harder to isolate during rebases. [VERIFIED: AGENTS.md] [VERIFIED: .planning/codebase/ARCHITECTURE.md]
- **Assuming upstream compatibility before checking ancestry:** The official upstream repo currently presents a broader tree than this checkout, so Phase 1 must verify history and layout compatibility first. [CITED: https://github.com/end-4/dots-hyprland] [VERIFIED: local structure scan]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Fork remote semantics | A custom remote naming scheme | Standard `origin` + `upstream` fork model | It is already documented, recognizable, and matches the requirement wording. [CITED: https://docs.github.com/en/enterprise-cloud@latest/pull-requests/collaborating-with-pull-requests/working-with-forks/configuring-a-remote-repository-for-a-fork] |
| Conflict memory | Ad hoc notes about repeated merge conflicts | `git rerere` | Git already records and reapplies normalized conflict resolutions. [CITED: https://git-scm.com/docs/rerere] |
| Sync rehearsal sandbox | Copy-paste temp directories | `git worktree` | Worktrees are the native way to test a second checkout without disturbing the main tree. [CITED: https://git-scm.com/docs/git-worktree.html] |
| Feature boundary identification | Memory-based “I think these are custom” rules | Explicit custom-owned seam map in phase docs | Rebase safety depends on repeatable ownership, not intuition. [VERIFIED: local planning docs] |

**Key insight:** Phase 1 is primarily a boundary-definition phase, not a feature-building phase; custom code already exists, so the win is making future conflicts predictable. [VERIFIED: git history] [VERIFIED: .planning/research/SUMMARY.md]

## Common Pitfalls

### Pitfall 1: Treating `panelFamilies/IllogicalImpulseFamily.qml` as a feature implementation file
**What goes wrong:** More launcher or overlay logic gets added directly to the family root. [VERIFIED: panelFamilies/IllogicalImpulseFamily.qml]
**Why it happens:** The file is the obvious place to “just hook one more thing in.” [VERIFIED: local code scan]
**How to avoid:** Limit it to imports and `PanelLoader` wiring; move new logic into owned module files. [VERIFIED: panelFamilies/IllogicalImpulseFamily.qml]
**Warning signs:** The file starts gaining visibility logic, focus handling, or layout code instead of only registration lines. [VERIFIED: local code scan]

### Pitfall 2: Expanding shared services for surface-specific behavior
**What goes wrong:** A launcher or overlay feature modifies shared services beyond a narrow adapter seam, increasing rebase blast radius. [VERIFIED: .planning/codebase/CONCERNS.md]
**Why it happens:** Shared singletons are easy to reach from QML and already own side effects. [VERIFIED: AGENTS.md]
**How to avoid:** Prefer feature-local QML and keep service edits limited to API-shaped adapters such as search result or media/state access. [VERIFIED: services/LauncherSearch.qml] [VERIFIED: modules/ii/topDrawer/TopDrawer.qml]
**Warning signs:** New feature requirements start adding unrelated state or UI toggles to `GlobalStates.qml` or broad logic into `services/*.qml`. [VERIFIED: GlobalStates.qml]

### Pitfall 3: Documenting a sync workflow before verifying repository compatibility
**What goes wrong:** The docs prescribe a routine merge flow that later fails because the official upstream history or layout does not line up with this repo. [CITED: https://github.com/end-4/dots-hyprland] [VERIFIED: local structure scan]
**Why it happens:** Adding a remote is easy, so teams skip the `merge-base` and divergence check. [CITED: https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/syncing-a-fork]
**How to avoid:** Make ancestry verification the first executable task in the phase. [VERIFIED: local planning docs]
**Warning signs:** The first fetch shows unexpected branch names, no common base, or a tree shape that cannot be mapped cleanly. [ASSUMED]

### Pitfall 4: Depending on `gh` or web UI in a repo that is maintained locally
**What goes wrong:** The documented process cannot be followed from this environment because `gh` is not installed. [VERIFIED: gh --version]
**Why it happens:** GitHub docs include multiple sync paths. [CITED: https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/syncing-a-fork]
**How to avoid:** Write the canonical workflow in plain Git commands and treat `gh` as optional. [VERIFIED: gh --version]
**Warning signs:** Instructions rely on `gh repo sync` or UI-only steps without a CLI fallback. [CITED: https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/syncing-a-fork]

## Code Examples

Verified patterns from official and local sources:

### Add and Verify `upstream`
```bash
# Source: GitHub Docs + local repo state
git remote -v
git remote add upstream https://github.com/end-4/dots-hyprland.git
git remote -v
```

### Local Divergence Inspection Before Integrating
```bash
# Source: repo-local recommendation on top of GitHub's fetch-first flow
git fetch upstream
git checkout main
git log --oneline --left-right HEAD...upstream/main
git merge-base HEAD upstream/main
```

### Narrow Family Registration Pattern
```qml
// Source: panelFamilies/IllogicalImpulseFamily.qml [VERIFIED: local code scan]
Scope {
    PanelLoader { component: BottomDrawer {} }
    PanelLoader { component: TopDrawer {} }
}
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| One-remote personal repo with no explicit upstream | Personal fork as `origin` plus authoritative project as `upstream` | Current GitHub fork docs [CITED: https://docs.github.com/en/enterprise-cloud@latest/pull-requests/collaborating-with-pull-requests/working-with-forks/configuring-a-remote-repository-for-a-fork] | Matches open-source fork maintenance norms and keeps push vs fetch responsibilities clear. [CITED: https://docs.github.com/en/enterprise-cloud@latest/pull-requests/collaborating-with-pull-requests/working-with-forks/configuring-a-remote-repository-for-a-fork] |
| Re-solving the same seam conflicts manually | `git rerere`-assisted repeated integrations | Current Git docs describe the feature in maintained releases. [CITED: https://git-scm.com/docs/rerere] | Worth enabling as soon as Phase 1 starts performing real sync rehearsals. [CITED: https://git-scm.com/docs/rerere] |
| Ad hoc second checkout copies | `git worktree` for isolated integration rehearsal | Current Git docs [CITED: https://git-scm.com/docs/git-worktree.html] | Safer rehearsals without disturbing the daily-driver checkout. [CITED: https://git-scm.com/docs/git-worktree.html] |

**Deprecated/outdated:**
- Relying on `gh repo sync` as the primary workflow for this repo is outdated for local planning because `gh` is not installed here. [VERIFIED: gh --version]
- Spreading custom surface logic through shared shell roots is outdated for this project because Phase 1 success is defined by narrow conflict zones, not convenience edits. [VERIFIED: .planning/REQUIREMENTS.md] [VERIFIED: panelFamilies/IllogicalImpulseFamily.qml]

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | The first real fetch from `upstream` may reveal no clean shared ancestry or a non-trivial layout mismatch that requires a different sync strategy | Common Pitfalls | Phase 1 plan may need a bootstrap or transplant task before ordinary upstream syncs are viable |

## Open Questions

1. **What is the actual merge base between this repo and `end-4/dots-hyprland`?**
   - What we know: `upstream` is not configured yet, and the official upstream repo currently presents a broader public tree than this repo. [VERIFIED: git remote -v] [CITED: https://github.com/end-4/dots-hyprland]
   - What's unclear: Whether this repo is a clean fork of the relevant upstream branch, a trimmed extraction, or a partially transplanted snapshot. [ASSUMED]
   - Recommendation: Make `git fetch upstream` plus `git merge-base HEAD upstream/<branch>` the first implementation task.

2. **Which upstream branch should be tracked as the canonical shell base?**
   - What we know: The public upstream repo default branch is represented as `main` on its landing page, but historical references to an `illogical-impulse` branch exist in community material. [CITED: https://github.com/end-4/dots-hyprland] [CITED: https://github.com/end-4/dots-hyprland/discussions/1093]
   - What's unclear: Whether this repo should track upstream `main` directly or another branch that better matches the current shell subset. [ASSUMED]
   - Recommendation: Verify branch inventory immediately after adding `upstream`, then lock the tracked branch in the phase docs.

3. **How many shared files are acceptable as custom integration seams?**
   - What we know: `shell.qml` is thin, `panelFamilies/IllogicalImpulseFamily.qml` is the family seam, and `services/LauncherSearch.qml` already carries a small custom delta. [VERIFIED: shell.qml] [VERIFIED: panelFamilies/IllogicalImpulseFamily.qml] [VERIFIED: services/LauncherSearch.qml]
   - What's unclear: Whether Phase 1 should freeze the seam list at those files or explicitly allow a small adapter set beyond them. [ASSUMED]
   - Recommendation: Produce a named allowlist of shared files that may carry custom wiring, and treat all other shared files as “upstream-hotspot: avoid edits.”

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Git CLI | Remote setup, fetch, merge-base, rerere, worktree | ✓ [VERIFIED: git --version] | 2.53.0 [VERIFIED: git --version] | — |
| GitHub network access | Real `upstream` fetch and rehearsal | Unknown in this sandbox [VERIFIED: session constraints] | — | Plan commands locally; execute fetch during implementation |
| GitHub CLI (`gh`) | Optional GitHub-native fork sync path | ✗ [VERIFIED: gh --version] | — | Use plain Git commands from official docs [CITED: https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/syncing-a-fork] |

**Missing dependencies with no fallback:**
- None for planning. Real upstream fetch still requires network access during implementation. [VERIFIED: session constraints]

**Missing dependencies with fallback:**
- `gh` is missing, but GitHub’s documented command-line workflow works with plain Git. [CITED: https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/syncing-a-fork] [VERIFIED: gh --version]

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | None detected for the repo. [VERIFIED: .planning/codebase/TESTING.md] |
| Config file | none — no repo test config detected. [VERIFIED: local test scan] |
| Quick run command | `git remote -v && git status --short --branch` |
| Full suite command | `git fetch upstream && git log --oneline --left-right HEAD...upstream/main` [ASSUMED: replace `main` if upstream branch differs] |

### Phase Requirements → Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| UPST-01 | `origin` remains this fork and `upstream` points to Illogical Impulse | smoke | `git remote -v` | ✅ |
| UPST-02 | Maintainer can follow the documented update workflow | manual + smoke | `git fetch upstream && git checkout main && git merge --no-commit --no-ff upstream/main` [ASSUMED: run in rehearsal worktree] | ❌ Wave 0 |
| UPST-03 | Conflicts stay concentrated in explicit seam files | manual diff audit | `git diff --name-only --diff-filter=U` [ASSUMED: during rehearsal] | ❌ Wave 0 |
| ARCH-02 | Shared roots/services stay wiring-only | manual review | `git diff --stat upstream/main...HEAD -- shell.qml panelFamilies/IllogicalImpulseFamily.qml GlobalStates.qml services` [ASSUMED: refine file set after upstream add] | ❌ Wave 0 |
| ARCH-03 | Launcher/top overlay live in owned module boundaries | smoke | `find modules/ii/launcher modules/ii/topDrawer modules/ii/bottomDrawer modules/ii/drawers -type f | sort` | ✅ |

### Sampling Rate
- **Per task commit:** `git status --short --branch`
- **Per wave merge:** `git remote -v && git log --oneline --left-right HEAD...upstream/main`
- **Phase gate:** Successful upstream fetch plus one documented integration rehearsal in a disposable worktree

### Wave 0 Gaps
- [ ] Add a small repo script or documented command block for the upstream rehearsal flow; none exists yet. [VERIFIED: local doc scan]
- [ ] Add a seam allowlist document naming approved shared integration files. [VERIFIED: .planning/ROADMAP.md]
- [ ] Define the exact upstream branch after remote configuration; it is not verified yet. [VERIFIED: git remote -v]

## Security Domain

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | Not a user-auth phase. [VERIFIED: .planning/ROADMAP.md] |
| V3 Session Management | no | Not a session phase. [VERIFIED: .planning/ROADMAP.md] |
| V4 Access Control | no | Repo-local workflow only; no new access-control surface planned. [VERIFIED: .planning/ROADMAP.md] |
| V5 Input Validation | yes | Validate remote URLs, branch names, and any helper-script arguments instead of interpolating unchecked strings. [VERIFIED: .planning/codebase/CONCERNS.md] |
| V6 Cryptography | no | No cryptographic behavior in scope. [VERIFIED: .planning/ROADMAP.md] |

### Known Threat Patterns for this phase

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Mistyped or malicious remote URL | Tampering | Verify `git remote -v` after configuration and document the canonical upstream URL explicitly. [CITED: https://docs.github.com/en/enterprise-cloud@latest/pull-requests/collaborating-with-pull-requests/working-with-forks/configuring-a-remote-repository-for-a-fork] |
| Destructive sync command on the main checkout | Denial of Service | Rehearse in a linked worktree first; avoid force flags in the documented default workflow. [CITED: https://git-scm.com/docs/git-worktree.html] |
| Shell injection in future sync helper scripts | Elevation of Privilege | Use direct argument arrays and avoid `bash -c` wrappers for remote names and paths. [VERIFIED: .planning/codebase/CONCERNS.md] |

## Sources

### Primary (HIGH confidence)
- https://docs.github.com/en/enterprise-cloud@latest/pull-requests/collaborating-with-pull-requests/working-with-forks/configuring-a-remote-repository-for-a-fork - standard `origin` + `upstream` remote model
- https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/syncing-a-fork - supported command-line sync workflow
- https://git-scm.com/docs/rerere - conflict reuse behavior and configuration
- https://git-scm.com/docs/git-worktree.html - linked worktree workflow for rehearsal
- Local repo inspection via `git remote -v`, `git status --short --branch`, `git branch -vv`, `git log --oneline --graph`, `git show --stat d537d67`, and direct file scans - actual repo state and seam layout

### Secondary (MEDIUM confidence)
- https://github.com/end-4/dots-hyprland - authoritative upstream repository identity and current public repo presentation
- https://github.com/end-4/dots-hyprland/discussions/1093 - historical evidence that upstream branch naming may not be as simple as “always `main`”

### Tertiary (LOW confidence)
- None

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH - Git workflow and local tool availability are directly verified. [VERIFIED: git --version] [VERIFIED: gh --version] [CITED: official docs]
- Architecture: HIGH - The owned module trees and shared seams are visible in the current repo and in the `d537d67` feature commit. [VERIFIED: local code scan] [VERIFIED: git diff --stat 5f093bd..d537d67]
- Pitfalls: MEDIUM - Most are strongly supported by local structure, but the exact upstream branch/layout compatibility still needs one live fetch to confirm. [VERIFIED: local structure scan] [CITED: https://github.com/end-4/dots-hyprland]

**Research date:** 2026-05-05
**Valid until:** 2026-06-04
