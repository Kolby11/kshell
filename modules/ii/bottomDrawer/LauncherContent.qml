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
    readonly property int searchBarHeight: 48
    readonly property int launcherWidth: Math.round(Appearance.sizes.searchWidth * 1.6)
    readonly property int maxResultsHeight: 480
    readonly property int resultItemLimit: 15

    property string searchingText: LauncherSearch.query
    property bool showResults: resultModel.values.length > 0

    implicitWidth: launcherWidth
    implicitHeight: (showResults ? resultsListView.height + padding : 0)
                    + searchBarHeight + padding * 2

    function focusSearchInput() {
        searchInput.forceActiveFocus()
    }

    function cancelSearch() {
        searchInput.text = ""
        LauncherSearch.query = ""
    }

    // ── Results list (above search bar) ──────────────────────────────────
    ListView {
        id: resultsListView
        visible: root.showResults
        opacity: root.showResults ? 1 : 0
        Behavior on opacity {
            NumberAnimation {
                duration: Appearance.animation.elementMoveFast.duration
                easing.type: Appearance.animation.elementMoveFast.type
                easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve
            }
        }
        width: root.launcherWidth - root.padding * 2
        x: root.padding
        anchors.bottom: searchBar.top
        anchors.bottomMargin: root.padding
        height: Math.min(contentHeight + topMargin + bottomMargin, root.maxResultsHeight)
        topMargin: 6
        bottomMargin: 6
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
                if (resultsListView.count > 0)
                    resultsListView.currentIndex = 0
            }
        }

        delegate: SearchItem {
            required property var modelData
            required property int index
            width: resultsListView.width
            entry: modelData
            keyboardDown: resultsListView.currentIndex === index
            query: StringUtils.cleanOnePrefix(root.searchingText, [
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

    // ── Search bar pill (at bottom) ───────────────────────────────────────
    Rectangle {
        id: searchBar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: root.padding
        implicitHeight: root.searchBarHeight
        radius: height / 2
        color: Appearance.colors.colSurfaceContainerHigh

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: root.padding + 4
            anchors.rightMargin: root.padding + 4
            spacing: 8

            MaterialSymbol {
                id: searchIcon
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
                        if (resultsListView.count === 0) return
                        resultsListView.currentIndex = resultsListView.currentIndex > 0
                            ? resultsListView.currentIndex - 1
                            : resultsListView.count - 1
                    }

                    Keys.onDownPressed: event => {
                        event.accepted = true
                        if (resultsListView.count === 0) return
                        resultsListView.currentIndex = resultsListView.currentIndex < resultsListView.count - 1
                            ? resultsListView.currentIndex + 1
                            : 0
                    }

                    Keys.onReturnPressed: event => {
                        event.accepted = true
                        const item = resultsListView.itemAtIndex(resultsListView.currentIndex)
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

                // Placeholder
                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: searchInput.text.length === 0
                    text: Translation.tr("Search, calculate or run...")
                    font.pixelSize: Appearance.font.pixelSize.small
                    font.family: Appearance.font.family.main
                    color: Appearance.colors.colOnSurfaceVariant
                }
            }

            MaterialSymbol {
                id: clearIcon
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
}
