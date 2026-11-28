import QtQuick
import Quickshell
import Quickshell.Io
import "../core"

Item {
    id: root

    property string cwd: Quickshell.env("HOME") || "/"
    property string output: ""
    property bool busy: false
    property string pendingCommand: ""

    function promptText() {
        return "osu-pop " + root.cwd + " $ ";
    }

    function append(text) {
        root.output += text;
        if (root.output.length > 12000)
            root.output = root.output.substring(root.output.length - 12000);
        scrollBottom.restart();
    }

    function run(command) {
        var cmd = String(command || "").trim();
        if (!cmd || root.busy) return;
        append(root.promptText() + cmd + "\n");
        root.busy = true;

        if (cmd === "clear") {
            root.output = "";
            root.busy = false;
            input.forceActiveFocus();
            return;
        }

        if (cmd.indexOf("cd") === 0 && (cmd.length === 2 || cmd.charAt(2) === " ")) {
            var target = cmd.substring(2).trim();
            if (!target || target === "~")
                target = Quickshell.env("HOME") || "/";
            cdProc.command = ["bash", "-lc", "cd -- \"$1\" && pwd -P", "_", target];
            cdProc.running = true;
            return;
        }

        root.pendingCommand = cmd;
        runProc.command = ["bash", "-lc", cmd];
        runProc.running = true;
    }

    function stop() {
        if (runProc.running) runProc.running = false;
        root.busy = false;
    }

    function focusInput() {
        Qt.callLater(input.forceActiveFocus);
    }

    Process {
        id: runProc
        workingDirectory: root.cwd
        stdout: StdioCollector { id: runOut }
        stderr: StdioCollector { id: runErr }
        onExited: function(exitCode, exitStatus) {
            var text = runOut.text + runErr.text;
            if (text.length > 0) root.append(text.endsWith("\n") ? text : text + "\n");
            if (exitCode !== 0 && runErr.text.length === 0)
                root.append("[exit " + exitCode + "]\n");
            root.busy = false;
            input.forceActiveFocus();
        }
    }

    Process {
        id: cdProc
        workingDirectory: root.cwd
        stdout: StdioCollector { id: cdOut }
        stderr: StdioCollector { id: cdErr }
        onExited: function(exitCode, exitStatus) {
            if (exitCode === 0) {
                var target = cdOut.text.trim();
                if (target.length > 0) root.cwd = target;
            } else {
                root.append(cdErr.text || "cd: 目录不存在\n");
            }
            root.busy = false;
            input.forceActiveFocus();
        }
    }

    Component.onCompleted: append(I18n.t("osu! pop terminal\n在仪表盘中直接执行 shell 命令。输入 help 查看常用命令。\n\n"))

    Timer {
        id: scrollBottom
        interval: 30
        repeat: false
        onTriggered: outputFlick.contentY = Math.max(0, outputText.height - outputFlick.height + 12)
    }

    Column {
        anchors.fill: parent
        spacing: 8

        Row {
            width: parent.width
            height: 30
            spacing: 8
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "TERMINAL"
                color: Theme.pinkLight
                font.family: Theme.fontDisplay
                font.pixelSize: 8
                font.weight: Font.ExtraBold
                font.letterSpacing: 1.4
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.cwd
                color: Theme.textFaint
                font.family: Theme.fontMono
                font.pixelSize: 9
                elide: Text.ElideMiddle
                width: parent.width - 180
            }
            BarButton {
                anchors.verticalCenter: parent.verticalCenter
                icon: "delete_sweep"
                tooltip: I18n.t("清空")
                buttonSize: 26
                iconSize: 16
                onClicked: root.output = ""
            }
            BarButton {
                anchors.verticalCenter: parent.verticalCenter
                icon: "home"
                tooltip: I18n.t("回到主目录")
                buttonSize: 26
                iconSize: 16
                onClicked: root.cwd = Quickshell.env("HOME") || "/"
            }
        }

        Rectangle {
            width: parent.width
            height: parent.height - 76
            radius: Theme.corner(10)
            color: "#0a000000"
            border.width: 1
            border.color: "#20ffffff"
            clip: true

            Flickable {
                id: outputFlick
                anchors.fill: parent
                anchors.margins: 10
                contentWidth: width
                contentHeight: outputText.height
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                flickableDirection: Flickable.VerticalFlick

                Text {
                    id: outputText
                    width: outputFlick.width
                    text: root.output
                    color: "#d8ffe8e8"
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    lineHeight: 1.25
                    wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 32
            radius: Theme.corner(9)
            color: "#12ffffff"
            border.width: 1
            border.color: input.activeFocus ? "#77ff66aa" : "#22ffffff"

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                text: root.busy ? "…" : "›"
                color: Theme.pinkLight
                font.family: Theme.fontMono
                font.pixelSize: 14
            }
            TextInput {
                id: input
                anchors.left: parent.left
                anchors.leftMargin: 30
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                color: "#ffffffff"
                font.family: Theme.fontMono
                font.pixelSize: 11
                selectByMouse: true
                enabled: !root.busy
                onAccepted: {
                    var cmd = text;
                    text = "";
                    root.run(cmd);
                }
                Keys.onEscapePressed: root.stop()
            }
        }
    }
}
