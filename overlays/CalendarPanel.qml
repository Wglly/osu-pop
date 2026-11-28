import QtQuick
import "../core"
import "../components"

FocusScope {
    id: root

    anchors.fill: parent
    focus: true

    property date today: new Date()
    property int shownYear: today.getFullYear()
    property int shownMonth: today.getMonth()
    property int selectedDay: today.getDate()

    readonly property int daysInMonth: new Date(shownYear, shownMonth + 1, 0).getDate()
    readonly property int firstWeekday: (new Date(shownYear, shownMonth, 1).getDay() + 6) % 7

    function monthName(m) {
        return I18n.monthName(m);
    }

    function shiftMonth(delta) {
        var d = new Date(shownYear, shownMonth + delta, 1);
        shownYear = d.getFullYear();
        shownMonth = d.getMonth();
        selectedDay = 1;
    }

    function isToday(day) {
        return day === today.getDate() && shownMonth === today.getMonth() && shownYear === today.getFullYear();
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            UIState.closeOverlay();
            event.accepted = true;
        }
    }

    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: root.today = new Date()
    }

    Rectangle {
        id: panel
        x: Math.max(14, Math.min(parent.width - width - 14,
              UIState.overlayAnchorX >= 0 ? UIState.overlayAnchorX - width / 2 : parent.width / 2 - width / 2))
        y: Theme.barHeight + 8
        width: 470
        height: 560
        radius: Theme.corner(26)
        opacity: root.visible ? 1 : 0
        transform: Translate {
            y: root.visible ? 0 : -24
            Behavior on y { NumberAnimation { duration: 300; easing.type: Easing.OutQuint } }
        }
        Behavior on opacity { NumberAnimation { duration: 180 } }
        color: "#f51a1523"
        border.width: 1
        border.color: "#2effffff"

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            z: -1
            onClicked: {}
        }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.0; color: "#12ffffff" }
                GradientStop { position: 1.0; color: "#08000000" }
            }
        }

        Item {
            id: header
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 88

            Column {
                anchors.left: parent.left
                anchors.leftMargin: 26
                anchors.verticalCenter: parent.verticalCenter
                spacing: 0
                Text {
                    text: I18n.english ? (root.monthName(root.shownMonth) + " " + root.shownYear) : (root.shownYear + "年 " + root.monthName(root.shownMonth))
                    color: "#ffffffff"
                    font.family: Theme.fontDisplay
                    font.pixelSize: 26
                    font.weight: Font.ExtraBold
                }
                Text {
                    text: "CALENDAR  ·  " + Qt.formatDateTime(root.today, "dddd").toUpperCase()
                    color: Theme.textFaint
                    font.family: Theme.fontDisplay
                    font.pixelSize: 8
                    font.letterSpacing: 1
                }
            }

            Row {
                anchors.right: parent.right
                anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                BarButton { icon: "chevron_left"; tooltip: "上个月"; onClicked: root.shiftMonth(-1) }
                BarButton { icon: "today"; tooltip: "今天"; onClicked: {
                    root.shownYear = root.today.getFullYear();
                    root.shownMonth = root.today.getMonth();
                    root.selectedDay = root.today.getDate();
                } }
                BarButton { icon: "chevron_right"; tooltip: "下个月"; onClicked: root.shiftMonth(1) }
                BarButton { icon: "close"; tooltip: "关闭"; onClicked: UIState.closeOverlay() }
            }
        }

        Rectangle { anchors.top: header.bottom; anchors.left: parent.left; anchors.right: parent.right; height: 1; color: "#1affffff" }

        Item {
            id: calendar
            anchors.top: header.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.topMargin: 16
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            height: 356

            Row {
                id: weekdays
                width: parent.width
                Repeater {
                    model: [I18n.weekdayName(1), I18n.weekdayName(2), I18n.weekdayName(3), I18n.weekdayName(4), I18n.weekdayName(5), I18n.weekdayName(6), I18n.weekdayName(0)]
                    delegate: Item {
                        required property string modelData
                        required property int index
                        width: calendar.width / 7
                        height: 28
                        Text {
                            anchors.centerIn: parent
                            text: modelData
                            color: index > 4 ? "#88ff9ac8" : Theme.textFaint
                            font.family: Theme.fontDisplay
                            font.pixelSize: 9
                            font.weight: Font.Bold
                        }
                    }
                }
            }

            Grid {
                id: daysGrid
                anchors.top: weekdays.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                columns: 7
                rowSpacing: 2
                columnSpacing: 0

                Repeater {
                    model: 42
                    delegate: Item {
                        required property int index
                        width: calendar.width / 7
                        height: 46

                        readonly property int dayNumber: index - root.firstWeekday + 1
                        readonly property bool valid: dayNumber >= 1 && dayNumber <= root.daysInMonth
                        readonly property bool current: valid && root.isToday(dayNumber)
                        readonly property bool selected: valid && dayNumber === root.selectedDay && !current

                        Rectangle {
                            anchors.centerIn: parent
                            width: 38
                            height: 38
                            radius: Theme.corner(19)
                            color: current ? Theme.pink : (selected ? "#33ff66aa" : (dayMouse.containsMouse && valid ? "#16ffffff" : "transparent"))
                            border.width: selected ? 1 : 0
                            border.color: "#66ff66aa"
                            Behavior on color { ColorAnimation { duration: 120 } }
                        }
                        Text {
                            anchors.centerIn: parent
                            text: valid ? dayNumber : ""
                            color: current ? "#ff1a1420" : (valid ? (index % 7 > 4 ? "#ccffc6df" : "#ffffffff") : "transparent")
                            font.family: Theme.fontDisplay
                            font.pixelSize: 13
                            font.weight: current ? Font.ExtraBold : Font.DemiBold
                        }
                        MouseArea {
                            id: dayMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: valid
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.selectedDay = dayNumber
                        }
                    }
                }
            }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 24
            height: 54
            radius: Theme.corner(14)
            color: "#0effffff"
            border.width: 1
            border.color: "#1affffff"

            Row {
                anchors.centerIn: parent
                spacing: 9
                Image {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 26
                    height: 26
                    source: Theme.star
                    fillMode: Image.PreserveAspectFit
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1
                    Text {
                        text: root.monthName(root.shownMonth) + " " + root.selectedDay + " 日"
                        color: Theme.textSoft
                        font.family: Theme.fontDisplay
                        font.pixelSize: 12
                        font.weight: Font.Bold
                    }
                    Text {
                        text: I18n.t("今天也要打出漂亮的准度。")
                        color: Theme.textFaint
                        font.family: Theme.fontBody
                        font.pixelSize: 9
                    }
                }
            }
        }
    }
}
