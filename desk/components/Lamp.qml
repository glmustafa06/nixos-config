import QtQuick
import qs.theme

Rectangle {
    property bool on: true

    implicitWidth: 6
    implicitHeight: 6
    width: implicitWidth
    height: implicitHeight
    color: on ? Colors.accent : Colors.lampOff
}
