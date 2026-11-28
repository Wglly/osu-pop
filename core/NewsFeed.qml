pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    property int index: 0

    readonly property var items: [
        {
            "source": "ARCH LINUX",
            "kind": "arch",
             "title": "Arch Linux 2026.11.01 安装镜像发布",
            "title_en": "Arch Linux 2026.11.01 installation image released",
            "detail": "包含 Linux 6.17 内核与更新后的安装程序，建议在升级前阅读官方公告。",
            "detail_en": "Ships Linux 6.17 and an updated installer; read the official announcement before upgrading.",
            "time": "2 天前",
            "time_en": "2 days ago"
        },
        {
            "source": "OSU!",
            "kind": "osu",
            "title": "osu!lazer 2026.1105 版本现已推出",
            "title_en": "osu!lazer 2026.1105 is out",
            "detail": "谱面编辑器、回放稳定性与音频性能获得更新。",
            "detail_en": "Beatmap editor, replay stability and audio performance updates.",
            "time": "1 天前",
            "time_en": "1 day ago"
        },
        {
            "source": "CACHYOS",
            "kind": "arch",
            "title": "CachyOS 十一月快照上线",
            "title_en": "CachyOS November snapshot available",
            "detail": "Handheld Edition、sched-ext 调度器与 NVIDIA 驱动更新。",
            "detail_en": "Handheld Edition, sched-ext scheduler and NVIDIA driver updates.",
            "time": "今天",
            "time_en": "Today"
        },
        {
            "source": "OSU!",
            "kind": "osu",
            "title": "Winter 2026 Fanart Contest 投票进行中",
            "title_en": "Winter 2026 Fanart Contest voting is open",
            "detail": "为最喜欢的 osu! 吉祥物冬季插画投出一票。",
            "detail_en": "Vote for your favorite winter illustration of the osu! mascots.",
            "time": "3 天前",
            "time_en": "3 days ago"
        },
        {
            "source": "ARCH LINUX",
            "kind": "arch",
            "title": "Arch Linux 安全公告：更新 glibc 与 sudo",
            "title_en": "Arch Linux security advisory: update glibc and sudo",
            "detail": "稳定仓库已推送修复版本，请尽快完成系统更新。",
            "detail_en": "The stable repositories have the fixes; update as soon as possible.",
            "time": "5 小时前",
            "time_en": "5 hours ago"
        },
        {
            "source": "OSU!",
            "kind": "osu",
            "title": "osu! World Cup 2026 小组赛进行中",
            "title_en": "osu! World Cup 2026 group stage is live",
            "detail": "关注官方赛程与直播，为你的地区队伍加油。",
            "detail_en": "Follow the schedule and streams and cheer for your region.",
            "time": "4 天前",
            "time_en": "4 days ago"
        }
    ]

    readonly property var current: items[index % items.length]
    readonly property string currentTitle: I18n.english ? current.title_en : current.title
    readonly property string currentDetail: I18n.english ? current.detail_en : current.detail
    readonly property string currentTime: I18n.english ? current.time_en : current.time

    function next() {
        index = (index + 1) % items.length;
    }

    function previous() {
        index = (index - 1 + items.length) % items.length;
    }

    Timer {
        interval: 7600
        running: true
        repeat: true
        onTriggered: root.next()
    }
}
