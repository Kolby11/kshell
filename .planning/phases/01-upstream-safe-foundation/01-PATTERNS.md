# Phase 1: Upstream-Safe Foundation - Pattern Map

**Mapped:** 2026-05-05
**Files analyzed:** 5
**Analogs found:** 5 / 5

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `shell.qml` | config | event-driven | `shell.qml` | exact |
| `panelFamilies/IllogicalImpulseFamily.qml` | provider | event-driven | `panelFamilies/IllogicalImpulseFamily.qml` | exact |
| `services/LauncherSearch.qml` | service | transform | `services/LauncherSearch.qml` | exact |
| `.planning/phases/01-upstream-safe-foundation/01-UPSTREAM-SYNC.md` | config | batch | `.planning/research/SUMMARY.md` | role-match |
| `.planning/phases/01-upstream-safe-foundation/01-SEAMS.md` | config | transform | `.planning/codebase/ARCHITECTURE.md` | role-match |

## Pattern Assignments

### `shell.qml` (config, event-driven)

**Analog:** `shell.qml`

**Why this file is in scope:** `01-RESEARCH.md` identifies `shell.qml` as a shared upstream hotspot that must stay thin and wiring-only (`01-RESEARCH.md:36-37`, `167`).

**Imports + bootstrap pattern** (`shell.qml:8-29`):
```qml
import QtQuick
import QtQuick.Window
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

ShellRoot {
    id: root

    ReloadPopup {}

    Component.onCompleted: {
        MaterialThemeLoader.reapplyTheme()
        Hyprsunset.load()
        HyprlandReadingMode.load()
        FirstRunExperience.load()
        ConflictKiller.load()
        Cliphist.refresh()
        Wallpapers.load()
        Updates.load()
    }
```

**Thin family-switch seam** (`shell.qml:38-56`):
```qml
property list<string> families: ["ii", "waffle"]
function cyclePanelFamily() {
    const currentIndex = families.indexOf(Config.options.panelFamily)
    const nextIndex = (currentIndex + 1) % families.length
    Config.options.panelFamily = families[nextIndex]
}

component PanelFamilyLoader: LazyLoader {
    required property string identifier
    property bool extraCondition: true
    active: Config.ready && Config.options.panelFamily === identifier && extraCondition
}

PanelFamilyLoader {
    identifier: "ii"
    component: IllogicalImpulseFamily {}
}
```

**Shared control wiring pattern** (`shell.qml:59-74`):
```qml
IpcHandler {
    target: "panelFamily"

    function cycle(): void {
        root.cyclePanelFamily()
    }
}

GlobalShortcut {
    name: "panelFamilyCycle"
    description: "Cycles panel family"

    onPressed: root.cyclePanelFamily()
}
```

**Copy rule:** keep Phase 1 edits in this file limited to family registration, startup loading, or top-level shortcut/IPC wiring. Do not move launcher or overlay behavior into this file.

---

### `panelFamilies/IllogicalImpulseFamily.qml` (provider, event-driven)

**Analog:** `panelFamilies/IllogicalImpulseFamily.qml`

**Why this file is in scope:** `01-RESEARCH.md` treats this as the primary shared registration seam and explicitly warns against turning it into a feature implementation file (`01-RESEARCH.md:9`, `130-139`, `184-187`).

**Import block pattern** (`panelFamilies/IllogicalImpulseFamily.qml:1-25`):
```qml
import QtQuick
import Quickshell

import qs.modules.common
import qs.modules.ii.background
import qs.modules.ii.bar
import qs.modules.ii.bottomDrawer
import qs.modules.ii.topDrawer
import qs.modules.ii.cheatsheet
import qs.modules.ii.dock
...
import qs.modules.ii.wallpaperSelector
```

**Registration-only pattern** (`panelFamilies/IllogicalImpulseFamily.qml:27-48`):
```qml
Scope {
    PanelLoader { extraCondition: !Config.options.bar.vertical; component: Bar {} }
    PanelLoader { component: BottomDrawer {} }
    PanelLoader { component: TopDrawer {} }
    PanelLoader { component: Background {} }
    PanelLoader { component: Cheatsheet {} }
    PanelLoader { extraCondition: Config.options.dock.enable; component: Dock {} }
    ...
    PanelLoader { extraCondition: Config.options.bar.vertical; component: VerticalBar {} }
    PanelLoader { component: WallpaperSelector {} }
}
```

**Copy rule:** preserve the one-line `PanelLoader` style. New custom surfaces should be imported here and mounted here, but visibility logic, focus handling, and layout stay in owned module files.

---

### `services/LauncherSearch.qml` (service, transform)

**Analog:** `services/LauncherSearch.qml`

**Why this file is in scope:** `01-RESEARCH.md` calls this a narrow adapter seam for launcher behavior and recommends keeping shared service edits API-shaped rather than surface-specific (`01-RESEARCH.md:48`, `143`, `193`, `269`).

**Singleton imports pattern** (`services/LauncherSearch.qml:1-10`):
```qml
pragma Singleton

import qs.modules.common
import qs.modules.common.models
import qs.modules.common.functions
import qs.services
import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
```

**State + helper pattern** (`services/LauncherSearch.qml:12-24`):
```qml
Singleton {
    id: root

    property string query: ""

    function ensurePrefix(prefix) {
        if ([Config.options.search.prefix.action, Config.options.search.prefix.app, Config.options.search.prefix.clipboard, Config.options.search.prefix.emojis, Config.options.search.prefix.math, Config.options.search.prefix.shellCommand, Config.options.search.prefix.webSearch,].some(i => root.query.startsWith(i))) {
            root.query = prefix + root.query.slice(1);
        } else {
            root.query = prefix + root.query;
        }
    }
```

**Filesystem-backed adapter pattern** (`services/LauncherSearch.qml:38-62`):
```qml
property var userActionScripts: {
    const actions = [];
    for (let i = 0; i < userActionsFolder.count; i++) {
        const fileName = userActionsFolder.get(i, "fileName");
        const filePath = userActionsFolder.get(i, "filePath");
        if (fileName && filePath) {
            const actionName = fileName.replace(/\.[^/.]+$/, "");
            actions.push({
                action: actionName,
                execute: ((path) => (args) => {
                    Quickshell.execDetached([path, ...(args ? args.split(" ") : [])]);
                })(FileUtils.trimFileProtocol(filePath.toString()))
            });
        }
    }
    return actions;
}

FolderListModel {
    id: userActionsFolder
    folder: Qt.resolvedUrl(Directories.userActions)
    showDirs: false
    showHidden: false
    sortField: FolderListModel.Name
}
```

**Async transform pattern** (`services/LauncherSearch.qml:144-173`):
```qml
Timer {
    id: nonAppResultsTimer
    interval: Config.options.search.nonAppResultDelay
    onTriggered: {
        if (!root.shouldEvaluateMath()) {
            root.mathResult = "";
            return;
        }
        let expr = root.query;
        if (expr.startsWith(Config.options.search.prefix.math)) {
            expr = expr.slice(Config.options.search.prefix.math.length);
        }
        mathProc.calculateExpression(expr);
    }
}

Process {
    id: mathProc
    property list<string> baseCommand: ["qalc", "-t"]
    function calculateExpression(expression) {
        mathProc.running = false;
        mathProc.command = baseCommand.concat(expression);
        mathProc.running = true;
    }
```

**Result aggregation pattern** (`services/LauncherSearch.qml:175-372`):
```qml
property list<var> results: {
    if (root.query == "")
        return [];
    ...
    let result = [];
    ...
    result = result.concat(appResultObjects);
    result = result.concat(launcherActionObjects);
    ...
    return result;
}

Component {
    id: resultComp
    LauncherSearchResult {}
}
```

**Copy rule:** if Phase 1 needs search-related cleanup, keep it at the adapter boundary: query normalization, result shaping, or command delegation. Do not add launcher window state, focus rules, or UI policy here.

---

### `.planning/phases/01-upstream-safe-foundation/01-UPSTREAM-SYNC.md` (config, batch)

**Analog:** `.planning/research/SUMMARY.md`

**Why this file is implied:** `UPST-02` requires a documented upstream update workflow, and `01-RESEARCH.md` already defines the key commands and preflight checks (`01-RESEARCH.md:77-79`, `159-161`, `223-226`, `301`).

**Metadata + executive-summary pattern** (`.planning/research/SUMMARY.md:1-16`):
```md
# Project Research Summary

**Project:** Custom Shell
**Domain:** Personal upstream-tracking Quickshell shell fork
**Researched:** 2026-05-04
**Confidence:** HIGH

## Executive Summary
```

**Phase-deliverable section pattern** (`.planning/research/SUMMARY.md:64-92`):
```md
### Phase 1: Upstream-Safe Foundation
**Rationale:** Maintenance strategy is the project’s core value and should constrain all later feature work
**Delivers:** Upstream remote plan, ownership boundaries, and structural seams for custom modules
...
### Phase 5: Upstream Sync Rehearsal
**Rationale:** The project is not truly successful until the update path is proven on the real repo
**Delivers:** documented and tested upstream sync workflow with isolated conflict zones
```

**Command block content to carry over** (`01-RESEARCH.md:77-79`, `223-226`):
```bash
git remote add upstream https://github.com/end-4/dots-hyprland.git
git config rerere.enabled true
git fetch upstream
git log --oneline --left-right HEAD...upstream/main
git merge-base HEAD upstream/main
```

**Copy rule:** structure this doc like a planning artifact, but keep the body operational: preflight checklist, exact commands, branch-name verification, rehearsal instructions, and rollback/safety notes.

---

### `.planning/phases/01-upstream-safe-foundation/01-SEAMS.md` (config, transform)

**Analog:** `.planning/codebase/ARCHITECTURE.md`

**Why this file is implied:** `UPST-03` and `ARCH-03` require an explicit seam/ownership map so later phases keep custom logic inside owned trees and shared files wiring-only (`01-RESEARCH.md:36-37`, `47-49`, `59`, `269`).

**Responsibility-table pattern** (`.planning/codebase/ARCHITECTURE.md:31-40`):
```md
## Component Responsibilities

| Component | Responsibility | File |
|-----------|----------------|------|
| Shell root | Boots shared services, selects the active panel family, exposes family switching IPC/shortcut | `shell.qml` |
| Panel families | Compose feature modules for each visual shell style | `panelFamilies/IllogicalImpulseFamily.qml`, `panelFamilies/WaffleFamily.qml` |
| Services | Wrap external processes, desktop APIs, persistence, and domain logic | `services/*.qml` |
| Feature modules | Render windows, overlays, drawers, bars, and popups for a family | `modules/ii/**`, `modules/waffle/**` |
```

**Constraint/explanation pattern** (`.planning/codebase/ARCHITECTURE.md:164-170`):
```md
## Architectural Constraints

- Shared mutable singletons are foundational.
- New visual surfaces are not discovered automatically.
- They must be imported and mounted explicitly in `panelFamilies/IllogicalImpulseFamily.qml` or `panelFamilies/WaffleFamily.qml`.
```

**Traceability-table pattern** (`.planning/REQUIREMENTS.md:58-79`):
```md
## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| UPST-01 | Phase 1 | Pending |
| UPST-02 | Phase 1 | Pending |
| UPST-03 | Phase 1 | Pending |
| ARCH-02 | Phase 1 | Pending |
| ARCH-03 | Phase 1 | Pending |
```

**Copy rule:** make this doc tabular and explicit. It should name owned trees, shared hotspots, allowed edit types, and review triggers for each hotspot.

---

## Shared Patterns

### Thin Shared-Seam Rule
**Source:** `shell.qml:38-56`, `panelFamilies/IllogicalImpulseFamily.qml:27-48`
**Apply to:** `shell.qml`, `panelFamilies/IllogicalImpulseFamily.qml`, any future shared family loader
```qml
component PanelFamilyLoader: LazyLoader {
    required property string identifier
    property bool extraCondition: true
    active: Config.ready && Config.options.panelFamily === identifier && extraCondition
}

Scope {
    PanelLoader { component: BottomDrawer {} }
    PanelLoader { component: TopDrawer {} }
}
```

### Owned Feature Consumes Shared Service
**Source:** `modules/ii/topDrawer/TopDrawer.qml:136-159`, `services/LauncherSearch.qml:175-372`
**Apply to:** owned launcher/overlay modules and any narrow shared adapters
```qml
Media {
    visible: MprisController.activePlayer !== null
}

IpcHandler {
    target: "topDrawer"
    function toggle(): void { root.open = !root.open }
}
```

### Phase-Doc Formatting
**Source:** `.planning/research/SUMMARY.md:1-16`, `.planning/codebase/ARCHITECTURE.md:31-40`, `.planning/REQUIREMENTS.md:58-79`
**Apply to:** `01-UPSTREAM-SYNC.md`, `01-SEAMS.md`
```md
# Title

**Date:** YYYY-MM-DD

## Section

| Column | Meaning |
|--------|---------|
```

### Git Workflow Is Command-Owned, Not Source-Owned
**Source:** `01-RESEARCH.md:77-79`, `223-226`
**Apply to:** local remote setup and rehearsal steps
```bash
git remote add upstream https://github.com/end-4/dots-hyprland.git
git config rerere.enabled true
git fetch upstream
git merge-base HEAD upstream/main
```

## No Analog Found

Files or state the planner should treat as command work, not file-copy work:

| File / State | Role | Data Flow | Reason |
|--------------|------|-----------|--------|
| `.git/config` remote entries | config | request-response | Local Git metadata is not tracked in the repo; use the command sequence from `01-RESEARCH.md` instead of copying a versioned file pattern. |

## Metadata

**Analog search scope:** `shell.qml`, `panelFamilies/`, `services/`, `modules/ii/topDrawer/`, `.planning/research/`, `.planning/codebase/`, `.planning/REQUIREMENTS.md`, `.planning/ROADMAP.md`
**Files scanned:** 9
**Pattern extraction date:** 2026-05-05
