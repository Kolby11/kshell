pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions
import qs.modules.ii.overview

Item {
    id: root

    signal close()

    readonly property int padding: Appearance.sizes.hyprlandGapsOut
    readonly property int searchBarHeight: 44
    readonly property int maxResultsHeight: 400
    readonly property int resultItemLimit: 12

    property bool showResults: resultModel.values.length > 0

    implicitHeight: searchBar.height + (showResults ? resultsList.height + padding : 0) + padding * 2

    function focusInput() {
        searchInput.forceActiveFocus()
    }

    function cancelSearch() {
        searchInput.text = ""
        LauncherSearch.query = ""
    }

    // ── Search bar pill ──────────────────────────────────────────────────────
    Rectangle {
        id: searchBar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: root.padding
        height: root.searchBarHeight
        radius: height / 2
        color: Appearance.colors.colSurfaceContainerHigh

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: root.padding + 4
            anchors.rightMargin: root.padding + 4
            spacing: 8

            MaterialSymbol {
                Layout.alignment: Qt.AlignVCenter
                text: "search"
                iconSize: Appearance.font.pixelSize.large
                color: Appearance.colors.colOnSurfaceVariant
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                TextInput {
                    id: searchInput
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    font.pixelSize: Appearance.font.pixelSize.small
                    font.family: Appearance.font.family.main
                    color: Appearance.m3colors.m3onSurface
                    selectionColor: Appearance.colors.colPrimary
                    selectedTextColor: Appearance.m3colors.m3onPrimary
                    clip: true

                    onTextChanged: LauncherSearch.query = text

                    Keys.onEscapePressed: root.close()

                    Keys.onUpPressed: event => {
                        event.accepted = true
                        if (resultsList.count === 0) return
                        resultsList.currentIndex = resultsList.currentIndex > 0
                            ? resultsList.currentIndex - 1
                            : resultsList.count - 1
                    }

                    Keys.onDownPressed: event => {
                        event.accepted = true
                        if (resultsList.count === 0) return
                        resultsList.currentIndex = resultsList.currentIndex < resultsList.count - 1
                            ? resultsList.currentIndex + 1
                            : 0
                    }

                    Keys.onReturnPressed: event => {
                        event.accepted = true
                        const item = resultsList.itemAtIndex(resultsList.currentIndex)
                        if (item) item.clicked()
                    }

                    Keys.onTabPressed: event => {
                        event.accepted = true
                        if (LauncherSearch.results.length === 0) return
                        const name = LauncherSearch.results[0].name
                        searchInput.text = name
                        LauncherSearch.query = name
                    }
                }

                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: searchInput.text.length === 0
                    text: Translation.tr("Search apps...")
                    font.pixelSize: Appearance.font.pixelSize.small
                    font.family: Appearance.font.family.main
                    color: Appearance.colors.colOnSurfaceVariant
                }
            }

            MaterialSymbol {
                Layout.alignment: Qt.AlignVCenter
                visible: searchInput.text.length > 0
                text: "close"
                iconSize: Appearance.font.pixelSize.large
                color: Appearance.colors.colOnSurfaceVariant
                opacity: searchInput.text.length > 0 ? 1 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: Appearance.animation.elementMoveFast.duration
                        easing.type: Appearance.animation.elementMoveFast.type
                        easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: searchInput.text = ""
                }
            }
        }
    }

    // ── Results list ─────────────────────────────────────────────────────────
    ListView {
        id: resultsList
        visible: root.showResults
        opacity: root.showResults ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: Appearance.animation.elementMoveFast.duration
                easing.type: Appearance.animation.elementMoveFast.type
                easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve
            }
        }

        anchors.top: searchBar.bottom
        anchors.topMargin: root.padding
        anchors.left: parent.left
        anchors.leftMargin: root.padding
        anchors.right: parent.right
        anchors.rightMargin: root.padding
        height: Math.min(contentHeight + topMargin + bottomMargin, root.maxResultsHeight)
        topMargin: 4
        bottomMargin: 4
        spacing: 2
        clip: true

        model: ScriptModel {
            id: resultModel
            objectProp: "key"
        }

        Connections {
            target: LauncherSearch
            function onResultsChanged() {
                resultModel.values = LauncherSearch.results.slice(0, root.resultItemLimit)
                if (resultsList.count > 0)
                    resultsList.currentIndex = 0
            }
        }

        delegate: SearchItem {
            required property var modelData
            required property int index
            width: resultsList.width
            entry: modelData
            keyboardDown: resultsList.currentIndex === index
            query: StringUtils.cleanOnePrefix(LauncherSearch.query, [
                Config.options.search.prefix.action,
                Config.options.search.prefix.app,
                Config.options.search.prefix.clipboard,
                Config.options.search.prefix.emojis,
                Config.options.search.prefix.math,
                Config.options.search.prefix.shellCommand,
                Config.options.search.prefix.webSearch
            ])
            onLaunched: {
                root.cancelSearch()
                root.close()
            }
        }
    }
}
