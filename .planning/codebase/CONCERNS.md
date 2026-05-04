# Codebase Concerns

**Analysis Date:** 2026-05-04

## Tech Debt

**Shell-command orchestration embedded in UI code:**
- Issue: UI components and services construct shell commands inline with `bash -c` and process management logic instead of routing through a small set of hardened helpers.
- Files: `services/Ai.qml`, `services/Weather.qml`, `services/Wallpapers.qml`, `services/Brightness.qml`, `services/Network.qml`, `modules/common/utils/ImageDownloaderProcess.qml`, `modules/common/widgets/Favicon.qml`, `modules/ii/mediaControls/PlayerControl.qml`, `services/LauncherSearch.qml`
- Impact: Quoting rules, error handling, retries, and capability checks are duplicated across the codebase. Small feature changes routinely become command-injection, portability, or silent-failure bugs.
- Fix approach: Move shell execution behind typed helper services with explicit argument arrays, validated inputs, centralized logging, and per-command capability probes.

**Implicit external dependency surface:**
- Issue: Runtime behavior depends on many host binaries and services with no central compatibility layer or startup validation.
- Files: `services/Network.qml`, `services/Brightness.qml`, `services/Weather.qml`, `services/Updates.qml`, `services/KeyringStorage.qml`, `modules/common/utils/ScreenshotAction.qml`, `modules/common/panels/lock/LockContext.qml`, `scripts/`
- Impact: The shell only works correctly on systems that happen to have `nmcli`, `ddcutil`, `brightnessctl`, `curl`, `jq`, `grim`, `magick`, `secret-tool`, `trans`, `tesseract`, `checkupdates`, `fprintd-list`, and related tools installed and behaving exactly as expected.
- Fix approach: Add a startup dependency audit service that records missing tools, degrades features explicitly, and keeps command definitions in one place.

**Secrets stored as a single JSON blob:**
- Issue: keyring state is serialized as one JSON document instead of separate entries per secret.
- Files: `services/KeyringStorage.qml`
- Impact: Parse failure or schema drift resets the full secret set at once, and all secret updates rewrite the whole blob.
- Fix approach: Store one secret per logical key, version the schema, and treat malformed payloads as partial recovery scenarios instead of full reset.

**Upstream-derived structure without isolation boundaries:**
- Issue: The repo openly mixes adapted code and patterns from multiple upstream shells, but the local project does not isolate the imported subsystems behind stable interfaces.
- Files: `README.md`, `modules/`, `services/`, `inspo/`
- Impact: Refactors become risky because behavior is distributed across copied patterns instead of local contracts. Upstream fixes are hard to reapply selectively.
- Fix approach: Identify local ownership boundaries first, then wrap high-churn subsystems such as AI, networking, wallpapering, and overlay tooling behind explicit service APIs.

## Known Bugs

**Weather GPS lookup uses two different coordinate property names:**
- Symptoms: GPS weather mode writes `root.location.long` but the declared model uses `lon`, so the service reads an undefined longitude when building the wttr request.
- Files: `services/Weather.qml`
- Trigger: Enable GPS weather and allow `PositionSource` to populate coordinates.
- Workaround: Disable GPS weather and use the city-based fallback.

**Wallpaper directory validation mutates state even for invalid paths:**
- Symptoms: `validateDirProc` assigns `root.directory` before checking whether the command result is `dir`, `file`, or `invalid`.
- Files: `services/Wallpapers.qml`
- Trigger: Paste or navigate to an invalid path in wallpaper selection flows.
- Workaround: Reopen the picker or manually navigate back to a valid directory.

**AI temperature validation accepts `NaN`:**
- Symptoms: `setTemperature()` checks `value == NaN`, which never succeeds in JavaScript, so invalid numeric input can be persisted.
- Files: `services/Ai.qml`
- Trigger: Set temperature from chat with a non-numeric string or an invalid parse result.
- Workaround: Reset the value manually in config or set it again with a valid number.

## Security Considerations

**Remote or user-controlled strings are interpolated into `bash -c`:**
- Risk: Several commands inject unescaped values directly into a shell string, including remote URLs, hostnames, search strings, and filesystem paths.
- Files: `modules/common/utils/ImageDownloaderProcess.qml`, `modules/common/widgets/Favicon.qml`, `modules/ii/mediaControls/PlayerControl.qml`, `services/Weather.qml`, `services/Wallpapers.qml`, `services/LauncherSearch.qml`
- Current mitigation: Some call sites escape single quotes for selected arguments via `StringUtils.shellSingleQuoteEscape()`, but many interpolated values bypass it entirely.
- Recommendations: Replace shell-string assembly with direct argument arrays wherever possible. For unavoidable shell scripts, escape every untrusted segment and confine values to allowlisted formats.

**AI tooling can expose and persist API keys:**
- Risk: `/key get` renders the current API key back into chat, and every completed interaction auto-saves the full chat transcript to `lastSession.json`.
- Files: `services/Ai.qml`, `services/KeyringStorage.qml`, `modules/common/Directories.qml`
- Current mitigation: Keys are stored in `secret-tool`, but they can still be copied into saved chat content through `printApiKey()`.
- Recommendations: Remove plaintext key display, redact secret-like values before chat persistence, and stop auto-saving sessions that contain privileged tool output.

**Gemini API keys are placed in request URLs:**
- Risk: The Gemini strategy appends the API key as a query parameter instead of using an authorization header.
- Files: `services/ai/GeminiApiStrategy.qml`
- Current mitigation: None in code beyond environment-variable substitution before script execution.
- Recommendations: Prefer header-based transport when the provider supports it; otherwise ensure request scripts never log endpoints and keep temporary artifacts private and short-lived.

## Performance Bottlenecks

**Anti-flashbang brightness path shells out on window and workspace events:**
- Problem: On Hyprland activity, the service triggers `grim` plus `magick` for each relevant screen to estimate scene brightness.
- Files: `services/Brightness.qml`
- Cause: The brightness multiplier pipeline is implemented as repeated screenshot capture and image processing inside a `Process`.
- Improvement path: Cache results more aggressively, debounce longer, or move lightness sampling into a persistent helper with a lower-overhead API.

**Network status refresh fans out into multiple commands per event:**
- Problem: Every `nmcli monitor` event triggers three more status commands plus network list refreshes elsewhere.
- Files: `services/Network.qml`
- Cause: State is reconstructed from multiple shell calls instead of a single authoritative data source.
- Improvement path: Collapse updates into one parseable command, or switch to a DBus-backed model that updates state incrementally.

**Media, favicon, and image downloaders re-fetch through shell wrappers:**
- Problem: Cover art, favicons, floating images, and booru previews all download through per-widget shell processes.
- Files: `modules/common/utils/ImageDownloaderProcess.qml`, `modules/common/widgets/Favicon.qml`, `modules/ii/mediaControls/PlayerControl.qml`, `modules/ii/sidebarLeft/anime/BooruImage.qml`, `modules/ii/overlay/floatingImage/FloatingImage.qml`
- Cause: Each consumer owns its own downloader behavior, cache decisions, and process lifecycle.
- Improvement path: Consolidate downloads behind one cache-aware service with request deduplication and bounded concurrency.

## Fragile Areas

**AI request and tool-execution pipeline:**
- Files: `services/Ai.qml`, `services/ai/GeminiApiStrategy.qml`
- Why fragile: Chat state, tool outputs, approval flow, file upload, persistence, and request streaming all live in the same singleton. Changes in one path can leak into unrelated behavior.
- Safe modification: Treat request construction, streaming parse, tool dispatch, and persistence as separate seams. Add focused regression coverage around `run_shell_command`, `printApiKey`, and file upload flows before changing them.
- Test coverage: No dedicated test files detected for `services/Ai.qml` or `services/ai/`.

**Wallpaper browsing and application flow:**
- Files: `services/Wallpapers.qml`, `modules/ii/wallpaperSelector/WallpaperSelectorContent.qml`, `scripts/colors/switchwall.sh`, `scripts/thumbnails/`
- Why fragile: Directory validation, search filtering, thumbnail generation, and wallpaper application span QML state plus external scripts and shell commands.
- Safe modification: Change one layer at a time and keep path normalization rules consistent across QML and scripts.
- Test coverage: No automated tests detected for wallpaper selection, thumbnail generation, or switchwall integration.

**Lock screen and keyring unlock integration:**
- Files: `modules/common/panels/lock/LockContext.qml`, `modules/common/panels/lock/LockScreen.qml`, `scripts/keyring/unlock.sh`, `services/KeyringStorage.qml`
- Why fragile: PAM, fingerprint retry logic, screen unlock, and keyring restart are coupled but implemented across QML and shell boundaries.
- Safe modification: Preserve unlock ordering, especially the sequence of PAM success, keyring handling, and `GlobalStates.screenLocked = false`.
- Test coverage: No automated tests detected for lock, fingerprint, or keyring behavior.

## Scaling Limits

**Desktop feature count scales linearly with shell processes:**
- Current capacity: The repo already runs many concurrent `Process` objects across bars, sidebars, AI, weather, brightness, networking, media, screenshots, and overlays.
- Limit: Startup cost and event-driven churn grow with enabled widgets, connected monitors, and active media/network changes.
- Scaling path: Merge duplicate polling/download logic into shared services and reduce the number of per-widget shell invocations.

## Dependencies at Risk

**Distro-specific command assumptions:**
- Risk: Some features assume Arch-family tools or command semantics, such as `checkupdates`, `pacman`, and specific Hyprland-oriented utilities.
- Impact: Non-Arch or partially provisioned systems lose functionality or fail silently.
- Migration plan: Gate each feature behind capability detection and move distro-specific commands into configurable adapters.

**Third-party web services with no fallback contract:**
- Risk: wttr.in, Google favicon lookup, booru providers, Gemini upload endpoints, and `uguu.se` are used directly.
- Impact: Rate limits, API changes, or provider outages break user-facing features.
- Migration plan: Add explicit provider abstraction, retries, and fallback providers for weather, downloads, and image search uploads.

## Missing Critical Features

**No automated dependency or environment validation:**
- Problem: The shell assumes a large set of host commands and services are available, but there is no first-run audit or degraded-mode report.
- Blocks: Reliable installs, bug triage, and portability across machines.

**No regression harness for service-level behavior:**
- Problem: High-risk services mutate state and shell out extensively, but the repo does not include a local test suite or CI workflow to catch breakage before runtime.
- Blocks: Safe refactors in `services/`, `modules/common/`, and shell-integrated widgets.

## Test Coverage Gaps

**Core services are effectively untested:**
- What's not tested: AI request construction, secret handling, weather fetching, brightness anti-flashbang, wallpaper selection, and network parsing.
- Files: `services/Ai.qml`, `services/ai/GeminiApiStrategy.qml`, `services/Weather.qml`, `services/Brightness.qml`, `services/Wallpapers.qml`, `services/Network.qml`
- Risk: Regressions surface only at runtime on a live desktop session.
- Priority: High

**Shell-script integrations are untested end to end:**
- What's not tested: keyring unlock, wallpaper switching, thumbnail generation, screenshot actions, translation generation, and random wallpaper scripts.
- Files: `scripts/keyring/unlock.sh`, `scripts/colors/switchwall.sh`, `scripts/thumbnails/thumbgen-venv.sh`, `modules/common/utils/ScreenshotAction.qml`, `scripts/ai/gemini-translate.sh`, `scripts/colors/random/random_konachan_wall.sh`, `scripts/colors/random/random_osu_wall.sh`
- Risk: Small quoting or dependency changes can break user workflows without compile-time signals.
- Priority: High

**No repo-level test or CI structure detected:**
- What's not tested: The project as a whole.
- Files: `modules/`, `services/`, `scripts/`
- Risk: There is no automated gate before interactive runtime use.
- Priority: High

---

*Concerns audit: 2026-05-04*
