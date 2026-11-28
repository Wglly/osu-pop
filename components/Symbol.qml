import QtQuick
import "../core"

Text {
    id: root

    property string name: "star"
    property int size: 22

    text: root.name
    color: Theme.text
    font.family: Theme.iconFont
    font.pixelSize: root.size
    font.weight: Font.Medium
    font.features: ({ "liga": 1, "rlig": 1 })
    font.hintingPreference: Font.PreferNoHinting
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    wrapMode: Text.NoWrap
}
