import QtQuick
import Quickshell
import SekaiDesk

PanelWindow {
    id: m3SettingsWin
    required property var m3Root

    visible: m3Root.settingsModalOpen
    readonly property int targetW: 468
    readonly property int targetH: Math.min(584, Math.max(420, m3Root.sh - 96))
    property bool draggingNow: false
    property double lastDragMs: 0
    property int savedX: -9999
    property int savedY: -9999
    readonly property int targetX: (savedX >= 0 && savedX <= Math.max(0, m3Root.sw - 80)) ? savedX : Math.round((m3Root.sw - targetW) * 0.5)
    readonly property int targetY: (savedY >= 40 && savedY <= Math.max(40, m3Root.sh - 80)) ? savedY : Math.round((m3Root.sh - targetH) * 0.5)

    function syncGeo() {
        if (!draggingNow)
            setPanelGeometry(targetX, targetY, targetW, targetH)
    }

    x: targetX; y: targetY; width: targetW; height: targetH
    blurBehind: false
    color: "transparent"

    Timer {
        id: settingsFocusTimer
        interval: 45
        repeat: false
        onTriggered: {
            if (m3Root.settingsModalOpen) {
                m3SettingsWin.focusActivate()
                settingsCard.forceActiveFocus()
                settingsFocusRetryTimer.restart()
            }
        }
    }
    Timer {
        id: settingsFocusRetryTimer
        interval: 120
        repeat: false
        onTriggered: {
            if (m3Root.settingsModalOpen && !settingsCard.activeFocus) {
                m3SettingsWin.focusActivate()
                settingsCard.forceActiveFocus()
            }
        }
    }

    Component.onCompleted: syncGeo()
    onTargetXChanged: syncGeo()
    onTargetYChanged: syncGeo()
    onTargetHChanged: syncGeo()
    onVisibleChanged: {
        if (visible) {
            syncGeo()
            focusActivate()
            settingsCard.forceActiveFocus()
            settingsFocusTimer.restart()
        } else {
            draggingNow = false
            settingsFocusTimer.stop()
            settingsFocusRetryTimer.stop()
        }
    }
    onWindowDeactivated: {
        if (m3Root.settingsModalOpen && !draggingNow) {
            m3Root.settingsModalClosedAt = Date.now()
            m3Root.settingsModalOpen = false
        }
    }

    Rectangle {
        id: settingsCard
        focus: true
        anchors.fill: parent
        radius: 28
        color: m3Root.colLayer1
        border.width: 1; border.color: m3Root.colLayer0Border

        MouseArea {
            id: settingsBgDragMa
            anchors.fill: parent
            z: -1
            cursorShape: m3SettingsWin.draggingNow ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            onPressed: {
                m3SettingsWin.draggingNow = true
                m3SettingsWin.lastDragMs = Date.now()
                m3SettingsWin.beginNativeDrag(0, 44, m3Root.sw - 80, m3Root.sh - 80)
            }
            onPositionChanged: {
                if (!m3SettingsWin.draggingNow)
                    return
                const now = Date.now()
                if ((now - m3SettingsWin.lastDragMs) >= 16) {
                    m3SettingsWin.lastDragMs = now
                    m3SettingsWin.stepNativeDrag()
                }
            }
            onReleased: {
                if (m3SettingsWin.draggingNow) {
                    m3SettingsWin.stepNativeDrag()
                    m3SettingsWin.endNativeDrag()
                    m3SettingsWin.savedX = m3SettingsWin.x
                    m3SettingsWin.savedY = m3SettingsWin.y
                    m3SettingsWin.draggingNow = false
                }
            }
            onCanceled: {
                if (m3SettingsWin.draggingNow) {
                    m3SettingsWin.endNativeDrag()
                    m3SettingsWin.draggingNow = false
                }
            }
        }

        Keys.onEscapePressed: {
            m3Root.settingsModalClosedAt = Date.now()
            m3Root.settingsModalOpen = false
        }

        Column {
            anchors.fill: parent; anchors.margins: 18; spacing: 12

            // Draggable Header
            Item {
                width: parent.width; height: 36

                MouseArea {
                    id: settingsHdrDragMa
                    anchors.left: parent.left
                    anchors.right: settingsCloseBtn.left
                    anchors.rightMargin: 8
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    cursorShape: m3SettingsWin.draggingNow ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                    onPressed: {
                        m3SettingsWin.draggingNow = true
                        m3SettingsWin.lastDragMs = Date.now()
                        m3SettingsWin.beginNativeDrag(0, 44, m3Root.sw - 80, m3Root.sh - 80)
                    }
                    onPositionChanged: {
                        if (!m3SettingsWin.draggingNow)
                            return
                        const now = Date.now()
                        if ((now - m3SettingsWin.lastDragMs) >= 16) {
                            m3SettingsWin.lastDragMs = now
                            m3SettingsWin.stepNativeDrag()
                        }
                    }
                    onReleased: {
                        if (m3SettingsWin.draggingNow) {
                            m3SettingsWin.stepNativeDrag()
                            m3SettingsWin.endNativeDrag()
                            m3SettingsWin.savedX = m3SettingsWin.x
                            m3SettingsWin.savedY = m3SettingsWin.y
                            m3SettingsWin.draggingNow = false
                        }
                    }
                    onCanceled: {
                        if (m3SettingsWin.draggingNow) {
                            m3SettingsWin.endNativeDrag()
                            m3SettingsWin.draggingNow = false
                        }
                    }
                }

                Row {
                    anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; spacing: 10
                    Rectangle {
                        width: 34; height: 34; radius: 17; color: m3Root.colPrimaryContainer
                        Text {
                            anchors.centerIn: parent
                            font.family: m3Root.iconFontName; font.pixelSize: 18
                            text: m3Root.hasSymbols ? "settings" : "⚙"
                            color: m3Root.colPrimary
                        }
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter; spacing: -1
                        Text {
                            text: "Material You Settings"
                            font.family: "Segoe UI"; font.pixelSize: 15; font.weight: Font.Bold
                            color: m3Root.colOnLayer0
                        }
                        Text {
                            text: "Status Bar · App Dock · Appearance"
                            font.family: "Segoe UI"; font.pixelSize: 10
                            color: m3Root.colOnLayer1; opacity: 0.72
                        }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        font.family: m3Root.iconFontName; font.pixelSize: 16
                        text: m3Root.hasSymbols ? "drag_indicator" : "⋮⋮"
                        color: m3Root.colOnLayer1; opacity: 0.55
                    }
                }

                Rectangle {
                    id: settingsCloseBtn
                    anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                    width: 30; height: 30; radius: 15
                    color: settingsCloseMa.containsMouse ? m3Root.colPrimaryContainer : m3Root.colLayer2
                    Text {
                        anchors.centerIn: parent
                        font.family: m3Root.iconFontName; font.pixelSize: 15
                        text: m3Root.hasSymbols ? "close" : "✕"
                        color: m3Root.colOnLayer0
                    }
                    MouseArea {
                        id: settingsCloseMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            m3Root.settingsModalClosedAt = Date.now()
                            m3Root.settingsModalOpen = false
                        }
                    }
                }
            }

            // Scrollable Settings Sections
            Flickable {
                width: parent.width
                height: Math.max(200, parent.height - 96)
                contentWidth: width
                contentHeight: settingsCol.implicitHeight + 6
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: settingsCol
                    width: parent.width
                    spacing: 12

                    Rectangle {
                        visible: m3Root.unifiedBarDock
                        width: parent.width; height: 48; radius: 16
                        color: m3Root.colPrimaryContainer
                        border.width: 1; border.color: m3Root.colPrimary

                        Row {
                            anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; spacing: 10
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                font.family: m3Root.iconFontName; font.pixelSize: 18
                                text: m3Root.hasSymbols ? "dock_to_left" : "✦"
                                color: m3Root.colPrimary
                            }
                            Column {
                                width: parent.width - 30; anchors.verticalCenter: parent.verticalCenter; spacing: 1
                                Text {
                                    width: parent.width; elide: Text.ElideRight
                                    text: "Unified Mode Active (Bar + Dock merged on " + m3Root.barEdge.toUpperCase() + ")"
                                    font.family: "Segoe UI"; font.pixelSize: 11; font.weight: Font.Bold
                                    color: m3Root.colOnPrimaryContainer
                                }
                                Text {
                                    width: parent.width; elide: Text.ElideRight
                                    text: "Move either bar to a different edge to separate them"
                                    font.family: "Segoe UI"; font.pixelSize: 10
                                    color: m3Root.colOnPrimaryContainer; opacity: 0.78
                                }
                            }
                        }
                    }

                    // =========================================================
                    // SECTION 1: Status Bar (4-Way Teleport + Auto-Hide)
                    // =========================================================
                    Rectangle {
                        width: parent.width
                        height: stBarSecCol.implicitHeight + 28
                        radius: 20
                        color: m3Root.colLayer2
                        border.width: 1; border.color: m3Root.colLayer0Border

                        Column {
                            id: stBarSecCol
                            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 }
                            spacing: 10

                            Item {
                                width: parent.width; height: 24
                                Row {
                                    anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; spacing: 8
                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        font.family: m3Root.iconFontName; font.pixelSize: 17
                                        text: m3Root.hasSymbols ? "toolbar" : "▬"
                                        color: m3Root.colPrimary
                                    }
                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: "Status Bar"
                                        font.family: "Segoe UI"; font.pixelSize: 13; font.weight: Font.Bold
                                        color: m3Root.colOnLayer0
                                    }
                                }
                                Rectangle {
                                    anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                                    height: 22; width: stBarEdgeBadge.implicitWidth + 14; radius: 11
                                    color: m3Root.colPrimaryContainer
                                    Text {
                                        id: stBarEdgeBadge
                                        anchors.centerIn: parent
                                        text: m3Root.barEdge.toUpperCase()
                                        font.family: "Segoe UI"; font.pixelSize: 10; font.weight: Font.Bold
                                        color: m3Root.colPrimary
                                    }
                                }
                            }

                            Row {
                                width: parent.width; spacing: 6
                                Repeater {
                                    model: [
                                        { id: "top",    lbl: "Top ↑" },
                                        { id: "bottom", lbl: "Bottom ↓" },
                                        { id: "left",   lbl: "Left ←" },
                                        { id: "right",  lbl: "Right →" }
                                    ]
                                    delegate: Rectangle {
                                        required property var modelData
                                        readonly property bool isSel: m3Root.barEdge === modelData.id
                                        width: (parent.width - 18) / 4; height: 32; radius: 12
                                        color: isSel ? m3Root.colPrimary : (barPosMa.containsMouse ? m3Root.colPrimaryContainer : m3Root.colLayer0)
                                        border.width: 1; border.color: isSel ? m3Root.colPrimary : m3Root.colLayer0Border
                                        Text {
                                            anchors.centerIn: parent
                                            text: modelData.lbl
                                            font.family: "Segoe UI"; font.pixelSize: 11; font.weight: Font.Bold
                                            color: isSel ? m3Root.colOnPrimary : m3Root.colOnLayer0
                                        }
                                        MouseArea {
                                            id: barPosMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                const edgeId = modelData.id
                                                Qt.callLater(() => {
                                                    if (m3Root.themeHub) m3Root.themeHub.setBarEdge(edgeId)
                                                })
                                            }
                                        }
                                    }
                                }
                            }

                            // Auto-Hide Status Bar toggle
                            Rectangle {
                                width: parent.width; height: 48; radius: 14
                                color: m3Root.colLayer0
                                Row {
                                    anchors { left: parent.left; leftMargin: 12; right: barAhSwitch.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                                    Column {
                                        width: parent.width; spacing: 1
                                        Text { text: "Auto-Hide Status Bar"; font.family: "Segoe UI"; font.pixelSize: 12; font.weight: Font.DemiBold; color: m3Root.colOnLayer0 }
                                        Text { width: parent.width; elide: Text.ElideRight; text: "Hide when windows overlap · hover edge to reveal"; font.family: "Segoe UI"; font.pixelSize: 10; color: m3Root.colOnLayer1; opacity: 0.72 }
                                    }
                                }
                                Rectangle {
                                    id: barAhSwitch
                                    anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                                    width: 44; height: 24; radius: 12
                                    color: m3Root.barAutoHide ? m3Root.colPrimary : m3Root.colSurfaceVariant
                                    Rectangle {
                                        width: 18; height: 18; radius: 9; anchors.verticalCenter: parent.verticalCenter
                                        x: m3Root.barAutoHide ? 23 : 3
                                        color: m3Root.barAutoHide ? m3Root.colOnPrimary : m3Root.colOnLayer1
                                        Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                                    }
                                }
                                MouseArea {
                                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                    onClicked: Qt.callLater(() => {
                                        if (!m3Root.themeHub) return
                                        const nextAh = !m3Root.barAutoHide
                                        m3Root.themeHub.setBarAutoHide(nextAh)
                                        if (m3Root.unifiedBarDock)
                                            m3Root.themeHub.setDockAutoHide(nextAh)
                                    })
                                }
                            }
                        }
                    }

                    // =========================================================
                    // SECTION 2: App Dock / Taskbar (4-Way Teleport + Auto-Hide)
                    // =========================================================
                    Rectangle {
                        width: parent.width
                        height: dockSecCol.implicitHeight + 28
                        radius: 20
                        color: m3Root.colLayer2
                        border.width: 1; border.color: m3Root.colLayer0Border

                        Column {
                            id: dockSecCol
                            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 }
                            spacing: 10

                            Item {
                                width: parent.width; height: 24
                                Row {
                                    anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; spacing: 8
                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        font.family: m3Root.iconFontName; font.pixelSize: 17
                                        text: m3Root.hasSymbols ? "apps" : "⊞"
                                        color: m3Root.colPrimary
                                    }
                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: "App Dock (Taskbar)"
                                        font.family: "Segoe UI"; font.pixelSize: 13; font.weight: Font.Bold
                                        color: m3Root.colOnLayer0
                                    }
                                }
                                Rectangle {
                                    anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                                    height: 22; width: stDockEdgeBadge.implicitWidth + 14; radius: 11
                                    color: m3Root.colPrimaryContainer
                                    Text {
                                        id: stDockEdgeBadge
                                        anchors.centerIn: parent
                                        text: m3Root.dockEdge.toUpperCase()
                                        font.family: "Segoe UI"; font.pixelSize: 10; font.weight: Font.Bold
                                        color: m3Root.colPrimary
                                    }
                                }
                            }

                            Row {
                                width: parent.width; spacing: 6
                                Repeater {
                                    model: [
                                        { id: "bottom", lbl: "Bottom ↓" },
                                        { id: "top",    lbl: "Top ↑" },
                                        { id: "left",   lbl: "Left ←" },
                                        { id: "right",  lbl: "Right →" }
                                    ]
                                    delegate: Rectangle {
                                        required property var modelData
                                        readonly property bool isSel: m3Root.dockEdge === modelData.id
                                        width: (parent.width - 18) / 4; height: 32; radius: 12
                                        color: isSel ? m3Root.colPrimary : (dockPosMa.containsMouse ? m3Root.colPrimaryContainer : m3Root.colLayer0)
                                        border.width: 1; border.color: isSel ? m3Root.colPrimary : m3Root.colLayer0Border
                                        Text {
                                            anchors.centerIn: parent
                                            text: modelData.lbl
                                            font.family: "Segoe UI"; font.pixelSize: 11; font.weight: Font.Bold
                                            color: isSel ? m3Root.colOnPrimary : m3Root.colOnLayer0
                                        }
                                        MouseArea {
                                            id: dockPosMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                const edgeId = modelData.id
                                                Qt.callLater(() => {
                                                    if (m3Root.themeHub) m3Root.themeHub.setDockEdge(edgeId)
                                                })
                                            }
                                        }
                                    }
                                }
                            }

                            // Auto-Hide Dock toggle
                            Rectangle {
                                width: parent.width; height: 48; radius: 14
                                color: m3Root.colLayer0
                                Row {
                                    anchors { left: parent.left; leftMargin: 12; right: dockAhSwitch.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                                    Column {
                                        width: parent.width; spacing: 1
                                        Text { text: "Auto-Hide App Dock"; font.family: "Segoe UI"; font.pixelSize: 12; font.weight: Font.DemiBold; color: m3Root.colOnLayer0 }
                                        Text { width: parent.width; elide: Text.ElideRight; text: "Dodge overlapping windows · hover edge to reveal"; font.family: "Segoe UI"; font.pixelSize: 10; color: m3Root.colOnLayer1; opacity: 0.72 }
                                    }
                                }
                                Rectangle {
                                    id: dockAhSwitch
                                    anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                                    width: 44; height: 24; radius: 12
                                    color: !m3Root.dockPinned ? m3Root.colPrimary : m3Root.colSurfaceVariant
                                    Rectangle {
                                        width: 18; height: 18; radius: 9; anchors.verticalCenter: parent.verticalCenter
                                        x: !m3Root.dockPinned ? 23 : 3
                                        color: !m3Root.dockPinned ? m3Root.colOnPrimary : m3Root.colOnLayer1
                                        Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                                    }
                                }
                                MouseArea {
                                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                    onClicked: Qt.callLater(() => {
                                        if (!m3Root.themeHub) return
                                        const nextAh = !m3Root.themeHub.dockAutoHide
                                        m3Root.themeHub.setDockAutoHide(nextAh)
                                        if (m3Root.unifiedBarDock)
                                            m3Root.themeHub.setBarAutoHide(nextAh)
                                    })
                                }
                            }

                            // Live Window Preview (Standalone Dock)
                            Rectangle {
                                width: parent.width; height: 48; radius: 14
                                color: m3Root.colLayer0
                                Row {
                                    anchors { left: parent.left; leftMargin: 12; right: prevStSwitch.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                                    Column {
                                        width: parent.width; spacing: 1
                                        Text { text: "Live Window Preview (Standalone)"; font.family: "Segoe UI"; font.pixelSize: 12; font.weight: Font.DemiBold; color: m3Root.colOnLayer0 }
                                        Text { width: parent.width; elide: Text.ElideRight; text: "DWM thumbnail on hover when Dock is separate"; font.family: "Segoe UI"; font.pixelSize: 10; color: m3Root.colOnLayer1; opacity: 0.72 }
                                    }
                                }
                                Rectangle {
                                    id: prevStSwitch
                                    anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                                    width: 44; height: 24; radius: 12
                                    color: m3Root.previewStandalone ? m3Root.colPrimary : m3Root.colSurfaceVariant
                                    Rectangle {
                                        width: 18; height: 18; radius: 9; anchors.verticalCenter: parent.verticalCenter
                                        x: m3Root.previewStandalone ? 23 : 3
                                        color: m3Root.previewStandalone ? m3Root.colOnPrimary : m3Root.colOnLayer1
                                        Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                                    }
                                }
                                MouseArea {
                                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                    onClicked: m3Root.setPreviewStandalone(!m3Root.previewStandalone)
                                }
                            }

                            // Live Window Preview (Unified Bar + Dock)
                            Rectangle {
                                width: parent.width; height: 48; radius: 14
                                color: m3Root.colLayer0
                                Row {
                                    anchors { left: parent.left; leftMargin: 12; right: prevUniSwitch.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                                    Column {
                                        width: parent.width; spacing: 1
                                        Text { text: "Live Window Preview (Unified)"; font.family: "Segoe UI"; font.pixelSize: 12; font.weight: Font.DemiBold; color: m3Root.colOnLayer0 }
                                        Text { width: parent.width; elide: Text.ElideRight; text: "DWM thumbnail on hover when Bar + Dock are merged"; font.family: "Segoe UI"; font.pixelSize: 10; color: m3Root.colOnLayer1; opacity: 0.72 }
                                    }
                                }
                                Rectangle {
                                    id: prevUniSwitch
                                    anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                                    width: 44; height: 24; radius: 12
                                    color: m3Root.previewUnified ? m3Root.colPrimary : m3Root.colSurfaceVariant
                                    Rectangle {
                                        width: 18; height: 18; radius: 9; anchors.verticalCenter: parent.verticalCenter
                                        x: m3Root.previewUnified ? 23 : 3
                                        color: m3Root.previewUnified ? m3Root.colOnPrimary : m3Root.colOnLayer1
                                        Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                                    }
                                }
                                MouseArea {
                                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                    onClicked: m3Root.setPreviewUnified(!m3Root.previewUnified)
                                }
                            }
                        }
                    }

                    // =========================================================
                    // SECTION 3: Appearance & Widgets
                    // =========================================================
                    Rectangle {
                        width: parent.width
                        height: appSecCol.implicitHeight + 28
                        radius: 20
                        color: m3Root.colLayer2
                        border.width: 1; border.color: m3Root.colLayer0Border

                        Column {
                            id: appSecCol
                            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 }
                            spacing: 8

                            Row {
                                spacing: 8
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    font.family: m3Root.iconFontName; font.pixelSize: 17
                                    text: m3Root.hasSymbols ? "tune" : "✦"
                                    color: m3Root.colPrimary
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "Appearance & Widgets"
                                    font.family: "Segoe UI"; font.pixelSize: 13; font.weight: Font.Bold
                                    color: m3Root.colOnLayer0
                                }
                            }

                            // Start with Windows (Global across all themes)
                            Rectangle {
                                width: parent.width; height: 48; radius: 14
                                color: m3Root.colLayer0
                                Row {
                                    anchors { left: parent.left; leftMargin: 12; right: startupSwitch.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                                    Column {
                                        width: parent.width; spacing: 1
                                        Text { text: "Start with Windows"; font.family: "Segoe UI"; font.pixelSize: 12; font.weight: Font.DemiBold; color: m3Root.colOnLayer0 }
                                        Text { width: parent.width; elide: Text.ElideRight; text: "Launch SekaiDesk on login · shared across all themes"; font.family: "Segoe UI"; font.pixelSize: 10; color: m3Root.colOnLayer1; opacity: 0.72 }
                                    }
                                }
                                Rectangle {
                                    id: startupSwitch
                                    anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                                    width: 44; height: 24; radius: 12
                                    color: SystemControl.launchAtStartup ? m3Root.colPrimary : m3Root.colSurfaceVariant
                                    Rectangle {
                                        width: 18; height: 18; radius: 9; anchors.verticalCenter: parent.verticalCenter
                                        x: SystemControl.launchAtStartup ? 23 : 3
                                        color: SystemControl.launchAtStartup ? m3Root.colOnPrimary : m3Root.colOnLayer1
                                        Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                                    }
                                }
                                MouseArea {
                                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                    onClicked: Qt.callLater(() => SystemControl.toggleLaunchAtStartup())
                                }
                            }

                            // Global Theme Color
                            Rectangle {
                                width: parent.width; height: 48; radius: 14
                                color: m3Root.colLayer0
                                Row {
                                    anchors { left: parent.left; leftMargin: 12; right: globEditBtn.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                                    spacing: 10
                                    Rectangle {
                                        width: 22; height: 22; radius: 11; anchors.verticalCenter: parent.verticalCenter
                                        color: m3Root.colPrimary
                                        border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.35)
                                    }
                                    Column {
                                        width: parent.width - 32; spacing: 1
                                        Text { text: "Global Theme Color"; font.family: "Segoe UI"; font.pixelSize: 12; font.weight: Font.DemiBold; color: m3Root.colOnLayer0 }
                                        Text {
                                            width: parent.width; elide: Text.ElideRight
                                            text: m3Root.globalUseSyncedColor ? "Synced with Wallpaper" : ("Custom: " + m3Root.globalCustomHex)
                                            font.family: "Segoe UI"; font.pixelSize: 10; color: m3Root.colOnLayer1; opacity: 0.72
                                        }
                                    }
                                }
                                Rectangle {
                                    id: globEditBtn
                                    anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
                                    width: 60; height: 28; radius: 14
                                    color: globEditMa.containsMouse ? m3Root.colPrimary : m3Root.colPrimaryContainer
                                    Text {
                                        anchors.centerIn: parent
                                        text: "Edit"
                                        font.family: "Segoe UI"; font.pixelSize: 11; font.weight: Font.Bold
                                        color: globEditMa.containsMouse ? m3Root.colOnPrimary : m3Root.colPrimary
                                    }
                                    MouseArea {
                                        id: globEditMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: Qt.callLater(() => m3Root.openWidgetColorEditor("", "All Theme"))
                                    }
                                }
                            }

                            // Live Wallpaper Color Sync (Wallpaper Engine / Lively / Dynamic)
                            Rectangle {
                                width: parent.width; height: 52; radius: 14
                                color: m3Root.colLayer0
                                Row {
                                    anchors { left: parent.left; leftMargin: 12; right: liveWpRightRow.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                                    Column {
                                        width: parent.width; spacing: 1
                                        Text { text: "Live Wallpaper Color Sync"; font.family: "Segoe UI"; font.pixelSize: 12; font.weight: Font.DemiBold; color: m3Root.colOnLayer0 }
                                        Text {
                                            width: parent.width; elide: Text.ElideRight
                                            text: WallpaperService.liveWallpaperSource !== ""
                                                  ? ("Active: " + WallpaperService.liveWallpaperSource)
                                                  : "Wallpaper Engine · Lively · Dynamic wallpapers"
                                            font.family: "Segoe UI"; font.pixelSize: 10; color: m3Root.colOnLayer1; opacity: 0.72
                                        }
                                    }
                                }
                                Row {
                                    id: liveWpRightRow
                                    anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
                                    spacing: 8
                                    Rectangle {
                                        width: 50; height: 26; radius: 13; anchors.verticalCenter: parent.verticalCenter
                                        color: liveWpSyncMa.containsMouse ? m3Root.colPrimary : m3Root.colPrimaryContainer
                                        Text {
                                            anchors.centerIn: parent; text: "Sync"
                                            font.family: "Segoe UI"; font.pixelSize: 11; font.weight: Font.Bold
                                            color: liveWpSyncMa.containsMouse ? m3Root.colOnPrimary : m3Root.colPrimary
                                        }
                                        MouseArea {
                                            id: liveWpSyncMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                            onClicked: Qt.callLater(() => {
                                                const pal = WallpaperService.extractCurrentPalette()
                                                if (pal && pal.accentA && m3Root.themeHub)
                                                    m3Root.themeHub.applyWallpaperPalette(pal)
                                            })
                                        }
                                    }
                                    Rectangle {
                                        id: m3LiveWpSwitch
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: 44; height: 24; radius: 12
                                        color: WallpaperService.liveWallpaperSync ? m3Root.colPrimary : m3Root.colSurfaceVariant
                                        Rectangle {
                                            width: 18; height: 18; radius: 9; anchors.verticalCenter: parent.verticalCenter
                                            x: WallpaperService.liveWallpaperSync ? 23 : 3
                                            color: WallpaperService.liveWallpaperSync ? m3Root.colOnPrimary : m3Root.colOnLayer1
                                            Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                                        }
                                        MouseArea {
                                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                            onClicked: WallpaperService.setLiveWallpaperSync(!WallpaperService.liveWallpaperSync)
                                        }
                                    }
                                }
                            }

                            // Bundled Portable Terminal & Color Sync (Alacritty + Windows Terminal)
                            Rectangle {
                                visible: typeof TerminalService !== "undefined"
                                width: parent.width
                                height: termSecCol.implicitHeight + 24
                                radius: 16
                                color: m3Root.colLayer0
                                border.width: 1; border.color: m3Root.colLayer0Border

                                Column {
                                    id: termSecCol
                                    anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
                                    spacing: 10

                                    Item {
                                        width: parent.width; height: 32
                                        Row {
                                            anchors { left: parent.left; right: termActRow.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                                            spacing: 8
                                            Text {
                                                anchors.verticalCenter: parent.verticalCenter
                                                font.family: m3Root.iconFontName; font.pixelSize: 18
                                                text: m3Root.hasSymbols ? "terminal" : ">_"
                                                color: m3Root.colPrimary
                                            }
                                            Column {
                                                width: parent.width - 26; spacing: 1
                                                Text {
                                                    width: parent.width; elide: Text.ElideRight
                                                    text: "Sekai Terminal (Ctrl+Alt+Enter)"
                                                    font.family: "Segoe UI"; font.pixelSize: 12; font.weight: Font.Bold
                                                    color: m3Root.colOnLayer0
                                                }
                                                Text {
                                                    width: parent.width; elide: Text.ElideRight
                                                    text: (typeof TerminalService !== "undefined") ? TerminalService.statusText : ""
                                                    font.family: "Segoe UI"; font.pixelSize: 10
                                                    color: m3Root.colOnLayer1; opacity: 0.72
                                                }
                                            }
                                        }
                                        Row {
                                            id: termActRow
                                            anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; spacing: 6
                                            Rectangle {
                                                width: 48; height: 26; radius: 13
                                                color: termOpenMa.containsMouse ? m3Root.colPrimary : m3Root.colPrimaryContainer
                                                Text { anchors.centerIn: parent; text: "Open"; font.family: "Segoe UI"; font.pixelSize: 11; font.weight: Font.Bold; color: termOpenMa.containsMouse ? m3Root.colOnPrimary : m3Root.colPrimary }
                                                MouseArea { id: termOpenMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Qt.callLater(() => TerminalService.launchTerminal()) }
                                            }
                                            Rectangle {
                                                width: 52; height: 26; radius: 13
                                                color: termDirMa.containsMouse ? m3Root.colPrimaryContainer : m3Root.colLayer2
                                                Text { anchors.centerIn: parent; text: "Folder"; font.family: "Segoe UI"; font.pixelSize: 11; font.weight: Font.DemiBold; color: m3Root.colOnLayer0 }
                                                MouseArea { id: termDirMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Qt.callLater(() => TerminalService.openConfigFolder()) }
                                            }
                                        }
                                    }

                                    Row {
                                        width: parent.width; spacing: 6
                                        Repeater {
                                            model: [
                                                { id: "alacritty", lbl: "Alacritty (Bundled)" },
                                                { id: "wt",        lbl: "Windows Terminal" }
                                            ]
                                            delegate: Rectangle {
                                                required property var modelData
                                                readonly property bool isSel: (typeof TerminalService !== "undefined") && TerminalService.preferredTerminal === modelData.id
                                                width: (parent.width - 6) * 0.5; height: 30; radius: 12
                                                color: isSel ? m3Root.colPrimary : (termPrefMa.containsMouse ? m3Root.colPrimaryContainer : m3Root.colLayer2)
                                                border.width: 1; border.color: isSel ? m3Root.colPrimary : m3Root.colLayer0Border
                                                Text {
                                                    anchors.centerIn: parent; text: modelData.lbl
                                                    font.family: "Segoe UI"; font.pixelSize: 11; font.weight: Font.Bold
                                                    color: isSel ? m3Root.colOnPrimary : m3Root.colOnLayer0
                                                }
                                                MouseArea {
                                                    id: termPrefMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                                    onClicked: TerminalService.setPreferredTerminal(modelData.id)
                                                }
                                            }
                                        }
                                    }

                                    // Toggle: Sync Terminal Colors
                                    Rectangle {
                                        width: parent.width; height: 42; radius: 12; color: m3Root.colLayer2
                                        Row {
                                            anchors { left: parent.left; leftMargin: 10; right: termSyncSw.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                                            Column {
                                                width: parent.width; spacing: 0
                                                Text { text: "Sync Terminal Colors"; font.family: "Segoe UI"; font.pixelSize: 11; font.weight: Font.DemiBold; color: m3Root.colOnLayer0 }
                                                Text { width: parent.width; elide: Text.ElideRight; text: "Live-reload Alacritty TOML with wallpaper palette"; font.family: "Segoe UI"; font.pixelSize: 10; color: m3Root.colOnLayer1; opacity: 0.72 }
                                            }
                                        }
                                        Rectangle {
                                            id: termSyncSw
                                            anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
                                            width: 42; height: 22; radius: 11
                                            color: (typeof TerminalService !== "undefined" && TerminalService.syncColorsEnabled) ? m3Root.colPrimary : m3Root.colSurfaceVariant
                                            Rectangle {
                                                width: 16; height: 16; radius: 8; anchors.verticalCenter: parent.verticalCenter
                                                x: (typeof TerminalService !== "undefined" && TerminalService.syncColorsEnabled) ? 23 : 3
                                                color: (typeof TerminalService !== "undefined" && TerminalService.syncColorsEnabled) ? m3Root.colOnPrimary : m3Root.colOnLayer1
                                                Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                                            }
                                        }
                                        MouseArea {
                                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                            onClicked: TerminalService.setSyncColorsEnabled(!TerminalService.syncColorsEnabled)
                                        }
                                    }

                                    // Toggle: Sync Windows Terminal (when wt is installed)
                                    Rectangle {
                                        visible: typeof TerminalService !== "undefined" && TerminalService.hasWindowsTerminal
                                        width: parent.width; height: 42; radius: 12; color: m3Root.colLayer2
                                        Row {
                                            anchors { left: parent.left; leftMargin: 10; right: wtSyncSw.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                                            Column {
                                                width: parent.width; spacing: 0
                                                Text { text: "Sync Windows Terminal"; font.family: "Segoe UI"; font.pixelSize: 11; font.weight: Font.DemiBold; color: m3Root.colOnLayer0 }
                                                Text { width: parent.width; elide: Text.ElideRight; text: "Update \"SekaiDesk\" colorScheme in settings.json"; font.family: "Segoe UI"; font.pixelSize: 10; color: m3Root.colOnLayer1; opacity: 0.72 }
                                            }
                                        }
                                        Rectangle {
                                            id: wtSyncSw
                                            anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
                                            width: 42; height: 22; radius: 11
                                            color: (typeof TerminalService !== "undefined" && TerminalService.syncWindowsTerminal) ? m3Root.colPrimary : m3Root.colSurfaceVariant
                                            Rectangle {
                                                width: 16; height: 16; radius: 8; anchors.verticalCenter: parent.verticalCenter
                                                x: (typeof TerminalService !== "undefined" && TerminalService.syncWindowsTerminal) ? 23 : 3
                                                color: (typeof TerminalService !== "undefined" && TerminalService.syncWindowsTerminal) ? m3Root.colOnPrimary : m3Root.colOnLayer1
                                                Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                                            }
                                        }
                                        MouseArea {
                                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                            onClicked: TerminalService.setSyncWindowsTerminal(!TerminalService.syncWindowsTerminal)
                                        }
                                    }
                                }
                            }

                            // Media Widget Auto-Hide
                            Rectangle {
                                width: parent.width; height: 48; radius: 14
                                color: m3Root.colLayer0
                                Row {
                                    anchors { left: parent.left; leftMargin: 12; right: mediaAhSwitch.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                                    Column {
                                        width: parent.width; spacing: 1
                                        Text { text: "Auto-Hide Media Widget"; font.family: "Segoe UI"; font.pixelSize: 12; font.weight: Font.DemiBold; color: m3Root.colOnLayer0 }
                                        Text { width: parent.width; elide: Text.ElideRight; text: "Show only when playing media or hovering"; font.family: "Segoe UI"; font.pixelSize: 10; color: m3Root.colOnLayer1; opacity: 0.72 }
                                    }
                                }
                                Rectangle {
                                    id: mediaAhSwitch
                                    anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                                    width: 44; height: 24; radius: 12
                                    color: m3Root.mediaAutoHide ? m3Root.colPrimary : m3Root.colSurfaceVariant
                                    Rectangle {
                                        width: 18; height: 18; radius: 9; anchors.verticalCenter: parent.verticalCenter
                                        x: m3Root.mediaAutoHide ? 23 : 3
                                        color: m3Root.mediaAutoHide ? m3Root.colOnPrimary : m3Root.colOnLayer1
                                        Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                                    }
                                }
                                MouseArea {
                                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                    onClicked: m3Root.setMediaAutoHide(!m3Root.mediaAutoHide)
                                }
                            }

                            // Rounded Screen Corners
                            Rectangle {
                                width: parent.width; height: 48; radius: 14
                                color: m3Root.colLayer0
                                Row {
                                    anchors { left: parent.left; leftMargin: 12; right: cornersSwitch.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                                    Column {
                                        width: parent.width; spacing: 1
                                        Text { text: "Rounded Screen Corners"; font.family: "Segoe UI"; font.pixelSize: 12; font.weight: Font.DemiBold; color: m3Root.colOnLayer0 }
                                        Text { width: parent.width; elide: Text.ElideRight; text: "18px rounded screen corner overlay"; font.family: "Segoe UI"; font.pixelSize: 10; color: m3Root.colOnLayer1; opacity: 0.72 }
                                    }
                                }
                                Rectangle {
                                    id: cornersSwitch
                                    anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                                    width: 44; height: 24; radius: 12
                                    color: m3Root.cornersEnabled ? m3Root.colPrimary : m3Root.colSurfaceVariant
                                    Rectangle {
                                        width: 18; height: 18; radius: 9; anchors.verticalCenter: parent.verticalCenter
                                        x: m3Root.cornersEnabled ? 23 : 3
                                        color: m3Root.cornersEnabled ? m3Root.colOnPrimary : m3Root.colOnLayer1
                                        Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                                    }
                                }
                                MouseArea {
                                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                    onClicked: m3Root.setCornersEnabled(!m3Root.cornersEnabled)
                                }
                            }

                            // Widget Edit & Resize Mode
                            Rectangle {
                                width: parent.width; height: 48; radius: 14
                                color: m3Root.colLayer0
                                Row {
                                    anchors { left: parent.left; leftMargin: 12; right: editSwitch.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                                    Column {
                                        width: parent.width; spacing: 1
                                        Text { text: "Widget Edit & Resize Mode"; font.family: "Segoe UI"; font.pixelSize: 12; font.weight: Font.DemiBold; color: m3Root.colOnLayer0 }
                                        Text { width: parent.width; elide: Text.ElideRight; text: "Show corner handles & edit chrome · Right-click for color"; font.family: "Segoe UI"; font.pixelSize: 10; color: m3Root.colOnLayer1; opacity: 0.72 }
                                    }
                                }
                                Rectangle {
                                    id: editSwitch
                                    anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                                    width: 44; height: 24; radius: 12
                                    color: m3Root.widgetEditMode ? m3Root.colPrimary : m3Root.colSurfaceVariant
                                    Rectangle {
                                        width: 18; height: 18; radius: 9; anchors.verticalCenter: parent.verticalCenter
                                        x: m3Root.widgetEditMode ? 23 : 3
                                        color: m3Root.widgetEditMode ? m3Root.colOnPrimary : m3Root.colOnLayer1
                                        Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                                    }
                                }
                                MouseArea {
                                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                    onClicked: m3Root.widgetEditMode = !m3Root.widgetEditMode
                                }
                            }
                        }
                    }
                }
            }

            // Footer Buttons
            Item {
                width: parent.width; height: 36
                Rectangle {
                    anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
                    width: 168; height: 34; radius: 17
                    color: resetAllMa.containsMouse ? m3Root.colPrimaryContainer : m3Root.colLayer2
                    Text {
                        anchors.centerIn: parent
                        text: "Reset Layout & Colors"
                        font.family: "Segoe UI"; font.pixelSize: 11; font.weight: Font.Bold
                        color: m3Root.colOnLayer0
                    }
                    MouseArea {
                        id: resetAllMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: Qt.callLater(() => m3Root.resetWidgetPositions())
                    }
                }

                Rectangle {
                    anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                    width: 104; height: 34; radius: 17
                    color: m3Root.colPrimary
                    Text {
                        anchors.centerIn: parent
                        text: "Done"
                        font.family: "Segoe UI"; font.pixelSize: 12; font.weight: Font.Bold
                        color: m3Root.colOnPrimary
                    }
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            m3Root.settingsModalClosedAt = Date.now()
                            m3Root.settingsModalOpen = false
                        }
                    }
                }
            }
        }
    }
}
