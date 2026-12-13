import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services

PanelWindow {
    id: root

    property bool blocked: false
    property bool replying: false

    property var entry: null
    readonly property var current: Notifications.current
    onCurrentChanged: {
        replying = false;
        if (current) {
            entry = current;
            replyField.text = "";
        }
    }

    readonly property var live: entry?.live ?? null
    readonly property string title: (live ? live.summary : entry?.summary) || (entry?.appName ?? "")
    readonly property string body: Notifications.plain(live ? live.body : (entry?.body ?? ""))
    readonly property string meta: [entry?.appName ?? "", entry ? Notifications.timeText(entry.time) : ""].filter(t => t !== "" && t !== title).join(" · ")
    readonly property bool canReply: Notifications.canReply(entry)
    readonly property var appActions: Notifications.actionsOf(entry)
    readonly property var buttons: {
        const list = [];
        if (canReply)
            list.push({
                text: "Yanıtla",
                run: () => root.startReply()
            });
        else if (appActions.length > 0)
            list.push({
                text: appActions[0].text,
                run: () => Notifications.invoke(root.entry, root.appActions[0])
            });
        if (live !== null && (entry?.appName ?? "") !== "" && entry?.urgency !== 2)
            list.push({
                text: "Sustur",
                run: () => Notifications.muteApp(root.entry.appName)
            });
        list.push({
            text: "Kapat",
            run: () => Notifications.next()
        });
        return list;
    }

    function startReply() {
        replying = true;
        replyField.forceActiveFocus();
    }

    function send() {
        if (replyField.text.trim() === "")
            return;
        Notifications.reply(entry, replyField.text);
        replying = false;
    }

    visible: current !== null && !blocked
    color: "transparent"
    anchors {
        top: true
        right: true
    }
    margins.top: Metrics.popoutTop
    margins.right: Metrics.popoutRight
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "desk-notice"
    WlrLayershell.keyboardFocus: replying ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    implicitWidth: Metrics.controlCenterWidth
    implicitHeight: panel.implicitHeight

    Binding {
        target: Notifications
        property: "hold"
        value: hover.hovered || root.replying
        when: root.visible
    }

    HyprlandFocusGrab {
        active: root.replying
        windows: [root]
        onCleared: root.replying = false
    }

    Rectangle {
        id: panel

        width: parent.width
        height: parent.height
        implicitHeight: column.implicitHeight + 2
        color: Colors.panel
        border.width: 1
        border.color: Colors.panelBorder

        HoverHandler {
            id: hover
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

            Item {
                Layout.fillWidth: true
                implicitHeight: content.implicitHeight + 28

                MouseArea {
                    anchors.fill: parent
                    enabled: !root.replying
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root.entry)
                            Notifications.activate(root.entry);
                    }
                }

                RowLayout {
                    id: content

                    anchors {
                        left: parent.left
                        right: parent.right
                        top: parent.top
                        margins: 14
                    }
                    spacing: 12

                    Item {
                        Layout.alignment: Qt.AlignTop
                        implicitWidth: 36
                        implicitHeight: 36

                        ClippingRectangle {
                            anchors.fill: parent
                            visible: (root.live?.image ?? "") !== ""
                            color: Colors.tile

                            Image {
                                anchors.fill: parent
                                source: root.live?.image ?? ""
                                sourceSize: Qt.size(72, 72)
                                fillMode: Image.PreserveAspectCrop
                            }
                        }
                        IconImage {
                            anchors.fill: parent
                            visible: (root.live?.image ?? "") === "" && (root.entry?.icon ?? "") !== ""
                            source: root.entry?.icon ?? ""
                            implicitSize: 36
                        }
                        Rectangle {
                            anchors.fill: parent
                            visible: (root.live?.image ?? "") === "" && (root.entry?.icon ?? "") === ""
                            color: Colors.tile

                            Icon {
                                anchors.centerIn: parent
                                name: root.entry?.glyph || "bell"
                                size: 18
                                strokeWidth: 2.2
                                color: Colors.text
                            }
                        }
                        IconImage {
                            visible: (root.live?.image ?? "") !== "" && (root.entry?.icon ?? "") !== ""
                            anchors {
                                right: parent.right
                                bottom: parent.bottom
                                rightMargin: -3
                                bottomMargin: -3
                            }
                            source: root.entry?.icon ?? ""
                            implicitSize: 16
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Rectangle {
                                implicitWidth: 6
                                implicitHeight: 6
                                color: root.entry?.urgency === 2 ? Colors.microphone : Colors.accent
                            }
                            Text {
                                Layout.fillWidth: true
                                text: root.title
                                color: Colors.text
                                font.family: Typography.family
                                font.pixelSize: Typography.body
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }
                            Text {
                                Layout.maximumWidth: 150
                                visible: text !== ""
                                text: root.meta
                                color: Colors.textFaint
                                font.family: Typography.mono
                                font.pixelSize: 11
                                elide: Text.ElideRight
                            }
                        }
                        Text {
                            Layout.fillWidth: true
                            visible: text !== ""
                            text: root.body
                            color: Colors.textMuted
                            font.family: Typography.family
                            font.pixelSize: 13
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 14
                Layout.rightMargin: 14
                Layout.bottomMargin: 14
                Layout.preferredHeight: 34
                visible: root.replying
                spacing: 8

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: Colors.field
                    border.width: 1
                    border.color: Colors.panelBorder

                    TextInput {
                        id: replyField

                        anchors {
                            fill: parent
                            leftMargin: 12
                            rightMargin: 12
                        }
                        verticalAlignment: TextInput.AlignVCenter
                        color: Colors.text
                        selectionColor: Colors.accent
                        selectedTextColor: Colors.accentForeground
                        font.family: Typography.family
                        font.pixelSize: 13
                        clip: true

                        Keys.onReturnPressed: root.send()
                        Keys.onEnterPressed: root.send()
                        Keys.onEscapePressed: root.replying = false

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: replyField.text === ""
                            text: root.live?.inlineReplyPlaceholder || "Yanıt yaz…"
                            color: Colors.textFaint
                            font: replyField.font
                        }
                    }
                }
                Rectangle {
                    Layout.fillHeight: true
                    implicitWidth: sendLabel.implicitWidth + 28
                    color: sendMouse.containsMouse ? Colors.accentHover : Colors.accent

                    Text {
                        id: sendLabel
                        anchors.centerIn: parent
                        text: "Gönder"
                        color: Colors.accentForeground
                        font.family: Typography.family
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                    }
                    MouseArea {
                        id: sendMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.send()
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                visible: !root.replying
                color: Colors.panelBorder
            }

            RowLayout {
                Layout.fillWidth: true
                visible: !root.replying
                spacing: 0

                Repeater {
                    model: root.buttons

                    delegate: RowLayout {
                        id: cell

                        required property var modelData
                        required property int index

                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        spacing: 0

                        Rectangle {
                            Layout.fillHeight: true
                            implicitWidth: 1
                            visible: cell.index > 0
                            color: Colors.panelBorder
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 34
                            color: buttonMouse.containsMouse ? Colors.hover : "transparent"

                            Text {
                                anchors.centerIn: parent
                                width: parent.width - 16
                                horizontalAlignment: Text.AlignHCenter
                                text: cell.modelData.text
                                color: Colors.text
                                font.family: Typography.family
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                elide: Text.ElideRight
                            }
                            MouseArea {
                                id: buttonMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: cell.modelData.run()
                            }
                        }
                    }
                }
            }
        }
    }
}
