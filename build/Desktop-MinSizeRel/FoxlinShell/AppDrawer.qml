import QtQuick
import QtQuick.Controls

Item {
    id: root
    property var appsModel
    signal launchApp(string appId)
    signal closeRequested()

    property real _startY: 0
    property bool _tracking: false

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

    Rectangle {
        anchors.fill: parent
        radius: 24
        color: "#1a1a1a"
        border.color: "#2a2a2a"
        border.width: 1

        GridView {
            anchors.top: parent.top
            anchors.topMargin: 36
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 20

            cellWidth: Math.max(128, width / 8)
            cellHeight: 128
            model: root.appsModel

            delegate: AppTile {
                width: parent.cellWidth - 16
                height: parent.cellHeight - 16
                title: model.title
                iconText: model.iconText
                onClicked: root.launchApp(model.appId)
            }
        }
    }
}
