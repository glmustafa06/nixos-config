import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services

// Kilit ekranının içeriği. Kilitte LockSurface.qml'in, deneme hâlinde (DESK_LOCK_TEST=1)
// sıradan bir pencerenin içinde durur.
//   üstte duvar kâğıdı (net, hafifçe karartılmış)
//   altta opak şerit, ince çizgilerle ayrılmış hücreler:
//     saat ve tarih | kişi, şifre kutusu, uyarı satırı | klavye düzeni, ağ, pil, müzik | uyku, yeniden başlat, kapat
Item {
    id: root

    required property var lock   // LockScreen.qml

    // ---------- Klavye odağı ----------
    // Yazılanlar hep şifre kutusuna gitsin. Uykudan dönünce ya da ekran kapanıp açılınca pencere
    // odağı bir an kaybedip geri alabiliyor; kutu o arada odağını yitirirse tıklamadan yazılamıyordu.
    // Pencere etkinleşince, görününce ve kutu odağı kaybedince odak geri verilir.
    // (Hyprland tarafı: hypr/scripts/idle.sh → resume, wake: imleci kıpırdatıp odağı yeniletir.)
    function focusInput() {
        if (!input.activeFocus)
            input.forceActiveFocus();
    }
    readonly property bool windowActive: Window.active
    onWindowActiveChanged: {
        if (windowActive)
            Qt.callLater(focusInput);
    }
    onVisibleChanged: {
        if (visible)
            Qt.callLater(focusInput);
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Binding {
        target: Media
        property: "trackPosition"
        value: true
        when: root.visible && Media.active && Media.hasPosition
    }

    // Kişinin adı (getent'teki tam ad; yoksa kullanıcı adı) ve resmi (~/.face, varsa)
    property bool hasFace: false
    Process {
        command: ["test", "-f", Quickshell.env("HOME") + "/.face"]
        running: true
        onExited: code => root.hasFace = code === 0
    }
    property string userName: {
        const user = Quickshell.env("USER") ?? "";
        return user.charAt(0).toUpperCase() + user.slice(1);
    }
    Process {
        command: ["sh", "-c", "getent passwd \"$USER\" | cut -d: -f5 | cut -d, -f1"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.trim() !== "")
                    root.userName = text.trim();
            }
        }
    }

    function upper(text) {
        return text.replace(/i/g, "İ").toUpperCase();
    }

    // ---------- Arka plan ----------
    Rectangle {
        anchors.fill: parent
        color: Colors.lockFallback

        Image {
            anchors.fill: parent
            source: Wallpaper.fileUrl(Wallpaper.current)
            sourceSize: Qt.size(root.width, root.height)
            fillMode: Image.PreserveAspectCrop
            asynchronous: false // kilit ilk karede hazır olsun
        }
        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(0, 0, 0, Colors.lockDimMin)
        }
    }

    // Açılırken içerik yumuşakça belirir
    Item {
        id: content
        anchors.fill: parent
        opacity: 0
        Component.onCompleted: opacity = 1

        Behavior on opacity {
            NumberAnimation {
                duration: 260
                easing.type: Easing.OutCubic
            }
        }

        // Deneme hâlinde sol üstte küçük bir not
        Rectangle {
            visible: root.lock.testMode
            x: 22
            y: 22
            width: testNote.implicitWidth + 20
            height: 26
            color: Colors.panel
            border.width: 1
            border.color: Colors.panelBorder

            Text {
                id: testNote
                anchors.centerIn: parent
                text: "Deneme: ekran kilitli değil · boşken Esc kapatır"
                color: Colors.text
                font.family: Typography.family
                font.pixelSize: 12
            }
        }

        // ---------- Alt şerit ----------
        Rectangle {
            id: strip

            anchors {
                left: parent.left
                right: parent.right
                bottom: parent.bottom
            }
            height: 133
            color: Colors.panel

            Rectangle {
                width: parent.width
                height: 1
                color: Colors.panelBorder
            }

            RowLayout {
                anchors {
                    fill: parent
                    topMargin: 1
                }
                spacing: 0

                // ---------- Saat ve tarih ----------
                Item {
                    Layout.preferredWidth: 340
                    Layout.fillHeight: true

                    Column {
                        anchors {
                            left: parent.left
                            leftMargin: 32
                            verticalCenter: parent.verticalCenter
                        }
                        spacing: 2

                        Text {
                            text: Qt.formatTime(clock.date, "HH:mm")
                            color: Colors.text
                            font.family: Typography.family
                            font.pixelSize: 68
                            font.weight: Font.Medium
                            font.features: {
                                "tnum": 1
                            }
                        }
                        Text {
                            text: root.upper(Qt.locale("tr_TR").toString(clock.date, "dddd, d MMMM"))
                            color: Colors.textMuted
                            font.family: Typography.mono
                            font.pixelSize: 12
                            font.letterSpacing: 2
                        }
                    }
                }

                VLine {}

                // ---------- Kişi ve şifre ----------
                Item {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 600
                    Layout.fillHeight: true

                    ColumnLayout {
                        anchors {
                            left: parent.left
                            right: parent.right
                            leftMargin: 28
                            rightMargin: 28
                            verticalCenter: parent.verticalCenter
                        }
                        spacing: 10

                        RowLayout {
                            spacing: 10

                            // Resim (~/.face) ya da adın baş harfi
                            Rectangle {
                                implicitWidth: 28
                                implicitHeight: 28
                                color: "transparent"
                                border.width: 1
                                border.color: Colors.panelBorder

                                Text {
                                    anchors.centerIn: parent
                                    visible: face.status !== Image.Ready
                                    text: root.userName.charAt(0)
                                    color: Colors.text
                                    font.family: Typography.mono
                                    font.pixelSize: 13
                                }
                                ClippingRectangle {
                                    anchors.fill: parent
                                    color: "transparent"
                                    visible: face.status === Image.Ready

                                    Image {
                                        id: face
                                        anchors.fill: parent
                                        source: root.hasFace ? Wallpaper.fileUrl(Quickshell.env("HOME") + "/.face") : ""
                                        sourceSize: Qt.size(56, 56)
                                        fillMode: Image.PreserveAspectCrop
                                    }
                                }
                            }
                            Text {
                                text: root.userName
                                color: Colors.text
                                font.family: Typography.family
                                font.pixelSize: 15
                                font.weight: Font.DemiBold
                            }
                        }

                        // Şifre kutusu: yazılanlar kare noktalar olarak; Enter ya da ok doğrular
                        Rectangle {
                            id: field

                            Layout.fillWidth: true
                            Layout.maximumWidth: 420
                            implicitHeight: 36
                            color: "#0f0e0d"
                            border.width: 1
                            border.color: root.lock.failure !== "" ? Colors.lockError : input.activeFocus ? Colors.accent : Colors.panelBorder

                            // Yanlış şifrede sağa sola sallanır
                            property real shift: 0
                            transform: Translate {
                                x: field.shift
                            }
                            SequentialAnimation {
                                id: shakeAnimation
                                loops: 1
                                NumberAnimation {
                                    target: field
                                    property: "shift"
                                    to: -10
                                    duration: 50
                                }
                                NumberAnimation {
                                    target: field
                                    property: "shift"
                                    to: 10
                                    duration: 70
                                }
                                NumberAnimation {
                                    target: field
                                    property: "shift"
                                    to: -6
                                    duration: 70
                                }
                                NumberAnimation {
                                    target: field
                                    property: "shift"
                                    to: 0
                                    duration: 60
                                }
                            }
                            Connections {
                                target: root.lock
                                function onShakeChanged() {
                                    shakeAnimation.restart();
                                }
                            }

                            TextInput {
                                id: input

                                anchors {
                                    fill: parent
                                    leftMargin: 14
                                    rightMargin: 40
                                }
                                verticalAlignment: TextInput.AlignVCenter
                                // Gerçek yazı görünmez; noktaları aşağıdaki satır çizer
                                color: "transparent"
                                selectionColor: "transparent"
                                selectedTextColor: "transparent"
                                cursorDelegate: Item {}
                                echoMode: TextInput.Password
                                font.pixelSize: 15
                                focus: true
                                // Doğrulanırken yazı değişmez ama odak kutuda kalır (enabled: false odağı düşürürdü)
                                readOnly: root.lock.busy
                                text: root.lock.password
                                onActiveFocusChanged: {
                                    if (!activeFocus && root.windowActive)
                                        Qt.callLater(root.focusInput);
                                }
                                onTextEdited: {
                                    root.lock.password = text;
                                    if (root.lock.failure === "wrong")
                                        root.lock.failure = "";
                                }

                                Keys.onPressed: event => {
                                    if (event.key === Qt.Key_CapsLock) {
                                        capsTimer.restart();
                                    } else if (event.key === Qt.Key_Escape) {
                                        if (root.lock.busy) {
                                            event.accepted = true;
                                            return;
                                        }
                                        if (root.lock.password === "")
                                            root.lock.cancel();
                                        root.lock.password = "";
                                        event.accepted = true;
                                    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                        root.lock.submit();
                                        event.accepted = true;
                                    }
                                }
                                Keys.onReleased: event => {
                                    if (event.key === Qt.Key_CapsLock)
                                        capsTimer.restart();
                                }
                            }

                            // Noktalar (en çok kutuya sığan kadar)
                            Row {
                                anchors {
                                    left: parent.left
                                    leftMargin: 14
                                    verticalCenter: parent.verticalCenter
                                }
                                spacing: 6
                                visible: !root.lock.busy

                                Repeater {
                                    model: Math.min(root.lock.password.length, 24)

                                    Rectangle {
                                        width: 8
                                        height: 8
                                        color: Colors.text
                                    }
                                }
                            }
                            Text {
                                anchors {
                                    left: parent.left
                                    leftMargin: 14
                                    verticalCenter: parent.verticalCenter
                                }
                                visible: root.lock.password === "" && !root.lock.busy
                                text: "Şifre"
                                color: Colors.textFaint
                                font.family: Typography.family
                                font.pixelSize: 14
                            }
                            // Doğrulanırken üç nokta yanıp söner
                            Row {
                                anchors.centerIn: parent
                                spacing: 8
                                visible: root.lock.busy

                                Repeater {
                                    model: 3

                                    Rectangle {
                                        id: dot
                                        required property int index
                                        width: 8
                                        height: 8
                                        color: Colors.text
                                        opacity: 0.3

                                        SequentialAnimation on opacity {
                                            running: root.lock.busy
                                            loops: Animation.Infinite
                                            PauseAnimation {
                                                duration: dot.index * 150
                                            }
                                            NumberAnimation {
                                                to: 1
                                                duration: 300
                                            }
                                            NumberAnimation {
                                                to: 0.3
                                                duration: 300
                                            }
                                            PauseAnimation {
                                                duration: (2 - dot.index) * 150
                                            }
                                        }
                                    }
                                }
                            }

                            // Ok: doğrula
                            Rectangle {
                                anchors {
                                    right: parent.right
                                    top: parent.top
                                    bottom: parent.bottom
                                    margins: 1
                                }
                                visible: root.lock.password !== "" && !root.lock.busy
                                width: 34
                                color: submitMouse.containsMouse ? Colors.hover : "transparent"

                                Rectangle {
                                    width: 1
                                    height: parent.height
                                    color: Colors.panelBorder
                                }
                                Icon {
                                    anchors.centerIn: parent
                                    name: "chevron-right"
                                    size: 15
                                    strokeWidth: 2.6
                                    color: Colors.text
                                }
                                MouseArea {
                                    id: submitMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.lock.submit()
                                }
                            }
                            // Kutuya tıklanınca yazı yeniden buraya
                            MouseArea {
                                anchors.fill: parent
                                z: -1
                                onClicked: input.forceActiveFocus()
                            }
                        }

                        // Uyarı satırı: yanlış şifre > Caps Lock (kutunun kırmızı kenarı ve sallanması da söyler)
                        RowLayout {
                            implicitHeight: 14
                            spacing: 8

                            Lamp {
                                visible: warning.text !== ""
                                color: root.lock.failure !== "" ? Colors.lockError : Colors.accent
                            }
                            Text {
                                id: warning
                                text: root.lock.failure !== "" ? root.upper(root.lock.failureText) : KeyboardLayout.capsLock ? "CAPS LOCK AÇIK" : ""
                                color: Colors.textMuted
                                font.family: Typography.mono
                                font.pixelSize: 11
                                font.letterSpacing: 1
                            }
                        }
                    }
                }

                VLine {}

                // ---------- Klavye düzeni, ağ, pil, müzik ----------
                Item {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 600
                    Layout.fillHeight: true

                    ColumnLayout {
                        anchors {
                            left: parent.left
                            right: parent.right
                            leftMargin: 28
                            rightMargin: 28
                            verticalCenter: parent.verticalCenter
                        }
                        spacing: 14

                        RowLayout {
                            spacing: 14

                            Text {
                                text: KeyboardLayout.code
                                color: Colors.text
                                font.family: Typography.mono
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                            }
                            Text {
                                Layout.maximumWidth: 220
                                text: root.upper(NetworkStatus.summary)
                                color: Colors.textMuted
                                font.family: Typography.mono
                                font.pixelSize: 11
                                font.letterSpacing: 1
                                elide: Text.ElideRight
                            }
                            RowLayout {
                                visible: BatteryStatus.present
                                spacing: 8

                                BatteryIcon {
                                    level: BatteryStatus.level
                                    charging: BatteryStatus.charging
                                    color: Colors.text
                                }
                                Text {
                                    text: "%" + Math.round(BatteryStatus.level * 100)
                                    color: Colors.textMuted
                                    font.family: Typography.mono
                                    font.pixelSize: 11
                                }
                            }
                        }

                        // Müzik (çalıyorsa): şarkı, tuşlar, ilerleme çizgisi
                        ColumnLayout {
                            Layout.fillWidth: true
                            visible: Media.active
                            spacing: 8

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 0

                                Text {
                                    Layout.fillWidth: true
                                    text: Media.artist !== "" ? `${Media.title} — ${Media.artist}` : Media.title
                                    color: Colors.text
                                    font.family: Typography.family
                                    font.pixelSize: 13
                                    elide: Text.ElideRight
                                }
                                MediaKey {
                                    icon: "skip-back"
                                    onClicked: Media.previous()
                                }
                                MediaKey {
                                    icon: Media.playing ? "pause" : "play"
                                    onClicked: Media.togglePlaying()
                                }
                                MediaKey {
                                    icon: "skip-forward"
                                    onClicked: Media.next()
                                }
                            }
                            Item {
                                Layout.fillWidth: true
                                implicitHeight: 2
                                visible: Media.hasPosition

                                Rectangle {
                                    anchors.fill: parent
                                    color: Colors.panelBorder
                                }
                                Rectangle {
                                    width: parent.width * Math.min(1, Media.position / Media.length)
                                    height: parent.height
                                    color: Colors.accent
                                }
                            }
                        }
                    }
                }

                VLine {}

                // ---------- Uyku, yeniden başlat, kapat ----------
                // Yeniden başlat ve kapat iki kez basınca olur (yanlışlıkla basılmasın)
                ColumnLayout {
                    Layout.fillWidth: false
                    Layout.preferredWidth: 220
                    Layout.fillHeight: true
                    spacing: 0

                    PowerKey {
                        icon: "moon"
                        label: "Uyku"
                        onConfirmed: Quickshell.execDetached(["systemctl", "suspend"])
                    }
                    HLine {}
                    PowerKey {
                        icon: "rotate-ccw"
                        label: "Yeniden başlat"
                        needsConfirm: true
                        onConfirmed: Quickshell.execDetached(["systemctl", "reboot"])
                    }
                    HLine {}
                    PowerKey {
                        icon: "power"
                        label: "Kapat"
                        needsConfirm: true
                        onConfirmed: Quickshell.execDetached(["systemctl", "poweroff"])
                    }
                }
            }
        }
    }

    // Caps Lock tuşundan hemen sonra durumu sor (Hyprland ışığı tuştan sonra değiştiriyor)
    Timer {
        id: capsTimer
        interval: 80
        onTriggered: KeyboardLayout.refresh()
    }
    Component.onCompleted: {
        KeyboardLayout.refresh();
        Qt.callLater(focusInput);
    }

    component VLine: Rectangle {
        Layout.fillHeight: true
        implicitWidth: 1
        color: Colors.panelBorder
    }

    component HLine: Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Colors.panelBorder
    }

    component MediaKey: Rectangle {
        id: mediaKey

        property string icon
        signal clicked

        implicitWidth: 30
        implicitHeight: 26
        color: mediaMouse.containsMouse ? Colors.hover : "transparent"

        Icon {
            anchors.centerIn: parent
            name: mediaKey.icon
            size: 14
            color: Colors.text
            fill: Colors.text
        }
        MouseArea {
            id: mediaMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: mediaKey.clicked()
        }
    }

    component PowerKey: Rectangle {
        id: powerKey

        property string icon
        property string label
        property bool needsConfirm: false
        property bool armed: false
        signal confirmed

        Layout.fillWidth: true
        Layout.fillHeight: true
        color: armed ? Qt.rgba(Colors.lockError.r, Colors.lockError.g, Colors.lockError.b, 0.22) : powerMouse.containsMouse ? Colors.hover : "transparent"

        Timer {
            id: disarm
            interval: 4000
            onTriggered: powerKey.armed = false
        }

        Row {
            anchors {
                left: parent.left
                leftMargin: 22
                verticalCenter: parent.verticalCenter
            }
            spacing: 12

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: powerKey.icon
                size: 15
                color: powerKey.armed ? Colors.lockError : Colors.text
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: powerKey.armed ? "Tekrar bas" : powerKey.label
                color: Colors.text
                font.family: Typography.family
                font.pixelSize: 13
            }
        }
        MouseArea {
            id: powerMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (!powerKey.needsConfirm || powerKey.armed) {
                    powerKey.armed = false;
                    powerKey.confirmed();
                } else {
                    powerKey.armed = true;
                    disarm.restart();
                }
            }
        }
    }
}
