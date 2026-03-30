pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

import qs
import Quickshell.Io
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.bar

Scope {
    id: root

    property bool open: false

    // Target height: content + vertical padding on both sides
    readonly property real targetHeight: content.implicitHeight + Appearance.sizes.hyprlandGapsOut * 2

    PanelWindow {
        id: panelWindow

        visible: root.open || showAnim.running || hideAnim.running

        WlrLayershell.namespace: "quickshell:topDrawer"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
        WlrLayershell.exclusiveZone: -1
        color: "transparent"

        // Full-screen so bg can animate within the viewport
        anchors.top: true
        anchors.bottom: true
        anchors.left: true
        anchors.right: true

        mask: Region { item: bg }

        onVisibleChanged: {
            if (visible) GlobalFocusGrab.addDismissable(panelWindow)
            else GlobalFocusGrab.removeDismissable(panelWindow)
        }

        Connections {
            target: GlobalFocusGrab
            function onDismissed() { root.open = false }
        }

        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) root.open = false
        }

        // Grow downward from screen top edge
        SequentialAnimation {
            id: showAnim

            PropertyAction { target: bg; property: "height"; value: 0 }
            NumberAnimation {
                target: bg
                property: "height"
                to: root.targetHeight
                duration: Appearance.animation.elementMoveEnter.duration
                easing.type: Appearance.animation.elementMoveEnter.type
                easing.bezierCurve: Appearance.animation.elementMoveEnter.bezierCurve
            }
            // Re-bind so height tracks content changes (media player appearing/disappearing)
            ScriptAction { script: bg.height = Qt.binding(() => root.targetHeight) }
        }

        // Shrink back up to screen top edge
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
        }

        Connections {
            target: root
            function onOpenChanged() {
                if (root.open) {
                    hideAnim.stop()
                    showAnim.start()
                } else {
                    showAnim.stop()
                    hideAnim.start()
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
            anchors.top: parent.top
            anchors.topMargin: Appearance.sizes.hyprlandGapsOut

            implicitWidth: content.implicitWidth + Appearance.sizes.hyprlandGapsOut * 4
            height: 0
            clip: true

            color: Appearance.colors.colLayer0
            border.width: height > 0 ? 1 : 0
            border.color: Appearance.colors.colLayer0Border

            ColumnLayout {
                id: content
                // Anchor to top: clock reveals first as panel grows downward,
                // media player reveals below it as the panel continues growing
                anchors.top: parent.top
                anchors.topMargin: Appearance.sizes.hyprlandGapsOut
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: Appearance.spacing.normal

                ClockWidget {
                    Layout.alignment: Qt.AlignHCenter
                    showDate: true
                }

                Media {
                    Layout.alignment: Qt.AlignHCenter
                    visible: MprisController.activePlayer !== null
                }
            }
        }
    }

    GlobalShortcut {
        name: "topDrawerToggle"
        description: "Toggle top dashboard drawer"
        onPressed: root.open = !root.open
    }

    IpcHandler {
        target: "topDrawer"
        function toggle(): void { root.open = !root.open }
        function open(): void { root.open = true }
        function close(): void { root.open = false }
    }
}
