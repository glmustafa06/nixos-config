import QtQuick
import qs.theme
import qs.components
import qs.services

BarItem {
    id: root

    visible: Screenshot.recording || Screenshot.phase === "countdown"
    onClicked: Screenshot.recording ? Screenshot.stopRecording() : Screenshot.cancel()

    Rectangle {
        visible: Screenshot.recording
        implicitWidth: 8
        implicitHeight: 8
        color: Colors.recordDot

        SequentialAnimation on opacity {
            running: Screenshot.recording
            loops: Animation.Infinite
            NumberAnimation {
                to: 0.35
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
    Icon {
        visible: !Screenshot.recording
        name: "timer"
        size: Metrics.barIconSize - 2
        strokeWidth: Metrics.barIconStroke
        color: Colors.barText
    }
    BarText {
        text: Screenshot.recording ? Media.formatTime(Screenshot.elapsed) : Screenshot.countdown
        font.family: Typography.mono
        font.pixelSize: Typography.small + 1
    }
}
