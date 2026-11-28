pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    property double lastHoverAt: 0

    readonly property var files: ({
        "hover": Theme.assetFile("sounds/button-hover.wav"),
        "select": Theme.assetFile("sounds/button-default-select.wav"),
        "play": Theme.assetFile("sounds/button-play-select.wav"),
        "back": Theme.assetFile("sounds/back-to-logo.wav"),
        "logo": Theme.assetFile("sounds/osu-logo-heartbeat.wav")
    })

    function play(name) {
        if (!Settings.uiSounds || Settings.uiSoundVolume <= 0.001) return;
        var path = files[name] || files.select;
        var volume = Math.max(0.02, Math.min(0.85, Settings.uiSoundVolume * 0.8));
        Quickshell.execDetached(["/usr/bin/pw-play", "--volume", String(volume), path]);
    }

    function hover() {
        var now = Date.now();
        if (now - lastHoverAt < 70) return;
        lastHoverAt = now;
        play("hover");
    }

    function select(accent) {
        play(accent === "play" ? "play" : "select");
    }

    function back() {
        play("back");
    }
}
