pragma ComponentBehavior: Bound

import QtQuick
import qs.modules.common

Rectangle {
    id: root

    readonly property real configRadius: Config.options.vivid?.cornerRadius ?? 22
    readonly property real configOpacity: Config.options.vivid?.backgroundOpacity ?? 0.25

    radius: configRadius
    clip: true

    color: Qt.rgba(
        Appearance.m3colors.m3surface.r,
        Appearance.m3colors.m3surface.g,
        Appearance.m3colors.m3surface.b,
        configOpacity
    )

    border.width: 1
    border.color: Qt.rgba(1, 1, 1, 0.10)
}
