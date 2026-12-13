import QtQuick
import qs.theme

// Yan yana seçenekler ("segmented control"): seçili olanın altındaki vurgu çizgisi kayarak gelir.
//   options: [[değer, "etiket"], …]   current: seçili değer   picked(değer)
Rectangle {
    id: root

    property var options: []
    property var current
    signal picked(var value)

    readonly property int currentIndex: options.findIndex(option => option[0] === current)
    readonly property Item currentItem: repeater.count > 0 && currentIndex >= 0 ? repeater.itemAt(currentIndex) : null

    implicitWidth: row.implicitWidth + 4
    implicitHeight: 28
    radius: 0
    color: "transparent"
    border.width: 1
    border.color: Colors.panelBorder

    Rectangle {
        visible: root.currentItem !== null
        x: (root.currentItem?.x ?? 0) + 2
        y: parent.height - 3
        width: root.currentItem?.width ?? 0
        height: 2
        radius: 0
        color: Colors.accent

        Behavior on x {
            NumberAnimation {
                duration: Metrics.durationNormal
                easing.type: Easing.OutCubic
            }
        }
        Behavior on width {
            NumberAnimation {
                duration: Metrics.durationNormal
                easing.type: Easing.OutCubic
            }
        }
    }

    Row {
        id: row
        x: 2
        y: 2

        Repeater {
            id: repeater
            model: root.options

            Item {
                id: segment

                required property var modelData
                required property int index
                readonly property bool selected: index === root.currentIndex

                width: label.implicitWidth + 24
                height: root.height - 4

                Text {
                    id: label
                    anchors.centerIn: parent
                    text: segment.modelData[1]
                    color: segment.selected || mouse.containsMouse ? Colors.text : Colors.textMuted
                    font.family: Typography.family
                    font.pixelSize: Typography.small + 1
                    font.weight: segment.selected ? Font.DemiBold : Font.Normal
                }
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.picked(segment.modelData[0])
                }
            }
        }
    }
}
