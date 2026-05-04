<!-- refreshed: 2026-05-04 -->
# Architecture

**Analysis Date:** 2026-05-04

## System Overview

```text
┌─────────────────────────────────────────────────────────────┐
│                 Quickshell UI Entry Layer                  │
├──────────────────┬──────────────────┬───────────────────────┤
│   Shell Runtime  │  Settings App    │   Welcome App         │
│   `shell.qml`    │ `settings.qml`   │ `welcome.qml`         │
└────────┬─────────┴────────┬─────────┴──────────┬────────────┘
         │                  │                     │
         ▼                  ▼                     ▼
┌─────────────────────────────────────────────────────────────┐
│          Composition + Shared State / Service Layer        │
│ `panelFamilies/*.qml` `modules/common/*.qml`               │
│ `services/*.qml` `GlobalStates.qml`                        │
└─────────────────────────────────────────────────────────────┘
         │
         ▼
┌─────────────────────────────────────────────────────────────┐
│         Filesystem / Processes / External Desktop APIs     │
│ `scripts/**` XDG paths via `modules/common/Directories.qml`│
│ Quickshell services, Hyprland, nmcli, qs, shell commands   │
└─────────────────────────────────────────────────────────────┘
```

## Component Responsibilities

| Component | Responsibility | File |
|-----------|----------------|------|
| Shell root | Boots shared services, selects the active panel family, exposes family switching IPC/shortcut | `shell.qml` |
| Panel families | Compose feature modules for each visual shell style | `panelFamilies/IllogicalImpulseFamily.qml`, `panelFamilies/WaffleFamily.qml` |
| Common state | Provides config, paths, appearance tokens, persistent UI state | `modules/common/Config.qml`, `modules/common/Directories.qml`, `modules/common/Appearance.qml`, `GlobalStates.qml` |
| Services | Wrap external processes, desktop APIs, persistence, and domain logic | `services/*.qml` |
| Feature modules | Render windows, overlays, drawers, bars, and popups for a family | `modules/ii/**`, `modules/waffle/**` |
| Utility apps | Expose standalone config and onboarding windows on top of the same shared singletons | `settings.qml`, `welcome.qml` |

## Pattern Overview

**Overall:** Singleton-backed declarative composition with lazy-mounted feature scopes

**Key Characteristics:**
- Bootstrapping happens at the QML root and eagerly pokes lazy singletons so file-backed state is loaded early in `shell.qml`.
- Shared state is centralized in singleton QML objects, then consumed directly by feature modules through bindings.
- Visual surfaces are assembled as `Scope` trees and usually mounted through `LazyLoader` so windows only exist when the related state says they should.

## Layers

**Entry / Bootstrap Layer:**
- Purpose: Start the shell or utility app and trigger initial side effects.
- Location: `shell.qml`, `settings.qml`, `welcome.qml`
- Contains: `ShellRoot` / `ApplicationWindow` roots, startup hooks, top-level shortcuts, page lists.
- Depends on: `modules/common`, `services`, `panelFamilies`, Quickshell runtime imports.
- Used by: The Quickshell process itself via `qs`.

**Composition Layer:**
- Purpose: Register family-specific windows and feature surfaces.
- Location: `panelFamilies/*.qml`, `modules/ii/**`, `modules/waffle/**`
- Contains: `Scope`, `PanelWindow`, `Variants`, `LazyLoader`, feature-local UI components.
- Depends on: `GlobalStates`, `Config`, `Appearance`, service singletons, Quickshell Wayland/Hyprland APIs.
- Used by: `shell.qml` family loaders and sometimes standalone flows like lock and notification UIs.

**Shared Model / State Layer:**
- Purpose: Provide globally shared configuration, theme tokens, directories, and transient shell state.
- Location: `modules/common/*.qml`, `GlobalStates.qml`, `modules/common/models/**`, `modules/common/functions/**`
- Contains: File-backed config adapter, theme tokens, XDG path helpers, utility JS/QML helpers, simple data models.
- Depends on: `Quickshell.Io`, `QtCore`, filesystem paths, helper functions.
- Used by: Nearly every module and service.

**Service / Integration Layer:**
- Purpose: Encapsulate desktop integrations, process execution, persistence, and non-visual feature logic.
- Location: `services/*.qml`, `services/ai/**`, `services/network/**`
- Contains: `Process`, `FileView`, Quickshell service adapters, domain-specific state machines.
- Depends on: External binaries such as `nmcli`, `qs`, `bash`, `hyprctl`, generated files under XDG state/cache.
- Used by: Shared state objects and feature modules in both panel families plus `settings.qml` and `welcome.qml`.

**Asset / Script Layer:**
- Purpose: Provide static resources and non-QML helpers invoked by services.
- Location: `assets/**`, `defaults/**`, `scripts/**`, `translations/**`
- Contains: Icons, wallpaper/theme defaults, Python/shell utilities, translation JSON files.
- Depends on: External interpreters and desktop tools.
- Used by: `Directories`, services such as `FirstRunExperience`, `HyprlandKeybinds`, and wallpaper/theme flows.

## Data Flow

### Primary Request Path

1. Shell startup enters `ShellRoot` and triggers eager service initialization in `Component.onCompleted` (`shell.qml:25`).
2. The active family loader waits for config readiness and `Config.options.panelFamily`, then mounts either `IllogicalImpulseFamily` or `WaffleFamily` (`shell.qml:45`, `shell.qml:51`, `shell.qml:56`).
3. The selected family instantiates feature modules via `PanelLoader`, which itself gates creation on `Config.ready` (`panelFamilies/IllogicalImpulseFamily.qml:27`, `panelFamilies/PanelLoader.qml:6`).
4. Feature modules bind against `Config`, `Appearance`, `GlobalStates`, and service singletons to create actual layer-shell windows such as the bar (`modules/ii/bar/Bar.qml:13`).

### Config Change Flow

1. Shared options are defined inside a `JsonAdapter` and backed by `Directories.shellConfigPath` (`modules/common/Config.qml:10`, `modules/common/Config.qml:64`, `modules/common/Directories.qml:33`).
2. Any bound UI or service mutates `Config.options.*` directly, or uses `Config.setNestedValue()` for dotted keys (`modules/common/Config.qml:16`).
3. `FileView.onAdapterUpdated` schedules a debounced write and persists the adapter back to disk (`modules/common/Config.qml:70`, `modules/common/Config.qml:55`).
4. Watchers and bindings react automatically, including family switching in `shell.qml` and feature visibility checks throughout `modules/**`.

### Notification Persistence Flow

1. `NotificationServer` receives a desktop notification and wraps it into a custom `Notif` object (`services/Notifications.qml:150`, `services/Notifications.qml:162`).
2. The service updates unread/popup state, emits a local signal, and serializes the list to `Directories.notificationsPath` (`services/Notifications.qml:171`, `services/Notifications.qml:184`, `modules/common/Directories.qml:39`).
3. On startup, `Component.onCompleted` reloads the file and reconstructs the in-memory list before new notifications are processed (`services/Notifications.qml:263`, `services/Notifications.qml:267`).

**State Management:**
- Persistent state is file-backed via `FileView` and `JsonAdapter` in `modules/common/Config.qml`.
- Ephemeral UI state is centralized in the `GlobalStates.qml` singleton.
- Service-local state lives inside singleton service objects and is exposed via properties and signals rather than a separate store.

## Key Abstractions

**Config Singleton:**
- Purpose: Canonical runtime/user configuration object for both shell families and utility apps.
- Examples: `modules/common/Config.qml`, `settings.qml`, `shell.qml`
- Pattern: File-backed singleton adapter with direct property binding.

**GlobalStates Singleton:**
- Purpose: Cross-surface transient visibility/focus state.
- Examples: `GlobalStates.qml`, `modules/ii/bar/Bar.qml`, `modules/common/panels/lock/LockScreen.qml`
- Pattern: Global UI state bag consumed reactively by many scopes.

**Panel Family Composition:**
- Purpose: Swap the entire shell surface set without changing the runtime entry point.
- Examples: `panelFamilies/IllogicalImpulseFamily.qml`, `panelFamilies/WaffleFamily.qml`, `panelFamilies/PanelLoader.qml`
- Pattern: Family root imports feature namespaces and mounts them through lazy loaders.

**Service Singleton:**
- Purpose: Encapsulate one integration area or domain workflow.
- Examples: `services/Network.qml`, `services/Notifications.qml`, `services/FirstRunExperience.qml`, `services/Ai.qml`
- Pattern: Long-lived singleton with `Process`/`FileView` children and imperative helper functions.

**Strategy Objects for AI Providers:**
- Purpose: Swap request/stream parsing behavior by API format while keeping one chat service.
- Examples: `services/Ai.qml`, `services/ai/ApiStrategy.qml`, `services/ai/OpenAiApiStrategy.qml`, `services/ai/GeminiApiStrategy.qml`, `services/ai/MistralApiStrategy.qml`
- Pattern: Component-injected strategy interface with provider-specific overrides.

## Entry Points

**Shell runtime:**
- Location: `shell.qml`
- Triggers: `qs` launching the main shell config.
- Responsibilities: Initialize cross-family services, expose family switching, mount the active panel family.

**Settings application:**
- Location: `settings.qml`
- Triggers: Launched as a standalone Quickshell application window.
- Responsibilities: Present config pages under `modules/settings/**`, bind edits directly into `Config.options`, and reload theme tokens on boot.

**Welcome application:**
- Location: `welcome.qml`
- Triggers: Spawned by `services/FirstRunExperience.qml` on first run.
- Responsibilities: First-run onboarding, translation generation, and seed configuration edits.

**Service-triggered process flows:**
- Location: `services/*.qml`, `scripts/**`
- Triggers: Startup hooks, file watchers, desktop notifications, Hyprland events, user interactions.
- Responsibilities: Bridge Quickshell UI state with shell commands, desktop APIs, and cached files.

## Architectural Constraints

- **Threading:** Single-threaded Qt/QML event loop with asynchronous work delegated to `Process`, `Timer`, `NotificationServer`, and `FileView` objects; no worker-thread abstraction was detected.
- **Global state:** Shared mutable singletons are foundational. Core examples are `modules/common/Config.qml`, `modules/common/Directories.qml`, `modules/common/Appearance.qml`, `GlobalStates.qml`, and most `services/*.qml`.
- **Circular imports:** No explicit circular import chain was detected in the sampled files. The design instead relies on broad singleton visibility through namespace imports.
- **Desktop coupling:** Many services assume Hyprland, Wayland layer shell, XDG paths, and specific Linux binaries such as `nmcli`, `hyprctl`, `bash`, and `qs`; examples include `services/Network.qml`, `services/HyprlandKeybinds.qml`, and `modules/common/panels/lock/LockScreen.qml`.
- **Family registration:** New visual surfaces are not discovered automatically. They must be imported and mounted explicitly in `panelFamilies/IllogicalImpulseFamily.qml` or `panelFamilies/WaffleFamily.qml`.

## Anti-Patterns

### Duplicated Surface Control Wiring

**What happens:** Similar IPC and shortcut handlers are redefined inside equivalent family modules, such as the bar implementations in `modules/ii/bar/Bar.qml` and `modules/waffle/bar/WaffleBar.qml`.
**Why it's wrong:** Behavioral fixes must be applied in multiple places, and family parity can drift because lifecycle and control logic is duplicated with only visual differences.
**Do this instead:** Keep family-specific rendering in `modules/ii/**` or `modules/waffle/**`, but move shared open/close/toggle wiring into a common wrapper under `modules/common/**` or a shared service consumed by both families.

### Global Side Effects Spread Across Singletons

**What happens:** Global singletons perform filesystem cleanup, spawn desktop processes, and mutate runtime state directly from many locations such as `modules/common/Directories.qml`, `services/FirstRunExperience.qml`, and `services/ConflictKiller.qml`.
**Why it's wrong:** Startup order and side effects become harder to reason about, and behavior is difficult to reuse or test without launching the whole shell runtime.
**Do this instead:** Keep imperative shell/process orchestration concentrated in focused service files under `services/**`, and keep `modules/common/**` primarily for data, paths, appearance tokens, and reusable declarative helpers.

## Error Handling

**Strategy:** Best-effort runtime resilience with fallback defaults, `onLoadFailed` handlers, and signal-driven retries instead of centralized exception management.

**Patterns:**
- File-backed state falls back by creating missing files or reloading on change, as in `modules/common/Config.qml`, `services/Notifications.qml`, and `services/FirstRunExperience.qml`.
- Process-backed services inspect stdout/stderr and mutate state reactively rather than raising structured errors, as in `services/Network.qml` and `services/HyprlandKeybinds.qml`.

## Cross-Cutting Concerns

**Logging:** Ad hoc `console.log`, `console.error`, and `print` calls inside services such as `services/Notifications.qml`, `services/Ai.qml`, and `services/Network.qml`.
**Validation:** Minimal schema validation. The main guardrail is the shape imposed by `JsonAdapter` properties in `modules/common/Config.qml`; external command outputs are parsed opportunistically.
**Authentication:** Not a shell-wide concern. The main credential flow is AI API key lookup via `KeyringStorage` inside `services/Ai.qml`; desktop auth prompts are surfaced through polkit and lock-related modules under `modules/common/panels/lock/**`, `modules/ii/polkit/**`, and `modules/waffle/polkit/**`.

---

*Architecture analysis: 2026-05-04*
