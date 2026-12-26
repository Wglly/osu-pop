pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    // The desktop menu is part of the bottom wallpaper layer. It can be folded
    // away without terminating the shell or touching the session.
    property bool menuVisible: true
    property string menuState: "initial" // initial | top
    property string overlay: ""         // launcher | settings | notifications | quick | calendar | media | power | exit
    property int settingsSection: 0
    property string launcherQuery: ""
    property int tipIndex: 0
    property bool osdVisible: false
    property string osdActive: "master"
    property int osdToken: 0
    property bool suppressOsd: false
    property real overlayAnchorX: -1
    property real overlayAnchorY: 0
    property bool bottomDrawerOpen: false
    property bool bottomDrawerForced: false
    property bool launcherPinMode: false
    property string bottomDrawerTool: "files"

    // Toast token is intentionally bumped for every toast so the view can
    // restart its timer even if the same message is emitted twice.
    property int toastToken: 0
    property string toastTitle: ""
    property string toastBody: ""
    property string toastIcon: "star"

    signal toastRequested()

    function toggleOverlay(name) {
        if (overlay === name) {
            overlay = "";
            return;
        }
        overlay = name;
    }

    onOverlayChanged: {
        if (overlay !== "") closeBottomDrawer()
        if (overlay !== "launcher") launcherPinMode = false
    }

    function openLauncher(pinMode) {
        if (overlay === "launcher" && launcherPinMode !== (pinMode === true)) {
            launcherPinMode = pinMode === true
            return
        }
        launcherPinMode = pinMode === true;
        openOverlay("launcher");
    }

    function openOverlay(name) {
        bottomDrawerOpen = false;
        bottomDrawerForced = false;
        overlayAnchorX = -1;
        overlayAnchorY = 0;
        toggleOverlay(name);
    }

    function openOverlayAt(name, item) {
        bottomDrawerOpen = false;
        bottomDrawerForced = false;
        if (item) {
            var p = item.mapToItem(null, item.width / 2, item.height + 6);
            overlayAnchorX = p.x;
            overlayAnchorY = p.y;
        } else {
            overlayAnchorX = -1;
            overlayAnchorY = 0;
        }
        toggleOverlay(name);
    }

    function closeOverlay() {
        overlay = "";
    }

    function openBottomDrawer() {
        if (!Settings.bottomDrawerEnabled || !Compositor.centerBarAvailable) return
        overlay = "";
        bottomDrawerForced = false;
        bottomDrawerOpen = true;
    }

    function openDashboardOverlay() {
        if (!Settings.bottomDrawerEnabled) return
        overlay = "";
        bottomDrawerForced = true;
        bottomDrawerOpen = true;
    }

    function closeBottomDrawer() {
        bottomDrawerOpen = false;
        bottomDrawerForced = false;
    }

    function toggleBottomDrawer() {
        if (bottomDrawerOpen)
            closeBottomDrawer();
        else
            openBottomDrawer();
    }

    function toggleDashboardOverlay() {
        if (bottomDrawerOpen) {
            closeBottomDrawer();
            return;
        }
        openDashboardOverlay();
    }

    function openMenu(initial) {
        menuVisible = true;
        if (initial === true)
            menuState = "initial";
    }

    function hideMenu() {
        menuState = "initial";
        menuVisible = false;
    }

    function toggleMainMenu() {
        if (!menuVisible) {
            menuVisible = true;
            menuState = "initial";
            return;
        }
        if (menuState === "initial")
            menuState = "top";
        else
            menuState = "initial";
    }

    function goHome() {
        menuVisible = true;
        menuState = "initial";
        overlay = "";
        bottomDrawerOpen = false;
    }

    function flashVolume(kind) {
        osdActive = kind || "master";
        osdToken++;
        osdVisible = true;
        osdTimer.restart();
    }

    function hideVolume() {
        osdVisible = false;
        osdTimer.stop();
    }

    function showToast(title, body, icon) {
        toastTitle = title;
        toastBody = body || "";
        toastIcon = icon || "star";
        toastToken++;
        toastRequested();
    }

    Timer {
        id: osdTimer
        interval: 2600
        repeat: false
        onTriggered: root.osdVisible = false
    }
}
