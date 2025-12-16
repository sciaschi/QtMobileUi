import QtQuick
import QtQuick.Controls

Flickable {
    id: grid
    clip: true

    // ListModel with roles: appId, title, iconText
    property var model

    property int rows: 4
    property int cellW: 170
    property int cellH: 170
    property int spacing: 18

    // long-press to start drag
    property int holdMs: 260

    // pad with empty slots so the last column is full (4 rows)
    property bool padToFullColumns: true

    property Item blurSourceItem: null

    signal launchApp(string appId)

    readonly property int realCount: model ? model.count : 0
    readonly property int paddedCount: {
        if (!padToFullColumns) return realCount
        if (realCount === 0) return 0
        return Math.ceil(realCount / rows) * rows
    }
    readonly property int columns: rows > 0 ? Math.ceil(Math.max(paddedCount, 1) / rows) : 0

    // horizontal scrolling
    contentWidth: Math.max(width, columns * (cellW + spacing) - spacing)
    contentHeight: rows * (cellH + spacing) - spacing
    flickableDirection: Flickable.HorizontalFlick

    // allow dragging past bounds; we'll animate back ourselves
    boundsBehavior: Flickable.DragOverBounds
    boundsMovement: Flickable.FollowBoundsBehavior

    // when dragging an item, disable scrolling
    property bool draggingAny: false
    interactive: !draggingAny

    // “spring back” if user drags past ends (Samsung feel)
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

                readonly property bool isReal: index < grid.realCount
                readonly property int col: Math.floor(index / grid.rows)
                readonly property int row: index % grid.rows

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
                    anchors.fill: parent
                    visible: slot.isReal
                    enabled: slot.isReal

                    blurSourceItem: grid.blurSourceItem

                    title: slot.isReal ? grid.model.get(index).title : ""
                    iconText: slot.isReal ? grid.model.get(index).iconText : ""
                }

                // Long-press drag + click, without killing Flickable scrolling
                MouseArea {
                    anchors.fill: parent
                    enabled: slot.isReal
                    preventStealing: slot.dragging   // only “lock” when dragging
                    pressAndHoldInterval: grid.holdMs

                    onPressed: {
                        // record grab offset inside the tile
                        slot.grabOffX = mouse.x
                        slot.grabOffY = mouse.y
                    }

                    onPressAndHold: {
                        slot.dragging = true
                        grid.draggingAny = true

                        // start at snapped position
                        slot.dragX = slot.lx
                        slot.dragY = slot.ly
                    }

                    onPositionChanged: {
                        if (!slot.dragging) return
                        // move tile in content coordinates (grid is not scrolling while dragging)
                        slot.dragX = slot.lx + (mouse.x - slot.grabOffX)
                        slot.dragY = slot.ly + (mouse.y - slot.grabOffY)
                    }

                    onReleased: {
                        if (!slot.dragging) {
                            // normal tap/click
                            grid.launchApp(grid.model.get(index).appId)
                            return
                        }

                        // DROP: snap to nearest cell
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

                        // end drag (snaps back via Behaviors)
                        slot.dragging = false
                        grid.draggingAny = false
                    }
                }
            }
        }
    }
}
