<!-- GSD:project-start source:PROJECT.md -->
## Project

**Custom Shell**

This project is a personal Quickshell-based desktop shell built on top of the existing Illogical Impulse shell codebase. The goal is to keep Illogical Impulse as the upstream foundation, selectively port the best launcher and overlay ideas from Caelestia, and shape the result into a daily-driver shell that remains practical to rebase as upstream evolves.

The shell is for one machine and one user for now. Ported features should feel native inside the Illogical Impulse architecture instead of introducing a second parallel shell system.

**Core Value:** Keep a highly customized personal shell that can still pull upstream Illogical Impulse changes with merge conflicts isolated to clearly owned custom modules.

### Constraints

- **Upstream Strategy**: Illogical Impulse must remain the primary upstream base — the repo should stay structurally compatible with pulling future upstream changes
- **Architecture**: Ported Caelestia features must be adapted onto Illogical Impulse services and composition patterns — importing a second shell architecture would increase merge and maintenance cost
- **Scope**: v1 only needs the Caelestia launcher and a top hover overlay with media controls, system stats, and calendar — narrower scope keeps the first roadmap realistic
- **Audience**: The shell is personal-only for now — no need to optimize early for broad installability
- **Rebase Priority**: Easier rebases are more important than exact Caelestia parity — this drives tradeoffs in structure and implementation
- **Platform**: Linux + Hyprland + Quickshell environment — the shell remains tied to the current desktop stack
<!-- GSD:project-end -->

<!-- GSD:stack-start source:codebase/STACK.md -->
## Technology Stack

## Languages
- QML with embedded JavaScript - Main UI, state, and service layer across `shell.qml`, `settings.qml`, `services/*.qml`, and `modules/**/*.qml`
- Bash - System integration, AI helpers, wallpaper switching, recording, keyring helpers, and thumbnail wrappers in `scripts/**/*.sh`
- Python 3 - Image processing, thumbnail generation, translation tooling, Hyprland config parsing, and Material color generation in `scripts/**/*.py` and `translations/tools/*.py`
- JavaScript - Small helper modules in `modules/common/widgets/shapes/*.js`, `modules/common/functions/levendist.js`, and `modules/waffle/taskView/window-layout.js`
- GLSL - Hyprland shader assets in `services/hyprlandAntiFlashbangShader/anti-flashbang.glsl` and `services/hyprlandReadingMode/reading-mode.glsl`
## Runtime
- Quickshell runtime on Linux desktop - Entrypoints in `shell.qml` and `settings.qml`
- Qt Quick / Qt Quick Controls / Qt Quick Layouts - UI framework imported throughout `shell.qml`, `settings.qml`, and `modules/**/*.qml`
- Wayland + Hyprland integration - Used through `Quickshell.Wayland` and `Quickshell.Hyprland` in `services/Ai.qml`, `shell.qml`, and multiple `modules/ii/**/*.qml`
- Not detected at repo root
- Lockfile: missing
## Frameworks
- Quickshell - Desktop shell runtime and IPC/process/file abstractions used throughout `shell.qml`, `services/*.qml`, and `modules/common/*.qml`
- Qt Quick / Qt Quick Controls - Declarative UI layer used throughout `modules/**/*.qml`
- QtPositioning - GPS-backed weather location in `services/Weather.qml`
- Not detected
- `qmlformat` - Formatting configuration in `.qmlformat.ini`
- Git submodule - Pulls `rounded-polygon-qmljs` into `modules/common/widgets/shapes` via `.gitmodules`
## Key Dependencies
- Quickshell imports (`Quickshell`, `Quickshell.Io`, `Quickshell.Hyprland`, `Quickshell.Wayland`) - Core runtime APIs for windows, processes, IPC, and compositor integration in `shell.qml`, `services/Ai.qml`, and `services/HyprlandData.qml`
- Hyprland CLI and protocol tooling (`hyprctl`, `hyprshade`, `hyprsunset`) - Window manager control and state in `services/HyprlandData.qml`, `services/HyprlandReadingMode.qml`, and `services/Hyprsunset.qml`
- NetworkManager CLI (`nmcli`) - Wi-Fi discovery and control in `services/Network.qml`
- Secret Service CLI (`secret-tool`) - API key and secret persistence in `services/KeyringStorage.qml`, `scripts/keyring/try_lookup.sh`, and `scripts/ai/*.sh`
- `curl` and `jq` - All HTTP integrations and JSON shaping in `services/Weather.qml`, `services/Ai.qml`, `modules/common/utils/ScreenshotAction.qml`, and `scripts/ai/*.sh`
- `materialyoucolor` and `Pillow` - Dynamic Material palette generation in `scripts/colors/generate_colors_material.py`
- `opencv-python` (`cv2`) and `numpy` - Region detection, wallpaper analysis, and image heuristics in `scripts/images/*.py` and `scripts/colors/scheme_for_image.py`
- `PyGObject` with `Gio` and `GnomeDesktop` - Freedesktop thumbnail generation in `scripts/thumbnails/thumbgen.py`
- `click`, `loguru`, and `tqdm` - Thumbnail CLI and progress logging in `scripts/thumbnails/thumbgen.py`
- Desktop utility CLIs: `grim`, `slurp`, `wf-recorder`, `tesseract`, `magick`, `wl-copy`, `trans`, `notify-send`, `playerctl`, `warp-cli`, `cliphist`, `ydotool`, `songrec`, `easyeffects` - Feature-specific integrations across `modules/common/utils/ScreenshotAction.qml`, `scripts/videos/record.sh`, `modules/ii/sidebarLeft/Translator.qml`, and `services/*.qml`
## Configuration
- Main user configuration is JSON at `~/.config/illogical-impulse/config.json`, managed by `modules/common/Config.qml`
- XDG directories are resolved at runtime in `modules/common/Directories.qml`
- Secrets are stored in the desktop keyring under the `illogical-impulse` application entry via `services/KeyringStorage.qml`
- Optional environment variables used by scripts:
- `.env` files: Not detected
- Formatting config: `.qmlformat.ini`
- Git submodule config: `.gitmodules`
- No `package.json`, `pyproject.toml`, `requirements.txt`, `Cargo.toml`, `go.mod`, `flake.nix`, or CI/build manifest detected at repo root
## Platform Requirements
- Linux desktop with Wayland and Hyprland
- Quickshell with Qt 6 modules required by imports in `shell.qml`, `settings.qml`, and `services/Weather.qml`
- System packages for the CLI tools invoked from `services/*.qml`, `modules/**/*.qml`, and `scripts/**/*.sh`
- Python 3 environment with image-processing and GI packages for `scripts/colors/*.py`, `scripts/images/*.py`, `scripts/thumbnails/thumbgen.py`, and `translations/tools/*.py`
- Local user session deployment, not a hosted service
- Expected target is a Hyprland-based Linux workstation running Quickshell and the helper binaries referenced in `services/`, `modules/`, and `scripts/`
<!-- GSD:stack-end -->

<!-- GSD:conventions-start source:CONVENTIONS.md -->
## Conventions

## Naming Patterns
- Use `PascalCase.qml` for QML components and singleton modules, especially under `modules/common/widgets/`, `modules/ii/`, `modules/waffle/`, and `services/` (`modules/common/widgets/StyledText.qml`, `services/Network.qml`, `modules/ii/sidebarLeft/AiChat.qml`).
- Use lowercase or kebab-case filenames for JavaScript helper files and Python utilities (`modules/common/widgets/shapes/material-shapes.js`, `modules/common/widgets/shapes/shapes/rounded-polygon.js`, `translations/tools/translation-manager.py`, `scripts/hyprland/get_keybinds.py`).
- Keep read-only inspiration code under `inspo/` out of the convention baseline; active implementation lives in `modules/`, `services/`, `scripts/`, and `translations/` (`README.md`).
- Use `lowerCamelCase` for QML/JS functions and handlers (`setNestedValue` in `modules/common/Config.qml`, `safeModelName` in `services/Ai.qml`, `connectToWifiNetwork` in `services/Network.qml`, `trimFileProtocol` in `modules/common/functions/FileUtils.qml`).
- Use `snake_case` for Python functions and methods (`read_content`, `autogenerate_comment`, `parse_keys` in `scripts/hyprland/get_keybinds.py`; `extract_translatable_texts` and `compare_translations` in `translations/tools/translation-manager.py`).
- Use `lowerCamelCase` for QML properties and local variables (`readWriteDelay`, `fileReloadTimer`, `wifiConnectTarget`, `promptSubstitutions` in `modules/common/Config.qml` and `services/Network.qml`).
- Prefix the root object as `id: root` and reference shared state through `root.*` in nearly every non-trivial QML file (`services/Ai.qml:18-84`, `services/Network.qml:14-97`, `modules/ii/sidebarLeft/AiChat.qml:14-45`).
- Use `snake_case` for Python locals only when matching CLI or filesystem terminology is clearer than camelCase (`source_dir`, `translations_dir`, `missing_keys` in `translations/tools/translation-manager.py`).
- Use QML type names and component filenames in `PascalCase` (`WifiAccessPoint`, `JsonObject`, `AiMessageData`, `ShapeCanvas` in `services/Network.qml`, `modules/common/Config.qml`, `services/Ai.qml`, `modules/common/widgets/shapes/example.qml`).
- Use Python classes in `PascalCase` (`TranslationManager`, `KeyBinding`, `Section` in `translations/tools/translation-manager.py` and `scripts/hyprland/get_keybinds.py`).
## Code Style
- Follow 4-space indentation in QML, JavaScript, shell, and Python files (`modules/common/Config.qml`, `services/Network.qml`, `translations/tools/manage-translations.sh`, `translations/tools/translation-manager.py`).
- Keep braces on the same line for QML objects, signal handlers, JS functions, and Python class/method definitions (`services/Ai.qml:18-84`, `modules/ii/sidebarLeft/AiChat.qml:45-198`, `translations/tools/translation-manager.py:18-86`).
- Preserve the repo’s mixed semicolon style. Semicolons appear in QML/JS for some statements and are omitted in others; do not normalize touched files unless you are reformatting the whole file (`modules/ii/sidebarLeft/AiChat.qml:29-43`, `services/Network.qml:57-69`).
- Keep long object literals and arrays vertically expanded instead of compressing them (`modules/common/Config.qml:88-160`, `services/Ai.qml:84-180`, `modules/ii/sidebarLeft/AiChat.qml:45-198`).
- No first-party lint config was detected in the active repo: no `.eslintrc*`, `eslint.config.*`, `.prettierrc*`, `biome.json`, `ruff.toml`, `pyproject.toml`, `.editorconfig`, `.luacheckrc`, or `qmllint` config files were found at repo scope.
- `qmllint` compatibility matters even without checked-in config. Active files contain targeted suppressions such as `// qmllint disable missing-property` and `// qmllint disable incompatible-type`; preserve them when touching those bindings (`modules/ii/launcher/items/WallpaperItem.qml:15-22`, `modules/ii/drawers/Backgrounds.qml:24-84`).
## Import Organization
- Use `qs`, `qs.modules.*`, and `qs.services.*` namespace imports for repo-local QML modules (`modules/ii/sidebarLeft/AiChat.qml`, `services/Ai.qml`, `services/Network.qml`).
- Use relative JavaScript imports only inside tightly scoped helper/demo folders (`modules/common/widgets/shapes/example.qml` imports `"material-shapes.js"`).
## Error Handling
- In QML services, prefer guard clauses and state updates over exceptions. Failed states are reflected through properties such as `ready`, `askingPassword`, `wifiStatus`, and `currentModelHasApiKey` (`modules/common/Config.qml:71-76`, `services/Network.qml:115-126`, `services/Ai.qml:43-51`).
- Handle recoverable I/O failures with callbacks that self-heal when possible, such as creating a missing config file in `onLoadFailed` (`modules/common/Config.qml:71-76`).
- Use `Process.stderr` or `onExited` to parse command failures and update UI state instead of bubbling raw shell errors (`services/Network.qml:115-126`, `services/Network.qml:186-219`).
- In Python utilities, catch I/O and decode failures narrowly, print a warning, and continue when partial work is still valid (`translations/tools/translation-manager.py:42-86`, `translations/tools/translation-manager.py:101-121`).
- Reserve `sys.exit(1)` for fatal CLI validation failures in scripts (`translations/tools/translation-manager.py:239-242`, `scripts/colors/scheme_for_image.py`, `scripts/images/find_regions.py`).
## Logging
- Use QML `print(...)` sparingly for ad hoc diagnostics; many calls are commented out rather than left active (`services/Network.qml:109-118`, `modules/waffle/taskView/TaskViewContent.qml`, `modules/ii/sidebarLeft/AiChat.qml:64`, `133`).
- Use Python `print(...)` for user-facing CLI progress and warnings instead of a structured logging library (`translations/tools/translation-manager.py:149-192`, `translations/tools/translation-cleaner.py:21-94`, `translations/tools/manage-translations.sh:8-144`).
## Comments
- Comment non-obvious compatibility workarounds, platform assumptions, and shell-command rationale (`services/Ai.qml:34-36`, `services/Network.qml:74-75`, `services/Network.qml:83-95`, `modules/common/Config.qml:30-31`).
- Keep TODOs inline near the blocked implementation point rather than tracking them in separate files (`services/Network.qml:87-88`, `modules/waffle/startMenu/StartMenuContent.qml`, `modules/ii/lock/PasswordChars.qml`).
- Use demo-only comments freely in sample files, but do not treat sample code as production architecture (`modules/common/widgets/shapes/example.qml:18-40`).
- Use docblocks on reusable QML singleton helpers and longer services when the intent is not obvious (`modules/common/functions/FileUtils.qml:7-69`, `services/Ai.qml:12-17`, `services/Network.qml:11-13`).
- Python utilities use standard triple-quoted docstrings on modules, classes, and functions (`translations/tools/translation-manager.py:3-6`, `18-29`, `88-142`; `translations/tools/translation-cleaner.py:3-5`, `21-22`, `91-92`).
## Function Design
## Module Design
<!-- GSD:conventions-end -->

<!-- GSD:architecture-start source:ARCHITECTURE.md -->
## Architecture

## System Overview
```text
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
- Bootstrapping happens at the QML root and eagerly pokes lazy singletons so file-backed state is loaded early in `shell.qml`.
- Shared state is centralized in singleton QML objects, then consumed directly by feature modules through bindings.
- Visual surfaces are assembled as `Scope` trees and usually mounted through `LazyLoader` so windows only exist when the related state says they should.
## Layers
- Purpose: Start the shell or utility app and trigger initial side effects.
- Location: `shell.qml`, `settings.qml`, `welcome.qml`
- Contains: `ShellRoot` / `ApplicationWindow` roots, startup hooks, top-level shortcuts, page lists.
- Depends on: `modules/common`, `services`, `panelFamilies`, Quickshell runtime imports.
- Used by: The Quickshell process itself via `qs`.
- Purpose: Register family-specific windows and feature surfaces.
- Location: `panelFamilies/*.qml`, `modules/ii/**`, `modules/waffle/**`
- Contains: `Scope`, `PanelWindow`, `Variants`, `LazyLoader`, feature-local UI components.
- Depends on: `GlobalStates`, `Config`, `Appearance`, service singletons, Quickshell Wayland/Hyprland APIs.
- Used by: `shell.qml` family loaders and sometimes standalone flows like lock and notification UIs.
- Purpose: Provide globally shared configuration, theme tokens, directories, and transient shell state.
- Location: `modules/common/*.qml`, `GlobalStates.qml`, `modules/common/models/**`, `modules/common/functions/**`
- Contains: File-backed config adapter, theme tokens, XDG path helpers, utility JS/QML helpers, simple data models.
- Depends on: `Quickshell.Io`, `QtCore`, filesystem paths, helper functions.
- Used by: Nearly every module and service.
- Purpose: Encapsulate desktop integrations, process execution, persistence, and non-visual feature logic.
- Location: `services/*.qml`, `services/ai/**`, `services/network/**`
- Contains: `Process`, `FileView`, Quickshell service adapters, domain-specific state machines.
- Depends on: External binaries such as `nmcli`, `qs`, `bash`, `hyprctl`, generated files under XDG state/cache.
- Used by: Shared state objects and feature modules in both panel families plus `settings.qml` and `welcome.qml`.
- Purpose: Provide static resources and non-QML helpers invoked by services.
- Location: `assets/**`, `defaults/**`, `scripts/**`, `translations/**`
- Contains: Icons, wallpaper/theme defaults, Python/shell utilities, translation JSON files.
- Depends on: External interpreters and desktop tools.
- Used by: `Directories`, services such as `FirstRunExperience`, `HyprlandKeybinds`, and wallpaper/theme flows.
## Data Flow
### Primary Request Path
### Config Change Flow
### Notification Persistence Flow
- Persistent state is file-backed via `FileView` and `JsonAdapter` in `modules/common/Config.qml`.
- Ephemeral UI state is centralized in the `GlobalStates.qml` singleton.
- Service-local state lives inside singleton service objects and is exposed via properties and signals rather than a separate store.
## Key Abstractions
- Purpose: Canonical runtime/user configuration object for both shell families and utility apps.
- Examples: `modules/common/Config.qml`, `settings.qml`, `shell.qml`
- Pattern: File-backed singleton adapter with direct property binding.
- Purpose: Cross-surface transient visibility/focus state.
- Examples: `GlobalStates.qml`, `modules/ii/bar/Bar.qml`, `modules/common/panels/lock/LockScreen.qml`
- Pattern: Global UI state bag consumed reactively by many scopes.
- Purpose: Swap the entire shell surface set without changing the runtime entry point.
- Examples: `panelFamilies/IllogicalImpulseFamily.qml`, `panelFamilies/WaffleFamily.qml`, `panelFamilies/PanelLoader.qml`
- Pattern: Family root imports feature namespaces and mounts them through lazy loaders.
- Purpose: Encapsulate one integration area or domain workflow.
- Examples: `services/Network.qml`, `services/Notifications.qml`, `services/FirstRunExperience.qml`, `services/Ai.qml`
- Pattern: Long-lived singleton with `Process`/`FileView` children and imperative helper functions.
- Purpose: Swap request/stream parsing behavior by API format while keeping one chat service.
- Examples: `services/Ai.qml`, `services/ai/ApiStrategy.qml`, `services/ai/OpenAiApiStrategy.qml`, `services/ai/GeminiApiStrategy.qml`, `services/ai/MistralApiStrategy.qml`
- Pattern: Component-injected strategy interface with provider-specific overrides.
## Entry Points
- Location: `shell.qml`
- Triggers: `qs` launching the main shell config.
- Responsibilities: Initialize cross-family services, expose family switching, mount the active panel family.
- Location: `settings.qml`
- Triggers: Launched as a standalone Quickshell application window.
- Responsibilities: Present config pages under `modules/settings/**`, bind edits directly into `Config.options`, and reload theme tokens on boot.
- Location: `welcome.qml`
- Triggers: Spawned by `services/FirstRunExperience.qml` on first run.
- Responsibilities: First-run onboarding, translation generation, and seed configuration edits.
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
### Global Side Effects Spread Across Singletons
## Error Handling
- File-backed state falls back by creating missing files or reloading on change, as in `modules/common/Config.qml`, `services/Notifications.qml`, and `services/FirstRunExperience.qml`.
- Process-backed services inspect stdout/stderr and mutate state reactively rather than raising structured errors, as in `services/Network.qml` and `services/HyprlandKeybinds.qml`.
## Cross-Cutting Concerns
<!-- GSD:architecture-end -->

<!-- GSD:skills-start source:skills/ -->
## Project Skills

No project skills found. Add skills to any of: `.claude/skills/`, `.agents/skills/`, `.cursor/skills/`, `.github/skills/`, or `.codex/skills/` with a `SKILL.md` index file.
<!-- GSD:skills-end -->

<!-- GSD:workflow-start source:GSD defaults -->
## GSD Workflow Enforcement

Before using Edit, Write, or other file-changing tools, start work through a GSD command so planning artifacts and execution context stay in sync.

Use these entry points:
- `/gsd-quick` for small fixes, doc updates, and ad-hoc tasks
- `/gsd-debug` for investigation and bug fixing
- `/gsd-execute-phase` for planned phase work

Do not make direct repo edits outside a GSD workflow unless the user explicitly asks to bypass it.
<!-- GSD:workflow-end -->



<!-- GSD:profile-start -->
## Developer Profile

> Profile not yet configured. Run `/gsd-profile-user` to generate your developer profile.
> This section is managed by `generate-claude-profile` -- do not edit manually.
<!-- GSD:profile-end -->
