# Codebase Structure

**Analysis Date:** 2026-05-04

## Directory Layout

```text
[project-root]/
├── assets/             # Static icons, images, and theme assets
├── defaults/           # Default AI prompt content shipped with the shell
├── modules/            # Shared QML primitives plus family-specific feature modules
├── panelFamilies/      # Family-level composition roots selected by `shell.qml`
├── scripts/            # Shell and Python helpers executed by services
├── services/           # Singleton integrations, persistence, and process wrappers
├── translations/       # UI translation JSON files and translation tooling docs
├── shell.qml           # Main Quickshell shell entry point
├── settings.qml        # Standalone settings application
├── welcome.qml         # Standalone onboarding application
└── GlobalStates.qml    # Shared transient UI state singleton
```

## Directory Purposes

**`modules/common/`:**
- Purpose: Shared runtime primitives reused by every shell family and utility app.
- Contains: Global appearance/config/path singletons, reusable widgets, helper functions, models, and panel primitives.
- Key files: `modules/common/Config.qml`, `modules/common/Directories.qml`, `modules/common/Appearance.qml`, `modules/common/widgets/**`, `modules/common/functions/**`

**`modules/ii/`:**
- Purpose: Illogical Impulse family feature implementations.
- Contains: One feature directory per surface or tool, each with its own root QML plus local subcomponents.
- Key files: `modules/ii/bar/Bar.qml`, `modules/ii/sidebarLeft/SidebarLeft.qml`, `modules/ii/overview/Overview.qml`, `modules/ii/lock/Lock.qml`

**`modules/waffle/`:**
- Purpose: Waffle family feature implementations.
- Contains: Family-specific surfaces and a dedicated `looks/` design system for that family.
- Key files: `modules/waffle/bar/WaffleBar.qml`, `modules/waffle/actionCenter/WaffleActionCenter.qml`, `modules/waffle/taskView/WaffleTaskView.qml`, `modules/waffle/looks/**`

**`modules/settings/`:**
- Purpose: Page components used by the standalone settings window.
- Contains: One QML file per settings page.
- Key files: `modules/settings/QuickConfig.qml`, `modules/settings/BarConfig.qml`, `modules/settings/ServicesConfig.qml`

**`panelFamilies/`:**
- Purpose: Top-level registration point for family modules.
- Contains: One family root per shell style and one shared loader helper.
- Key files: `panelFamilies/IllogicalImpulseFamily.qml`, `panelFamilies/WaffleFamily.qml`, `panelFamilies/PanelLoader.qml`

**`services/`:**
- Purpose: Non-visual domain logic and desktop/system integrations.
- Contains: Singleton QML services, provider-specific subdirectories, and service-owned data types.
- Key files: `services/Notifications.qml`, `services/Network.qml`, `services/Ai.qml`, `services/MaterialThemeLoader.qml`, `services/FirstRunExperience.qml`

**`services/ai/`:**
- Purpose: AI-provider request/response abstractions used by `services/Ai.qml`.
- Contains: Strategy objects and simple model/message types.
- Key files: `services/ai/ApiStrategy.qml`, `services/ai/OpenAiApiStrategy.qml`, `services/ai/GeminiApiStrategy.qml`, `services/ai/AiModel.qml`

**`scripts/`:**
- Purpose: Imperative helpers invoked from QML services.
- Contains: Shell scripts and Python tools grouped by domain such as AI, colors, Hyprland, images, thumbnails, and videos.
- Key files: `scripts/hyprland/get_keybinds.py`, `scripts/colors/switchwall.sh`, `scripts/ai/gemini-translate.sh`, `scripts/videos/record.sh`

**`assets/`:**
- Purpose: Static resources referenced by UI and first-run flows.
- Contains: Icons and images.
- Key files: `assets/icons/**`, `assets/images/**`

**`defaults/ai/`:**
- Purpose: Bundled prompt content and defaults for AI features.
- Contains: Prompt files and docs.
- Key files: `defaults/ai/prompts/**`, `defaults/ai/README.md`

**`translations/`:**
- Purpose: Localized UI strings and translation helper docs.
- Contains: Locale JSON files and contributor guidance.
- Key files: `translations/en_US.json`, `translations/de_DE.json`, `translations/tools/README.md`

**`inspo/`:**
- Purpose: Local reference material from upstream/inspiration repositories.
- Contains: Imported or copied inspiration trees and READMEs.
- Key files: `inspo/caelestia-shell/**`, `inspo/dotfiles/**`, `inspo/ilyamiro-nixos-configuration/**`

## Key File Locations

**Entry Points:**
- `shell.qml`: Main shell bootstrap and panel-family switcher.
- `settings.qml`: Standalone settings app root.
- `welcome.qml`: Standalone welcome/onboarding app root.

**Configuration:**
- `modules/common/Config.qml`: User config schema and JSON persistence adapter.
- `modules/common/Directories.qml`: Runtime path map for state/cache/config/assets/scripts.
- `GlobalStates.qml`: In-memory UI visibility and focus flags.

**Core Logic:**
- `panelFamilies/IllogicalImpulseFamily.qml`: Registers the full Illogical Impulse feature set.
- `panelFamilies/WaffleFamily.qml`: Registers the full Waffle feature set.
- `services/*.qml`: Process/file/service integrations.
- `modules/common/panels/lock/LockScreen.qml`: Shared lock-screen infrastructure used by family-specific lock UIs.

**Testing:**
- Not detected. No dedicated test directory or test runner config was found in the repository root scan.

## Naming Conventions

**Files:**
- Use `PascalCase.qml` for QML components and singletons. Examples: `services/Notifications.qml`, `modules/common/widgets/NavigationRail.qml`, `modules/ii/sidebarRight/SidebarRight.qml`.
- Use lowercase extension-specific names for JS/Python helpers when they act as utility scripts rather than importable QML types. Examples: `modules/ii/cheatsheet/periodic_table.js`, `scripts/hyprland/get_keybinds.py`, `scripts/colors/switchwall.sh`.
- Use descriptive family prefixes for Waffle-specific files where the same conceptual feature exists in another family. Examples: `modules/waffle/bar/WaffleBar.qml`, `modules/waffle/notificationPopup/WaffleNotificationPopup.qml`.

**Directories:**
- Use feature-based directories under `modules/ii/` and `modules/waffle/`, usually in lowerCamelCase. Examples: `modules/ii/sidebarLeft`, `modules/ii/onScreenDisplay`, `modules/waffle/notificationCenter`.
- Use domain-based directories under `scripts/` and `services/` subfolders. Examples: `scripts/images`, `scripts/hyprland`, `services/ai`, `services/network`.

## Where to Add New Code

**New Feature:**
- Primary code: Add a new feature directory under the owning family, such as `modules/ii/<feature>/` or `modules/waffle/<feature>/`, with a root `PascalCase.qml` surface component.
- Registration: Import and mount that root in `panelFamilies/IllogicalImpulseFamily.qml` or `panelFamilies/WaffleFamily.qml`.
- Shared state/service dependencies: Add or extend a singleton under `services/*.qml` or `modules/common/*.qml` only if the feature is reused across families or standalone apps.
- Tests: Not applicable in-repo; no test harness was detected.

**New Component/Module:**
- Shared visual primitive: Put reusable widgets in `modules/common/widgets/`.
- Shared non-visual helper: Put QML/JS helpers in `modules/common/functions/` or `modules/common/models/`.
- Shared panel/window infrastructure: Put it under `modules/common/panels/` if it is not family-specific.
- Family-specific visual implementation: Keep it inside the owning feature directory under `modules/ii/**` or `modules/waffle/**`.

**Utilities:**
- Shared helpers: Use `modules/common/functions/` for declarative/runtime helper functions and `services/` for long-lived process-backed helpers.
- External command/script helpers: Add scripts under the closest domain folder in `scripts/`; create a new subdirectory only when the helper belongs to a new subsystem.
- Settings surfaces: Add new settings pages under `modules/settings/` and wire them into the `pages` array in `settings.qml`.

## Special Directories

**`services/ai/`:**
- Purpose: Provider abstraction layer for AI requests and streaming response parsing.
- Generated: No
- Committed: Yes

**`modules/common/panels/lock/`:**
- Purpose: Shared lock-screen infrastructure, including PAM-related config support.
- Generated: No
- Committed: Yes

**`assets/`:**
- Purpose: Static design assets consumed at runtime.
- Generated: No
- Committed: Yes

**`translations/`:**
- Purpose: Locale resources loaded by the translation system.
- Generated: Some locale files may be human- or AI-generated, but the directory is committed source state.
- Committed: Yes

**`inspo/`:**
- Purpose: Local reference repositories used for inspiration and comparison, not core runtime code.
- Generated: No
- Committed: Yes

---

*Structure analysis: 2026-05-04*
