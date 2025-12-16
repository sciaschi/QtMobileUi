import QtQuick
import QtQuick.Controls
import QtQuick.Effects

Item {
    id: root
    width: 128
    height: 128

    property string title: ""
    property string iconSource: ""
    property Item blurSourceItem: null
    property real scrollX: 0
    property real scrollY: 0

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
    onXChanged: Qt.callLater(updateSourceRect)
    onYChanged: Qt.callLater(updateSourceRect)
    onWidthChanged: updateSourceRect()
    onHeightChanged: updateSourceRect()
    onBlurSourceItemChanged: updateSourceRect()
    onScrollXChanged: updateSourceRect()
    onScrollYChanged: updateSourceRect()

    signal clicked()

    Rectangle {
        id: appTileRect
        anchors.fill: parent
        radius: 10
        color: "transparent"
        clip: true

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
            radius: 20
            color: "transparent"
            border.width: 1
            border.color: "#40FFFFFF"

            Image {
                width: root.width
                height: root.height
                source: root.iconSource
                fillMode: Image.PreserveAspectFit
                smooth: true
            }
        }

        Text {
            text: root.title
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.clicked()
    }
}
