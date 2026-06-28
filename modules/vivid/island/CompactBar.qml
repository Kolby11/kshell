pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.UPower
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.bar

Item {
    id: root

    readonly property int sidePadding: 14

    implicitWidth: row.implicitWidth + sidePadding * 2
    implicitHeight: Appearance.sizes.baseBarHeight

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 8

        // Media player (only when something is playing)
        Media {
            id: media
            visible: MprisController.activePlayer !== null
            Layout.fillHeight: true
        }

        // Divider between media and workspaces
        Rectangle {
            visible: media.visible
            Layout.topMargin: 8
            Layout.bottomMargin: 8
            Layout.fillHeight: true
            implicitWidth: 1
            color: Appearance.colors.colOutlineVariant
        }

        Workspaces {
            id: workspacesWidget
            Layout.fillHeight: true
        }

        // Center divider
        Rectangle {
            Layout.topMargin: 8
            Layout.bottomMargin: 8
            Layout.fillHeight: true
            implicitWidth: 1
            color: Appearance.colors.colOutlineVariant
        }

        ClockWidget {
            showDate: false
            Layout.alignment: Qt.AlignVCenter
        }

        // Right divider
        Rectangle {
            Layout.topMargin: 8
            Layout.bottomMargin: 8
            Layout.fillHeight: true
            implicitWidth: 1
            color: Appearance.colors.colOutlineVariant
        }

        // Status icons row
        RowLayout {
            spacing: 10
            Layout.alignment: Qt.AlignVCenter

            // Muted speaker
            MaterialSymbol {
                visible: Audio.sink?.audio?.muted ?? false
                text: "volume_off"
                iconSize: Appearance.font.pixelSize.large
                color: Appearance.colors.colOnLayer0
            }

            // Mic muted
            MaterialSymbol {
                visible: Audio.source?.audio?.muted ?? false
                text: "mic_off"
                iconSize: Appearance.font.pixelSize.large
                color: Appearance.colors.colOnLayer0
            }

            // Network
            MaterialSymbol {
                text: Network.materialSymbol
                iconSize: Appearance.font.pixelSize.large
                color: Appearance.colors.colOnLayer0
            }

            // Bluetooth
            MaterialSymbol {
                visible: BluetoothStatus.available
                text: BluetoothStatus.connected
                    ? "bluetooth_connected"
                    : BluetoothStatus.enabled ? "bluetooth" : "bluetooth_disabled"
                iconSize: Appearance.font.pixelSize.large
                color: Appearance.colors.colOnLayer0
            }

            // Battery
            BatteryIndicator {
                visible: Battery.available
                Layout.alignment: Qt.AlignVCenter
            }
        }
    }
}
