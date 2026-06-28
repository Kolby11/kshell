pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets

Scope {
    id: root

    property bool searchOpen: false

    readonly property int compactHeight: Appearance.sizes.baseBarHeight
    readonly property int expandedWidth: Math.round(Appearance.sizes.searchWidth * 1.6)
    readonly property int gapsOut: Appearance.sizes.hyprlandGapsOut

    PanelWindow {
        id: win

        // Always visible for the compact bar
        visible: true

        WlrLayershell.namespace: "quickshell:vividIsland"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: root.searchOpen
            ? WlrKeyboardFocus.OnDemand
            : WlrKeyboardFocus.None
        WlrLayershell.exclusiveZone: -1
        color: "transparent"

        anchors.top: true
        anchors.bottom: true
        anchors.left: true
        anchors.right: true

        mask: Region { item: bg }

        // ── Expand (compact → search) ─────────────────────────────────────
        SequentialAnimation {
            id: showAnim

            // Snapshot current dimensions before animating
            ScriptAction {
                script: {
                    bg.width  = bg.width
                    bg.height = bg.height
                }
            }

            ParallelAnimation {
                NumberAnimation {
                    target: bg
                    property: "height"
                    to: root.compactHeight + searchContent.implicitHeight
                    duration: Appearance.animation.elementMoveEnter.duration
                    easing.type: Appearance.animation.elementMoveEnter.type
                    easing.bezierCurve: Appearance.animation.elementMoveEnter.bezierCurve
                }
                NumberAnimation {
                    target: bg
                    property: "width"
                    to: Math.max(root.expandedWidth, compactBar.implicitWidth)
                    duration: Appearance.animation.elementMoveEnter.duration
                    easing.type: Appearance.animation.elementMoveEnter.type
                    easing.bezierCurve: Appearance.animation.elementMoveEnter.bezierCurve
                }
            }

            // Rebind height so it tracks search results populating
            ScriptAction {
                script: bg.height = Qt.binding(() =>
                    root.compactHeight + searchContent.implicitHeight)
            }
        }

        // ── Collapse (search → compact) ───────────────────────────────────
        SequentialAnimation {
            id: hideAnim

            // Break both bindings before animating
            ScriptAction {
                script: {
                    bg.height = bg.height
                    bg.width  = bg.width
                }
            }

            ParallelAnimation {
                NumberAnimation {
                    target: bg
                    property: "height"
                    to: root.compactHeight
                    duration: Appearance.animation.elementMoveExit.duration
                    easing.type: Appearance.animation.elementMoveExit.type
                    easing.bezierCurve: Appearance.animation.elementMoveExit.bezierCurve
                }
                NumberAnimation {
                    target: bg
                    property: "width"
                    to: compactBar.implicitWidth
                    duration: Appearance.animation.elementMoveExit.duration
                    easing.type: Appearance.animation.elementMoveExit.type
                    easing.bezierCurve: Appearance.animation.elementMoveExit.bezierCurve
                }
            }

            // Restore width binding so it follows content changes, clear search
            ScriptAction {
                script: {
                    bg.width = Qt.binding(() => compactBar.implicitWidth)
                    searchContent.cancelSearch()
                }
            }
        }

        Connections {
            target: root
            function onSearchOpenChanged() {
                if (root.searchOpen) {
                    hideAnim.stop()
                    showAnim.start()
                    grabDelayTimer.start()
                    searchContent.focusInput()
                } else {
                    showAnim.stop()
                    hideAnim.start()
                    grabDelayTimer.stop()
                    GlobalFocusGrab.removeDismissable(win)
                }
            }
        }

        Timer {
            id: grabDelayTimer
            interval: 100
            onTriggered: GlobalFocusGrab.addDismissable(win)
        }

        Connections {
            target: GlobalFocusGrab
            function onDismissed() { root.searchOpen = false }
        }

        StyledRectangularShadow {
            target: bg
            radius: bg.radius
        }

        Background {
            id: bg

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: root.gapsOut

            width: compactBar.implicitWidth
            height: root.compactHeight

            CompactBar {
                id: compactBar
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: root.compactHeight
            }

            SearchContent {
                id: searchContent
                anchors.top: parent.top
                anchors.topMargin: root.compactHeight
                anchors.left: parent.left
                anchors.right: parent.right

                opacity: root.searchOpen ? 1 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: Appearance.animation.elementMoveFast.duration
                        easing.type: Appearance.animation.elementMoveFast.type
                        easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve
                    }
                }

                onClose: root.searchOpen = false
            }
        }
    }

    // Toggle on bare Super tap (same pattern as BottomDrawer)
    GlobalShortcut {
        name: "vividIslandToggle"
        description: "Toggle Vivid island search on Super release"

        onPressed: GlobalStates.superReleaseMightTrigger = true

        onReleased: {
            if (!GlobalStates.superReleaseMightTrigger) {
                GlobalStates.superReleaseMightTrigger = true
                return
            }
            root.searchOpen = !root.searchOpen
        }
    }

    GlobalShortcut {
        name: "vividIslandInterrupt"
        description: "Interrupt Super-tap from opening Vivid island"

        onPressed: GlobalStates.superReleaseMightTrigger = false
    }
}
