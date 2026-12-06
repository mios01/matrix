import QtQuick 2.4

// One falling column: a bright leading glyph and a fading trail above it.
Item {
    id: column

    property real sceneWidth: 1920
    property real sceneHeight: 1080
    property real cellWidth: 34
    property real cellHeight: 30
    property real scaleFactor: 1
    property real speed: 1
    property var colors: ({ head: "#eafff2", trail: "#00ff6a", glow: "#19ff7a" })
    property int lane: 0

    property int trailLength: 10 + Math.floor(Math.random() * 15)
    property real speedJitter: 0.55 + Math.random() * 0.95
    property real jitter: (Math.random() * 2 - 1) * cellWidth * 0.12
    property real headY: 0
    property bool placed: false

    width: cellWidth
    height: trailLength * cellHeight
    x: lane * cellWidth + jitter
    y: headY - height + cellHeight

    // A lane change slides the column to its new vertical line.
    Behavior on x {
        NumberAnimation { duration: 1800; easing.type: Easing.InOutQuad }
    }

    function randomGlyph() {
        var r = Math.random()
        if (r < 0.62) {
            // Half-width katakana, the glyphs most associated with the film.
            return String.fromCharCode(0xFF66 + Math.floor(Math.random() * 0x37))
        }
        if (r < 0.82) {
            return String.fromCharCode(0x30 + Math.floor(Math.random() * 10))
        }
        var letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
        return letters.charAt(Math.floor(Math.random() * letters.length))
    }

    function reset(initial) {
        if (initial) {
            headY = Math.random() * (sceneHeight + height)
        } else {
            headY = -height * (0.2 + Math.random() * 0.8)
        }
    }

    function placeIfNeeded() {
        if (!placed && sceneWidth > 0 && sceneHeight > 0 && cellHeight > 0) {
            placed = true
            reset(true)
        }
    }

    function advance(dt) {
        if (!placed) {
            placeIfNeeded()
            return
        }
        headY += dt * 90 * speed * speedJitter * scaleFactor
        if (headY > sceneHeight + 40) {
            reset(false)
        }
    }

    function mutate() {
        var count = 1 + Math.floor(Math.random() * 2)
        var i
        for (i = 0; i < count; i++) {
            var n = Math.floor(Math.random() * trailLength)
            var item = glyphRepeater.itemAt(n)
            if (item) item.text = randomGlyph()
        }
    }

    Component.onCompleted: placeIfNeeded()
    onSceneWidthChanged: placeIfNeeded()
    onSceneHeightChanged: placeIfNeeded()
    onCellHeightChanged: placeIfNeeded()

    Repeater {
        id: glyphRepeater
        model: column.trailLength

        Text {
            id: glyph
            width: column.cellWidth
            height: column.cellHeight
            y: (column.trailLength - 1 - index) * column.cellHeight

            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            font.family: "monospace"
            font.pixelSize: Math.max(8, Math.round(column.cellHeight * 0.82))

            text: "0"
            color: index === 0 ? column.colors.head : column.colors.trail
            opacity: index === 0 ? 1.0 : Math.max(0.04, Math.pow(1 - index / column.trailLength, 1.25) * 0.95)

            // A few glyphs are mirrored, as in the film's code rain.
            property bool mirrored: index > 0 && Math.random() < 0.08
            transform: Scale {
                xScale: glyph.mirrored ? -1 : 1
                origin.x: glyph.width / 2
                origin.y: glyph.height / 2
            }

            Component.onCompleted: glyph.text = column.randomGlyph()
        }
    }

    Timer {
        interval: 90 + Math.random() * 160
        running: true
        repeat: true
        onTriggered: column.mutate()
    }
}
