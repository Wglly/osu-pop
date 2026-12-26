import QtQuick
import Quickshell.Io
import Quickshell
import Qt.labs.folderlistmodel
import "../core"

Item {
    id: root

    property string path: Quickshell.env("HOME") || "/"
    property string selectedPath: ""
    property bool selectedIsDir: false
    property string error: ""

    function navigate(p) {
        p = String(p || "").trim();
        if (!p) return;
        if (p.indexOf("~/") === 0)
            p = (Quickshell.env("HOME") || "/") + p.substring(1);
        root.path = p.replace(/\/+$/, "") || "/";
        root.selectedPath = "";
        root.selectedIsDir = false;
        root.error = "";
    }

    function parentPath() {
        var p = root.path.replace(/\/+$/, "");
        var i = p.lastIndexOf("/");
        return i <= 0 ? "/" : p.substring(0, i);
    }

    function humanSize(bytes) {
        var n = Number(bytes) || 0;
        if (n < 1024) return n + " B";
        if (n < 1048576) return (n / 1024).toFixed(1) + " KB";
        if (n < 1073741824) return (n / 1048576).toFixed(1) + " MB";
        return (n / 1073741824).toFixed(1) + " GB";
    }

    function openSelected() {
        if (!selectedPath) return;
        if (selectedIsDir) navigate(selectedPath);
        else Quickshell.execDetached(["xdg-open", selectedPath]);
    }

    function makeFolder() {
        Backend.request({op:"mkdir",path:root.path,english:Settings.language.startsWith("en")})
    }

    function trashSelected() {
        if (!selectedPath) return;
        trashProc.command = ["gio", "trash", root.selectedPath];
        trashProc.running = true;
    }

    FolderListModel {
        id: folderModel
        folder: WallpaperService.fileUrlFor(root.path)
        showDirs: true
        showFiles: true
        showHidden: false
        nameFilters: ["*"]
        sortField: FolderListModel.Name
    }

    Connections {
        target: Backend
        function onCreated(result) {
            if (result.path !== root.path) return
            root.error = result.error || ""
            if (!root.error) {
                root.selectedPath = result.created
                root.selectedIsDir = true
            }
        }
    }

    Process {
        id: trashProc
        stderr: StdioCollector { id: trashErr }
        onExited: {
            if (exitCode !== 0) root.error = trashErr.text.trim();
            else { root.selectedPath = ""; root.selectedIsDir = false; root.error = "" }
            folderModel.folder = "";
            folderModel.folder = WallpaperService.fileUrlFor(root.path);
        }
    }

    Column {
        anchors.fill: parent
        spacing: 8

        Item {
            width: parent.width
            height: 36

            Row {
                id: controlsRow
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                height: 36
                spacing: 4

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "FILES"
                    color: Theme.pinkLight
                    font.family: Theme.fontDisplay
                    font.pixelSize: 8
                    font.weight: Font.ExtraBold
                    font.letterSpacing: 1.4
                }
                BarButton {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "arrow_upward"
                    tooltip: I18n.t("上级目录")
                    buttonSize: 28
                    iconSize: 17
                    onClicked: root.navigate(root.parentPath())
                }
                BarButton {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "home"
                    tooltip: I18n.t("主目录")
                    buttonSize: 28
                    iconSize: 17
                    onClicked: root.navigate(Quickshell.env("HOME") || "/")
                }
                BarButton {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "refresh"
                    tooltip: I18n.t("刷新")
                    buttonSize: 28
                    iconSize: 17
                    onClicked: {
                        folderModel.folder = "";
                        folderModel.folder = WallpaperService.fileUrlFor(root.path);
                    }
                }
                BarButton {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "create_new_folder"
                    tooltip: I18n.t("新建文件夹")
                    buttonSize: 28
                    iconSize: 17
                    onClicked: root.makeFolder()
                }
                BarButton {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "delete"
                    tooltip: I18n.t("移到回收站")
                    buttonSize: 28
                    iconSize: 17
                    onClicked: root.trashSelected()
                }
            }

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                width: 470
                height: 30
                radius: Theme.corner(9)
                color: "#12ffffff"
                border.width: 1
                border.color: pathInput.activeFocus ? "#77ff66aa" : "#22ffffff"
                TextInput {
                    id: pathInput
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.path
                    color: "#ffffffe0"
                    font.family: Theme.fontMono
                    font.pixelSize: 9
                    selectByMouse: true
                    clip: true
                    onEditingFinished: root.navigate(text)
                }
            }
        }

        ListView {
            id: fileList
            width: parent.width
            height: parent.height - 44
            clip: true
            spacing: 2
            model: folderModel
            boundsBehavior: Flickable.StopAtBounds

            delegate: Rectangle {
                id: fileDelegate
                required property string fileName
                required property string filePath
                required property bool fileIsDir
                required property real fileSize
                required property var fileModified

                width: fileList.width
                height: 34
                radius: Theme.corner(7)
                color: root.selectedPath === filePath ? "#26ff66aa" : (fileMouse.containsMouse ? "#12ffffff" : "transparent")
                Behavior on color { Tint {} }

                Symbol {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    name: fileDelegate.fileIsDir ? "folder" : "draft"
                    size: 18
                    color: fileDelegate.fileIsDir ? Theme.gold : Theme.textMuted
                }
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 32
                    anchors.right: sizeText.left
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: fileDelegate.fileName
                    color: "#ffffffe0"
                    font.family: Theme.fontBody
                    font.pixelSize: 10
                    elide: Text.ElideRight
                }
                Text {
                    id: sizeText
                    anchors.right: modifiedText.left
                    anchors.rightMargin: 18
                    anchors.verticalCenter: parent.verticalCenter
                    text: fileDelegate.fileIsDir ? I18n.t("文件夹") : root.humanSize(fileDelegate.fileSize)
                    color: Theme.textFaint
                    font.family: Theme.fontMono
                    font.pixelSize: 9
                }
                Text {
                    id: modifiedText
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    width: 118
                    text: fileDelegate.fileModified ? Qt.formatDateTime(fileDelegate.fileModified, "MM-dd HH:mm") : ""
                    color: Theme.textFaint
                    font.family: Theme.fontMono
                    font.pixelSize: 8
                    horizontalAlignment: Text.AlignRight
                }
                MouseArea {
                    id: fileMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.selectedPath = fileDelegate.filePath;
                        root.selectedIsDir = fileDelegate.fileIsDir;
                    }
                    onDoubleClicked: {
                        root.selectedPath = fileDelegate.filePath;
                        root.selectedIsDir = fileDelegate.fileIsDir;
                        root.openSelected();
                    }
                }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: folderModel.count === 0 && folderModel.status === FolderListModel.Ready
            text: I18n.t("这个目录是空的")
            color: Theme.textFaint
            font.family: Theme.fontBody
            font.pixelSize: 10
        }

        Text {
            visible: root.error.length > 0
            text: root.error
            color: Theme.exitPink
            font.family: Theme.fontBody
            font.pixelSize: 8
        }
    }
}
