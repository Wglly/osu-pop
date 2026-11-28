pragma Singleton
import QtQuick

QtObject {
    id: root

    property bool arcaea: false

    // ---------------------------------------------------------------- colours
    readonly property color pink: arcaea ? "#ff5ec4" : "#ff66aa"
    readonly property color pinkLight: arcaea ? "#7df9ff" : "#ff9ac8"
    readonly property color pinkDeep: arcaea ? "#6c5cff" : "#d94d8f"
    readonly property color purple: arcaea ? "#4e5cff" : "#6644cc"
    readonly property color purpleDark: arcaea ? "#3a37b8" : "#5e3fba"
    readonly property color gold: arcaea ? "#f3c969" : "#eeaa00"
    readonly property color goldDark: arcaea ? "#d2a94e" : "#dca000"
    readonly property color lime: arcaea ? "#58e0c0" : "#a5cc00"
    readonly property color exitPink: arcaea ? "#ff6b9e" : "#ee3399"
    readonly property color settingsGrey: arcaea ? "#293042" : "#555555"
    readonly property color backBlue: arcaea ? "#1d2942" : "#333a5e"

    readonly property color ink: arcaea ? "#060812" : "#17131c"
    readonly property color inkSoft: arcaea ? "#0d1424" : "#211b28"
    readonly property color panel: arcaea ? "#f20a1020" : "#f51a1523"
    readonly property color panelOpaque: arcaea ? "#ff080d1a" : "#ff1b1721"
    readonly property color panelLight: arcaea ? "#f2151d30" : "#ee2d2536"
    readonly property color panelFlat: arcaea ? "#101827" : "#2a2333"
    readonly property color line: arcaea ? "#32a8ecff" : "#24ffffff"
    readonly property color lineStrong: arcaea ? "#55d6f7ff" : "#40ffffff"
    readonly property color text: "#ffffff"
    readonly property color textSoft: "#ccffffff"
    readonly property color textMuted: "#88ffffff"
    readonly property color textFaint: "#55ffffff"
    readonly property color shadow: "#66000000"

    // ---------------------------------------------------------------- fonts
    readonly property string fontDisplay: "Nunito"
    readonly property string fontBody: "Inter"
    readonly property string fontMono: "JetBrainsMono Nerd Font"
    readonly property string iconFont: "Material Symbols Rounded"

    // ---------------------------------------------------------------- metrics
    property real cornerScale: 1.0

    function corner(base) {
        return arcaea ? 0 : Math.max(0, base * cornerScale);
    }

    readonly property int radiusSmall: 8
    readonly property int radius: 14
    readonly property int radiusLarge: 22
    readonly property int barHeight: 60
    readonly property int buttonHeight: 152
    readonly property int buttonWidth: 192
    readonly property int logoSize: 310
    readonly property int menuStripHeight: 152

    // ---------------------------------------------------------------- assets
    function assetUrl(path) {
        return Qt.resolvedUrl("../assets/" + path);
    }

    function assetFile(path) {
        var s = assetUrl(path).toString();
        if (s.indexOf("file://") === 0)
            s = s.substring(7);
        return decodeURIComponent(s);
    }

    readonly property var backgrounds: [
        {
            "src": assetUrl("images/bg-festival.jpg"),
            "name": "祭典之夜",
            "name_en": "Festival Night",
            "sub": "FESTIVAL NIGHT",
            "tone": "#3a1130"
        },
        {
            "src": assetUrl("images/bg-sakura.jpg"),
            "name": "櫻花拍點",
            "name_en": "Sakura Beats",
            "sub": "SAKURA BEATS",
            "tone": "#40233c"
        },
        {
            "src": assetUrl("images/bg-triangles-pink.jpg"),
            "name": "三角回廊",
            "name_en": "Triangle Loop",
            "sub": "TRIANGLE LOOP",
            "tone": "#5a2950"
        },
        {
            "src": assetUrl("images/bg-triangles-dark.jpg"),
            "name": "深夜連打",
            "name_en": "Midnight Stream",
            "sub": "MIDNIGHT STREAM",
            "tone": "#18262e"
        }
    ]

    readonly property var avatar: assetUrl("images/avatar.png")
    readonly property var avatarRound: assetUrl("images/avatar-round.png")
    readonly property var logo: arcaea ? assetUrl("images/arcaea-logo.svg") : assetUrl("images/osu-logo.png")
    readonly property var arcaeaLogo: assetUrl("images/arcaea-logo.svg")
    readonly property var arcaeaBackground: assetUrl("images/bg-arcaea.svg")
    readonly property var star: assetUrl("images/star.png")
    readonly property var triangles: assetUrl("images/triangles.png")
    readonly property var archIcon: assetUrl("icons/arch.svg")

    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    function mix(a, b, t) {
        return Qt.rgba(a.r + (b.r - a.r) * t,
                       a.g + (b.g - a.g) * t,
                       a.b + (b.b - a.b) * t,
                       a.a + (b.a - a.a) * t);
    }
}
