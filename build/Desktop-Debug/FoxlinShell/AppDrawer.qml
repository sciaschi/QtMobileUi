import QtQuick
import QtQuick.Controls
import QtQuick.Effects

Item {
    id: root
    property var appsModel
    signal launchApp(string appId)
    signal closeRequested()

    property Item blurSourceItem: null

    property real _startY: 0
    property bool _tracking: false

    property rect _srcRect: Qt.rect(0, 0, 0, 0)

    function updateSourceRect() {
        if (!blurSourceItem) {
            _srcRect = Qt.rect(0, 0, 0, 0)
            return
        }
        const p = root.mapToItem(blurSourceItem, 0, 0)
        _srcRect = Qt.rect(p.x, p.y, root.width, root.height)
    }

    Component.onCompleted: Qt.callLater(updateSourceRect)
    onWidthChanged: updateSourceRect()
    onHeightChanged: updateSourceRect()
    onBlurSourceItemChanged: updateSourceRect()

    MultiPointTouchArea {
        anchors.fill: parent
        maximumTouchPoints: 1
        onPressed: (points) => { _tracking = true; _startY = points[0].y }
        onReleased: (points) => {
            if (!_tracking) return
            _tracking = false
            const dy = points[0].y - _startY
            if (dy > 80) root.closeRequested()
        }
        onCanceled: { _tracking = false }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        onPressed: (m) => { _tracking = true; _startY = m.y }
        onReleased: (m) => {
            if (!_tracking) return
            _tracking = false
            const dy = m.y - _startY
            if (dy > 80) root.closeRequested()
        }
    }

    ShaderEffectSource {
        id: effectSource
        anchors.fill: parent
        sourceItem: blurSourceItem
        sourceRect: root._srcRect
        textureSize: Qt.size(width, height)
        visible: false
        live: true
        smooth: true
    }

    MultiEffect {
        anchors.fill: parent
        source: effectSource
        autoPaddingEnabled: true
        blurEnabled: true
        blurMax: 24
        blur: 1
    }

    Rectangle {
        anchors.fill: parent
        radius: 24
        color: "transparent"

        AppGrid {
            anchors.top: parent.top   // or your topBar.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 24
            blurSourceItem: wallpaper

            rows: 4
            cellW: 170
            cellH: 170
            spacing: 18
            holdMs: 280

            model: root.appsModel

            onLaunchApp: (appId) => root.launchApp(appId)
        }
    }
}
