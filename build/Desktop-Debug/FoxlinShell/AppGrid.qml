import QtQuick
import QtQuick.Controls

Flickable {
    id: grid
    clip: true

    property var model

    property int rows: 4
    property int cellW: 170
    property int cellH: 170
    property int spacing: 18

    property int holdMs: 260

    property bool padToFullColumns: true

    property Item blurSourceItem: null

    signal launchApp(string appId)



    readonly property int realCount: model ? model.rowCount() : 0
    readonly property int paddedCount: {
        if (!padToFullColumns) return realCount
        if (realCount === 0) return 0
        return Math.ceil(realCount / rows) * rows
    }
    readonly property int columns: rows > 0 ? Math.ceil(Math.max(paddedCount, 1) / rows) : 0

    contentWidth: Math.max(width, columns * (cellW + spacing) - spacing)
    contentHeight: rows * (cellH + spacing) - spacing
    flickableDirection: Flickable.HorizontalFlick

    boundsBehavior: Flickable.DragOverBounds
    boundsMovement: Flickable.FollowBoundsBehavior

    property bool draggingAny: false
    interactive: !draggingAny

    readonly property real minX: 0
    readonly property real maxX: Math.max(0, contentWidth - width)

    onMovementEnded: {
        if (contentX < minX) bounceX.to = minX, bounceX.start()
        else if (contentX > maxX) bounceX.to = maxX, bounceX.start()
    }

    NumberAnimation {
        id: bounceX
        target: grid
        property: "contentX"
        duration: 220
        easing.type: Easing.OutCubic
    }

    Item {
        id: content
        width: grid.contentWidth
        height: grid.contentHeight

        Repeater {
            model: grid.paddedCount

            delegate: Item {
                id: slot
                width: grid.cellW
                height: grid.cellH

                readonly property bool isReal: index < AppModel.rowCount()
                readonly property int col: Math.floor(index / grid.rows)
                readonly property int row: index % grid.rows
                readonly property bool tileApp: isReal ? AppModel.get(index) : null

                readonly property real lx: col * (grid.cellW + grid.spacing)
                readonly property real ly: row * (grid.cellH + grid.spacing)

                // drag state
                property bool dragging: false
                property real dragX: lx
                property real dragY: ly
                property real grabOffX: 0
                property real grabOffY: 0

                x: dragging ? dragX : lx
                y: dragging ? dragY : ly
                z: dragging ? 1000 : 0

                Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                Behavior on y { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

                AppTile {
                    id: appTile
                    anchors.fill: parent
                    visible: slot.isReal
                    enabled: slot.isReal

                    blurSourceItem: grid.blurSourceItem
                    scrollX: grid.contentX
                    scrollY: grid.contentY
                    title: slot.isReal ? tileApp.name : ""
                    iconSource: slot.isReal ? "image://appicon/" + index : null
                    onClicked: AppModel.launch(index)
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: slot.isReal
                    preventStealing: slot.dragging
                    pressAndHoldInterval: grid.holdMs

                    onPressed: (mouse) => {
                        slot.grabOffX = mouse.x
                        slot.grabOffY = mouse.y
                    }

                    onPressAndHold: {
                        slot.dragging = true
                        grid.draggingAny = true

                        slot.dragX = slot.lx
                        slot.dragY = slot.ly
                    }

                    onPositionChanged: (mouse) => {
                        if (!slot.dragging) return
                        slot.dragX = slot.lx + (mouse.x - slot.grabOffX)
                        slot.dragY = slot.ly + (mouse.y - slot.grabOffY)
                    }

                    onReleased: {
                        if (!slot.dragging) {
                            grid.launchApp(grid.model.get(index).appId)
                            return
                        }

                        const pitchX = grid.cellW + grid.spacing
                        const pitchY = grid.cellH + grid.spacing

                        const cx = slot.dragX + slot.width * 0.5
                        const cy = slot.dragY + slot.height * 0.5

                        let dropCol = Math.floor((cx + pitchX * 0.5) / pitchX)
                        let dropRow = Math.floor((cy + pitchY * 0.5) / pitchY)

                        dropCol = Math.max(0, Math.min(dropCol, grid.columns - 1))
                        dropRow = Math.max(0, Math.min(dropRow, grid.rows - 1))

                        let dropIndex = dropCol * grid.rows + dropRow
                        dropIndex = Math.max(0, Math.min(dropIndex, grid.realCount - 1))

                        const fromIndex = index
                        if (grid.model && fromIndex !== dropIndex) {
                            grid.model.move(fromIndex, dropIndex, 1)
                        }

                        slot.dragging = false
                        grid.draggingAny = false
                    }
                }
            }
        }
    }
}
