# Technology Stack

**Analysis Date:** 2026-05-04

## Languages

**Primary:**
- QML with embedded JavaScript - Main UI, state, and service layer across `shell.qml`, `settings.qml`, `services/*.qml`, and `modules/**/*.qml`

**Secondary:**
- Bash - System integration, AI helpers, wallpaper switching, recording, keyring helpers, and thumbnail wrappers in `scripts/**/*.sh`
- Python 3 - Image processing, thumbnail generation, translation tooling, Hyprland config parsing, and Material color generation in `scripts/**/*.py` and `translations/tools/*.py`
- JavaScript - Small helper modules in `modules/common/widgets/shapes/*.js`, `modules/common/functions/levendist.js`, and `modules/waffle/taskView/window-layout.js`
- GLSL - Hyprland shader assets in `services/hyprlandAntiFlashbangShader/anti-flashbang.glsl` and `services/hyprlandReadingMode/reading-mode.glsl`

## Runtime

**Environment:**
- Quickshell runtime on Linux desktop - Entrypoints in `shell.qml` and `settings.qml`
- Qt Quick / Qt Quick Controls / Qt Quick Layouts - UI framework imported throughout `shell.qml`, `settings.qml`, and `modules/**/*.qml`
- Wayland + Hyprland integration - Used through `Quickshell.Wayland` and `Quickshell.Hyprland` in `services/Ai.qml`, `shell.qml`, and multiple `modules/ii/**/*.qml`

**Package Manager:**
- Not detected at repo root
- Lockfile: missing

## Frameworks

**Core:**
- Quickshell - Desktop shell runtime and IPC/process/file abstractions used throughout `shell.qml`, `services/*.qml`, and `modules/common/*.qml`
- Qt Quick / Qt Quick Controls - Declarative UI layer used throughout `modules/**/*.qml`
- QtPositioning - GPS-backed weather location in `services/Weather.qml`

**Testing:**
- Not detected

**Build/Dev:**
- `qmlformat` - Formatting configuration in `.qmlformat.ini`
- Git submodule - Pulls `rounded-polygon-qmljs` into `modules/common/widgets/shapes` via `.gitmodules`

## Key Dependencies

**Critical:**
- Quickshell imports (`Quickshell`, `Quickshell.Io`, `Quickshell.Hyprland`, `Quickshell.Wayland`) - Core runtime APIs for windows, processes, IPC, and compositor integration in `shell.qml`, `services/Ai.qml`, and `services/HyprlandData.qml`
- Hyprland CLI and protocol tooling (`hyprctl`, `hyprshade`, `hyprsunset`) - Window manager control and state in `services/HyprlandData.qml`, `services/HyprlandReadingMode.qml`, and `services/Hyprsunset.qml`
- NetworkManager CLI (`nmcli`) - Wi-Fi discovery and control in `services/Network.qml`
- Secret Service CLI (`secret-tool`) - API key and secret persistence in `services/KeyringStorage.qml`, `scripts/keyring/try_lookup.sh`, and `scripts/ai/*.sh`
- `curl` and `jq` - All HTTP integrations and JSON shaping in `services/Weather.qml`, `services/Ai.qml`, `modules/common/utils/ScreenshotAction.qml`, and `scripts/ai/*.sh`

**Infrastructure:**
- `materialyoucolor` and `Pillow` - Dynamic Material palette generation in `scripts/colors/generate_colors_material.py`
- `opencv-python` (`cv2`) and `numpy` - Region detection, wallpaper analysis, and image heuristics in `scripts/images/*.py` and `scripts/colors/scheme_for_image.py`
- `PyGObject` with `Gio` and `GnomeDesktop` - Freedesktop thumbnail generation in `scripts/thumbnails/thumbgen.py`
- `click`, `loguru`, and `tqdm` - Thumbnail CLI and progress logging in `scripts/thumbnails/thumbgen.py`
- Desktop utility CLIs: `grim`, `slurp`, `wf-recorder`, `tesseract`, `magick`, `wl-copy`, `trans`, `notify-send`, `playerctl`, `warp-cli`, `cliphist`, `ydotool`, `songrec`, `easyeffects` - Feature-specific integrations across `modules/common/utils/ScreenshotAction.qml`, `scripts/videos/record.sh`, `modules/ii/sidebarLeft/Translator.qml`, and `services/*.qml`

## Configuration

**Environment:**
- Main user configuration is JSON at `~/.config/illogical-impulse/config.json`, managed by `modules/common/Config.qml`
- XDG directories are resolved at runtime in `modules/common/Directories.qml`
- Secrets are stored in the desktop keyring under the `illogical-impulse` application entry via `services/KeyringStorage.qml`
- Optional environment variables used by scripts:
  - `ILLOGICAL_IMPULSE_VIRTUAL_ENV` for Python wrappers in `scripts/colors/generate_colors_material.py`, `scripts/hyprland/get_keybinds.py`, `scripts/hyprland/hyprconfigurator.py`, `scripts/images/find-regions-venv.sh`, and `scripts/thumbnails/thumbgen-venv.sh`
  - `GEMINI_MODEL` in `scripts/ai/gemini-translate.sh`
  - `GEMINI_WALLPAPER_MODEL` and `GEMINI_WALLPAPER_PROMPT` in `scripts/ai/gemini-categorize-wallpaper.sh`
  - `XDG_CONFIG_HOME`, `XDG_STATE_HOME`, and `XDG_CACHE_HOME` in multiple shell and Python helpers such as `scripts/colors/applycolor.sh` and `scripts/kvantum/changeAdwColors.py`
- `.env` files: Not detected

**Build:**
- Formatting config: `.qmlformat.ini`
- Git submodule config: `.gitmodules`
- No `package.json`, `pyproject.toml`, `requirements.txt`, `Cargo.toml`, `go.mod`, `flake.nix`, or CI/build manifest detected at repo root

## Platform Requirements

**Development:**
- Linux desktop with Wayland and Hyprland
- Quickshell with Qt 6 modules required by imports in `shell.qml`, `settings.qml`, and `services/Weather.qml`
- System packages for the CLI tools invoked from `services/*.qml`, `modules/**/*.qml`, and `scripts/**/*.sh`
- Python 3 environment with image-processing and GI packages for `scripts/colors/*.py`, `scripts/images/*.py`, `scripts/thumbnails/thumbgen.py`, and `translations/tools/*.py`

**Production:**
- Local user session deployment, not a hosted service
- Expected target is a Hyprland-based Linux workstation running Quickshell and the helper binaries referenced in `services/`, `modules/`, and `scripts/`

---

*Stack analysis: 2026-05-04*
