import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.folderlistmodel

Item {
    id: root
    focus: true

    property bool useDarkMode: Appearance.m3colors.darkmode
    property string currentFilter: "All" // All | Video | Search
    property string searchQuery: ""

    readonly property int itemWidth: 400
    readonly property int itemHeight: 420
    readonly property int borderWidth: 3
    readonly property int itemSpacing: 10
    readonly property real skewFactor: -0.35
    readonly property int visibleItemCount: {
        let count = 0;
        for (let i = 0; i < Wallpapers.folderModel.count; i++) {
            const fileName = Wallpapers.folderModel.get(i, "fileName") || "";
            const filePath = Wallpapers.folderModel.get(i, "filePath") || "";
            const isDir = Wallpapers.folderModel.get(i, "fileIsDir") || false;
            if (matchesFilter(fileName, filePath, isDir)) count++;
        }
        return count;
    }

    readonly property var transitions: ["grow", "outer", "any", "wipe", "wave", "pixel", "center"]

    function normalizePath(path) {
        return FileUtils.trimFileProtocol(path || "");
    }

    function isVideoFile(fileName, filePath) {
        const v = `${fileName} ${filePath}`.toLowerCase();
        return v.endsWith(".mp4") || v.endsWith(".mkv") || v.endsWith(".mov") || v.endsWith(".webm") || v.endsWith(".avi");
    }

    function matchesFilter(fileName, filePath, isDir) {
        if (isDir) return false;
        if (currentFilter === "Video") return isVideoFile(fileName, filePath);
        if (currentFilter === "Search") {
            if (!searchQuery || searchQuery.trim().length === 0) return true;
            return `${fileName} ${filePath}`.toLowerCase().includes(searchQuery.trim().toLowerCase());
        }
        return true;
    }

    function matchesFilterAt(index) {
        if (index < 0 || index >= Wallpapers.folderModel.count) return false;
        return matchesFilter(
            Wallpapers.folderModel.get(index, "fileName") || "",
            Wallpapers.folderModel.get(index, "filePath") || "",
            Wallpapers.folderModel.get(index, "fileIsDir") || false
        );
    }

    function focusFirstValid() {
        for (let i = 0; i < Wallpapers.folderModel.count; i++) {
            if (matchesFilterAt(i)) {
                view.currentIndex = i;
                view.positionViewAtIndex(i, ListView.Center);
                return;
            }
        }
        view.currentIndex = 0;
    }

    function stepToNextValidIndex(direction) {
        const count = Wallpapers.folderModel.count;
        if (count <= 0) return;

        let next = view.currentIndex;
        for (let i = 0; i < count; i++) {
            next += direction;
            if (next < 0) next = count - 1;
            if (next >= count) next = 0;
            if (matchesFilterAt(next)) {
                view.currentIndex = next;
                view.positionViewAtIndex(next, ListView.Contain);
                return;
            }
        }
    }

    function applyCurrent() {
        const idx = view.currentIndex;
        const filePath = Wallpapers.folderModel.get(idx, "filePath") || Wallpapers.folderModel.get(idx, "fileURL");
        if (!filePath || String(filePath).length === 0) return;
        root.selectPath(filePath);
    }

    function selectPath(filePath) {
        const normalizedPath = root.normalizePath(filePath);
        if (!normalizedPath || normalizedPath.length === 0) return;

        // Keep the shell background in sync immediately, then let switchwall
        // handle theming and any extra side effects.
        Config.options.background.wallpaperPath = normalizedPath;
        if (!root.isVideoFile("", normalizedPath)) {
            Config.options.background.thumbnailPath = "";
        }

        Wallpapers.apply(normalizedPath, useDarkMode);
    }

    function selectAt(index) {
        const filePath = Wallpapers.folderModel.get(index, "filePath") || Wallpapers.folderModel.get(index, "fileURL");
        if (!filePath || String(filePath).length === 0) return;
        root.selectPath(filePath);
    }

    function focusPicker() {
        view.forceActiveFocus();
    }

    onCurrentFilterChanged: {
        if (currentFilter !== "Search") {
            searchQuery = "";
            Wallpapers.searchQuery = "";
        }
        focusFirstValid();
    }
    onSearchQueryChanged: {
        Wallpapers.searchQuery = searchQuery;
        if (currentFilter === "Search")
            focusFirstValid();
    }

    Component.onCompleted: {
        Wallpapers.searchQuery = "";
        focusFirstValid();
        view.forceActiveFocus();
    }

    Connections {
        target: Wallpapers.folderModel
        function onCountChanged() {
            focusFirstValid();
        }
    }

    Connections {
        target: Wallpapers
        function onChanged() {
            GlobalStates.wallpaperSelectorOpen = false;
        }
    }

    ListView {
        id: view
        anchors.fill: parent
        anchors.topMargin: 76
        anchors.bottomMargin: 18
        spacing: 0
        orientation: ListView.Horizontal
        clip: false
        focus: true
        Keys.onLeftPressed: event => {
            root.stepToNextValidIndex(-1);
            event.accepted = true;
        }
        Keys.onRightPressed: event => {
            root.stepToNextValidIndex(1);
            event.accepted = true;
        }
        Keys.onReturnPressed: event => {
            root.applyCurrent();
            event.accepted = true;
        }
        Keys.onEnterPressed: event => {
            root.applyCurrent();
            event.accepted = true;
        }
        Keys.onEscapePressed: event => {
            if (root.currentFilter === "Search") {
                root.currentFilter = "All";
                event.accepted = true;
                return;
            }
            GlobalStates.wallpaperSelectorOpen = false;
            event.accepted = true;
        }

        model: Wallpapers.folderModel

        highlightRangeMode: ListView.StrictlyEnforceRange
        preferredHighlightBegin: (width / 2) - ((root.itemWidth * 1.5 + root.itemSpacing) / 2)
        preferredHighlightEnd: (width / 2) + ((root.itemWidth * 1.5 + root.itemSpacing) / 2)
        highlightMoveDuration: 260

        header: Item { width: Math.max(0, (view.width / 2) - ((root.itemWidth * 1.5) / 2)) }
        footer: Item { width: Math.max(0, (view.width / 2) - ((root.itemWidth * 1.5) / 2)) }

        delegate: Item {
            id: delegateRoot
            required property var modelData
            required property int index

            readonly property string fileName: String(modelData.fileName || "")
            readonly property string filePath: root.normalizePath(modelData.filePath || modelData.fileURL || "")
            readonly property bool isDir: Boolean(modelData.fileIsDir)
            readonly property bool isVideo: root.isVideoFile(fileName, filePath)
            readonly property bool matches: root.matchesFilter(fileName, filePath, isDir)
            readonly property bool isCurrent: ListView.isCurrentItem
            readonly property bool isVisuallyEnlarged: isCurrent

            readonly property real targetWidth: isVisuallyEnlarged ? (root.itemWidth * 1.5) : (root.itemWidth * 0.5)
            readonly property real targetHeight: isVisuallyEnlarged ? (root.itemHeight + 30) : root.itemHeight

            width: matches ? (targetWidth + root.itemSpacing) : 0
            height: matches ? targetHeight : 0
            visible: width > 0.1 || opacity > 0.01
            opacity: matches ? (isVisuallyEnlarged ? 1.0 : 0.6) : 0.0
            scale: matches ? 1.0 : 0.5
            anchors.verticalCenter: view.verticalCenter
            anchors.verticalCenterOffset: 15
            z: isVisuallyEnlarged ? 10 : 1

            Behavior on scale { NumberAnimation { duration: 250; easing.type: Easing.InOutQuad } }
            Behavior on width { NumberAnimation { duration: 250; easing.type: Easing.InOutQuad } }
            Behavior on height { NumberAnimation { duration: 250; easing.type: Easing.InOutQuad } }
            Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.InOutQuad } }

            MouseArea {
                anchors.fill: parent
                enabled: delegateRoot.matches
                onClicked: {
                    view.currentIndex = delegateRoot.index;
                    root.selectPath(delegateRoot.filePath);
                }
            }

            Item {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: ((root.itemHeight - height) / 2) * root.skewFactor
                width: parent.width > 0 ? parent.width * (targetWidth / (targetWidth + root.itemSpacing)) : 0
                height: parent.height

                transform: Matrix4x4 {
                    property real s: root.skewFactor
                    matrix: Qt.matrix4x4(1, s, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
                }

                Image {
                    anchors.fill: parent
                    source: `file://${delegateRoot.filePath}`
                    sourceSize: Qt.size(1, 1)
                    fillMode: Image.Stretch
                    asynchronous: true
                }

                Item {
                    anchors.fill: parent
                    anchors.margins: root.borderWidth
                    Rectangle { anchors.fill: parent; color: "black" }
                    clip: true

                    Image {
                        anchors.centerIn: parent
                        anchors.horizontalCenterOffset: -50
                        width: (root.itemWidth * 1.5) + ((root.itemHeight + 30) * Math.abs(root.skewFactor)) + 50
                        height: root.itemHeight + 30
                        fillMode: Image.PreserveAspectCrop
                        source: `file://${delegateRoot.filePath}`
                        asynchronous: true

                        transform: Matrix4x4 {
                            property real s: -root.skewFactor
                            matrix: Qt.matrix4x4(1, s, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
                        }
                    }

                    Rectangle {
                        visible: delegateRoot.isVideo
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.margins: 10
                        width: 32
                        height: 32
                        radius: 6
                        color: "#60000000"
                        transform: Matrix4x4 {
                            property real s: -root.skewFactor
                            matrix: Qt.matrix4x4(1, s, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
                        }

                        Canvas {
                            anchors.fill: parent
                            anchors.margins: 8
                            onPaint: {
                                const ctx = getContext("2d");
                                ctx.fillStyle = "#EEFFFFFF";
                                ctx.beginPath();
                                ctx.moveTo(4, 0);
                                ctx.lineTo(14, 8);
                                ctx.lineTo(4, 16);
                                ctx.closePath();
                                ctx.fill();
                            }
                        }
                    }

                    Rectangle {
                        visible: delegateRoot.filePath === root.normalizePath(Config.options.background.wallpaperPath)
                        anchors.left: parent.left
                        anchors.bottom: parent.bottom
                        anchors.margins: 10
                        radius: 8
                        color: ColorUtils.transparentize(Appearance.colors.colPrimary, 0.15)
                        border.width: 1
                        border.color: Appearance.colors.colPrimary
                        implicitWidth: currentLabel.implicitWidth + 16
                        implicitHeight: currentLabel.implicitHeight + 6

                        StyledText {
                            id: currentLabel
                            anchors.centerIn: parent
                            text: Translation.tr("Current")
                            color: Appearance.colors.colOnPrimary
                            font.pixelSize: Appearance.font.pixelSize.smaller
                            font.weight: Font.Medium
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        id: topBar
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: 12
        z: 20
        height: 56
        width: row.implicitWidth + 24
        radius: 14
        color: ColorUtils.transparentize(Appearance.colors.colLayer0, 0.08)
        border.width: 1
        border.color: Appearance.colors.colLayer0Border

        Row {
            id: row
            anchors.centerIn: parent
            spacing: 12

            Rectangle {
                height: 40
                width: notifText.implicitWidth + 24
                visible: root.visibleItemCount === 0
                color: ColorUtils.transparentize(Appearance.colors.colLayer1, 0.25)
                border.width: 1
                border.color: Appearance.colors.colLayer0Border
                radius: 10

                StyledText {
                    id: notifText
                    anchors.centerIn: parent
                    text: root.currentFilter === "Search" && root.searchQuery.trim().length === 0
                        ? Translation.tr("Type to search this folder")
                        : Translation.tr("No wallpapers found")
                    font.weight: Font.Medium
                }
            }

            Repeater {
                model: [
                    { name: "All", icon: "grid_view" },
                    { name: "Video", icon: "play_circle" }
                ]

                delegate: RippleButton {
                    required property var modelData
                    implicitWidth: 44
                    implicitHeight: 44
                    buttonRadius: 10
                    toggled: root.currentFilter === modelData.name
                    onClicked: root.currentFilter = modelData.name

                    contentItem: MaterialSymbol {
                        text: modelData.icon
                        color: toggled ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnLayer1
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        iconSize: Appearance.font.pixelSize.large
                    }
                }
            }

            Rectangle {
                id: searchBox
                height: 44
                width: root.currentFilter === "Search" ? 340 : 44
                radius: 10
                clip: true
                color: root.currentFilter === "Search" ? ColorUtils.transparentize(Appearance.colors.colLayer1, 0.2) : "transparent"
                border.width: 1
                border.color: root.currentFilter === "Search" ? Appearance.colors.colPrimary : Appearance.colors.colLayer0Border

                Behavior on width { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.currentFilter = root.currentFilter === "Search" ? "All" : "Search"
                    cursorShape: Qt.PointingHandCursor
                }

                MaterialSymbol {
                    id: searchIcon
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: "search"
                    color: root.currentFilter === "Search" ? Appearance.colors.colOnLayer1 : Appearance.colors.colSubtext
                    iconSize: Appearance.font.pixelSize.large
                }

                TextField {
                    id: searchInput
                    anchors.left: searchIcon.right
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.currentFilter === "Search"
                    opacity: visible ? 1 : 0
                    placeholderText: Translation.tr("Search in current folder")
                    text: root.searchQuery
                    color: Appearance.colors.colOnLayer1
                    background: null
                    onTextChanged: root.searchQuery = text
                    onAccepted: view.forceActiveFocus()
                }
            }

            RippleButton {
                implicitWidth: 44
                implicitHeight: 44
                buttonRadius: 10
                onClicked: root.useDarkMode = !root.useDarkMode
                contentItem: MaterialSymbol {
                    text: root.useDarkMode ? "dark_mode" : "light_mode"
                    color: Appearance.colors.colOnLayer1
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    iconSize: Appearance.font.pixelSize.large
                }
            }

            RippleButton {
                implicitWidth: 44
                implicitHeight: 44
                buttonRadius: 10
                onClicked: {
                    Wallpapers.randomFromCurrentFolder(root.useDarkMode);
                    GlobalStates.wallpaperSelectorOpen = false;
                }
                contentItem: MaterialSymbol {
                    text: "shuffle"
                    color: Appearance.colors.colOnLayer1
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    iconSize: Appearance.font.pixelSize.large
                }
            }

            RippleButton {
                implicitWidth: 44
                implicitHeight: 44
                buttonRadius: 10
                onClicked: {
                    Wallpapers.openFallbackPicker(root.useDarkMode);
                    GlobalStates.wallpaperSelectorOpen = false;
                }
                contentItem: MaterialSymbol {
                    text: "folder_open"
                    color: Appearance.colors.colOnLayer1
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    iconSize: Appearance.font.pixelSize.large
                }
            }

            RippleButton {
                implicitWidth: 44
                implicitHeight: 44
                buttonRadius: 10
                onClicked: GlobalStates.wallpaperSelectorOpen = false
                contentItem: MaterialSymbol {
                    text: "close"
                    color: Appearance.colors.colOnLayer1
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    iconSize: Appearance.font.pixelSize.large
                }
            }
        }
    }
}
