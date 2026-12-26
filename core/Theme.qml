pragma Singleton
import QtQuick

QtObject {
    id: root

    property bool inFalsus: false

    // ---------------------------------------------------------------- colours
    readonly property color pink: inFalsus ? "#ff4d6d" : "#ff66aa"
    readonly property color pinkLight: inFalsus ? "#72f2ff" : "#ff9ac8"
    readonly property color pinkDeep: inFalsus ? "#4f7dff" : "#d94d8f"
    readonly property color purple: inFalsus ? "#3f6dff" : "#6644cc"
    readonly property color purpleDark: inFalsus ? "#2846bd" : "#5e3fba"
    readonly property color gold: inFalsus ? "#d8c88e" : "#eeaa00"
    readonly property color goldDark: inFalsus ? "#d2a94e" : "#dca000"
    readonly property color lime: inFalsus ? "#62e7d0" : "#a5cc00"
    readonly property color exitPink: inFalsus ? "#ff4d6d" : "#ee3399"
    readonly property color settingsGrey: inFalsus ? "#242d40" : "#555555"
    readonly property color backBlue: inFalsus ? "#1d2942" : "#333a5e"

    readonly property color ink: inFalsus ? "#060812" : "#17131c"
    readonly property color inkSoft: inFalsus ? "#0d1424" : "#211b28"
    readonly property color panel: inFalsus ? "#f2060b16" : "#f51a1523"
    readonly property color panelOpaque: inFalsus ? "#ff050914" : "#ff1b1721"
    readonly property color panelLight: inFalsus ? "#f20d1628" : "#ee2d2536"
    readonly property color panelFlat: inFalsus ? "#0b1424" : "#2a2333"
    readonly property color line: inFalsus ? "#326ee8ff" : "#24ffffff"
    readonly property color lineStrong: inFalsus ? "#5572f2ff" : "#40ffffff"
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
        return inFalsus ? 0 : Math.max(0, base * cornerScale);
    }

    readonly property int radiusSmall: 8
    readonly property int radius: 14
    readonly property int radiusLarge: 22
    property real barHeight: 60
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

    readonly property var osuBackgrounds: [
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

    readonly property var inFalsusBackgrounds: [
        {
            "src": assetUrl("images/bg-in-falsus-1.svg"),
            "name": "伪证回廊",
            "name_en": "False Testimony",
            "sub": "FALSE TESTIMONY",
            "tone": "#0b2730"
        },
        {
            "src": assetUrl("images/bg-in-falsus-2.svg"),
            "name": "断层信号",
            "name_en": "Fault Signal",
            "sub": "FAULT SIGNAL",
            "tone": "#1c0d1e"
        },
        {
            "src": assetUrl("images/bg-in-falsus-3.svg"),
            "name": "零号边界",
            "name_en": "Boundary Zero",
            "sub": "BOUNDARY ZERO",
            "tone": "#0a1724"
        },
        {
            "src": assetUrl("images/bg-in-falsus-4.svg"),
            "name": "血色残响",
            "name_en": "Crimson Echo",
            "sub": "CRIMSON ECHO",
            "tone": "#230b16"
        }
    ]

    readonly property var backgrounds: (inFalsus ? inFalsusBackgrounds : osuBackgrounds).concat(WallpaperService.customBackgrounds)
        .concat(Settings.dropWallpaper ? [{src: Settings.dropWallpaper, name: "Drop Circle", name_en: "Drop Circle", sub: "DROP CIRCLE", tone:"#0b1424", custom:true}] : [])
    readonly property int customWallpaperCount: WallpaperService.count
    readonly property string customWallpaperStatus: WallpaperService.status

    readonly property var avatar: assetUrl("images/avatar.png")
    readonly property var avatarRound: assetUrl("images/avatar-round.png")
    readonly property var logo: inFalsus ? assetUrl("images/in-falsus-logo.svg") : assetUrl("images/osu-logo.png")
    readonly property var inFalsusLogo: assetUrl("images/in-falsus-logo.svg")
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
