# Feature Research

**Domain:** Personal upstream-tracking Quickshell shell fork
**Researched:** 2026-05-04
**Confidence:** HIGH

## Feature Landscape

### Table Stakes (Users Expect These)

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Upstream sync path to Illogical Impulse | This project fails its core value if upstream updates become unmanageable | HIGH | Must include explicit git remote strategy and localized ownership boundaries |
| Stable launcher integrated with shell search and app launching | A daily-driver shell needs dependable app launching | MEDIUM | This repo already has a launcher implementation and search services that can be evolved |
| Top overlay that feels native to the shell | The requested UX needs to behave like a first-class surface, not a bolted-on demo | MEDIUM | Hover/toggle behavior, focus handling, and dismissal rules matter as much as visuals |
| Service adaptation instead of dual architecture | The shell must stay operable and maintainable after feature ports | HIGH | Reusing Illogical Impulse services is the main anti-fragility rule |

### Differentiators (Competitive Advantage)

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| Caelestia launcher UX ported onto Illogical Impulse | Delivers the desired “best of both worlds” feel without abandoning the base shell | MEDIUM | High value because it is explicitly user-requested and visually distinctive |
| Top hover overlay with media, system stats, and calendar | Gives a concise dashboard-style interaction surface | MEDIUM | Existing top drawer likely provides a strong starting seam but is not feature-complete for the desired v1 |
| Rebase-friendly customization boundaries | Makes future upstream pulls a repeatable maintenance habit instead of a crisis | HIGH | This is a developer-experience differentiator more than a user-facing one, but it directly defines success |

### Anti-Features (Commonly Requested, Often Problematic)

| Feature | Why Requested | Why Problematic | Alternative |
|---------|---------------|-----------------|-------------|
| Import all of Caelestia wholesale | Feels faster in the short term | It creates a second competing architecture and makes rebases harder | Port only the surfaces and minimal adapters needed for the chosen features |
| Deep refactors across common/shared upstream files before feature seams exist | Seems like “cleaning up first” | It expands the future conflict surface before value is shipped | Add narrow seams first, then refactor behind them incrementally |
| Broad v1 feature grab from both shells | Tempting when both codebases already exist locally | Increases scope and delays the point where the shell becomes a stable daily driver | Keep v1 to launcher, overlay, and sync strategy |

## Feature Dependencies

```text
Upstream-sync strategy
    └──requires──> custom ownership boundaries
                       └──requires──> isolated launcher/overlay integration seams

Caelestia launcher port
    └──requires──> Illogical Impulse service adapters

Top hover overlay
    ├──requires──> stable trigger/visibility model
    └──enhances──> daily-driver polish

Whole-system Caelestia import ──conflicts──> easy rebases
```

### Dependency Notes

- **Upstream-sync strategy requires ownership boundaries:** without them, future pulls conflict in many unrelated files
- **Launcher port requires service adapters:** the Caelestia launcher uses its own service/config expectations that should be bridged onto Illogical Impulse patterns
- **Top hover overlay requires stable visibility rules:** hover/toggle UX is brittle if dismissal, focus, and z-layer behavior are not defined early
- **Whole-system Caelestia import conflicts with easy rebases:** importing parallel infrastructure directly violates the project’s main maintenance goal

## MVP Definition

### Launch With (v1)

- [ ] Keep `illogicalimpulse` as the true upstream sync target — essential to the project goal
- [ ] Localize customization boundaries so upstream pulls mainly touch custom-owned modules — essential to long-term maintainability
- [ ] Ship a stable Caelestia-style launcher integrated with Illogical Impulse services — core user-facing value
- [ ] Ship a top hover overlay with media controls, system stats, and calendar — core requested UX
- [ ] Document and validate the upstream update workflow on the real repo — essential to daily-driver confidence

### Add After Validation (v1.x)

- [ ] Expand overlay content beyond the initial three widgets — add only after the base interaction model feels right
- [ ] Improve settings/config surfaces for imported features — add once the port stabilizes
- [ ] Harden regression checks around launcher and overlay behavior — add once the implementation shape settles

### Future Consideration (v2+)

- [ ] Broader Caelestia feature imports — defer until the maintenance model proves itself
- [ ] Multi-user packaging/install story — defer because the project is personal-only today
- [ ] Larger service cleanup/refactor passes — defer until the shell’s owned seams are clear

## Feature Prioritization Matrix

| Feature | User Value | Implementation Cost | Priority |
|---------|------------|---------------------|----------|
| Upstream sync strategy | HIGH | MEDIUM | P1 |
| Launcher port completion/stabilization | HIGH | MEDIUM | P1 |
| Top hover overlay v1 | HIGH | MEDIUM | P1 |
| Service adaptation for imported features | HIGH | HIGH | P1 |
| Expanded overlay extras | MEDIUM | MEDIUM | P2 |
| Broader Caelestia imports | LOW | HIGH | P3 |

**Priority key:**
- P1: Must have for launch
- P2: Should have, add when possible
- P3: Nice to have, future consideration

## Competitor Feature Analysis

| Feature | Illogical Impulse | Caelestia | Our Approach |
|---------|-------------------|-----------|--------------|
| Upstream base | Mature base architecture in this repo | Not the chosen base | Keep Illogical Impulse authoritative |
| Launcher | Existing local port/start exists | Source UX donor | Use Caelestia UX where it helps, but bind it to Illogical Impulse services |
| Top overlay | Existing top drawer is simpler | Dashboard-style donor surfaces exist | Extend the local top drawer/overlay seam toward the desired dashboard behavior |

## Sources

- Local codebase map under `.planning/codebase/`
- Local repository history, especially commit `d537d67` (`feat: Implement launcher and top drawer components`)
- Local donor repo at `/home/kolby/caelestia-shell`

---
*Feature research for: personal upstream-tracking shell fork*
*Researched: 2026-05-04*
