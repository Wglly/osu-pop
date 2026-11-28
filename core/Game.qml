pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    function launch() {
        if (UIState.overlay !== "")
            UIState.closeOverlay();
        if (Compositor.focusApp("osu!")) {
            UIState.showToast("osu!lazer", I18n.t("已切換至遊戲視窗"), "sports_esports");
            return;
        }
        Quickshell.execDetached([Settings.gameCommand]);
        UIState.showToast("osu!lazer", I18n.t("正在啟動遊戲…"), "sports_esports");
    }

    function openBeatmaps() {
        Quickshell.execDetached(["xdg-open", "https://osu.ppy.sh/beatmapsets"]);
        UIState.showToast(I18n.t("osu! 譜面"), I18n.t("已在瀏覽器開啟譜面列表"), "library_music");
    }

    function openMultiplayer() {
        Quickshell.execDetached(["xdg-open", "https://osu.ppy.sh/community/matches"]);
        UIState.showToast(I18n.t("osu! 多人"), I18n.t("已在瀏覽器開啟多人房間列表"), "groups");
    }

    function openWebsite() {
        Quickshell.execDetached(["xdg-open", "https://osu.ppy.sh"]);
    }

    function runCommand(command) {
        if (!command || command.length === 0) return;
        Quickshell.execDetached(["/bin/sh", "-c", command]);
    }

    function openTerminal(command) {
        Quickshell.execDetached(["xdg-terminal-exec", "-e", "/bin/sh", "-c", command]);
    }
}
