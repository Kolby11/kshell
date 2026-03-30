pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

import qs.modules.common
import qs.modules.common.functions
import qs.services

Singleton {
    id: root

    readonly property string shaderPath: Quickshell.shellPath("services/hyprlandReadingMode/reading-mode.glsl")
    readonly property bool enabled: root.currentShaderPath == root.shaderPath
    readonly property var config: Config.options?.light?.readingMode
    readonly property bool forceLightMode: config?.forceLightMode ?? true
    readonly property bool adjustBrightness: config?.adjustBrightness ?? true
    readonly property real targetBrightness: config?.brightness ?? 0.37
    readonly property bool useWallpaper: config?.useWallpaper ?? false
    readonly property string wallpaperPath: FileUtils.trimFileProtocol(config?.wallpaperPath ?? "")
    property string currentShaderPath: ""

    readonly property var readingOverrides: ({
        "animations:enabled": 0,
        "decoration:shadow:enabled": 0,
        "decoration:blur:enabled": 0,
        "decoration:rounding": 0,
        "general:gaps_in": 0,
        "general:gaps_out": 0,
        "general:border_size": 2,
        "general:col.active_border": "rgba(000000ff)",
        "general:col.inactive_border": "rgba(000000ff)",
        "decoration:dim_inactive": 0
    })
    function load() {
        fetchState();
    }

    function fetchState() {
        fetchShaderProc.running = true;
    }

    function applyRuntimeOverrides() {
        Quickshell.execDetached([
            "hyprctl", "--batch",
            "keyword animations:enabled 0;"
                + "keyword decoration:shadow:enabled 0;"
                + "keyword decoration:blur:enabled 0;"
                + "keyword decoration:rounding 0;"
                + "keyword general:gaps_in 0;"
                + "keyword general:gaps_out 0;"
                + "keyword general:border_size 2;"
                + "keyword general:col.active_border rgba(000000ff);"
                + "keyword general:col.inactive_border rgba(000000ff);"
                + "keyword decoration:dim_inactive 0"
        ]);
    }

    function toggle() {
        if (root.enabled)
            disable();
        else
            enable();
    }

    function enable() {
        if (!Config.ready || !Persistent.ready || root.enabled)
            return;

        saveRestoreState();
        root.currentShaderPath = root.shaderPath;

        Quickshell.execDetached(["hyprshade", "on", root.shaderPath]);
        applyRuntimeOverrides();

        if (root.adjustBrightness)
            setAllBrightness(root.targetBrightness);

        const targetDarkMode = root.forceLightMode ? false : Appearance.m3colors.darkmode;
        if (root.forceLightMode && Appearance.m3colors.darkmode)
            Wallpapers.switchMode(false);

        if (root.useWallpaper && root.wallpaperPath.length > 0)
            Wallpapers.apply(root.wallpaperPath, targetDarkMode);
    }

    function disable() {
        if (!Persistent.ready || (!root.enabled && !Persistent.states.light.readingMode.saved))
            return;

        restoreScreenShader();
        restoreBrightness();
        restoreWallpaperAndMode();
        clearRestoreState();
    }

    function saveRestoreState() {
        const state = Persistent.states.light.readingMode;
        state.saved = true;
        state.previousDarkMode = Appearance.m3colors.darkmode;
        state.previousWallpaperPath = FileUtils.trimFileProtocol(Config.options?.background?.wallpaperPath || "");
        state.previousScreenShader = root.currentShaderPath;
        state.brightnesses = Brightness.monitors
            .filter(monitor => monitor.ready)
            .map(monitor => {
                return {
                    "screenName": monitor.screen.name,
                    "brightness": monitor.brightness
                };
            });
    }

    function clearRestoreState() {
        const state = Persistent.states.light.readingMode;
        state.saved = false;
        state.previousDarkMode = Appearance.m3colors.darkmode;
        state.previousWallpaperPath = "";
        state.previousScreenShader = "";
        state.brightnesses = [];
    }

    function restoreScreenShader() {
        const previousShader = `${Persistent.states.light.readingMode.previousScreenShader ?? ""}`;
        root.currentShaderPath = previousShader;

        let command = "hyprshade off >/dev/null 2>&1; hyprctl reload >/dev/null 2>&1";
        if (previousShader.length > 0) {
            command += `; hyprctl keyword decoration:screen_shader '${StringUtils.shellSingleQuoteEscape(previousShader)}' >/dev/null 2>&1`;
        }
        Quickshell.execDetached(["bash", "-lc", command]);
    }

    function restoreBrightness() {
        const brightnesses = Persistent.states.light.readingMode.brightnesses ?? [];
        for (let i = 0; i < brightnesses.length; i++) {
            const savedMonitor = brightnesses[i];
            const monitor = Brightness.monitors.find(item => item.screen.name === savedMonitor.screenName);
            if (monitor)
                monitor.setBrightness(savedMonitor.brightness);
        }
    }

    function restoreWallpaperAndMode() {
        const state = Persistent.states.light.readingMode;
        if (!state.saved)
            return;

        const previousWallpaperPath = `${state.previousWallpaperPath ?? ""}`;
        const previousDarkMode = !!state.previousDarkMode;

        if (previousWallpaperPath.length > 0) {
            Wallpapers.apply(previousWallpaperPath, previousDarkMode);
            return;
        }

        if (Appearance.m3colors.darkmode !== previousDarkMode)
            Wallpapers.switchMode(previousDarkMode);
    }

    function setAllBrightness(value: real) {
        for (let i = 0; i < Brightness.monitors.length; i++) {
            const monitor = Brightness.monitors[i];
            if (monitor.ready)
                monitor.setBrightness(value);
        }
    }

    Connections {
        target: Persistent

        function onReadyChanged() {
            if (Persistent.ready && Persistent.isNewHyprlandInstance && !root.enabled)
                clearRestoreState();
        }
    }

    Process {
        id: fetchShaderProc
        command: ["hyprctl", "-j", "getoption", "decoration:screen_shader"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const obj = JSON.parse(text);
                    for (const key in obj) {
                        if (key === "option" || key === "set")
                            continue;
                        root.currentShaderPath = `${obj[key] ?? ""}`;
                        return;
                    }
                } catch (e) {
                    root.currentShaderPath = "";
                }
            }
        }
    }

    IpcHandler {
        target: "readingMode"

        function toggle(): void {
            root.toggle();
        }

        function open(): void {
            root.enable();
        }

        function close(): void {
            root.disable();
        }
    }
}
