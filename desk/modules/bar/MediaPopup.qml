import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.components
import qs.services

PanelWindow {
    id: root

    property var controller: null
    property string menuKey: ""
    property Item anchorItem: null
    readonly property bool open: controller !== null && controller.openMenu === menuKey && Media.active
    readonly property var windows: visible ? [root] : []

    // Esc kapatır. Oklar, Tab, Enter, Boşluk: services/KeyNav.qml; hiçbir şey seçili değilken
    // Boşluk çalar/duraklatır.
    function handleKey(event) {
        if (event.key === Qt.Key_Escape) {
            controller?.closeMenus();
            return true;
        }
        if (KeyNav.handle(panel, event, null))
            return true;
        if (event.key === Qt.Key_Space) {
            Media.togglePlaying();
            return true;
        }
        return false;
    }

    onOpenChanged: {
        controller?.menuOpened(root, open);
        KeyNav.reset();
    }

    readonly property real popupLeft: {
        if (!open || !anchorItem)
            return 0;
        const x = anchorItem.mapToItem(null, 0, 0).x;
        const screenWidth = screen?.width ?? 1920;
        return Math.round(Math.max(0, Math.min(x, screenWidth - implicitWidth)));
    }

    visible: open && anchorItem !== null
    color: "transparent"
    screen: controller?.screen ?? null
    anchors {
        top: true
        left: true
    }
    margins.left: popupLeft
    margins.top: Metrics.popoutTop
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "desk-media"

    implicitWidth: Metrics.controlCenterWidth
    implicitHeight: panel.implicitHeight

    Rectangle {
        id: panel

        width: parent.width
        height: parent.height
        implicitHeight: column.implicitHeight + 2
        color: Colors.panel
        border.width: 1
        border.color: Colors.panelBorder

        Item {
            anchors.fill: parent
            focus: true
            Keys.onPressed: event => event.accepted = root.handleKey(event)
        }

        ColumnLayout {
            id: column

            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: 1
            }
            spacing: 0

            RowLayout {
                Layout.fillWidth: true
                Layout.margins: 14
                spacing: 14

                AlbumArt {
                    size: 64
                    source: Media.artUrl

                    TapHandler {
                        onTapped: {
                            root.controller?.closeMenus();
                            Media.raise();
                        }
                    }
                    NavTarget {
                        onActivated: {
                            root.controller?.closeMenus();
                            Media.raise();
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 3

                    Text {
                        Layout.fillWidth: true
                        text: Media.title
                        color: Colors.text
                        font.family: Typography.family
                        font.pixelSize: Typography.body
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }
                    Text {
                        Layout.fillWidth: true
                        visible: text !== ""
                        text: [Media.artist, Media.source].filter(s => s !== "").join(" · ")
                        color: Colors.textMuted
                        font.family: Typography.family
                        font.pixelSize: Typography.small
                        elide: Text.ElideRight
                    }
                }
            }

            Hairline {
                visible: Media.hasPosition
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 34
                Layout.leftMargin: 14
                Layout.rightMargin: 14
                visible: Media.hasPosition
                spacing: 10

                Text {
                    text: Media.formatTime(Media.position)
                    color: Colors.textFaint
                    font.family: Typography.mono
                    font.pixelSize: 11
                }

                Item {
                    Layout.fillWidth: true
                    implicitHeight: 2

                    Rectangle {
                        anchors.fill: parent
                        color: Colors.sliderTrack
                    }
                    Rectangle {
                        width: parent.width * Math.min(1, Media.position / Media.length)
                        height: parent.height
                        color: Colors.accent
                    }
                    MouseArea {
                        anchors {
                            fill: parent
                            topMargin: -10
                            bottomMargin: -10
                        }
                        enabled: Media.canSeek
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mouse => Media.seek(mouse.x / width)
                    }
                    // Klavye: ←/→ 5 saniye
                    NavTarget {
                        anchors.fill: undefined
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        height: 14
                        enabled: Media.canSeek
                        horizontal: true
                        onStepped: delta => Media.seek((Media.position + delta * 5) / Media.length)
                    }
                }

                Text {
                    text: "-" + Media.formatTime(Media.length - Media.position)
                    color: Colors.textFaint
                    font.family: Typography.mono
                    font.pixelSize: 11
                }
            }

            Hairline {}

            RowLayout {
                Layout.fillWidth: true
                spacing: 0

                GridButton {
                    icon: "skip-back"
                    onClicked: Media.previous()
                }
                Divider {}
                GridButton {
                    icon: Media.playing ? "pause" : "play"
                    onClicked: Media.togglePlaying()
                }
                Divider {}
                GridButton {
                    icon: "skip-forward"
                    onClicked: Media.next()
                }
            }
        }
    }

    component Hairline: Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Colors.panelBorder
    }

    component Divider: Rectangle {
        Layout.fillHeight: true
        implicitWidth: 1
        color: Colors.panelBorder
    }

    component GridButton: Rectangle {
        id: button

        property string icon
        signal clicked

        Layout.fillWidth: true
        implicitHeight: 40
        color: buttonMouse.containsMouse ? Colors.hover : "transparent"

        Icon {
            anchors.centerIn: parent
            name: button.icon
            size: 17
            strokeWidth: 2
            color: Colors.text
            fill: Colors.text
        }

        MouseArea {
            id: buttonMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: button.clicked()
        }
        NavTarget {
            onActivated: button.clicked()
        }
    }
}
