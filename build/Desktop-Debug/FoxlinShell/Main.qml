import QtQuick
import QtQuick.Controls
import QtQuick.Window
import QtQuick.Effects

Window {
    id: win
    visible: true
    visibility: Window.FullScreen
    color: "#111"

    Keys.onEscapePressed: Qt.quit()

    Shortcut {
        sequence: "Ctrl+Q"
        onActivated: Qt.quit()
    }

    Image {
        id: wallpaper
        anchors.fill: parent
        source: "assets/wallpapers/wallpaper.jpg"
        fillMode: Image.PreserveAspectCrop
        smooth: true
        mipmap: true
        cache: true
    }

    StackView {
        id: stack
        anchors.fill: parent
        initialItem: HomeScreen {
            appsModel: AppModel
            onOpenDrawerRequested: appDrawer.open()
            onLaunchApp: (appId) => console.log("Launch from home:", appId)
        }
    }

    Drawer {
        id: appDrawer
        edge: Qt.BottomEdge
        width: parent.width
        height: parent.height

        modal: true
        interactive: true
        dragMargin: 0

        closePolicy: Popup.CloseOnPressOutside | Popup.CloseOnEscape

        AppDrawer {
            anchors.fill: parent
            appsModel: AppModel
            onCloseRequested: appDrawer.close()
            blurSourceItem: wallpaper
            onLaunchApp: (appId) => {
                console.log("Launch from drawer:", appId)
                appDrawer.close()
            }
        }
    }
}
