import QtQuick
import qs.theme
import qs.services

// Klavyeyle seçilebilen öğenin işareti (services/KeyNav.qml). Tıklanabilir öğenin içine konur
// ve onu kaplar; seçiliyken vurgu renginde ince bir çerçeve çizer. Fareyi etkilemez.
Item {
    id: root

    readonly property bool navTarget: true
    property bool horizontal: false   // ←/→ değeri değiştirir (sürgü)
    property bool deletable: false    // Delete ile silinir (bildirim)
    property bool frame: true         // yazı kutusu kendi kenarını boyuyor
    property int outset: 0            // çerçeve öğenin dışında (vurgu renginde dolu düğme, anahtar)
    property Item field: null         // yazı kutusu: seçilince klavye odağı buna geçer
    readonly property bool selected: KeyNav.current === root

    signal activated
    signal stepped(int delta)
    signal deleted

    anchors.fill: parent
    z: 100

    Rectangle {
        anchors {
            fill: parent
            margins: -root.outset
        }
        visible: root.selected && root.frame
        color: "transparent"
        border.width: 1
        border.color: Colors.accent
    }
}
