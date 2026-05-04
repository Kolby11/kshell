# Pitfalls Research

**Domain:** Personal upstream-tracking Quickshell shell fork
**Researched:** 2026-05-04
**Confidence:** HIGH

## Critical Pitfalls

### Pitfall 1: Importing Caelestia as a Second Architecture

**What goes wrong:**
The shell gains duplicated config models, services, and module expectations from both projects, making future work confusing and upstream pulls expensive.

**Why it happens:**
Direct copying feels faster than adapter design when a donor feature already exists.

**How to avoid:**
Port only the desired surfaces and build thin adapters onto Illogical Impulse services and state.

**Warning signs:**
- New files start mirroring Caelestia config/service trees wholesale
- Multiple ways to get the same data exist in the repo
- Shared upstream files need repeated edits to make donor code function

**Phase to address:**
Phase 1

---

### Pitfall 2: Letting Upstream Hot Spots Become Custom Feature Dumps

**What goes wrong:**
Files like `panelFamilies/IllogicalImpulseFamily.qml`, shared services, and common widgets become dense with custom logic, so upstream pulls conflict constantly.

**Why it happens:**
These files are easy entry points and already central to shell behavior.

**How to avoid:**
Keep hot-spot edits minimal and push real logic into dedicated launcher/overlay modules and helper adapters.

**Warning signs:**
- Feature work regularly edits root/family/shared files instead of local modules
- A single upstream change collides with multiple unrelated local features
- Rebases require understanding many unrelated custom edits

**Phase to address:**
Phase 1

---

### Pitfall 3: Treating the Existing Partial Port as Finished

**What goes wrong:**
The repo already contains launcher/top-drawer work, but it may only cover part of the desired UX. Assuming it is “done” hides integration gaps and design drift.

**Why it happens:**
Local files and prior commits make the feature look complete at a glance.

**How to avoid:**
Audit the current launcher and top drawer against the desired Caelestia behaviors before planning implementation.

**Warning signs:**
- Requirements are written from file names instead of runtime behavior
- Overlay lacks requested widgets even though a `TopDrawer.qml` exists
- Launcher visuals exist but rely on assumptions not supported by current services

**Phase to address:**
Phase 2

---

### Pitfall 4: Re-solving the Same Merge Conflicts Forever

**What goes wrong:**
Each upstream sync becomes a manual repeat of the same conflict resolutions, making updates painful enough that they stop happening.

**Why it happens:**
The repo has no explicit upstream remote workflow, no conflict reuse tooling, and no discipline about local patch boundaries.

**How to avoid:**
Add the upstream remote, enable `git rerere`, keep feature commits intelligible, and validate the update workflow early.

**Warning signs:**
- Upstream pulls are deferred because they are “too annoying”
- The same files conflict on every sync
- No one remembers the exact resolution steps from the previous merge

**Phase to address:**
Phase 1 and Phase 5

---

### Pitfall 5: Building Hover UX Without Robust Visibility Rules

**What goes wrong:**
The top overlay feels flaky: accidental opens/closes, broken focus behavior, strange stacking, or dismissal bugs.

**Why it happens:**
Hover surfaces are interaction-heavy and easy to prototype incorrectly.

**How to avoid:**
Define trigger, hover hold, focus, escape, and dismissal behavior as requirements before polishing the UI.

**Warning signs:**
- Overlay opens when moving across unrelated screen areas
- Keyboard focus gets trapped or lost
- Overlay state logic leaks into multiple modules

**Phase to address:**
Phase 3

## Technical Debt Patterns

| Shortcut | Immediate Benefit | Long-term Cost | When Acceptable |
|----------|-------------------|----------------|-----------------|
| Copy Caelestia helper services directly | Faster first render | Duplicate state systems and harder rebases | Never for this project |
| Edit shared upstream files to “just get it working” | Quick progress | Repeated merge conflicts in high-churn files | Only for tiny registration hooks |
| Skip explicit upstream workflow documentation | Less setup now | Future updates become ad hoc and error-prone | Never once v1 planning starts |

## Integration Gotchas

| Integration | Common Mistake | Correct Approach |
|-------------|----------------|------------------|
| Git remotes | Keeping only `origin` and mentally treating it as upstream | Keep `origin` as your repo and add the true Illogical Impulse remote as `upstream` |
| Launcher services | Importing Caelestia search/action plumbing wholesale | Adapt result/action expectations onto existing Illogical Impulse services |
| Overlay widgets | Pulling donor dashboard modules without mapping data dependencies | Rebuild the surface around existing media/stats/date services and only import UI where it pays off |

## Performance Traps

| Trap | Symptoms | Prevention | When It Breaks |
|------|----------|------------|----------------|
| Duplicate polling/services for imported widgets | Higher CPU usage and desynced values | Reuse existing service singletons | Breaks as soon as multiple surfaces watch the same data |
| Over-animated hover overlays | Janky entry/exit and focus issues | Keep animation ownership inside one module and tie it to stable visibility state | Breaks immediately in daily use |
| Heavy feature work in shared files | Slow rebases and merge fatigue | Move complexity into custom modules | Breaks on each upstream sync cycle |

## Security Mistakes

| Mistake | Risk | Prevention |
|---------|------|------------|
| Copying donor shell commands blindly | Command quoting and environment assumptions may not match this repo | Route actions through existing validated services/helpers where possible |
| Expanding shell command surface during porting | More injection and reliability risk in a codebase that already shells out heavily | Prefer typed argument arrays and reuse existing helper patterns carefully |
| Pulling external provider logic into the overlay unnecessarily | More credentials or network behaviors in a purely local UI surface | Keep the overlay local unless the feature truly needs remote data |

## UX Pitfalls

| Pitfall | User Impact | Better Approach |
|---------|-------------|-----------------|
| Launcher looks like Caelestia but behaves unlike the rest of the shell | Daily use feels inconsistent | Match Illogical Impulse shortcuts, dismissal rules, and service behavior where possible |
| Overlay becomes a general-purpose dashboard too early | Scope balloons and polish drops | Keep v1 to media, stats, and calendar |
| Upstream-safe boundaries are invisible to future you | Maintenance discipline decays | Document ownership and sync workflow in repo docs/planning artifacts |

## "Looks Done But Isn't" Checklist

- [ ] **Launcher:** Ported visuals still need service integration and dismissal behavior verification
- [ ] **Top overlay:** Presence of `TopDrawer.qml` does not guarantee media, stats, and calendar are all delivered
- [ ] **Upstream sync:** Adding an `upstream` remote is not enough — the rebase/conflict workflow must be tested
- [ ] **Custom boundaries:** A working feature is not upstream-safe unless its edits are localized

## Recovery Strategies

| Pitfall | Recovery Cost | Recovery Steps |
|---------|---------------|----------------|
| Parallel architecture creep | HIGH | Identify donor imports, collapse them behind adapters, remove duplicated service/config paths |
| Repeated merge pain | MEDIUM | Enable `rerere`, reduce hot-spot edits, split custom logic into local modules, document sync flow |
| Hover UX instability | MEDIUM | Simplify triggers, centralize visibility state, test focus/dismissal paths before restyling |

## Pitfall-to-Phase Mapping

| Pitfall | Prevention Phase | Verification |
|---------|------------------|--------------|
| Second architecture creep | Phase 1 | Custom boundaries and adapter rules are documented and visible in repo structure |
| Upstream hot-spot sprawl | Phase 1 | Shared/root file diffs stay narrow after the first structural pass |
| Partial-port false confidence | Phase 2 | Current launcher/top drawer audited against target behavior |
| Repeated merge conflict pain | Phase 5 | Upstream sync rehearsal completes with documented steps |
| Hover instability | Phase 3 | Overlay interactions behave consistently in daily use |

## Sources

- https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/configuring-a-remote-repository-for-a-fork
- https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/syncing-a-fork
- https://git-scm.com/docs/git-rerere
- Local repository history and current files

---
*Pitfalls research for: personal upstream-tracking shell fork*
*Researched: 2026-05-04*
