pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property string defaultLayout: "logo:L,workspaces:L,window:L,clock:C,media:R,status:R,wifi:R,bluetooth:R,resources:R,brightness:R,weather:R,keepawake:R,visualizer:R,bell:R,profile:R"

    readonly property var widgets: [
        { "id": "logo",       "name": "osu! 标志", "icon": "sports_esports", "defaultSection": "L" },
        { "id": "workspaces", "name": "工作区",     "icon": "view_week",      "defaultSection": "L" },
        { "id": "window",     "name": "窗口标题",   "icon": "window",         "defaultSection": "L" },
        { "id": "clock",      "name": "时钟",       "icon": "schedule",       "defaultSection": "C" },
        { "id": "media",      "name": "媒体控制",   "icon": "music_note",     "defaultSection": "R" },
        { "id": "status",     "name": "系统状态",   "icon": "tune",           "defaultSection": "R" },
        { "id": "wifi",       "name": "Wi-Fi",      "icon": "wifi",           "defaultSection": "R" },
        { "id": "bluetooth",  "name": "蓝牙",       "icon": "bluetooth",      "defaultSection": "R" },
        { "id": "resources",  "name": "资源占用",   "icon": "monitor_heart",  "defaultSection": "R" },
        { "id": "brightness", "name": "亮度",       "icon": "brightness_6",   "defaultSection": "R" },
        { "id": "weather",    "name": "天气",       "icon": "partly_cloudy_day", "defaultSection": "R" },
        { "id": "keepawake",  "name": "保持唤醒",   "icon": "coffee",         "defaultSection": "R" },
        { "id": "visualizer", "name": "音频可视化", "icon": "graphic_eq",    "defaultSection": "R" },
        { "id": "bell",       "name": "通知",       "icon": "notifications",  "defaultSection": "R" },
        { "id": "profile",    "name": "用户",       "icon": "account_circle", "defaultSection": "R" }
    ]

    readonly property var parsed: parse(Settings.topbarLayout)

    function defFor(id) {
        for (var i = 0; i < widgets.length; ++i) {
            if (widgets[i].id === id) return widgets[i];
        }
        return null;
    }

    function sectionName(sec) {
        if (sec === "L") return I18n.t("左侧");
        if (sec === "C") return I18n.t("中间");
        return I18n.t("右侧");
    }

    function sectionIds(sec) {
        return parsed[sec] || [];
    }

    function sectionOf(id) {
        var p = parsed;
        if (p.L.indexOf(id) >= 0) return "L";
        if (p.C.indexOf(id) >= 0) return "C";
        if (p.R.indexOf(id) >= 0) return "R";
        return "L";
    }

    function parse(raw) {
        var result = { "L": [], "C": [], "R": [] };
        var seen = ({});
        var source = raw && raw.length > 0 ? raw : defaultLayout;
        var tokens = source.split(",");
        for (var i = 0; i < tokens.length; ++i) {
            var parts = tokens[i].split(":");
            var id = parts[0];
            var sec = parts[1];
            if (!defFor(id) || seen[id]) continue;
            if (sec !== "L" && sec !== "C" && sec !== "R") continue;
            result[sec].push(id);
            seen[id] = true;
        }
        // Keep every widget reachable even after a hand-edited or old config.
        for (var j = 0; j < widgets.length; ++j) {
            var w = widgets[j];
            if (!seen[w.id])
                result[w.defaultSection].push(w.id);
        }
        return result;
    }

    function serialize(l, c, r) {
        var out = [];
        for (var i = 0; i < l.length; ++i) out.push(l[i] + ":L");
        for (var j = 0; j < c.length; ++j) out.push(c[j] + ":C");
        for (var k = 0; k < r.length; ++k) out.push(r[k] + ":R");
        return out.join(",");
    }

    function setSection(id, target) {
        if (target !== "L" && target !== "C" && target !== "R") return;
        var p = parse(Settings.topbarLayout);
        var lists = { "L": p.L.slice(), "C": p.C.slice(), "R": p.R.slice() };
        for (var k in lists) {
            var idx = lists[k].indexOf(id);
            if (idx >= 0) lists[k].splice(idx, 1);
        }
        lists[target].push(id);
        Settings.topbarLayout = serialize(lists.L, lists.C, lists.R);
    }

    function move(id, delta) {
        var p = parse(Settings.topbarLayout);
        var lists = { "L": p.L.slice(), "C": p.C.slice(), "R": p.R.slice() };
        for (var k in lists) {
            var idx = lists[k].indexOf(id);
            if (idx < 0) continue;
            var next = idx + delta;
            if (next < 0 || next >= lists[k].length) return;
            var tmp = lists[k][idx];
            lists[k][idx] = lists[k][next];
            lists[k][next] = tmp;
            Settings.topbarLayout = serialize(lists.L, lists.C, lists.R);
            return;
        }
    }

    function reset() {
        Settings.topbarLayout = defaultLayout;
    }
}
