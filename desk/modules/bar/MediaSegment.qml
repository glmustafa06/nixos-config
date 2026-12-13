import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.components
import qs.services
import qs.settings

Item {
    id: root

    required property var bar
    readonly property string menuKey: "media"
    readonly property bool open: bar.openMenu === menuKey

    visible: Media.active && Settings.s.bar.media
    onVisibleChanged: {
        if (!visible && open)
            bar.closeMenus();
    }
    implicitWidth: row.implicitWidth + Metrics.barItemPadding * 2 + 1
    implicitHeight: Metrics.barHeight

    Binding {
        target: Media
        property: "trackPosition"
        value: true
        when: root.visible && Media.hasPosition
    }

    Rectangle {
        width: 1
        height: parent.height
        color: Colors.barBorder
    }

    Rectangle {
        anchors {
            fill: parent
            leftMargin: 1
            bottomMargin: 1
        }
        color: root.open || mouse.containsMouse ? Colors.barHover : "transparent"
    }

    RowLayout {
        id: row

        anchors {
            left: parent.left
            leftMargin: Metrics.barItemPadding + 1
            verticalCenter: parent.verticalCenter
        }
        spacing: 8

        Wave {
            bars: 3
            maxHeight: 11
            playing: Media.playing
            color: Colors.barAccent
        }
        BarText {
            Layout.maximumWidth: Metrics.barMediaWidth
            text: Media.title
            elide: Text.ElideRight
        }
        BarText {
            Layout.maximumWidth: Metrics.barMediaWidth / 2
            visible: Media.artist !== ""
            text: Media.artist
            color: Colors.barTextMuted
            elide: Text.ElideRight
        }
    }

    Rectangle {
        anchors {
            left: parent.left
            leftMargin: 1
            bottom: parent.bottom
        }
        width: Media.hasPosition ? (parent.width - 1) * Math.min(1, Media.position / Media.length) : 0
        height: 2
        color: Colors.barAccent
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: event => {
            if (event.button === Qt.MiddleButton)
                Media.togglePlaying();
            else
                root.bar.toggleMenu(root.menuKey);
        }
    }

    MediaPopup {
        controller: root.bar
        menuKey: root.menuKey
        anchorItem: root
    }
}
