import QtQuick 2.4
import QtQuick.Window 2.4

// A resizable window around the preview, for qmlscene or pyside6-qml.
Window {
    width: 1280
    height: 720
    visible: true
    color: "black"
    title: "Matrix - preview"

    Preview {
        anchors.fill: parent
    }
}
