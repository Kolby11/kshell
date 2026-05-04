# External Integrations

**Analysis Date:** 2026-05-04

## APIs & External Services

**LLM and AI APIs:**
- Google Gemini - Streaming chat, file upload for multimodal prompts, UI translation, and wallpaper categorization
  - SDK/Client: Custom `curl` clients in `services/Ai.qml`, `services/ai/GeminiApiStrategy.qml`, `scripts/ai/gemini-translate.sh`, and `scripts/ai/gemini-categorize-wallpaper.sh`
  - Auth: keyring entry `apiKeys.gemini` stored by `services/KeyringStorage.qml`
- Mistral API - Chat completions for sidebar AI models
  - SDK/Client: OpenAI-style streaming request builder in `services/Ai.qml` and `services/ai/MistralApiStrategy.qml`
  - Auth: keyring entry `apiKeys.mistral`
- OpenRouter - Default custom OpenAI-compatible model endpoint defined in `modules/common/Config.qml`
  - SDK/Client: OpenAI-compatible request builder in `services/ai/OpenAiApiStrategy.qml`
  - Auth: keyring entry `apiKeys.openrouter`
- Ollama on `http://localhost:11434` - Local chat models discovered by `scripts/ai/show-installed-ollama-models.sh` and registered in `services/Ai.qml`
  - SDK/Client: OpenAI-compatible local HTTP endpoint
  - Auth: none

**Image and content services:**
- yande.re - Anime image search in `services/Booru.qml`
  - SDK/Client: Custom `curl`/QML HTTP flow
  - Auth: none
- Konachan - Anime wallpaper search in `services/Booru.qml`
  - SDK/Client: Custom `curl`/QML HTTP flow
  - Auth: none
- Zerochan - Anime image search in `services/Booru.qml`
  - SDK/Client: Custom `curl`/QML HTTP flow
  - Auth: config value `Config.options.sidebar.booru.zerochan.username` in `modules/common/Config.qml`
- Danbooru - Anime image and tag search in `services/Booru.qml`
  - SDK/Client: Custom `curl`/QML HTTP flow
  - Auth: none
- Gelbooru - Anime image and tag search in `services/Booru.qml`
  - SDK/Client: Custom `curl`/QML HTTP flow
  - Auth: none
- waifu.im - Curated anime image search in `services/Booru.qml`
  - SDK/Client: Custom `curl`/QML HTTP flow
  - Auth: none
- t.alcy.cc - Image feed integration in `services/Booru.qml`
  - SDK/Client: Custom text-response parser in `services/Booru.qml`
  - Auth: none
- Google favicon service - Site favicon downloads in `modules/common/widgets/Favicon.qml`
  - SDK/Client: `curl` download to local cache
  - Auth: none

**Weather and search services:**
- wttr.in - Weather data in `services/Weather.qml`
  - SDK/Client: `curl` plus `jq`
  - Auth: none
- Google Search - Search URLs built from `Config.options.search.engineBaseUrl` in `modules/common/Config.qml` and used by `modules/ii/sidebarLeft/Translator.qml`
  - SDK/Client: browser open via `Qt.openUrlExternally`
  - Auth: none
- Google Lens upload-by-URL - Reverse image search entrypoint in `modules/common/utils/ScreenshotAction.qml` and `modules/common/Config.qml`
  - SDK/Client: browser open via `xdg-open`
  - Auth: none

**Upload and sharing services:**
- `uguu.se` - Temporary image upload for screenshot reverse-image-search flow in `modules/common/utils/ScreenshotAction.qml`
  - SDK/Client: `curl -F`
  - Auth: none

**Desktop and system services:**
- NetworkManager - Wi-Fi and connectivity via `nmcli` in `services/Network.qml`
  - SDK/Client: CLI process calls
  - Auth: system-level NetworkManager permissions
- Hyprland - Compositor/window manager state and control via `hyprctl` in `services/HyprlandData.qml`, `services/HyprlandReadingMode.qml`, and `scripts/videos/record.sh`
  - SDK/Client: `Quickshell.Hyprland` plus CLI
  - Auth: same-user desktop session
- GNOME Keyring / Secret Service - Sensitive data storage via `secret-tool` in `services/KeyringStorage.qml` and `scripts/keyring/*.sh`
  - SDK/Client: CLI process calls
  - Auth: unlocked user keyring
- MPRIS / media players - Player discovery and control in `services/MprisController.qml`
  - SDK/Client: Quickshell MPRIS integration
  - Auth: same-user desktop session
- Cloudflare WARP - VPN control in `modules/common/models/quickToggles/CloudflareWarpToggle.qml`
  - SDK/Client: `warp-cli`
  - Auth: local WARP registration state

## Data Storage

**Databases:**
- None
  - Connection: Not applicable
  - Client: Not applicable

**File Storage:**
- Local filesystem only
- Persistent shell config in `~/.config/illogical-impulse/config.json` via `modules/common/Config.qml`
- Generated translations in `~/.config/illogical-impulse/translations` via `services/Translation.qml` and `scripts/ai/gemini-translate.sh`
- Saved AI chats in `~/.local/state/.../user/ai/chats` via `modules/common/Directories.qml` and `services/Ai.qml`
- Todo, notes, notifications, generated colors, wallpaper categories, and downloads stored under XDG config/state/cache paths defined in `modules/common/Directories.qml`

**Caching:**
- Local XDG cache only
- Favicon cache in `Directories.favicons` from `modules/common/Directories.qml`
- Cover art, booru previews, LaTeX output, cliphist decode output, screenshots, and temp images in `modules/common/Directories.qml`

## Authentication & Identity

**Auth Provider:**
- Custom local secret storage using Secret Service / GNOME Keyring
  - Implementation: `services/KeyringStorage.qml` reads and writes a JSON blob keyed by provider IDs such as `gemini`, `mistral`, and `openrouter`

## Monitoring & Observability

**Error Tracking:**
- None

**Logs:**
- QML logging through `console.log`, `console.info`, and `console.error` in `services/*.qml`
- Python thumbnail worker logging via `loguru` in `scripts/thumbnails/thumbgen.py`
- User-facing status via `notify-send` across `services/*.qml`, `scripts/ai/gemini-translate.sh`, and `scripts/videos/record.sh`

## CI/CD & Deployment

**Hosting:**
- Local desktop session only

**CI Pipeline:**
- None detected

## Environment Configuration

**Required env vars:**
- `ILLOGICAL_IMPULSE_VIRTUAL_ENV` for Python wrapper scripts in `scripts/images/find-regions-venv.sh`, `scripts/thumbnails/thumbgen-venv.sh`, and Python shebang wrappers under `scripts/colors/` and `scripts/hyprland/`
- `XDG_CONFIG_HOME`, `XDG_STATE_HOME`, and `XDG_CACHE_HOME` are consumed when present by `modules/common/Directories.qml`, `scripts/colors/*.sh`, and `scripts/kvantum/*.py`

**Secrets location:**
- Secret Service keyring entry for application `illogical-impulse`, accessed with `secret-tool` in `services/KeyringStorage.qml` and `scripts/keyring/try_lookup.sh`
- Non-secret user configuration lives in `~/.config/illogical-impulse/config.json` and generated files/directories referenced by `modules/common/Directories.qml`

## Webhooks & Callbacks

**Incoming:**
- None

**Outgoing:**
- HTTP requests to Gemini, Mistral, OpenRouter-compatible endpoints, Ollama localhost, wttr.in, booru providers, Google favicon service, and `uguu.se` from `services/Ai.qml`, `services/Booru.qml`, `services/Weather.qml`, `modules/common/widgets/Favicon.qml`, and `modules/common/utils/ScreenshotAction.qml`

---

*Integration audit: 2026-05-04*
