import QtQuick
import qs.theme
import qs.components

// Bölümün kare simgesi (kenar çubuğunda ve sayfa başlarında)
Rectangle {
    id: root

    property string section
    property string icon
    property real size: 24

    implicitWidth: size
    implicitHeight: size
    radius: 0
    color: "transparent"
    border.width: 1
    border.color: Colors.panelBorder

    Icon {
        anchors.centerIn: parent
        name: root.icon
        size: root.size * 0.62
        strokeWidth: 2.2
        color: Colors.text
    }
}
