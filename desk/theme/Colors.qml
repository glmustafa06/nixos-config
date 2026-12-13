pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.settings

// Renkler: Grafit (koyu) tema.
// Yüzeyler opak ve nötr; vurgu rengi duvar kâğıdından gelir (çizgi ve lamba olarak).
//
// OKUNABİLİRLİK KURALI: bu dosyada bir renk değiştirince
//     python3 scripts/contrast.py
// Betik buradaki değerleri okuyup kontrastı hesaplar; kural bozulursa söyler.
// Modüllerde elle renk yazma: hepsi buradan gelsin ki betik görsün.
Singleton {
    id: root

    // ===== Yüzeyler: menüler, kontrol merkezi, bildirimler, ses göstergesi, dock, arama =====
    readonly property color panel: "#161514"
    readonly property color panelBorder: "#302e2b"
    readonly property color windowBorder: "#302e2b"
    readonly property color tile: Qt.rgba(1, 1, 1, 0.08)
    readonly property color hover: Qt.rgba(1, 1, 1, 0.14)           // satırın üstüne gelince
    readonly property color lampOff: Qt.rgba(1, 1, 1, 0.16)

    // --- Düğmeler ve alanlar
    readonly property color circleOff: Qt.rgba(1, 1, 1, 0.11)       // kapalı düğmenin zemini
    readonly property color button: circleOff
    readonly property color buttonHover: Qt.rgba(1, 1, 1, 0.15)
    readonly property color field: Qt.rgba(0, 0, 0, 0.25)            // yazı kutusu
    readonly property color sliderTrack: Qt.rgba(1, 1, 1, 0.13)
    readonly property color sliderFill: "#efede8"
    readonly property color footerText: "#cfc9bf"
    // Tehlikeli eylemler (unut, sil)
    readonly property color danger: "#ffcdc7"
    readonly property color dangerFill: Qt.rgba(1, 0.4, 0.35, 0.10)
    readonly property color dangerFillHover: Qt.rgba(1, 0.4, 0.35, 0.16)

    // Uzun listede nerede olduğunu gösteren ince çizgi (arama, pano)
    readonly property color scrollIndicator: Qt.rgba(1, 1, 1, 0.28)
    // Klavyeyle seçilen ya da üstüne gelinen resmin çerçevesi (duvar kâğıdı seçici)
    readonly property color selectionRing: Qt.rgba(1, 1, 1, 0.55)

    // --- Menüler
    readonly property color menu: panel
    readonly property color menuSeparator: Qt.rgba(1, 1, 1, 0.09)

    // --- Dock (zemini de panel)
    readonly property color dockHover: Qt.rgba(1, 1, 1, 0.10)        // simgenin üstüne gelince arkası
    readonly property color dockDropTarget: Qt.rgba(accent.r, accent.g, accent.b, 0.32) // üstüne dosya getirilince
    // Bildirim rozeti: beyaz yazıyla okunur kırmızı (kontrast ≥ 4.5; macOS'unkinden biraz koyu)
    readonly property color badge: "#dc3226"
    readonly property color badgeText: "#ffffff"
    readonly property color badgeBorder: Qt.rgba(0, 0, 0, 0.22)

    // --- Ekran görüntüsü (modules/screenshot)
    readonly property color screenshotDimIdle: Qt.rgba(0, 0, 0, 0.22)   // seçim başlamadan donmuş ekran
    readonly property color screenshotDim: Qt.rgba(0, 0, 0, 0.45)       // seçilen yerin dışı
    readonly property color screenshotEdge: Qt.rgba(1, 1, 1, 0.92)      // seçimin kenarı
    readonly property color previewBadge: Qt.rgba(0, 0, 0, 0.62)        // önizlemedeki yuvarlak düğmeler
    readonly property color previewButtonHover: Qt.rgba(0, 0, 0, 0.8)
    readonly property color previewShade: Qt.rgba(0, 0, 0, 0.62)        // önizlemenin altındaki karartma
    readonly property color recordDot: "#ff453a"                        // kayıt sürerken bardaki nokta
    readonly property color switcherSelected: Qt.rgba(1, 1, 1, 0.16)    // pencere değiştiricide seçili simgenin zemini
    readonly property color dockIndicator: Qt.rgba(233 / 255, 230 / 255, 224 / 255, 0.62) // açık uygulamanın noktası
    readonly property color dockIndicatorFocused: accent                // odaktaki uygulamanınki
    readonly property color dockShadow: Qt.rgba(0, 0, 0, 0.32)         // dock'un altındaki yumuşak gölge
    // Ad etiketi
    readonly property color tooltip: Qt.rgba(22 / 255, 21 / 255, 20 / 255, 1)

    // --- Ayarlar penceresi (modules/settings)
    readonly property color settingsBackground: "#121110"
    readonly property color settingsCard: Qt.rgba(1, 1, 1, 0)          // ayar kartı
    readonly property color settingsCardBorder: "#302e2b"
    readonly property color settingsSeparator: "#302e2b"      // kartın satırları arası
    readonly property color settingsRowHover: Qt.rgba(1, 1, 1, 0.04)
    readonly property color sidebarSelected: Qt.rgba(1, 1, 1, 0.13)        // seçili bölüm
    readonly property color segment: Qt.rgba(0, 0, 0, 0.26)                // seçenek düğmelerinin zemini
    readonly property color segmentSelected: Qt.rgba(1, 1, 1, 0.16)
    readonly property color sliderTrackThin: Qt.rgba(1, 1, 1, 0.16)
    readonly property color sliderKnob: "#f3f1ed"
    readonly property color keyCap: Qt.rgba(1, 1, 1, 0)                 // kısayol tuşu
    readonly property color keyCapBorder: "#302e2b"
    readonly property color dragShadow: Qt.rgba(0, 0, 0, 0.45)             // sürüklenen satırın gölgesi
    // Bölüm simgelerinin kareleri (beyaz simge okunsun diye orta-koyu tonlar)
    readonly property var settingsSections: ({
            appearance: "#8a5cd6",
            windows: "#2f6fd6",
            bar: "#56657a",
            dock: "#5452c9",
            notifications: "#d63c42",
            display: "#1f7fb8",
            power: "#2a9448",
            input: "#636b76",
            screenshot: "#b65d16",
            shortcuts: "#4a5260",
            about: "#7c828b"
        })
    readonly property color settingsSectionIcon: "#ffffff"
    // Karenin rengi; top: üst kenarı (%12 aydınlık, macOS simgeleri gibi hafif degrade)
    function settingsSectionColor(section, top) {
        const c = settingsSections[section] ?? settingsSections.about;
        return top ? Qt.lighter(c, 1.12) : Qt.color(c);
    }
    // Hazır vurgu renkleri (Ayarlar → Görünüm); okunur hâle Colors.readableAccent getirir
    readonly property var accentPresets: [
        { name: "Mavi", color: "#3d8bfd" },
        { name: "Mor", color: "#9d6bf2" },
        { name: "Pembe", color: "#ec6aa5" },
        { name: "Kırmızı", color: "#ec5b54" },
        { name: "Turuncu", color: "#f29a3a" },
        { name: "Sarı", color: "#e6c547" },
        { name: "Yeşil", color: "#5fbf6e" },
        { name: "Turkuaz", color: "#5dbfae" },
        { name: "Grafit", color: "#9aa3ad" }
    ]
    // Duvar kâğıdının vurgusu (Ayarlar'da "Otomatik" seçeneğinin rengi)
    readonly property color wallpaperAccent: readableAccent(Qt.color(colorFile.accent))

    // --- Yazı
    readonly property color text: "#ece8e0"
    readonly property color textMuted: "#a8a299"   // ikincil bilgi (alt başlık, ağ adı)
    readonly property color textFaint: "#8c877e"   // önemsiz bilgi (süre, ipucu, bölüm başlığı)

    // --- Durum renkleri
    readonly property color microphone: "#ff9a2a"
    readonly property color warning: "#ffb25e"     // panelin üstündeki uyarı yazısı

    readonly property color albumPlaceholder: "#1d2a2e"

    // ===== Kilit ekranı: net duvar kâğıdı lockDimMin kadar karartılır, altta opak şerit (panel) =====
    readonly property color lockFallback: "#14171b"                  // duvar kâğıdı yoksa
    readonly property real lockDimMin: 0.30                          // scripts/login_screen.py → DIM de aynı
    readonly property color lockShade: Qt.rgba(0, 0, 0, lockDimMin)   // duvar kâğıdının üstündeki karartma
    readonly property color lockField: "#0f0e0d"                      // şifre kutusu
    readonly property color lockError: "#e5484d"                      // yanlış şifrede kutunun kenarı

    // ===== Bar: opak şerit =====
    // Renklerin üretildiği resim (colors.sh); duvar kâğıdı seçilmemişse başlangıç duvar kâğıdı bu olur
    readonly property string source: colorFile.source
    readonly property color barBackground: Qt.rgba(22 / 255, 21 / 255, 20 / 255, 1)
    readonly property color barBorder: "#302e2b"
    readonly property color barText: "#ece8e0"
    readonly property color barTextMuted: "#a8a299"
    readonly property color barHover: Qt.rgba(1, 1, 1, 0.08)
    readonly property color barAccent: accent
    readonly property color barWarning: microphone

    // ===== Vurgu: matugen'in ürettiği renk =====
    // Çok soluk ya da çok parlak çıkarsa doygunluk ve açıklık sınırlanır
    // (karar: "vurgu duvar kâğıdından, uçlar dengelenir").
    // Mavi ve mor gibi koyu tonlar ayrıca açılır: panelin üstünde simge olarak da okunmalı.
    readonly property real accentSaturationMin: 0.35
    readonly property real accentSaturationMax: 0.75
    readonly property real accentLightnessMin: 0.55
    readonly property real accentLightnessMax: 0.72
    readonly property real accentMinLuminance: 0.37
    // Ayarlar → Görünüm → Vurgu rengi: boşsa duvar kâğıdından (matugen)
    readonly property string accentSetting: Settings.s.appearance.accent
    readonly property color _raw: /^#[0-9a-fA-F]{6}$/.test(accentSetting) ? accentSetting : colorFile.accent
    readonly property color accent: readableAccent(_raw)
    readonly property color accentHover: Qt.lighter(accent, 1.08)
    // Vurgu renginin üstündeki yazı: aynı tonun çok koyusu
    readonly property color accentForeground: _raw.hslHue < 0 ? "#0b1714" : Qt.hsla(_raw.hslHue, 0.35, 0.08, 1)

    function clamp(value, low, high) {
        return Math.min(Math.max(value, low), high);
    }

    // WCAG göreli parlaklık (contrast.py'deki hesabın aynısı)
    function luminance(c) {
        const lin = v => v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
        return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b);
    }

    // Herhangi bir vurgunun üstündeki yazı rengi (accentForeground'un aynısı)
    function accentForegroundFor(c) {
        const color = Qt.color(c);
        return color.hslHue < 0 ? Qt.color("#0b1714") : Qt.hsla(color.hslHue, 0.35, 0.08, 1);
    }

    // scripts/themelib.py → accent_from ile aynı adımlar (raw: renk ya da "#rrggbb")
    function readableAccent(raw) {
        raw = Qt.color(raw);
        if (raw.hslHue < 0)
            return raw; // gri: olduğu gibi
        const s = clamp(raw.hslSaturation, accentSaturationMin, accentSaturationMax);
        let l = clamp(raw.hslLightness, accentLightnessMin, accentLightnessMax);
        let c = Qt.hsla(raw.hslHue, s, l, 1);
        while (luminance(c) < accentMinLuminance && l < 0.9) {
            l += 0.01;
            c = Qt.hsla(raw.hslHue, s, l, 1);
        }
        return c;
    }

    // scripts/colors.sh bu dosyayı yazar; değişince renk anında güncellenir
    FileView {
        path: Quickshell.env("HOME") + "/.local/state/desk/colors.json"
        watchChanges: true
        printErrors: false // dosya henüz yoksa sessizce varsayılanı kullan
        onFileChanged: reload()

        JsonAdapter {
            id: colorFile
            property string accent: "#5DBFAE" // dosya yoksa resimlerdeki yeşil
            property string accentForeground: "#0b1714"
            property string source: ""
        }
    }
}
