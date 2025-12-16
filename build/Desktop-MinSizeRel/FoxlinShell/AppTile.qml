import QtQuick
import QtQuick.Controls
import QtQuick.Effects

Item {
    id: root
    width: 128
    height: 128

    property string title: "App"
    property string iconText: "⬛"
    property Item blurSourceItem: null

    signal clicked()

    Rectangle {
        anchors.fill: parent
        radius: 20
        color: "#1c1c1c"
        border.color: "#2a2a2a"
        border.width: 1

        ShaderEffectSource {
            id: effectSource
            anchors.fill: parent
            sourceItem: root.blurSourceItem

            property point p: root.mapToItem(root.blurSourceItem, 0, 0)
            sourceRect: Qt.rect(p.x, p.y, root.width, root.panelHeight)
            visible: false
        }

        MultiEffect {
            anchors.fill: effectSource
            source: effectSource
            autoPaddingEnabled: true
            blurEnabled: true
            blurMax: 24
            blur: 0.35
        }

        Rectangle {
            anchors.fill: parent
            radius: 20
            color: "transparent"
            border.width: 1
            border.color: "#40FFFFFF"
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.clicked()
    }
}
