import QtQuick
import Quickshell
import qs.services
import qs.modules.menu

// Sistem menüsü: barın sol üstündeki Nix logosu açar (macOS'taki elma menüsü gibi).
// Bilgisayarın kendisiyle ilgili işler; hangi uygulamanın açık olduğuna bağlı değil
// (uygulamaya ait olanlar yanındaki uygulama adı menüsünde, AppMenu.qml).
// Geri alınamayanlar (yeniden başlat, kapat, oturumu kapat) burada doğrudan çalışmaz: kontrol
// merkezinin Güç sayfası açılır, orada ikinci tıklamayla onaylanır (controlcenter/SessionPage.qml).
MenuPopup {
    id: root

    entries: [
        {
            text: "Bu bilgisayar hakkında",
            icon: "info",
            action: () => Ui.openSettings("about")
        },
        {
            separator: true
        },
        {
            text: "Ayarlar…",
            icon: "settings",
            shortcut: "Super ,",
            action: () => Ui.openSettings("")
        },
        {
            text: "Arama",
            icon: "search",
            shortcut: "Super Boşluk",
            action: () => Ui.searchRequested()
        },
        {
            separator: true
        },
        {
            text: "Uyku",
            icon: "moon",
            // Önce kilitlenir, uyanınca kilit ekranı gelir (SessionPage'deki "Uyku" ile aynı komut)
            action: () => Quickshell.execDetached(["sh", "-c", "loginctl lock-session && sleep 1 && systemctl suspend"])
        },
        {
            text: "Kilitle",
            icon: "lock",
            shortcut: "Super Esc",
            action: () => Quickshell.execDetached(["loginctl", "lock-session"])
        },
        {
            text: "Yeniden başlat, kapat…",
            icon: "power",
            shortcut: "Super ⇧ Esc",
            action: () => Ui.controlCenterRequested("session")
        }
    ]
}
