pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string configDir: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/osu-pop-rust"
    readonly property string filePath: configDir + "/config.json"
    property bool ready: false
    property int writeDelay: 120

    // Public, persisted options. Keep these flat so the JSON stays readable.
    property alias language: adapter.language
    property alias uiTheme: adapter.uiTheme
    property alias backgroundIndex: adapter.backgroundIndex
    property alias inFalsusBackgroundIndex: adapter.inFalsusBackgroundIndex
    property alias wallpaperDir: adapter.wallpaperDir
    property alias backgroundRotation: adapter.backgroundRotation
    property alias backgroundDim: adapter.backgroundDim
    property alias triangles: adapter.triangles
    property alias reduceMotion: adapter.reduceMotion
    property alias uiSounds: adapter.uiSounds
    property alias uiSoundVolume: adapter.uiSoundVolume
    property alias musicVolume: adapter.musicVolume
    property alias showDock: adapter.showDock
    property alias dockPinned: adapter.dockPinned
    property alias showNowPlaying: adapter.showNowPlaying
    property alias showTips: adapter.showTips
    property alias use24h: adapter.use24h
    property alias showSeconds: adapter.showSeconds
    property alias panelOpacity: adapter.panelOpacity
    property alias cornerScale: adapter.cornerScale
    property alias statusBarRadius: adapter.statusBarRadius
    property alias bottomDrawerRadius: adapter.bottomDrawerRadius
    property alias settingsPanelRadius: adapter.settingsPanelRadius
    property alias notificationRadius: adapter.notificationRadius
    property alias topbarHeight: adapter.topbarHeight
    property alias topbarScale: adapter.topbarScale
    property alias powerShowLock: adapter.powerShowLock
    property alias powerShowLogout: adapter.powerShowLogout
    property alias powerShowSuspend: adapter.powerShowSuspend
    property alias powerShowReboot: adapter.powerShowReboot
    property alias powerShowShutdown: adapter.powerShowShutdown
    property alias powerConfirm: adapter.powerConfirm
    property alias powerQuickButton: adapter.powerQuickButton
    property alias userName: adapter.userName
    property alias avatarPath: adapter.avatarPath
    property alias weatherLocation: adapter.weatherLocation
    property alias userTag: adapter.userTag
    property alias gameCommand: adapter.gameCommand
    property alias dnd: adapter.dnd
    property alias accentPulse: adapter.accentPulse
    property alias topbarLayout: adapter.topbarLayout
    property alias topbarDisabled: adapter.topbarDisabled
    property alias mediaStyle: adapter.mediaStyle
    property alias mediaPanelHeight: adapter.mediaPanelHeight
    property alias centerBarEnabled: adapter.centerBarEnabled
    property alias centerBarScale: adapter.centerBarScale
    property alias centerBarShear: adapter.centerBarShear
    property alias showCenterSettings: adapter.showCenterSettings
    property alias showCenterGame: adapter.showCenterGame
    property alias sliderLaunch: adapter.sliderLaunch
    property alias dropCircle: adapter.dropCircle
    property alias vinylMode: adapter.vinylMode
    property alias vinylTint: adapter.vinylTint
    property alias sliderTracks: adapter.sliderTracks
    property alias dropWallpaper: adapter.dropWallpaper
    property alias centerAlbumArt: adapter.centerAlbumArt
    property alias audioVisualizer: adapter.audioVisualizer
    property alias audioSensitivity: adapter.audioSensitivity
    property alias showCenterFiles: adapter.showCenterFiles
    property alias showCenterTerminal: adapter.showCenterTerminal
    property alias showCenterCollapse: adapter.showCenterCollapse
    property alias bottomDrawerEnabled: adapter.bottomDrawerEnabled
    property alias bottomDrawerHeight: adapter.bottomDrawerHeight
    property alias overviewDesktopCount: adapter.overviewDesktopCount
    property alias overviewLayout: adapter.overviewLayout
    property alias overviewVerticalCount: adapter.overviewVerticalCount
    property alias bottomDrawerAnimationMs: adapter.bottomDrawerAnimationMs

    readonly property string avatarSource: {
        var p = avatarPath;
        if (!p)
            return Theme.avatarRound;
        if (p.indexOf("~/") === 0)
            p = (Quickshell.env("HOME") || "") + p.substring(1);
        if (p.indexOf("://") >= 0)
            return p;
        return "file://" + p;
    }

    readonly property int activeBackgroundIndex: Theme.inFalsus
        ? inFalsusBackgroundIndex : backgroundIndex

    function setActiveBackgroundIndex(index) {
        if (index < 0 || index >= Theme.backgrounds.length) return;
        if (Theme.inFalsus)
            root.inFalsusBackgroundIndex = index;
        else
            root.backgroundIndex = index;
    }

    function switchBackground(index) {
        setActiveBackgroundIndex(index);
    }

    function nextBackground() {
        setActiveBackgroundIndex((activeBackgroundIndex + 1) % Theme.backgrounds.length);
    }

    function resetAppearance() {
        root.language = "zh_CN";
        root.uiTheme = "osu";
        root.backgroundRotation = true;
        root.backgroundDim = 0.40;
        root.triangles = true;
        root.reduceMotion = false;
        root.panelOpacity = 0.93;
        root.cornerScale = 1.0;
        Theme.cornerScale = 1.0;
        root.statusBarRadius = 18;
        root.bottomDrawerRadius = 24;
        root.settingsPanelRadius = 24;
        root.notificationRadius = 24;
        root.topbarHeight = 60;
        root.topbarScale = 1.0;
        root.accentPulse = true;
        root.sliderLaunch = true;
        root.dropCircle = true;
        root.vinylMode = 0;
        root.vinylTint = false;
        root.centerAlbumArt = false;
        root.audioVisualizer = true;
        root.audioSensitivity = 1.35;
    }

    function resetAll() {
        resetAppearance();
        root.dropWallpaper = "";
        root.sliderTracks = "";
        root.uiSounds = true;
        root.uiSoundVolume = 0.55;
        root.musicVolume = 0.80;
        root.showDock = true;
        root.dockPinned = "Alacritty,Nautilus,Brave Origin,Visual Studio Code,osu!lazer";
        root.showNowPlaying = true;
        root.showTips = true;
        root.use24h = true;
        root.showSeconds = false;
        root.dnd = false;
        root.avatarPath = "";
        root.weatherLocation = "auto";
        root.backgroundIndex = 0;
        root.inFalsusBackgroundIndex = 0;
        root.wallpaperDir = "";
        root.topbarLayout = "logo:L,workspaces:L,window:L,media:L,clock:C,status:R,wifi:R,bluetooth:R,resources:R,brightness:R,weather:R,keepawake:R,visualizer:R,bell:R,profile:R";
        root.topbarDisabled = "";
        root.powerShowLock = true;
        root.powerShowLogout = true;
        root.powerShowSuspend = true;
        root.powerShowReboot = true;
        root.powerShowShutdown = true;
        root.powerConfirm = true;
        root.powerQuickButton = true;
        root.mediaStyle = "cover";
        root.mediaPanelHeight = 340;
        root.centerBarEnabled = true;
        root.centerBarScale = 1.0;
        root.centerBarShear = 18;
        root.showCenterSettings = true;
        root.showCenterGame = true;
        root.showCenterFiles = true;
        root.showCenterTerminal = true;
        root.showCenterCollapse = true;
        root.bottomDrawerEnabled = true;
        root.bottomDrawerHeight = 780;
        root.overviewDesktopCount = 5;
        root.overviewLayout = "horizontal";
        root.overviewVerticalCount = 3;
        root.bottomDrawerAnimationMs = 820;
    }

    onWallpaperDirChanged: {
        WallpaperService.directory = wallpaperDir;
        root.backgroundIndex = 0;
        root.inFalsusBackgroundIndex = 0;
    }

    onUiThemeChanged: {
        if (uiTheme === "arcaea") {
            uiTheme = "in-falsus";
            return;
        }
        Theme.inFalsus = uiTheme === "in-falsus";
    }
    onCornerScaleChanged: Theme.cornerScale = cornerScale
    onTopbarHeightChanged: Theme.barHeight = topbarHeight

    Component.onCompleted: {
        Theme.inFalsus = uiTheme === "in-falsus";
        Theme.cornerScale = cornerScale;
        Theme.barHeight = topbarHeight;
        WallpaperService.directory = wallpaperDir;
    }

    Timer {
        id: reloadTimer
        interval: root.writeDelay
        repeat: false
        onTriggered: settingsFile.reload()
    }

    Timer {
        id: saveTimer
        interval: root.writeDelay
        repeat: false
        onTriggered: settingsFile.writeAdapter()
    }

    FileView {
        id: settingsFile
        path: root.filePath
        watchChanges: true
        onFileChanged: reloadTimer.restart()
        onAdapterUpdated: saveTimer.restart()
        onLoaded: {
            if (!root.ready) saveTimer.restart();
            root.ready = true;
        }
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) {
                root.ready = true;
                saveTimer.restart();
            } else {
                console.log("[osu-pop] settings load failed: " + error);
            }
        }

        adapter: JsonAdapter {
            id: adapter

            property string language: "zh_CN"
            property string uiTheme: "osu"
            property int backgroundIndex: 0
            property int inFalsusBackgroundIndex: 0
            property string wallpaperDir: ""
            property bool backgroundRotation: true
            property real backgroundDim: 0.40
            property bool triangles: true
            property bool reduceMotion: false
            property bool uiSounds: true
            property real uiSoundVolume: 0.55
            property real musicVolume: 0.80
            property bool showDock: true
            property string dockPinned: "Alacritty,Nautilus,Brave Origin,Visual Studio Code,osu!lazer"
            property bool showNowPlaying: true
            property bool showTips: true
            property bool use24h: true
            property bool showSeconds: false
            property real panelOpacity: 0.93
            property real cornerScale: 1.0
            property real statusBarRadius: 18
            property real bottomDrawerRadius: 24
            property real settingsPanelRadius: 24
            property real notificationRadius: 24
            property real topbarHeight: 60
            property real topbarScale: 1.0
            property string userName: "sennyou"
            property string avatarPath: ""
            property string weatherLocation: "auto"
            property string userTag: "LOCAL PLAYER"
            property string gameCommand: "osu-lazer"
            property bool dnd: false
            property bool accentPulse: true
            property bool sliderLaunch: true
            property bool dropCircle: true
            property int vinylMode: 0
            property bool vinylTint: false
            property string sliderTracks: ""
            property string dropWallpaper: ""
            property bool centerAlbumArt: false
            property bool audioVisualizer: true
            property real audioSensitivity: 1.35
            property string topbarLayout: "logo:L,workspaces:L,window:L,media:L,clock:C,status:R,wifi:R,bluetooth:R,resources:R,brightness:R,weather:R,keepawake:R,visualizer:R,bell:R,profile:R"
            property string topbarDisabled: ""
            property bool powerShowLock: true
            property bool powerShowLogout: true
            property bool powerShowSuspend: true
            property bool powerShowReboot: true
            property bool powerShowShutdown: true
            property bool powerConfirm: true
            property bool powerQuickButton: true
            property string mediaStyle: "cover"
            property real mediaPanelHeight: 340
            property bool centerBarEnabled: true
            property real centerBarScale: 1.0
            property real centerBarShear: 18
            property bool showCenterSettings: true
            property bool showCenterGame: true
            property bool showCenterFiles: true
            property bool showCenterTerminal: true
            property bool showCenterCollapse: true
            property bool bottomDrawerEnabled: true
            property int bottomDrawerHeight: 780
            property int overviewDesktopCount: 5
            property string overviewLayout: "horizontal"
            property int overviewVerticalCount: 3
            property int bottomDrawerAnimationMs: 820
        }
    }
}
