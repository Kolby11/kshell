# Project: kshell — II (End-4) base + Caelestia drawers

## Source repositories

- **Working shell**: `/home/kolby/kshell` — your fork of End-4 II (this repo)
- **Inspiration folder**: `/home/kolby/kshell/inspo` — all imported reference configs/repos live here
- **Caelestia reference**: `/home/kolby/kshell/inspo/caelestia-shell` — read-only, use for visual/animation inspiration
- **NixOS reference**: `/home/kolby/kshell/inspo/nixos-configuration` — read-only, use for config ideas
- The II upstream lives at End-4's repo; Caelestia lives at its own repo

## Current feature targets

- **Bottom drawer** (`modules/ii/bottomDrawer/`) — Caelestia-inspired launcher, grows upward from screen bottom
- **Top drawer** (`modules/ii/topDrawer/`) — Caelestia-inspired dashboard (clock + media), grows downward from screen top

## Key Caelestia animation patterns to follow

When porting or improving animations, reference these files in `/home/kolby/kshell/inspo/caelestia-shell`:
- `modules/launcher/Wrapper.qml` — height-grow animation with `SequentialAnimation`, binding re-establishment after show, binding break before hide
- `modules/dashboard/Wrapper.qml` — same pattern for top panel
- `modules/launcher/Background.qml` / `modules/dashboard/Background.qml` — adaptive corner radius: `roundingY = flatten ? height / 2 : rounding` where `flatten = height < rounding * 2`

### Animation pattern summary

```
show: PropertyAction(height=0) → NumberAnimation(height→target) → ScriptAction(re-bind to content)
hide: ScriptAction(break binding: height=height) → NumberAnimation(height→0)
```

- Use `clip: true` on the panel background so content is hidden during grow
- Anchor content to the edge it grows from (bottom for bottom drawer, top for top drawer)
- Adaptive radius: `radius: height < fullRadius * 2 ? height / 2 : fullRadius`

---

# Merge plan: End-4 II as base, Caelestia for selected features

That choice is sensible. End-4 is the better moving target, but that also means your merge should be minimally invasive so upstream updates stay easy to pull.

## 1. The operating model

Build this as:

**your fork of End-4 II**  
+ **small, isolated ports from Caelestia**  
+ **a compatibility layer for shared services/config**

Do **not** try to fuse both repos wholesale. The safer model is to keep End-4 as the real shell and treat Caelestia as a source of ideas, layouts, and selected modules.

### Goal

Keep your custom changes in a few places only:

- `modules/custom/...`
- `services/custom/...`
- `config/custom/...`
- a thin patch to End-4’s entry points/imports

That way, when End-4 changes upstream, your merge burden stays controlled.

---

## 2. Project structure to use

Use three repos or folders mentally, even if you only keep one final config:

### A. `upstream/end4`
A clean clone of End-4’s repo.

### B. `reference/caelestia`
A read-only clone of Caelestia’s shell repo for borrowing code patterns and assets.

### C. `my-shell`
Your actual working fork based on End-4.

This separation matters because Caelestia is structured as its own standalone Quickshell shell, while End-4 is a larger full-environment repo with its own Quickshell structure and runtime assumptions.

---

## 3. What to port first

Start with features that are mostly UI-level.

### Best first-wave ports

These are usually practical:

- launcher / dashboard visuals
- media widget visuals
- notification center visuals
- quick settings panel sections
- wallpaper picker visuals
- lock / session screen visuals
- search UI patterns

### Leave for later

These are high-friction:

- direct IPC layer reuse
- CLI integration
- exact config schema reuse
- install scripts
- dependency-heavy features like beat detection / cava-driven visuals
- anything tightly coupled to Caelestia’s CLI or JSON config loader

---

## 4. The order of work

### Phase 1 — freeze the base

1. Fork End-4.
2. Install and run it unchanged.
3. Confirm it survives restart, wallpaper change, monitor hotplug, and your normal app workflow.
4. Create a branch like `feature/caelestia-merge`.

**Exit condition:** End-4 II works cleanly on your machine before any merge begins.

---

### Phase 2 — inventory both shells

Create a simple matrix:

| Feature | End-4 has | Caelestia has | Action |
|---|---:|---:|---|
| bar | yes | yes | keep End-4, maybe port visuals |
| overview/search | yes | yes | compare interaction model |
| media widget | yes | yes | maybe port presentation only |
| lock/session | yes | yes | evaluate complexity |
| wallpaper picker | yes | yes | maybe port UI |
| notifications | yes | yes | prefer adapting visuals |

### Priority rule

For each feature, classify it as:

- **visual-only port**
- **visual + logic adaptation**
- **full rewrite inspired by Caelestia**
- **do not port**

Most things should land in the first two buckets.

---

### Phase 3 — build a compatibility layer

Before porting any Caelestia component, create a small adapter layer in your End-4 fork.

Example ideas:

- `services/custom/MediaAdapter.qml`
- `services/custom/WallpaperAdapter.qml`
- `services/custom/DrawerAdapter.qml`
- `config/custom/ThemeAdapter.qml`

These adapters translate End-4-native data/services into the shape expected by the new UI component.

This is the single biggest thing that will keep the project maintainable.

---

## 5. How to port each feature

For each Caelestia feature you want:

### Step A — identify its dependency surface

Check whether the component depends on:

- Caelestia-only imports
- shell JSON config values
- CLI / IPC targets
- specific fonts/icons
- helper scripts
- system binaries
- global singleton state

### Step B — strip it to presentation

Copy only:

- QML layout
- animation ideas
- spacing/shape logic
- icon arrangement
- state presentation

Avoid copying:

- its startup flow
- global registries
- CLI hooks
- config loaders
- install/build scripts

### Step C — rebind to End-4 services

Make the new component consume End-4’s data through your adapters rather than Caelestia APIs directly.

### Step D — gate with a feature flag

Add a toggle like:

- `custom.useCaelestiaMedia = true`
- `custom.useCaelestiaDrawer = false`

That lets you disable broken modules quickly after an upstream End-4 update.

---

## 6. What not to merge directly

### Don’t directly merge Caelestia’s:

- `cmake` install flow
- package assumptions
- CLI wiring
- JSON config as your primary config model
- full dependency list unless a feature truly needs it

### Don’t patch End-4 core everywhere

End-4 gets frequent updates. Scattering your edits across the active core will make rebases unpleasant.

---

## 7. Recommended feature sequence

This is the order I’d use:

### Wave 1 — low risk

1. **Typography / iconography / spacing**
2. **Standalone cards** in dashboard or side panels
3. **Media widget visuals**
4. **Notification item visuals**

### Wave 2 — medium risk

5. **Launcher/search result presentation**
6. **Quick settings page sections**
7. **Wallpaper chooser UI**

### Wave 3 — high risk

8. **Drawers / overview behavior**
9. **Session / lock screen**
10. **Anything using Caelestia CLI or special services**

This sequence minimizes the chance that you break your daily shell early.

---

## 8. Upstream-sync strategy

Since you chose End-4 mainly for update cadence, design for easy rebasing.

### Branches

Use:

- `main` → your stable shell
- `upstream-sync` → only End-4 syncs
- `feature/<module>` → one port per branch

### Rule

Each imported Caelestia feature should ideally be **one branch, one merge**.

### Rebase cycle

Whenever End-4 updates:

1. sync `upstream/end4`
2. rebase `upstream-sync`
3. merge or rebase your feature branches
4. test only the modules you changed

---

## 9. Testing checklist

After every module port, test:

- shell startup
- reload/restart
- workspace switching
- notifications
- media controls
- multi-monitor behavior
- lock/unlock
- suspend/resume
- hotplugging audio/network
- scaling/fractional scaling

---

## 10. Dependency policy

Use a strict rule:

### A dependency gets added only if:

- the feature is high value to you
- End-4 does not already provide an equivalent source
- the dependency does not hijack core architecture

This matters because “just copy the feature” can quietly turn into “recreate half of Caelestia’s stack.”

---

## 11. Licensing

Because both projects are GPL-3.0, your merged shell can be made for personal use without issue, and redistribution is possible as long as you comply with GPL-3.0 obligations.

---

## 12. Concrete first week plan

### Day 1

- Fork End-4
- Run it clean
- Make a list of the **3 Caelestia features you actually care about most**

### Day 2

- Create `custom/` folders for modules/services/config
- Add feature flags
- Port only fonts/icons/spacing/theme tokens

### Day 3

- Port one self-contained widget card
- Rebind it to End-4 data through an adapter

### Day 4

- Port one medium-complexity module, probably media or notifications

### Day 5

- Refactor common helpers
- Document every custom dependency and file you touched

### Weekend

- Pull latest End-4 changes
- Rebase once
- See whether your architecture survives the rebase cleanly

If it does, your structure is good.

---

## 13. Direct recommendation

### Keep from End-4 II

- shell core
- services
- startup/autostart behavior
- config backbone
- anything system-integration-heavy

### Borrow from Caelestia

- visual design language
- selected widget layouts
- some interaction patterns
- panel card structure
- animations where they are local and self-contained

That gives you the best ratio of fresh upstream updates to low maintenance cost.

---

## 14. One-sentence version

**Use End-4 II as the engine, treat Caelestia as a design/component donor, and port features through adapters instead of transplanting Caelestia’s runtime model.**
