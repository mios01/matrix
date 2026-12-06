import QtQuick 2.4

// One falling column in a perspective field: a bright leading glyph, a fading
// trail, and a depth that scales it toward the viewer.
Item {
    id: column

    property real sceneWidth: 1920
    property real sceneHeight: 1080
    property real cellWidth: 32
    property real cellHeight: 28
    property real scaleFactor: 1
    property real speed: 1
    property var colors: ({ head: "#eafff2", trail: "#00ff6a", glow: "#19ff7a" })

    property real nearDepth: 0.50
    property real farDepth: 3.0
    property real fallBase: 135
    property real forwardBase: 0.20

    property real depth: 1.0
    property real worldX: 0
    property real worldY: 0
    property real horizontalOffset: 0

    property int trailLength: 10 + Math.floor(Math.random() * 15)
    property real speedJitter: 0.8 + Math.random() * 0.4
    property bool placed: false
    property int shuffleGeneration: 0

    property real depthScale: 1 / depth
    property real headScreenX: sceneWidth / 2 + worldX * depthScale
    property real headScreenY: sceneHeight / 2 + worldY * depthScale

    width: cellWidth
    height: trailLength * cellHeight
    x: headScreenX - (width / 2) * depthScale + horizontalOffset
    y: headScreenY - (height - cellHeight / 2) * depthScale
    scale: depthScale
    transformOrigin: Item.TopLeft

    // Nearer columns draw on top of farther ones.
    z: Math.round((farDepth + 1 - depth) * 100)
    opacity: Math.min(1, 0.38 + depthScale * 0.55)

    NumberAnimation {
        id: offsetAnimation
        target: column
        property: "horizontalOffset"
        duration: 1800
        easing.type: Easing.InOutQuad
    }

    function randomGlyph() {
        var r = Math.random()
        if (r < 0.62) {
            return String.fromCharCode(0xFF66 + Math.floor(Math.random() * 0x37))
        }
        if (r < 0.82) {
            return String.fromCharCode(0x30 + Math.floor(Math.random() * 10))
        }
        var letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
        return letters.charAt(Math.floor(Math.random() * letters.length))
    }

    function reset(initial) {
        if (sceneWidth <= 0 || sceneHeight <= 0 || cellHeight <= 0) return

        if (initial) {
            depth = nearDepth + Math.random() * (farDepth - nearDepth)
        } else {
            depth = farDepth + Math.random() * 0.4
            speedJitter = 0.8 + Math.random() * 0.4
        }

        var s = 1 / depth
        var sx
        var sy
        if (initial) {
            // Fill the screen immediately on the first frame.
            sx = Math.random() * sceneWidth
            sy = Math.random() * sceneHeight
        } else {
            // New drops emerge near the vanishing point and zoom outward.
            var angle = Math.random() * 6.283185
            var radius = Math.sqrt(Math.random()) * Math.min(sceneWidth, sceneHeight) * 0.20
            sx = sceneWidth / 2 + Math.cos(angle) * radius
            sy = sceneHeight / 2 + Math.sin(angle) * radius
        }
        worldX = (sx - sceneWidth / 2) / s
        worldY = (sy - sceneHeight / 2) / s
        horizontalOffset = 0
        offsetAnimation.stop()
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
        var v = speed * speedJitter
        worldY += dt * fallBase * scaleFactor * v
        depth -= dt * forwardBase * v

        var s = depthScale
        var sx = sceneWidth / 2 + worldX * s
        var sy = sceneHeight / 2 + worldY * s
        if (depth < nearDepth || sx < -sceneWidth * 0.2 || sx > sceneWidth * 1.2 || sy > sceneHeight + 80) {
            reset(false)
        }
    }

    // Move this vertical line to a new horizontal position, gliding there.
    function reshuffleHorizontal() {
        if (!placed) return
        var s = depthScale
        var oldX = sceneWidth / 2 + worldX * s
        var newScreenX = (0.08 + Math.random() * 0.84) * sceneWidth
        var newWorldX = (newScreenX - sceneWidth / 2) / s
        var freshX = sceneWidth / 2 + newWorldX * s
        worldX = newWorldX
        horizontalOffset += oldX - freshX
        offsetAnimation.from = horizontalOffset
        offsetAnimation.to = 0
        offsetAnimation.start()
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
    onSceneWidthChanged: if (placed) reset(true); else placeIfNeeded()
    onSceneHeightChanged: if (placed) reset(true); else placeIfNeeded()
    onCellHeightChanged: placeIfNeeded()
    onShuffleGenerationChanged: if (shuffleGeneration > 0 && placed) reshuffleHorizontal()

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
