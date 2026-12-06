import QtQuick 2.4
import ".."

// Local development harness. Not used on the TV; main.qml supplies the real
// WebOSWindow and Glasshouse's level/choice values.
Item {
    id: preview

    property string paletteName: "green"
    property real rainSpeed: 1
    property real rainDensity: 0.72
    property int level: 1
    property bool showHud: true

    property int paletteIndex: 0
    property var paletteNames: ["green", "amber", "blue"]
    property string choice: "palette=" + paletteName
                           + "&speed=" + rainSpeed.toFixed(2)
                           + "&density=" + rainDensity.toFixed(2)

    focus: true
    Component.onCompleted: forceActiveFocus()

    Scene {
        id: rainScene
        objectName: "rainScene"
        anchors.fill: parent
        level: preview.level
        choice: preview.choice
    }

    Rectangle {
        visible: preview.showHud
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: 18
        width: hud.width + 28
        height: hud.height + 18
        radius: 8
        color: "#cc040804"
        border.width: 1
        border.color: "#3355ff88"

        Text {
            id: hud
            anchors.centerIn: parent
            color: "#c8ffdf"
            font.family: "monospace"
            font.pixelSize: 16
            lineHeight: 1.35
            text: preview.width + "×" + preview.height
                  + "  ·  " + rainScene.columnCount + " columns / " + rainScene.laneCount + " lanes"
                  + "\n" + preview.paletteName + "  ·  speed ×" + preview.rainSpeed.toFixed(2)
                  + "  ·  density " + preview.rainDensity.toFixed(2)
                  + "\n" + (preview.level ? "bright" : "dim")
                  + "  ·  ← → density   ↑ ↓ speed   P palette   L level   S shuffle"
        }
    }

    Keys.onPressed: {
        if (event.key === Qt.Key_Left) {
            preview.rainDensity = Math.max(0.30, Math.round((preview.rainDensity - 0.05) * 100) / 100)
        } else if (event.key === Qt.Key_Right) {
            preview.rainDensity = Math.min(1.00, Math.round((preview.rainDensity + 0.05) * 100) / 100)
        } else if (event.key === Qt.Key_Up) {
            preview.rainSpeed = Math.min(2.0, Math.round((preview.rainSpeed + 0.1) * 10) / 10)
        } else if (event.key === Qt.Key_Down) {
            preview.rainSpeed = Math.max(0.4, Math.round((preview.rainSpeed - 0.1) * 10) / 10)
        } else if (event.key === Qt.Key_P) {
            preview.paletteIndex = (preview.paletteIndex + 1) % preview.paletteNames.length
            preview.paletteName = preview.paletteNames[preview.paletteIndex]
        } else if (event.key === Qt.Key_L) {
            preview.level = preview.level ? 0 : 1
        } else if (event.key === Qt.Key_S) {
            rainScene.reshuffleLanes()
        } else {
            return
        }
        event.accepted = true
    }
}
