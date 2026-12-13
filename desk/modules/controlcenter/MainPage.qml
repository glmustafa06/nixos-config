import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs.theme
import qs.components
import qs.services

// Kontrol merkezinin ana sayfası: ince çizgili ızgara
ColumnLayout {
    id: root

    required property var center   // ControlCenter: sayfa değiştirmek ve kapatmak için

    spacing: 10

    // --- Mikrofonu kullanan uygulama
    RowLayout {
        visible: AudioStatus.micInUse
        Layout.leftMargin: 6
        Layout.topMargin: 2
        spacing: 8

        Rectangle {
            implicitWidth: 7
            implicitHeight: 7
            radius: 0
            color: Colors.microphone
        }
        Text {
            text: "Mikrofon kullanılıyor" + (AudioStatus.micApps.length > 0 ? " ·" : "")
            color: Colors.footerText
            font.family: Typography.family
            font.pixelSize: Typography.small
        }
        Text {
            Layout.maximumWidth: 200
            text: AudioStatus.micApps.join(", ")
            color: Colors.text
            font.family: Typography.family
            font.pixelSize: Typography.small
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: grid.implicitHeight + 2
        color: "transparent"
        border.width: 1
        border.color: Colors.panelBorder

        ColumnLayout {
            id: grid

            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: 1
            }
            spacing: 0

            CellRow {
                Cell {
                    icon: NetworkStatus.wifiEnabled ? "wifi" : "wifi-off"
                    on: NetworkStatus.wifiEnabled
                    title: "Wi-Fi"
                    subtitle: NetworkStatus.summary
                    hasDetails: true
                    onClicked: NetworkStatus.setWifiEnabled(!NetworkStatus.wifiEnabled)
                    onOpened: root.center.show("wifi")
                }
                VLine {}
                Cell {
                    icon: BluetoothStatus.enabled ? "bluetooth" : "bluetooth-off"
                    on: BluetoothStatus.enabled
                    title: "Bluetooth"
                    subtitle: BluetoothStatus.summary
                    hasDetails: true
                    onClicked: BluetoothStatus.setEnabled(!BluetoothStatus.enabled)
                    onOpened: root.center.show("bluetooth")
                }
            }
            HLine {}
            CellRow {
                Cell {
                    icon: PowerMode.modes.find(m => m.profile === PowerMode.profile)?.icon ?? "zap"
                    on: PowerMode.profile !== PowerProfile.Balanced
                    title: "Güç modu"
                    subtitle: PowerMode.name
                    onClicked: root.center.show("battery")
                }
                VLine {}
                Cell {
                    icon: "moon"
                    on: QuickSettings.doNotDisturb
                    title: "Rahatsız etme"
                    subtitle: QuickSettings.doNotDisturb ? "Açık" : "Kapalı"
                    onClicked: QuickSettings.setDoNotDisturb(!QuickSettings.doNotDisturb)
                }
            }
            HLine {}
            CellRow {
                Cell {
                    icon: "sun-medium"
                    on: QuickSettings.nightLight
                    title: "Gece ışığı"
                    subtitle: QuickSettings.nightLight ? "Açık" : "Kapalı"
                    onClicked: QuickSettings.setNightLight(!QuickSettings.nightLight)
                }
                VLine {}
                Cell {
                    icon: "clipboard-list"
                    lamp: false
                    title: "Pano"
                    subtitle: "Super V"
                    onClicked: {
                        root.center.close();
                        Ui.clipboardRequested();
                    }
                }
            }
            HLine {}

            // --- Ekran parlaklığı
            ColumnLayout {
                Layout.fillWidth: true
                Layout.margins: 12
                visible: Brightness.available
                spacing: 6

                Legend {
                    text: "Ekran"
                }
                Slider {
                    Layout.fillWidth: true
                    icon: "sun-medium"
                    value: Brightness.level
                    onMoved: value => Brightness.set(value)
                }
            }
            HLine {
                visible: Brightness.available
            }

            // --- Ses: başlıkta çıkış aygıtı (tıklayınca aygıt listesi)
            ColumnLayout {
                Layout.fillWidth: true
                Layout.margins: 12
                spacing: 6

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Legend {
                        Layout.fillWidth: true
                        text: "Ses"
                    }

                    Item {
                        implicitWidth: outputRow.implicitWidth
                        implicitHeight: outputRow.implicitHeight

                        RowLayout {
                            id: outputRow
                            spacing: 4

                            Icon {
                                name: /head/i.test(AudioStatus.outputName) ? "headphones" : "speaker"
                                size: 13
                                color: outputMouse.containsMouse ? Colors.text : Colors.textMuted
                            }
                            Text {
                                Layout.maximumWidth: 210
                                text: AudioStatus.outputName
                                color: outputMouse.containsMouse ? Colors.text : Colors.textMuted
                                font.family: Typography.family
                                font.pixelSize: Typography.small
                                elide: Text.ElideRight
                            }
                            Icon {
                                name: "chevron-right"
                                size: 13
                                color: outputMouse.containsMouse ? Colors.text : Colors.textMuted
                            }
                        }

                        MouseArea {
                            id: outputMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.center.show("sound")
                        }
                        NavTarget {
                            onActivated: root.center.show("sound")
                        }
                    }
                }

                Slider {
                    Layout.fillWidth: true
                    icon: AudioStatus.icon
                    value: AudioStatus.muted ? 0 : AudioStatus.volume
                    onMoved: value => AudioStatus.setVolume(value)
                }
            }

            // --- Çalan müzik
            HLine {
                visible: Media.active
            }
            RowLayout {
                Layout.fillWidth: true
                visible: Media.active
                spacing: 0

                RowLayout {
                    Layout.fillWidth: true
                    Layout.margins: 8
                    spacing: 10

                    AlbumArt {
                        size: 36
                        source: Media.artUrl
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1

                        Text {
                            Layout.fillWidth: true
                            text: Media.title
                            color: Colors.text
                            font.family: Typography.family
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                        }
                        Text {
                            Layout.fillWidth: true
                            text: Media.artist
                            color: Colors.textMuted
                            font.family: Typography.family
                            font.pixelSize: Typography.small
                            elide: Text.ElideRight
                        }
                    }
                }
                VLine {}
                Key {
                    icon: "skip-back"
                    filled: true
                    onClicked: Media.previous()
                }
                VLine {}
                Key {
                    icon: Media.playing ? "pause" : "play"
                    filled: true
                    onClicked: Media.togglePlaying()
                }
                VLine {}
                Key {
                    icon: "skip-forward"
                    filled: true
                    onClicked: Media.next()
                }
            }

            // --- Alt satır: pil, duvar kâğıdı, ayarlar, güç
            HLine {}
            RowLayout {
                Layout.fillWidth: true
                spacing: 0

                Item {
                    Layout.fillWidth: true
                    implicitHeight: 40

                    Rectangle {
                        anchors.fill: parent
                        color: batteryMouse.containsMouse ? Colors.tile : "transparent"
                    }
                    RowLayout {
                        anchors {
                            left: parent.left
                            leftMargin: 12
                            right: parent.right
                            rightMargin: 8
                            verticalCenter: parent.verticalCenter
                        }
                        spacing: 9

                        BatteryIcon {
                            visible: BatteryStatus.present
                            level: BatteryStatus.level
                            charging: BatteryStatus.charging
                            color: Colors.text
                        }
                        Text {
                            Layout.fillWidth: true
                            text: BatteryStatus.summary
                            color: batteryMouse.containsMouse ? Colors.text : Colors.footerText
                            font.family: Typography.family
                            font.pixelSize: Typography.small
                            elide: Text.ElideRight
                        }
                    }
                    MouseArea {
                        id: batteryMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.center.show("battery")
                    }
                    NavTarget {
                        onActivated: root.center.show("battery")
                    }
                }
                VLine {}
                Key {
                    icon: "image"
                    onClicked: {
                        root.center.close();
                        Ui.wallpaperRequested();
                    }
                }
                VLine {}
                Key {
                    icon: "settings"
                    onClicked: {
                        root.center.close();
                        Ui.openSettings("");
                    }
                }
                VLine {}
                Key {
                    icon: "power"
                    onClicked: root.center.show("session")
                }
            }
        }
    }

    component CellRow: RowLayout {
        Layout.fillWidth: true
        spacing: 0
    }

    component Cell: ToggleCell {
        Layout.fillWidth: true
        Layout.preferredWidth: 1
    }

    component HLine: Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Colors.panelBorder
    }

    component VLine: Rectangle {
        Layout.fillHeight: true
        implicitWidth: 1
        color: Colors.panelBorder
    }

    component Legend: Text {
        color: Colors.textFaint
        font.family: Typography.mono
        font.pixelSize: 11
        font.letterSpacing: 1.2
        font.capitalization: Font.AllUppercase
    }

    component Key: Item {
        id: key

        property string icon
        property bool filled: false
        signal clicked

        Layout.fillHeight: true
        implicitWidth: 40
        implicitHeight: 40

        Rectangle {
            anchors.fill: parent
            color: keyMouse.containsMouse ? Colors.tile : "transparent"
        }
        Icon {
            anchors.centerIn: parent
            name: key.icon
            size: 16
            strokeWidth: 2
            color: Colors.text
            fill: key.filled ? Colors.text : "transparent"
        }
        MouseArea {
            id: keyMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: key.clicked()
        }
        NavTarget {
            onActivated: key.clicked()
        }
    }
}
