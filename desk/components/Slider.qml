import QtQuick
import qs.theme

// Ölçek gibi sürgü: çentikler ve vurgu renginde ibre; sağda değer.
// Değer 0..1. Sürükleyince, tıklayınca ya da tekerlekle değişir; moved() ile bildirilir.
Item {
    id: root

    property real value: 0
    property string icon: ""
    // Tekerleğin bir çentiği ne kadar değiştirsin
    property real wheelStep: 0.05

    signal moved(real value)

    implicitHeight: Metrics.sliderHeight
    implicitWidth: 200

    readonly property real level: Math.max(0, Math.min(1, value))
    readonly property real scaleLeft: icon !== "" ? 26 : 1
    readonly property real scaleRight: width - 32
    readonly property real scaleWidth: scaleRight - scaleLeft
    readonly property real lineY: Math.round(height / 2 + 5)

    function valueAt(x) {
        return Math.max(0, Math.min(1, (x - scaleLeft) / scaleWidth));
    }

    Icon {
        anchors.verticalCenter: parent.verticalCenter
        visible: root.icon !== ""
        name: root.icon
        size: 15
        strokeWidth: 2.2
        color: Colors.textMuted
    }

    Rectangle {
        x: root.scaleLeft
        y: root.lineY
        width: root.scaleWidth + 1
        height: 1
        color: Colors.panelBorder
    }

    Repeater {
        model: 21

        Rectangle {
            required property int index
            readonly property bool major: index % 5 === 0

            x: Math.round(root.scaleLeft + root.scaleWidth * index / 20)
            y: root.lineY - height
            width: 1
            height: major ? 9 : 5
            color: index / 20 <= root.level ? Colors.text : Colors.textFaint
            opacity: index / 20 <= root.level ? 0.8 : 0.45
        }
    }

    Rectangle {
        id: needle

        x: Math.round(root.scaleLeft + root.scaleWidth * root.level) - 1
        y: root.lineY - 13
        width: 2
        height: 16
        color: Colors.accent

        Behavior on x {
            enabled: !mouse.pressed
            NumberAnimation {
                duration: Metrics.durationFast
                easing.type: Easing.OutCubic
            }
        }
    }

    Text {
        anchors {
            right: parent.right
            verticalCenter: parent.verticalCenter
        }
        width: 26
        horizontalAlignment: Text.AlignRight
        text: Math.round(root.level * 100)
        color: Colors.text
        font.family: Typography.mono
        font.pixelSize: 11
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        preventStealing: true
        onPressed: mouse => root.moved(root.valueAt(mouse.x))
        onPositionChanged: mouse => {
            if (pressed)
                root.moved(root.valueAt(mouse.x));
        }
        onWheel: wheel => {
            const steps = wheel.angleDelta.y / 120;
            root.moved(Math.max(0, Math.min(1, root.value + steps * root.wheelStep)));
        }
    }

    // Klavye: ←/→ tekerleğin bir çentiği kadar
    NavTarget {
        horizontal: true
        onStepped: delta => root.moved(Math.max(0, Math.min(1, root.value + delta * root.wheelStep)))
    }
}
