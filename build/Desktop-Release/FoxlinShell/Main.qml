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

    // Shared app list (Home + Drawer use the same model)
    ListModel {
        id: apps
        ListElement { appId: "settings"; title: "Settings"; iconText: "⚙" }
        ListElement { appId: "browser";  title: "Browser";  iconText: "🌐" }
        ListElement { appId: "files";    title: "Files";    iconText: "📁" }
        ListElement { appId: "terminal"; title: "Terminal"; iconText: "⌨" }
        ListElement { appId: "music";    title: "Music";    iconText: "🎵" }
        ListElement { appId: "camera";   title: "Camera";   iconText: "📷" }
        ListElement { appId: "notes";    title: "Notes";    iconText: "📝" }
        ListElement { appId: "store";    title: "Store";    iconText: "🛍" }
    }

    StackView {
        id: stack
        anchors.fill: parent
        initialItem: HomeScreen {
            appsModel: apps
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
        background: Item {
            anchors.fill: parent
            clip: true

            // Grab the part of the window *under* the drawer
            ShaderEffectSource {
                id: grab
                anchors.fill: parent

                // capture everything in the window (including your home screen)
                sourceItem: win.contentItem

                // only the region under the drawer (and track while it slides)
                sourceRect: Qt.rect(
                    0,
                    win.height - appDrawer.height * appDrawer.position,
                    win.width,
                    appDrawer.height
                )

                // Only update while the drawer is opening/open
                live: appDrawer.position > 0

                // BIG perf win: blur a lower-res texture
                textureSize: Qt.size(width / 2, height / 2)
            }

            MultiEffect {
                anchors.fill: parent
                source: grab
                blurEnabled: true
                blur: 1.0          // 0..1
                blurMax: 32        // pixel radius; 64 is heavier
                autoPaddingEnabled: false
            }

            // Optional “glass tint” overlay (makes it look like iOS/Android)
            Rectangle {
                anchors.fill: parent
                color: "#55FFFFFF"     // white tint w/ alpha
            }

            // Optional border
            Rectangle {
                anchors.fill: parent
                color: "transparent"
                border.width: 1
                border.color: "#33FFFFFF"
                radius: 24
            }
        }

        AppDrawer {
            anchors.fill: parent
            appsModel: apps
            onCloseRequested: appDrawer.close()
            onLaunchApp: (appId) => {
                console.log("Launch from drawer:", appId)
                appDrawer.close()
            }
        }
    }
}
