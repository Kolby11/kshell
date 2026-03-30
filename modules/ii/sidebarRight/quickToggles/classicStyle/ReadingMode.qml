import QtQuick
import qs.modules.common
import qs.modules.common.widgets
import qs.services

QuickToggleButton {
    toggled: HyprlandReadingMode.enabled
    buttonIcon: "auto_stories"

    onClicked: {
        HyprlandReadingMode.toggle()
    }

    StyledToolTip {
        text: Translation.tr("Reading Mode")
    }
}
