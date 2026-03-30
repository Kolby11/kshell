pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

import qs
import Quickshell.Io
import qs.services
import qs.modules.common
import qs.modules.common.widgets

Scope {
    id: root

    property bool open: false

    PanelWindow {
        id: panelWindow

        visible: root.open || showAnim.running || hideAnim.running

        WlrLayershell.namespace: "quickshell:bottomDrawer"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
        WlrLayershell.exclusiveZone: -1
        color: "transparent"

        anchors.top: true
        anchors.bottom: true
        anchors.left: true
        anchors.right: true

        mask: Region { item: bg }

        // Delay before grabbing focus so Super key events from the
        // open shortcut are fully processed before the grab activates.
        // Without this, the grab immediately clears on the first press.
        Timer {
            id: grabDelayTimer
            interval: 100
            onTriggered: GlobalFocusGrab.addDismissable(panelWindow)
        }

        Connections {
            target: GlobalFocusGrab
            function onDismissed() { root.open = false }
        }

        // Grow upward from screen bottom edge
        SequentialAnimation {
            id: showAnim

            PropertyAction { target: bg; property: "height"; value: 0 }
            NumberAnimation {
                target: bg
                property: "height"
                to: launcherContent.implicitHeight
                duration: Appearance.animation.elementMoveEnter.duration
                easing.type: Appearance.animation.elementMoveEnter.type
                easing.bezierCurve: Appearance.animation.elementMoveEnter.bezierCurve
            }
            // Re-bind so height tracks content changes (search results appearing)
            ScriptAction { script: bg.height = Qt.binding(() => launcherContent.implicitHeight) }
        }

        // Shrink back down to screen bottom edge
        SequentialAnimation {
            id: hideAnim

            // Break the binding before animating
            ScriptAction { script: bg.height = bg.height }
            NumberAnimation {
                target: bg
                property: "height"
                to: 0
                duration: Appearance.animation.elementMoveExit.duration
                easing.type: Appearance.animation.elementMoveExit.type
                easing.bezierCurve: Appearance.animation.elementMoveExit.bezierCurve
            }
            ScriptAction { script: launcherContent.cancelSearch() }
        }

        Connections {
            target: root
            function onOpenChanged() {
                if (root.open) {
                    hideAnim.stop()
                    showAnim.start()
                    grabDelayTimer.start()
                    launcherContent.focusSearchInput()
                } else {
                    showAnim.stop()
                    hideAnim.start()
                    grabDelayTimer.stop()
                    GlobalFocusGrab.removeDismissable(panelWindow)
                }
            }
        }

        StyledRectangularShadow {
            target: bg
            radius: bg.radius
        }

        Rectangle {
            id: bg

            // Adaptive radius: pill when small, full screen rounding when tall
            readonly property real fullRadius: Appearance.rounding.screenRounding - Appearance.sizes.hyprlandGapsOut + 1
            radius: height < fullRadius * 2 ? height / 2 : fullRadius

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Appearance.sizes.hyprlandGapsOut

            width: launcherContent.implicitWidth
            height: 0
            clip: true

            color: Appearance.colors.colLayer0
            border.width: height > 0 ? 1 : 0
            border.color: Appearance.colors.colLayer0Border

            LauncherContent {
                id: launcherContent
                // Anchor to bottom: search bar always at bottom edge,
                // results reveal above it as the panel grows upward
                anchors.bottom: parent.bottom
                width: parent.width
                onClose: root.open = false
            }
        }
    }

    GlobalShortcut {
        name: "launcherToggle"
        description: "Toggle bottom launcher drawer"
        onPressed: root.open = !root.open
    }

    GlobalShortcut {
        name: "searchToggleRelease"
        description: "Toggle bottom launcher drawer on Super release"

        onPressed: {
            GlobalStates.superReleaseMightTrigger = true
        }

        onReleased: {
            if (!GlobalStates.superReleaseMightTrigger) {
                GlobalStates.superReleaseMightTrigger = true
                return
            }
            root.open = !root.open
        }
    }

    GlobalShortcut {
        name: "searchToggleReleaseInterrupt"
        description: "Interrupts possibility of launcher being toggled on release"

        onPressed: {
            GlobalStates.superReleaseMightTrigger = false
        }
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void { root.open = !root.open }
        function open(): void { root.open = true }
        function close(): void { root.open = false }
    }
}
