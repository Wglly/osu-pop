pragma Singleton
import QtQuick
import Quickshell

QtObject {
    readonly property var preset: JSON.parse(Quickshell.env("OSU_POP_MOTION")).appearance
    function ms(key) {
        return Settings.reduceMotion ? 0 : preset.animDurations["expressive" + key]
    }
    function curve(key) { return preset.curves["expressive" + key] }
}
