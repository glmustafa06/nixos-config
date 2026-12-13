import QtQuick
import qs.theme

// Aç/kapa anahtarı (Wi-Fi ve Bluetooth sayfalarının başında)
Item {
    id: root

    property bool checked: false
    signal toggled

    implicitWidth: 38
    implicitHeight: 22

    Rectangle {
        anchors.fill: parent
        radius: 0
        color: "transparent"
        border.width: 1
        border.color: root.checked ? Colors.accent : Colors.panelBorder

        Behavior on border.color {
            ColorAnimation { duration: Metrics.durationFast }
        }
    }

    Rectangle {
        width: parent.height - 8
        height: width
        radius: 0
        y: 4
        x: root.checked ? parent.width - width - 4 : 4
        color: root.checked ? Colors.accent : Colors.textFaint

        Behavior on x {
            NumberAnimation {
                duration: Metrics.durationFast
                easing.type: Easing.OutCubic
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
    NavTarget {
        outset: 3
        onActivated: root.toggled()
    }
}
