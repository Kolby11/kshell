import QtQuick
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets

QuickToggleModel {
    name: Translation.tr("Reading Mode")
    tooltipText: Translation.tr("Reading Mode")
    icon: "auto_stories"
    toggled: HyprlandReadingMode.enabled

    mainAction: () => {
        HyprlandReadingMode.toggle()
    }
    hasMenu: true
}
