import QtQuick 2.4

// A 3D field of falling code. Columns have depth, perspective-scale toward the
// viewer, and are periodically shifted horizontally for OLED care.
Item {
    id: scene

    property int level: 1
    property string choice: ""
    property real elapsed: 0

    property string paletteName: {
        var m = /(?:^|&)palette=([a-z]+)/.exec(choice)
        return m ? m[1] : "green"
    }
    property real speed: {
        var m = /(?:^|&)speed=([0-9.]+)/.exec(choice)
        var v = m ? parseFloat(m[1]) : 1
        if (isNaN(v)) v = 1
        if (v < 0.4) v = 0.4
        if (v > 2) v = 2
        return v
    }
    property real density: {
        var m = /(?:^|&)density=([0-9.]+)/.exec(choice)
        var v = m ? parseFloat(m[1]) : 0.72
        if (isNaN(v)) v = 0.72
        if (v < 0.3) v = 0.3
        if (v > 1) v = 1
        return v
    }

    property var palettes: ({
        green: { head: "#eafff2", trail: "#00ff6a", glow: "#19ff7a" },
        amber: { head: "#fff4d6", trail: "#ffb000", glow: "#ffc233" },
        blue:  { head: "#e8f8ff", trail: "#2bb8ff", glow: "#56c9ff" }
    })
    property var rainPalette: palettes[paletteName] || palettes.green

    // Base glyph grid, scaled with the window height so 1080p and 4K look alike.
    property real scaleFactor: Math.max(0.6, height / 1080)
    property real cellWidth: Math.round(32 * scaleFactor)
    property real cellHeight: Math.round(28 * scaleFactor)

    // Perspective depth range. Depth 1 draws at 1:1; smaller depths are nearer
    // and larger, larger depths are farther and smaller.
    property real nearDepth: 0.50
    property real farDepth: 3.0
    // 135 px/s at depth 1 is 50% faster than the previous 90 px/s baseline.
    property real fallSpeed: 135
    property real forwardSpeed: 0.20

    property int columnCount: Math.max(24, Math.floor(112 * density))
    property int shuffleInterval: 120000
    property int shuffleGeneration: 0

    function requestShuffle() {
        shuffleGeneration += 1
    }

    Component.onCompleted: elapsed = Math.random() * 1000

    Rectangle {
        anchors.fill: parent
        color: "black"
    }

    Item {
        id: rain
        anchors.fill: parent

        // At 65% and below Glasshouse draws this dimmer version and lays
        // black over it for the lower brightness steps.
        opacity: scene.level ? 1.0 : 0.55

        Repeater {
            id: columnRepeater
            model: scene.columnCount

            RainColumn {
                objectName: "rainColumn"
                sceneWidth: scene.width
                sceneHeight: scene.height
                cellWidth: scene.cellWidth
                cellHeight: scene.cellHeight
                scaleFactor: scene.scaleFactor
                speed: scene.speed
                colors: scene.rainPalette
                nearDepth: scene.nearDepth
                farDepth: scene.farDepth
                fallBase: scene.fallSpeed
                forwardBase: scene.forwardSpeed
                shuffleGeneration: scene.shuffleGeneration
            }
        }
    }

    // One 30 fps timer moves every column through depth and fall.
    Timer {
        interval: 33
        running: true
        repeat: true
        onTriggered: {
            var dt = 0.033
            scene.elapsed += dt
            var i
            for (i = 0; i < columnRepeater.count; i++) {
                var column = columnRepeater.itemAt(i)
                if (column) column.advance(dt)
            }
        }
    }

    // Every other minute, shift every column to a new horizontal position.
    Timer {
        interval: scene.shuffleInterval
        running: true
        repeat: true
        onTriggered: scene.requestShuffle()
    }
}
