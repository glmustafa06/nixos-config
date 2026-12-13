import QtQuick
import QtQuick.Layouts

// desk'in giriş ekranı (SDDM, Qt 6). Kilit ekranıyla aynı düzen (desk/modules/lock/LockContent.qml):
//   üstte duvar kâğıdı (net, hafifçe karartılmış: /var/lib/desk/login.jpg, scripts/login_screen.py)
//   altta opak şerit, ince çizgilerle ayrılmış hücreler:
//     saat ve tarih | kişi, şifre kutusu, uyarı satırı | klavye düzeni, oturum seçici | uyku, yeniden başlat, kapat
// SDDM'in verdikleri: sddm, userModel, sessionModel, keyboard, config.
Rectangle {
    id: root

    width: 1920
    height: 1080
    color: config.background || "#121110"

    readonly property string shared: "file://" + (config.shared || "/var/lib/desk")
    readonly property var turkish: Qt.locale("tr_TR")

    // Renkler: desk/theme/Colors.qml'deki panel renkleri
    readonly property color panelColor: "#161514"
    readonly property color lineColor: "#302e2b"
    readonly property color textColor: "#ece8e0"
    readonly property color mutedColor: "#a8a299"
    readonly property color faintColor: "#8c877e"
    readonly property color fieldColor: "#0f0e0d"
    readonly property color hoverColor: Qt.rgba(1, 1, 1, 0.14)
    readonly property color errorColor: "#e5484d"
    readonly property string fontFamily: "IBM Plex Sans"
    readonly property string monoFamily: "IBM Plex Mono"

    // ---------- Durum ----------
    property string password: ""
    property bool busy: false
    property string failure: ""
    property int shakes: 0
    property var now: new Date()

    // Kullanıcılar ve oturumlar (SDDM'in modellerinden düz listeye)
    property var users: []
    property var sessions: []
    property int userIndex: 0
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    readonly property var user: users.length > 0 ? users[Math.min(userIndex, users.length - 1)] : ({
            name: userModel.lastUser,
            realName: ""
        })
    readonly property string displayName: {
        const real = (user.realName ?? "").split(",")[0].trim();
        const name = user.name ?? "";
        return real !== "" ? real : name.charAt(0).toUpperCase() + name.slice(1);
    }

    function upper(text) {
        return text.replace(/i/g, "İ").toUpperCase();
    }

    function submit() {
        if (busy || password === "")
            return;
        busy = true;
        failure = "";
        sddm.login(user.name, password, sessionIndex);
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.busy = false;
            root.failure = "Şifre yanlış";
            root.password = "";
            root.shakes++;
            input.forceActiveFocus();
        }
        function onLoginSucceeded() {
            root.busy = true;
        }
    }

    Repeater {
        model: userModel
        delegate: Item {
            Component.onCompleted: {
                const list = root.users.slice();
                list[index] = {
                    name: model.name,
                    realName: model.realName ?? ""
                };
                root.users = list;
                if (model.name === userModel.lastUser)
                    root.userIndex = index;
            }
        }
    }
    Repeater {
        model: sessionModel
        delegate: Item {
            Component.onCompleted: {
                const list = root.sessions.slice();
                list[index] = model.name;
                root.sessions = list;
            }
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    // ---------- Arka plan ----------
    Image {
        anchors.fill: parent
        source: root.shared + "/login.jpg"
        fillMode: Image.PreserveAspectCrop
        smooth: true
        asynchronous: false
        cache: false
    }
    // Boş yere tıklayınca oturum listesi kapanır, yazı şifre kutusuna döner
    MouseArea {
        anchors.fill: parent
        onClicked: {
            sessionMenu.visible = false;
            input.forceActiveFocus();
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
        color: root.panelColor

        Rectangle {
            width: parent.width
            height: 1
            color: root.lineColor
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
                        text: Qt.formatTime(root.now, "HH:mm")
                        color: root.textColor
                        font.family: root.fontFamily
                        font.pixelSize: 68
                        font.weight: Font.Medium
                        font.features: {
                            "tnum": 1
                        }
                    }
                    Text {
                        text: root.upper(root.turkish.toString(root.now, "dddd, d MMMM"))
                        color: root.mutedColor
                        font.family: root.monoFamily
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

                    // Resim (/var/lib/desk/avatar-<kullanıcı>.png) ya da adın baş harfi;
                    // birden çok kullanıcı varsa ada tıklayınca sıradaki
                    RowLayout {
                        spacing: 10

                        Rectangle {
                            implicitWidth: 28
                            implicitHeight: 28
                            color: "transparent"
                            border.width: 1
                            border.color: root.lineColor
                            clip: true

                            Text {
                                anchors.centerIn: parent
                                visible: face.status !== Image.Ready
                                text: root.displayName.charAt(0)
                                color: root.textColor
                                font.family: root.monoFamily
                                font.pixelSize: 13
                            }
                            Image {
                                id: face
                                anchors.fill: parent
                                visible: status === Image.Ready
                                source: root.user.name ? root.shared + "/avatar-" + root.user.name + ".png" : ""
                                sourceSize: Qt.size(56, 56)
                                fillMode: Image.PreserveAspectCrop
                                cache: false
                            }
                        }
                        Text {
                            text: root.displayName
                            color: root.textColor
                            font.family: root.fontFamily
                            font.pixelSize: 15
                            font.weight: Font.DemiBold

                            MouseArea {
                                anchors.fill: parent
                                enabled: root.users.length > 1
                                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                onClicked: {
                                    root.userIndex = (root.userIndex + 1) % root.users.length;
                                    root.password = "";
                                    root.failure = "";
                                    input.forceActiveFocus();
                                }
                            }
                        }
                    }

                    // Şifre kutusu: yazılanlar kare noktalar olarak; Enter ya da ok giriş yapar
                    Rectangle {
                        id: field

                        Layout.fillWidth: true
                        Layout.maximumWidth: 420
                        implicitHeight: 36
                        color: root.fieldColor
                        border.width: 1
                        border.color: root.failure !== "" ? root.errorColor : input.activeFocus ? root.mutedColor : root.lineColor

                        // Yanlış şifrede sağa sola sallanır
                        property real shift: 0
                        transform: Translate {
                            x: field.shift
                        }
                        SequentialAnimation {
                            id: shake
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
                            target: root
                            function onShakesChanged() {
                                shake.restart();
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
                            enabled: !root.busy
                            text: root.password
                            onTextEdited: {
                                root.password = text;
                                root.failure = "";
                            }
                            Keys.onPressed: event => {
                                if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                    root.submit();
                                    event.accepted = true;
                                } else if (event.key === Qt.Key_Escape) {
                                    root.password = "";
                                    sessionMenu.visible = false;
                                    event.accepted = true;
                                }
                            }
                        }

                        Row {
                            anchors {
                                left: parent.left
                                leftMargin: 14
                                verticalCenter: parent.verticalCenter
                            }
                            spacing: 6
                            visible: !root.busy

                            Repeater {
                                model: Math.min(root.password.length, 24)

                                Rectangle {
                                    width: 8
                                    height: 8
                                    color: root.textColor
                                }
                            }
                        }
                        Text {
                            anchors {
                                left: parent.left
                                leftMargin: 14
                                verticalCenter: parent.verticalCenter
                            }
                            visible: root.password === "" && !root.busy
                            text: "Şifre"
                            color: root.faintColor
                            font.family: root.fontFamily
                            font.pixelSize: 14
                        }
                        // Giriş yapılırken üç nokta yanıp söner
                        Row {
                            anchors.centerIn: parent
                            spacing: 8
                            visible: root.busy

                            Repeater {
                                model: 3

                                Rectangle {
                                    id: dot
                                    required property int index
                                    width: 8
                                    height: 8
                                    color: root.textColor
                                    opacity: 0.3

                                    SequentialAnimation on opacity {
                                        running: root.busy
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
                        // Ok: giriş yap
                        Rectangle {
                            anchors {
                                right: parent.right
                                top: parent.top
                                bottom: parent.bottom
                                margins: 1
                            }
                            visible: root.password !== "" && !root.busy
                            width: 34
                            color: submitMouse.containsMouse ? root.hoverColor : "transparent"

                            Rectangle {
                                width: 1
                                height: parent.height
                                color: root.lineColor
                            }
                            Icon {
                                anchors.centerIn: parent
                                name: "chevron-right"
                                size: 15
                                strokeWidth: 2.6
                                color: root.textColor
                            }
                            MouseArea {
                                id: submitMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.submit()
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            z: -1
                            onClicked: input.forceActiveFocus()
                        }
                    }

                    // Uyarı satırı: yanlış şifre > Caps Lock
                    RowLayout {
                        implicitHeight: 14
                        spacing: 8

                        Rectangle {
                            visible: warning.text !== ""
                            implicitWidth: 6
                            implicitHeight: 6
                            color: root.failure !== "" ? root.errorColor : root.textColor
                        }
                        Text {
                            id: warning
                            text: root.failure !== "" ? root.upper(root.failure) : keyboard.capsLock ? "CAPS LOCK AÇIK" : ""
                            color: root.mutedColor
                            font.family: root.monoFamily
                            font.pixelSize: 11
                            font.letterSpacing: 1
                        }
                    }
                }
            }

            VLine {}

            // ---------- Klavye düzeni ve oturum ----------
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
                    spacing: 12

                    Text {
                        visible: text !== ""
                        text: {
                            const layouts = keyboard.layouts ?? [];
                            const current = layouts[keyboard.currentLayout];
                            return current ? (current.shortName ?? "").toUpperCase() : "";
                        }
                        color: root.textColor
                        font.family: root.monoFamily
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                    }

                    // Oturum seçici: tıklayınca şeridin üstünde liste açılır
                    Rectangle {
                        id: sessionButton

                        visible: root.sessions.length > 0
                        implicitWidth: sessionRow.implicitWidth + 24
                        implicitHeight: 32
                        color: sessionMouse.containsMouse || sessionMenu.visible ? root.hoverColor : "transparent"
                        border.width: 1
                        border.color: root.lineColor

                        RowLayout {
                            id: sessionRow
                            anchors.centerIn: parent
                            spacing: 8

                            Icon {
                                name: "monitor"
                                size: 14
                                color: root.textColor
                            }
                            Text {
                                text: root.upper(root.sessions[root.sessionIndex] ?? "")
                                color: root.textColor
                                font.family: root.monoFamily
                                font.pixelSize: 11
                                font.letterSpacing: 1
                            }
                            Icon {
                                visible: root.sessions.length > 1
                                name: "chevron-up"
                                size: 12
                                color: root.mutedColor
                                rotation: sessionMenu.visible ? 0 : 180
                            }
                        }
                        MouseArea {
                            id: sessionMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: root.sessions.length > 1
                            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                            onClicked: {
                                sessionMenu.x = sessionButton.mapToItem(root, 0, 0).x;
                                sessionMenu.visible = !sessionMenu.visible;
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
                    visible: sddm.canSuspend
                    icon: "moon"
                    label: "Uyku"
                    onConfirmed: sddm.suspend()
                }
                HLine {
                    visible: sddm.canSuspend
                }
                PowerKey {
                    visible: sddm.canReboot
                    icon: "rotate-ccw"
                    label: "Yeniden başlat"
                    needsConfirm: true
                    onConfirmed: sddm.reboot()
                }
                HLine {
                    visible: sddm.canReboot && sddm.canPowerOff
                }
                PowerKey {
                    visible: sddm.canPowerOff
                    icon: "power"
                    label: "Kapat"
                    needsConfirm: true
                    onConfirmed: sddm.powerOff()
                }
            }
        }
    }

    // Oturum listesi: şeridin üstünde, seçicinin hizasında
    Rectangle {
        id: sessionMenu

        visible: false
        y: strip.y - height + 1
        width: Math.max(240, sessionList.implicitWidth + 2)
        height: sessionList.implicitHeight + 10
        color: root.panelColor
        border.width: 1
        border.color: root.lineColor

        Column {
            id: sessionList
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: 1
                topMargin: 5
            }

            Repeater {
                model: root.sessions

                Rectangle {
                    id: sessionItem
                    required property int index
                    required property string modelData

                    width: sessionList.width
                    height: 32
                    color: itemMouse.containsMouse ? root.hoverColor : "transparent"

                    Rectangle {
                        visible: sessionItem.index === root.sessionIndex
                        width: 3
                        height: parent.height
                        color: root.textColor
                    }
                    Text {
                        anchors {
                            left: parent.left
                            right: parent.right
                            leftMargin: 14
                            rightMargin: 10
                            verticalCenter: parent.verticalCenter
                        }
                        text: sessionItem.modelData
                        color: root.textColor
                        font.family: root.fontFamily
                        font.pixelSize: 13
                        elide: Text.ElideRight
                    }
                    MouseArea {
                        id: itemMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.sessionIndex = sessionItem.index;
                            sessionMenu.visible = false;
                            input.forceActiveFocus();
                        }
                    }
                }
            }
        }
    }

    Component.onCompleted: input.forceActiveFocus()

    component VLine: Rectangle {
        Layout.fillHeight: true
        implicitWidth: 1
        color: root.lineColor
    }

    component HLine: Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: root.lineColor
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
        color: armed ? Qt.rgba(229 / 255, 72 / 255, 77 / 255, 0.22) : powerMouse.containsMouse ? root.hoverColor : "transparent"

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
                color: powerKey.armed ? root.errorColor : root.textColor
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: powerKey.armed ? "Tekrar bas" : powerKey.label
                color: root.textColor
                font.family: root.fontFamily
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
