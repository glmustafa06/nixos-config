import QtQuick
import qs.theme

// Pil simgesi: keskin çerçeve, içinde 5 blok ve uçtaki küçük tümsek.
// Şarj olurken bloklar vurgu renginde ve sıradaki blok yanıp söner; %15'in altında tek blok kırmızı.
Item {
    id: root

    property real level: 1 // 0..1
    property bool charging: false
    property color color: Colors.text
    property color accentColor: Colors.accent       // şarj olurken
    property color warningColor: Colors.recordDot   // pil azken

    implicitWidth: 26
    implicitHeight: 12

    readonly property real clamped: Math.min(Math.max(level, 0), 1)
    readonly property int filled: clamped > 0 ? Math.max(1, Math.round(clamped * 5)) : 0
    readonly property color fillColor: charging ? accentColor : clamped < 0.15 ? warningColor : color
    readonly property color dimColor: Qt.rgba(color.r, color.g, color.b, 0.5)

    // Çerçeve
    Rectangle {
        width: 24
        height: 12
        color: "transparent"
        border.width: 1
        border.color: root.dimColor
    }

    // Uç
    Rectangle {
        x: 24
        y: 4
        width: 2
        height: 4
        color: root.dimColor
    }

    Repeater {
        model: 5

        Rectangle {
            id: block

            required property int index
            readonly property bool lit: index < root.filled
            readonly property bool next: root.charging && index === root.filled

            x: 2 + index * 4
            y: 2
            width: 3
            height: 8
            color: lit || next ? root.fillColor : Qt.rgba(root.color.r, root.color.g, root.color.b, 0.15)

            SequentialAnimation on opacity {
                running: block.next
                loops: Animation.Infinite
                onStopped: block.opacity = 1
                NumberAnimation {
                    to: 0.2
                    duration: 900
                    easing.type: Easing.InOutSine
                }
                NumberAnimation {
                    to: 1
                    duration: 900
                    easing.type: Easing.InOutSine
                }
            }
        }
    }
}
