import QtQuick 2.4
import Eos.Window 0.1

// The TV's screen saver window. Keep this part as it is: the size, window
// type and app id are what let Glasshouse run the folder as a screen saver.
WebOSWindow {
    id: win

    width: 1920
    height: 1080
    windowType: "_WEBOS_WINDOW_TYPE_SCREENSAVER"
    appId: "com.webos.app.screensaver"
    title: "Screen Saver"
    visible: true
    color: "black"

    // Filled in by Glasshouse: 1 above 65% brightness, 0 at or below it.
    property int level: __TVWEB_LEVEL__
    // Filled in with the value of the picked choice, e.g.
    // "palette=green&speed=1&density=0.72".
    property string choice: "__TVWEB_CHOICE__"

    Scene {
        anchors.fill: parent
        level: win.level
        choice: win.choice
    }
}
