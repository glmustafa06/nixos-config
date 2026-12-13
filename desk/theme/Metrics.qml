pragma Singleton

import QtQuick
import Quickshell
import qs.settings

// Ölçüler: resimlerdeki köşe yarıçapları, boşluklar ve boyutlar.
// Bir değeri burada değiştirmek bütün shell'e yansır.
Singleton {
    // --- Üst bar
    readonly property int barHeight: 32
    readonly property int barPadding: 0      // barın sol ve sağ kenar boşluğu
    readonly property int barItemHeight: 32
    readonly property int barItemPadding: 9  // öğelerin iç yatay boşluğu
    readonly property int barItemSpacing: 1
    readonly property int barGroupGap: 6     // sağdaki simge grupları arasındaki ek boşluk
    readonly property int barIconSize: 16
    readonly property real barIconStroke: 2.1  // 24 birimlik ölçekte; bardaki bütün çizgi simgeler aynı kalınlıkta
    readonly property int barCellWidth: 30
    readonly property int barMediaWidth: 220
    readonly property int durationDot: Math.round(150 * motion)   // çalışma alanı noktası

    // --- Kontrol merkezi ve ses göstergesi (barın altında, sağda)
    readonly property int controlCenterWidth: 392
    readonly property int osdWidth: 336
    readonly property int popoutTop: 31      // ekranın üstünden (bar 32 - 1: kenar çizgileri üst üste)
    readonly property int popoutRight: 0
    readonly property int sliderHeight: 28
    // Kilit ekranı. Kenarların koyulaşması ekran yüksekliğinin oranı olarak (contrast.py de okur)
    readonly property int lockMusicWidth: 400
    readonly property int lockFieldWidth: 280
    readonly property real lockUserTop: 0.70     // kişi ve şifre kutusunun başladığı yer
    readonly property real lockEdgeTop: 0.22     // üst koyulaşma burada biter
    readonly property real lockEdgeBottom: 0.50  // alt koyulaşma burada başlar
    // Duvar kâğıdı seçici (ekranın ortasında)
    readonly property int wallpaperPickerWidth: 880
    readonly property int wallpaperPickerHeight: 560
    readonly property int wallpaperColumns: 4
    // Bildirim merkezi en çok dock'un üstüne kadar uzar (fazlası kaydırılır)
    readonly property int notificationBottomGap: dockHeight + dockMargin * 2

    // --- Ayarlar penceresi
    readonly property int settingsWidth: 940
    readonly property int settingsHeight: 660
    readonly property int settingsSidebar: 224
    readonly property int settingsContentMax: 640   // içerik bundan genişse ortalanır
    readonly property int settingsRowHeight: 46
    readonly property int settingsRadius: 0        // kartlar

    // --- Menüler
    readonly property int menuRadius: 0
    readonly property int menuPadding: 6
    readonly property int menuItemHeight: 30
    readonly property int menuMinWidth: 220
    readonly property int menuOffset: -1   // bar ile menü arasındaki boşluk

    // --- Dock
    readonly property int dockIconSize: Math.max(24, Math.min(48, Settings.s.dock.iconSize)) // Ayarlar → Dock
    readonly property int dockPadding: 8      // simgelerle kutunun kenarı arası
    readonly property int dockSpacing: 0      // simgeler arası
    readonly property int dockSeparatorSize: 9
    readonly property int switcherCell: 96     // pencere değiştiricide bir simgenin kutusu (simge %72'si)
    readonly property int dockRadius: 0
    readonly property int dockMargin: 0       // ekranın alt kenarıyla dock arası
    readonly property int dockCell: dockIconSize + dockPadding * 2
    readonly property int dockHeight: dockCell + 2
    // Dock'un üstünde ad etiketi ve sağ tık menüsü için ayrılan yer (menü dock penceresinin içinde)
    readonly property int dockMenuSpace: 420
    // Dock penceresi: menü yeri + dock + alt boşluk (fazlası saydam ve tıklamaları geçirir)
    readonly property int dockWindowHeight: dockMenuSpace + dockHeight + dockMargin
    readonly property int dockHideDelay: 400  // pencere dock'a girince bu kadar bekleyip gizlenir
    readonly property int durationDock: Math.round(220 * motion)   // dock'un kayarak gizlenip çıkması

    // --- Arama
    readonly property int searchWidth: 640
    readonly property int searchBoxHeight: 56
    readonly property int searchRowHeight: 46
    readonly property int searchRadius: 0
    // Pencere en çok bu kadar uzun (8 sonuç); panel sonuç sayısına göre kısalır
    readonly property int searchRows: 8 // görünen en çok sonuç; fazlası kayar (pano)
    readonly property int searchWindowHeight: searchBoxHeight + searchRows * searchRowHeight + 24

    // --- Köşe yarıçapları
    readonly property int radiusSmall: 0   // bar öğesi, menü satırı
    readonly property int radiusWindow: 0 // pencereler (Hyprland'de de 0)
    readonly property int radiusTile: 0   // kontrol merkezi kutucukları, dock simgeleri
    readonly property int radiusPanel: 0  // paneller
    readonly property int radiusDock: 0

    // --- Boşluklar
    readonly property int gap: 10          // pencereler arası ve kenarlar
    readonly property int spacing: 8

    // --- Hareket süreleri (ms). Ayarlar → Görünüm → "Hareketi azalt" hepsini yarıya indirir.
    readonly property real motion: Settings.reduceMotion ? 0.5 : 1
    readonly property int durationFast: Math.round(120 * motion)
    readonly property int durationNormal: Math.round(200 * motion)
    readonly property int durationPage: Math.round(160 * motion)   // kontrol merkezinde sayfa geçişi
}
