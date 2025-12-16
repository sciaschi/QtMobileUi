import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    property var appsModel
    signal launchApp(string appId)
    signal openDrawerRequested()

    property real _startY: 0
    property bool _tracking: false

    MultiPointTouchArea {
        anchors.fill: parent
        maximumTouchPoints: 1

        onPressed: (points) => {
            _tracking = true
            _startY = points[0].y
        }
        onReleased: (points) => {
            if (!_tracking) return
            _tracking = false
            const endY = points[0].y
            const dy = endY - _startY
            if (dy < -80) root.openDrawerRequested()
        }
        onCanceled: { _tracking = false }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        propagateComposedEvents: true

        onPressed: (m) => { _startY = m.y; _tracking = true }
        onReleased: (m) => {
            if (!_tracking) return
            _tracking = false
            const dy = m.y - _startY
            if (dy < -80) root.openDrawerRequested()
        }
    }

    Image {
        id: wallpaper
        anchors.fill: parent
        source: "assets/wallpapers/wallpaper.jpg"
        fillMode: Image.PreserveAspectCrop
        smooth: true
        cache: true
    }

    Rectangle {
        id: header
        anchors.top: parent.top
        color: "#55000000"
        height: dateText.contentHeight + timeText.contentHeight + 20

        Text {
            id: dateText
            anchors.top: parent.top
            anchors.left: parent.right
            anchors.margins: 25
            font.pixelSize: 80
            color: "white"

            property var currentTime: new Date()

            text: Qt.formatDateTime(currentTime, "ddd MMM d, yyyy")
        }

        Text {
            id: timeText
            anchors.top: dateText.bottom
            anchors.left: parent.left
            anchors.margins: 25
            font.pixelSize: 80
            color: "white"

            property var currentTime: new Date()

            text: Qt.formatDateTime(currentTime, "hh:mm:ss A")
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            var now = new Date();
            timeText.text = Qt.formatDateTime(now, "hh:mm:ss A")
            dateText.text = Qt.formatDateTime(now, "ddd MMM d, yyyy")
        }
    }

    AppGrid {
        anchors.top: header.bottom   // or your topBar.bottom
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
