import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.components

Item {
    id: root

    property string icon
    property bool on: false
    property bool lamp: true
    property string title
    property string subtitle
    property bool hasDetails: false

    signal clicked
    signal opened

    implicitHeight: 52

    Item {
        id: main

        anchors {
            left: parent.left
            top: parent.top
            bottom: parent.bottom
            right: details.visible ? details.left : parent.right
        }

        Rectangle {
            anchors.fill: parent
            color: mainMouse.containsMouse ? Colors.tile : "transparent"
        }

        Icon {
            anchors {
                left: parent.left
                leftMargin: 14
                verticalCenter: parent.verticalCenter
            }
            name: root.icon
            size: 17
            strokeWidth: 2.2
            color: root.on ? Colors.text : Colors.textMuted
        }

        ColumnLayout {
            anchors {
                left: parent.left
                leftMargin: 42
                right: parent.right
                rightMargin: 20
                verticalCenter: parent.verticalCenter
            }
            spacing: 1

            Text {
                Layout.fillWidth: true
                text: root.title
                color: Colors.text
                font.family: Typography.family
                font.pixelSize: 13
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Text {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.subtitle
                color: Colors.textMuted
                font.family: Typography.family
                font.pixelSize: Typography.small
                elide: Text.ElideRight
            }
        }

        Rectangle {
            anchors {
                top: parent.top
                right: parent.right
                topMargin: 9
                rightMargin: 9
            }
            visible: root.lamp
            width: 6
            height: 6
            color: root.on ? Colors.accent : Colors.lampOff

            Behavior on color {
                ColorAnimation { duration: Metrics.durationFast }
            }
        }

        MouseArea {
            id: mainMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
        }
        NavTarget {
            onActivated: root.clicked()
        }
    }

    Item {
        id: details

        anchors {
            top: parent.top
            bottom: parent.bottom
            right: parent.right
        }
        visible: root.hasDetails
        width: 28

        Rectangle {
            anchors.fill: parent
            color: detailsMouse.containsMouse ? Colors.tile : "transparent"
        }
        Rectangle {
            width: 1
            height: parent.height
            color: Colors.panelBorder
        }
        Icon {
            anchors.centerIn: parent
            name: "chevron-right"
            size: 13
            color: detailsMouse.containsMouse ? Colors.text : Colors.textMuted
        }
        MouseArea {
            id: detailsMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.opened()
        }
        NavTarget {
            onActivated: root.opened()
        }
    }
}
