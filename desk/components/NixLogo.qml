import QtQuick
import QtQuick.Effects
import Quickshell
import qs.theme

// NixOS logosu, temanın renklerinde. Kullanım: NixLogo { size: 16; color: Colors.barAccent }
// Barın sol üstü (modules/bar/Bar.qml) ve Ayarlar → Hakkında (modules/settings/AboutPage.qml).
//
// Logo altı koldan oluşur: orijinalde üçü koyu, üçü açık mavi. Dosyalar Nix'ten gelir
// (desk/nix/home.nix → nixLogo; yolu DESK_NIX_LOGO): dark.svg koyu kollar, light.svg açık kollar,
// ikisi de beyaz. Her biri MultiEffect ile boyanır; beyaz bir resim boyanınca tam o renk olur.
//   color       koyu kollar (verilen renk, örneğin vurgu rengi)
//   lightColor  açık kollar: aynı rengin daha açık tonu, orijinaldeki iki mavi gibi
// Vurgu rengi değişince (duvar kâğıdı, Ayarlar → Görünüm) logo da kendiliğinden değişir.
Item {
    id: root

    property real size: 16
    property color color: Colors.accent
    property color lightColor: Qt.hsla(color.hslHue, color.hslSaturation, Math.min(color.hslLightness + 0.14, 0.9), color.a)

    readonly property string folder: Quickshell.env("DESK_NIX_LOGO") ?? ""
    // İki dosya da yüklendiyse true. Değilse (desk servisin dışında başlatıldıysa ya da Nix logoyu
    // ayıramadıysa) kullanan yer kendi yedeğini gösterir.
    readonly property bool ready: darkPart.status === Image.Ready && lightPart.status === Image.Ready

    implicitWidth: size
    implicitHeight: size

    // Logonun bir yarısı: beyaz SVG, istenen renge boyanmış
    component Part: Image {
        id: part

        required property string file
        required property color tint

        anchors.fill: parent
        source: root.folder !== "" ? "file://" + root.folder + "/" + file : ""
        // SVG iki kat büyük çizilip küçültülür: küçük boyda kenarlar daha düzgün olur
        sourceSize: Qt.size(root.size * 2, root.size * 2)
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true

        layer.enabled: true
        layer.effect: MultiEffect {
            colorization: 1
            colorizationColor: part.tint
        }
    }

    // Sıra önemli: orijinalde koyu kollar açıkların üstünde
    Part {
        id: lightPart
        file: "light.svg"
        tint: root.lightColor
    }
    Part {
        id: darkPart
        file: "dark.svg"
        tint: root.color
    }
}
