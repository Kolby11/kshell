# Coding Conventions

**Analysis Date:** 2026-05-04

## Naming Patterns

**Files:**
- Use `PascalCase.qml` for QML components and singleton modules, especially under `modules/common/widgets/`, `modules/ii/`, `modules/waffle/`, and `services/` (`modules/common/widgets/StyledText.qml`, `services/Network.qml`, `modules/ii/sidebarLeft/AiChat.qml`).
- Use lowercase or kebab-case filenames for JavaScript helper files and Python utilities (`modules/common/widgets/shapes/material-shapes.js`, `modules/common/widgets/shapes/shapes/rounded-polygon.js`, `translations/tools/translation-manager.py`, `scripts/hyprland/get_keybinds.py`).
- Keep read-only inspiration code under `inspo/` out of the convention baseline; active implementation lives in `modules/`, `services/`, `scripts/`, and `translations/` (`README.md`).

**Functions:**
- Use `lowerCamelCase` for QML/JS functions and handlers (`setNestedValue` in `modules/common/Config.qml`, `safeModelName` in `services/Ai.qml`, `connectToWifiNetwork` in `services/Network.qml`, `trimFileProtocol` in `modules/common/functions/FileUtils.qml`).
- Use `snake_case` for Python functions and methods (`read_content`, `autogenerate_comment`, `parse_keys` in `scripts/hyprland/get_keybinds.py`; `extract_translatable_texts` and `compare_translations` in `translations/tools/translation-manager.py`).

**Variables:**
- Use `lowerCamelCase` for QML properties and local variables (`readWriteDelay`, `fileReloadTimer`, `wifiConnectTarget`, `promptSubstitutions` in `modules/common/Config.qml` and `services/Network.qml`).
- Prefix the root object as `id: root` and reference shared state through `root.*` in nearly every non-trivial QML file (`services/Ai.qml:18-84`, `services/Network.qml:14-97`, `modules/ii/sidebarLeft/AiChat.qml:14-45`).
- Use `snake_case` for Python locals only when matching CLI or filesystem terminology is clearer than camelCase (`source_dir`, `translations_dir`, `missing_keys` in `translations/tools/translation-manager.py`).

**Types:**
- Use QML type names and component filenames in `PascalCase` (`WifiAccessPoint`, `JsonObject`, `AiMessageData`, `ShapeCanvas` in `services/Network.qml`, `modules/common/Config.qml`, `services/Ai.qml`, `modules/common/widgets/shapes/example.qml`).
- Use Python classes in `PascalCase` (`TranslationManager`, `KeyBinding`, `Section` in `translations/tools/translation-manager.py` and `scripts/hyprland/get_keybinds.py`).

## Code Style

**Formatting:**
- Follow 4-space indentation in QML, JavaScript, shell, and Python files (`modules/common/Config.qml`, `services/Network.qml`, `translations/tools/manage-translations.sh`, `translations/tools/translation-manager.py`).
- Keep braces on the same line for QML objects, signal handlers, JS functions, and Python class/method definitions (`services/Ai.qml:18-84`, `modules/ii/sidebarLeft/AiChat.qml:45-198`, `translations/tools/translation-manager.py:18-86`).
- Preserve the repo’s mixed semicolon style. Semicolons appear in QML/JS for some statements and are omitted in others; do not normalize touched files unless you are reformatting the whole file (`modules/ii/sidebarLeft/AiChat.qml:29-43`, `services/Network.qml:57-69`).
- Keep long object literals and arrays vertically expanded instead of compressing them (`modules/common/Config.qml:88-160`, `services/Ai.qml:84-180`, `modules/ii/sidebarLeft/AiChat.qml:45-198`).

**Linting:**
- No first-party lint config was detected in the active repo: no `.eslintrc*`, `eslint.config.*`, `.prettierrc*`, `biome.json`, `ruff.toml`, `pyproject.toml`, `.editorconfig`, `.luacheckrc`, or `qmllint` config files were found at repo scope.
- `qmllint` compatibility matters even without checked-in config. Active files contain targeted suppressions such as `// qmllint disable missing-property` and `// qmllint disable incompatible-type`; preserve them when touching those bindings (`modules/ii/launcher/items/WallpaperItem.qml:15-22`, `modules/ii/drawers/Backgrounds.qml:24-84`).

## Import Organization

**Order:**
1. Put `pragma` directives first when used, especially `pragma Singleton` and `pragma ComponentBehavior: Bound` (`modules/common/Config.qml:1-2`, `services/Ai.qml:1-2`, `services/Network.qml:1-2`).
2. Keep import blocks contiguous at the top of the file before the root component (`modules/ii/sidebarLeft/AiChat.qml:1-13`, `modules/common/widgets/shapes/example.qml:1-4`).
3. Preserve the local file’s existing grouping rather than forcing a repo-wide sort. Some files place `qs.*` imports before Qt/Quickshell imports (`modules/ii/sidebarLeft/AiChat.qml:1-12`), while others import Qt/Quickshell first and project modules last (`modules/common/Config.qml:3-6`, `services/Network.qml:6-9`).

**Path Aliases:**
- Use `qs`, `qs.modules.*`, and `qs.services.*` namespace imports for repo-local QML modules (`modules/ii/sidebarLeft/AiChat.qml`, `services/Ai.qml`, `services/Network.qml`).
- Use relative JavaScript imports only inside tightly scoped helper/demo folders (`modules/common/widgets/shapes/example.qml` imports `"material-shapes.js"`).

## Error Handling

**Patterns:**
- In QML services, prefer guard clauses and state updates over exceptions. Failed states are reflected through properties such as `ready`, `askingPassword`, `wifiStatus`, and `currentModelHasApiKey` (`modules/common/Config.qml:71-76`, `services/Network.qml:115-126`, `services/Ai.qml:43-51`).
- Handle recoverable I/O failures with callbacks that self-heal when possible, such as creating a missing config file in `onLoadFailed` (`modules/common/Config.qml:71-76`).
- Use `Process.stderr` or `onExited` to parse command failures and update UI state instead of bubbling raw shell errors (`services/Network.qml:115-126`, `services/Network.qml:186-219`).
- In Python utilities, catch I/O and decode failures narrowly, print a warning, and continue when partial work is still valid (`translations/tools/translation-manager.py:42-86`, `translations/tools/translation-manager.py:101-121`).
- Reserve `sys.exit(1)` for fatal CLI validation failures in scripts (`translations/tools/translation-manager.py:239-242`, `scripts/colors/scheme_for_image.py`, `scripts/images/find_regions.py`).

## Logging

**Framework:** `print` in QML and Python

**Patterns:**
- Use QML `print(...)` sparingly for ad hoc diagnostics; many calls are commented out rather than left active (`services/Network.qml:109-118`, `modules/waffle/taskView/TaskViewContent.qml`, `modules/ii/sidebarLeft/AiChat.qml:64`, `133`).
- Use Python `print(...)` for user-facing CLI progress and warnings instead of a structured logging library (`translations/tools/translation-manager.py:149-192`, `translations/tools/translation-cleaner.py:21-94`, `translations/tools/manage-translations.sh:8-144`).

## Comments

**When to Comment:**
- Comment non-obvious compatibility workarounds, platform assumptions, and shell-command rationale (`services/Ai.qml:34-36`, `services/Network.qml:74-75`, `services/Network.qml:83-95`, `modules/common/Config.qml:30-31`).
- Keep TODOs inline near the blocked implementation point rather than tracking them in separate files (`services/Network.qml:87-88`, `modules/waffle/startMenu/StartMenuContent.qml`, `modules/ii/lock/PasswordChars.qml`).
- Use demo-only comments freely in sample files, but do not treat sample code as production architecture (`modules/common/widgets/shapes/example.qml:18-40`).

**JSDoc/TSDoc:**
- Use docblocks on reusable QML singleton helpers and longer services when the intent is not obvious (`modules/common/functions/FileUtils.qml:7-69`, `services/Ai.qml:12-17`, `services/Network.qml:11-13`).
- Python utilities use standard triple-quoted docstrings on modules, classes, and functions (`translations/tools/translation-manager.py:3-6`, `18-29`, `88-142`; `translations/tools/translation-cleaner.py:3-5`, `21-22`, `91-92`).

## Function Design

**Size:** Keep leaf helpers short and single-purpose in singleton utility modules, but allow large service/controller files when they own a full feature workflow (`modules/common/functions/FileUtils.qml`, `services/Ai.qml`, `services/Network.qml`).

**Parameters:** Use explicit typed parameters in QML when the type matters (`connectToWifiNetwork(accessPoint: WifiAccessPoint)`, `changePassword(network: WifiAccessPoint, password: string, username = "")` in `services/Network.qml`) and plain Python annotations in CLI tooling (`translations/tools/translation-manager.py`, `scripts/hyprland/get_keybinds.py`).

**Return Values:** Return empty strings, `null`, booleans, or stateful objects instead of throwing when a helper cannot resolve a value (`modules/common/functions/FileUtils.qml:23-69`, `services/Network.qml:25-33`, `scripts/hyprland/get_keybinds.py:36-120`).

## Module Design

**Exports:** Export one primary QML type per file. Shared services and utility namespaces are usually `Singleton` objects (`services/*.qml`, `modules/common/functions/*.qml`, `modules/waffle/looks/Looks.qml`).

**Barrel Files:** Not detected. Namespace composition is handled by QML import paths (`qs.modules.*`, `qs.services.*`) rather than JS/TS-style barrel files.

---

*Convention analysis: 2026-05-04*
