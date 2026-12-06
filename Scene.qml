import QtQuick 2.4

// The rain field. Glasshouse gives screen savers a 1920x1080 window, but the
// grid is derived from the actual size so it scales cleanly in the preview.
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

    // Keep the rain visually the same from 720p through 4K.
    property real scaleFactor: Math.max(0.6, height / 1080)
    property real cellWidth: Math.round(32 * scaleFactor)
    property real cellHeight: Math.round(28 * scaleFactor)
    property int laneCount: Math.max(1, Math.floor(width / cellWidth))
    property int columnCount: Math.max(6, Math.floor(laneCount * density))
    property var laneForColumn: []

    // Every other minute the lit vertical lanes move, so no column burns a
    // fixed line into the panel.
    property int shuffleInterval: 120000

    function reshuffleLanes() {
        var n = laneCount
        var m = Math.min(columnCount, n)
        var lanes = []
        var i
        for (i = 0; i < n; i++) lanes.push(i)
        for (i = n - 1; i > 0; i--) {
            var j = Math.floor(Math.random() * (i + 1))
            var t = lanes[i]
            lanes[i] = lanes[j]
            lanes[j] = t
        }
        laneForColumn = lanes.slice(0, m)
    }

    Component.onCompleted: {
        elapsed = Math.random() * 1000
        reshuffleLanes()
    }
    onLaneCountChanged: reshuffleLanes()
    onColumnCountChanged: reshuffleLanes()

    Rectangle {
        anchors.fill: parent
        color: "black"
    }

    Item {
        id: rain
        anchors.fill: parent

        // At 65% and below, Glasshouse draws the dim version and lays black
        // over it for lower brightness steps.
        opacity: scene.level ? 1.0 : 0.55

        Repeater {
            id: columnRepeater
            model: scene.columnCount

            RainColumn {
                sceneWidth: scene.width
                sceneHeight: scene.height
                cellWidth: scene.cellWidth
                cellHeight: scene.cellHeight
                scaleFactor: scene.scaleFactor
                speed: scene.speed
                colors: scene.rainPalette
                lane: {
                    var a = scene.laneForColumn
                    return (a && a[index] !== undefined) ? a[index] : index % scene.laneCount
                }
            }
        }
    }

    // A single 30 fps timer moves every column.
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

    Timer {
        interval: scene.shuffleInterval
        running: true
        repeat: true
        onTriggered: scene.reshuffleLanes()
    }
}
