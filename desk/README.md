# desk

Hyprland 0.57 + Quickshell 0.3 üzerinde kendi masaüstü shell'im: atölye cihazı havasında, opak ve keskin.

## Görünüm

- **Yüzeyler opak** (Grafit, `#161514`), köşeler keskin, bölümler 1 piksellik ince çizgilerle ayrılır (`#302e2b`).
  Bulanıklık ve saydamlık yok.
- **Vurgu rengi** duvar kâğıdından gelir (matugen) ve yalnızca çizgi ya da lamba olarak görünür: odaktaki pencerenin
  kenarlığı, açık anahtarın kenarı, seçili öğenin çerçevesi, kontrol merkezindeki lambalar.
- **Yazı tipleri:** arayüzde IBM Plex Sans, teknik değerlerde (saat, yüzde, kısaltmalar) IBM Plex Mono; kitty'de
  JetBrains Mono.
- **Pencereler:** 1 piksellik kenarlık; odaktakininki vurgu renginde. İstenirse odakta olmayanlar hafifçe kararır
  (Ayarlar → Pencereler).
- Simgeler çoğunlukla Lucide'den, ince çizgili; uygulama simgeleri Colloid-Grey-Gruvbox-Dark.

## Kurulum ve çalıştırma

desk `~/nixos-config/desk`'te durur ve Nix modülleriyle kurulur (`nix/`):

- `nix/home.nix` (Home Manager; `home.nix`'te `imports` ve `desk.enable = true`): desk'in kullandığı programlar,
  `~/.config/quickshell/desk` → desk'in klasörü (`desk.source`), pano geçmişi (cliphist), `desk` ve `hypridle`
  servisleri, ilk kurulum (kitty.conf'a `include`, `scripts/apps_theme.py`, `scripts/dolphin_setup.py`,
  `scripts/login_screen.py`; her updatenix'te eksik olanı tamamlar).
- `nix/nixos.nix` (`flake.nix` → modules, `configuration.nix`'te `desk.enable = true`): kilit ekranının şifre
  denetimi (PAM), giriş ekranı teması ve `/var/lib/desk`, pil (upower), pil korumanın yazma izni (udev), güç modu,
  ekran kaydı izni, yazı tipleri (IBM Plex, JetBrains Mono).

desk grafik oturumla başlayan bir servis; çökerse 2 sn sonra kendini açar. Kod Nix deposuna kopyalanmaz:
bir `.qml` dosyasını kaydettiğin an desk kendini yeniler.

```
journalctl --user -u desk -f          # hatalar, uyarılar
systemctl --user restart desk         # yeniden başlat
systemctl --user stop desk            # durdur; elle denemek için: qs -c desk
```

Uygulamalar (dock, arama, uygulama menüsü) `uwsm app` ile kendi birimlerinde açılır: desk yeniden başlarken
kapanmazlar; terminalde açılması gerekenler (btop, nvim) kitty'de açılır (`xdg-terminal-exec`).

Kilit ekranı ayrı bir örnektir (`lock.qml`); normalde hypridle açar. Ekranı kilitlemeden denemek için:

```
DESK_LOCK_TEST=1 qs -p ~/.config/quickshell/desk/lock.qml
```

Aynı görünüm sıradan bir pencerede açılır; doğru şifre ya da boşken Esc kapatır.

## Kısayollar

Hepsi `~/nixos-config/hypr/config/keybinds.lua` ve `layouts.lua`'da. Açıklamaları Ayarlar → Kısayollar'da
listelenir (Super+.); panellerin içindeki tuşlar da orada.

| Tuş | İş |
|---|---|
| Super+Boşluk | Arama |
| Super+V | Pano geçmişi |
| Super+S | Kontrol merkezi |
| Super+N / Super+Shift+N | Bildirim merkezi ve takvim / Rahatsız etme |
| Super+P | Müzik paneli (bir şey çalarken) |
| Super+W | Duvar kâğıdı |
| Super+, / Super+. | Ayarlar / Kısayol listesi |
| Super+Esc / Super+Shift+Esc | Kilitle / Oturum (kilitle, uyku, yeniden başlat, kapat) |
| Super+Enter, Super+E, Super+B | kitty, Dolphin, Zen |
| Print / Shift+Print / Super+Print | Seçim ekranı / bütün ekran / ekran kaydı (başlat, durdur) |
| Alt+F4 | Pencereyi kapat |
| Super+F / Super+M / Super+Shift+F | Tam ekran / büyüt / yüzer ↔ döşeli |
| Super+Shift+P | Pencereyi bütün alanlarda göster (sabitle) |
| Super+C | Ortala: yüzen pencere ya da kayan düzende sütun |
| Alt+Tab / Alt+Shift+Tab | Pencere değiştirici |
| Super+oklar (hjkl) | Odak; Shift ile taşı, Ctrl ile boyutlandır |
| Super+1…9 | Alana git; bulunduğun alanın numarası önceki alana döner |
| Super+Shift+1…9 / Super+Ctrl+1…9 | Pencereyi alana taşı ve git / gönder, burada kal |
| Super+Tab / Super+Shift+Tab | Sonraki / önceki alan |
| Super+Z / Super+Shift+Z | Karalama alanı / pencereyi oraya gönder |
| Super+Alt+N / Super+Alt+D, S, M | Sıradaki düzen / döşeli, kayan, tek pencere |
| Super+Alt+oklar | Döşeli düzende sıradaki pencere o yanda açılsın (↓: alt alta) |
| Super+R | Kayan düzende sütun genişliği |
| Caps Lock | Klavye düzeni (TR ↔ US); büyük harf kilidi Shift+Caps Lock |

**Panellerin içinde** (kontrol merkezi, bildirim merkezi, müzik paneli; `services/KeyNav.qml`): oklar o yöndeki en
yakın öğeye geçer, Tab sırayla gezer, Enter ya da Boşluk seçer, sürgüde ←/→ değeri değiştirir, Delete seçili
bildirimi siler, Esc geri döner ya da kapatır. Seçili öğe vurgu renginde ince bir çerçeveyle görünür; ilk ok
tuşuna kadar hiçbiri seçili değildir. Tıklanabilir her öğenin içinde bir `NavTarget` (`components/NavTarget.qml`) durur.
Kontrol merkezi açıkken harfler sayfa açar: **W** Wi-Fi, **B** Bluetooth, **A** ses, **P** pil, **O** oturum.

## Renkler

```
scripts/colors.sh ~/Pictures/duvar-kagidi.jpg
```

Duvar kâğıdından vurgu rengini üretir (matugen → `~/.local/state/desk/colors.json`), sonra uygulamaların renklerini
(`scripts/apps_theme.py`, aşağıda) ve giriş ekranının duvar kâğıdını (`scripts/login_screen.py`) yazar. Duvar kâğıdı
Super+W ile seçilince betik kendiliğinden çalışır; elle çalıştırmak yalnızca başka yoldan değiştirince gerekir.
Vurgu Ayarlar → Görünüm'de sabit bir renge de çevrilebilir.

## Ayarlar

Super+Virgül, kontrol merkezindeki çark, Nix logosunun menüsündeki "Ayarlar…" ya da aramada "Ayarlar" açar
(ayrı bir pencere; Esc kapatır). Her değişiklik anında uygulanır ve `~/nixos-config/desk-ayarlar.json`'a yazılır:
git'le saklanır, başka bilgisayara taşınır. Dosyada yalnızca varsayılandan farklı olanlar durur; elle de
değiştirilebilir, desk hemen görür (bozuk dosyada varsayılanlarla devam eder).

| Bölüm | Neler var |
|---|---|
| Görünüm | vurgu rengi (duvar kâğıdından ya da sabit; uygulamalar da geçer), hareketi azalt, duvar kâğıdı |
| Pencereler | pencereler arası ve kenar boşluğu, kenarlık kalınlığı, alan geçişi (solma, kayma), odakta olmayanları karartma |
| Üst bar | önizleme, sağdaki simgelerin sırası (sürükle) ve görünürlüğü, saat (gün, tarih, saniye), pil yüzdesi, Pencere ve Düzen menüleri, çalışma alanları, müzik |
| Dock | simge boyu, gizlenme (akıllı, hep gizli, hep görünür), İndirilenler ve çöp, rozetler, açık uygulama işareti, sabitlenenler |
| Bildirimler | açılır bildirimin ekranda kalma süresi, rahatsız etme ve zamanlaması, uygulama başına açılır bildirim, takvimde varsayılan hatırlatma |
| Ekran | parlaklık, gece ışığı (sıcaklık, zamanlama) |
| Pil ve güç | pil durumu ve sağlığı, pil koruma, güç modu, pilde hafif görünüm, boşta karartma/kilit/uyku (pilde ve prizde), kapak |
| Klavye ve fare | klavye düzenleri ve geçiş tuşu, tuş tekrarı, işaretçi hızı, odak fareyi izlesin, dokunmatik yüzey |
| Ekran görüntüsü | köşedeki önizleme, kayıt yerleri, kayıtta kare hızı, imleç, ses |
| Kısayollar | Hyprland'deki açıklamalı kısayollar (`hyprctl binds -j`) ve panellerin tuşları |
| Hakkında | donanım, sistem ve sürümler, ayarlar dosyası, sıfırlama |

Nasıl uygulanır:

- desk'in kendi ayarları (bar, dock, renkler…) bağlamayla anında değişir (`settings/Settings.qml`, her yerde `Settings.s.…`).
- Hyprland'inkiler (boşluk, kenarlık, karartma, animasyonlar, klavye, fare): `services/Theming.qml` →
  `hyprctl eval 'desk.apply_settings({…})'` (`hypr/config/desk.lua`); `hyprctl reload`'dan sonra yeniden verilir.
  Dosyadaki değerler (`appearance.lua`, `input.lua`) desk açılana kadar geçerli.
- Boşta kalma süreleri: `services/PowerSettings.qml` → `~/.local/state/desk/hypridle.conf`; hypridle servisi bu dosyayla
  başlar ve süre değişince yeniden başlatılır. Dosya yoksa `~/.config/hypr/hypridle.conf`.
- Kapak: `~/.local/state/desk/lid.env` (`hypr/scripts/lid.sh` her kapanışta okur).
- Pil koruma: `scripts/battery_care.sh` (Lenovo'da koruma modu, şarj ~%60'ta durur; ötekilerde %80 sınırı).
  Yazma izni `nix/nixos.nix`'teki udev kuralından; ilk kurulumdan sonra bir kez yeniden başlatmak gerekir.

Pencerenin kimliği `desk-settings` (`shell.qml` → `//@ pragma AppId`): dock ve bar onu "Ayarlar" adıyla ve simgesiyle
gösterir (`desk-settings.desktop`), Hyprland ortada yüzer açar (`rules.lua`).

```
qs ipc -c desk call settings toggle
qs ipc -c desk call settings open dock     # bölümle: appearance, windows, bar, dock, notifications, display, power, input, screenshot, shortcuts, about
```

## Bar

Üstte opak bir şerit; öğeler ince dikey çizgilerle ayrılmış sekmeler gibi durur.

- **Solda:** Nix logosu (vurgu renginin iki tonunda; menüsü: Hakkında, Ayarlar, Arama, Uyku, Kilitle, Yeniden başlat /
  Kapat), numaralı çalışma alanı hücreleri, uygulamanın adı (menüsü: yeni pencere, açık pencereleri, uygulamadan çık;
  duvar kâğıdı, kontrol merkezi, Ayarlar, kilit, oturum), Pencere ve Düzen menüleri.
- **Sağda:** geri sayım ya da kayıt süresi (kırmızı noktayla; tıklayınca durur), çalan şarkı ve ilerleme çizgisi
  (tıklayınca müzik paneli), sistem tepsisi, durum simgeleri (klavye dili, ses, Bluetooth, Wi-Fi, pil), arama,
  kontrol merkezi, tarih ve saat. Sıra ve görünürlük Ayarlar → Üst bar'da (kontrol merkezi ve saat hep görünür).
- Pil simgesi bölmeli; mikrofon kullanılıyorsa kontrol merkezi simgesinin yanında turuncu nokta.
- Bir menü açıkken öbür başlığa gelince o menüye geçilir (macOS gibi). Geçiş farenin gerçekten oynamasına bağlı:
  kısayolla panel açılınca imlecin altındaki başlık kendiliğinden açılmaz.

## Dock

- Ekranın altında ortada, alt kenara yapışık ince bir şerit. Sabitlenenler Ayarlar → Dock'ta ve
  `desk-ayarlar.json`'da; dock'ta sağ tık → **Dock'ta tut** ile de değişir.
- Gizlenme: **Akıllı** (bu alandaki bir pencere dock'un yerine girince gizlenir), **Hep gizli**, **Hep görünür**
  (pencereler yer açar). Gizliyken fare ekranın alt kenarına gelince çıkar.
- Açık bir uygulamaya tıklayınca penceresine gider; birden çok penceresi varsa her tıklamada sıradakine geçer.
  Orta tık her zaman yeni pencere açar. Sağ tıkta pencere listesi, uygulamanın eylemleri ve kapatma var.
- Sağ tık menüsü ve ad etiketi dock'un kendi penceresinde çizilir (ayrı pencerede menüye tıklanamıyordu, plan: Sorun 62).
- **Sıralama:** sabitlenen bir simgeyi sürükle; ötekiler kayarak yer açar, bırakınca sıra kaydedilir. Açık ama
  sabitlenmemiş bir uygulamayı sabitlenenlerin arasına sürüklersen sabitlenir. Dock'un çok üstünde bırakırsan
  vazgeçilir (simge soluklaşır, yerine döner).
- **Rozet:** uygulamanın görmediğin bildirimlerinin sayısı simgenin köşesinde kırmızı. Bildirim gelirken o uygulama
  odaktaysa sayılmaz; uygulamaya geçince sıfırlanır; merkezden silinen bildirim sayıdan düşer.
- **Dosya bırakma:** Dolphin'den bir dosyayı uygulamanın simgesine bırak, onunla açılır (yalnızca dosya açabilen
  uygulamalar vurgulanır; uwsm `%f`/`%U` alanlarını kendisi doldurur). Çöp kutusuna bırakırsan çöpe taşınır
  (`gio trash`; Dolphin'in çöp kutusundan geri yüklenir). Kaynak dosyaya dokunulmaz (kopyala eylemi). Dock
  gizliyse dosyayı ekranın alt kenarına getir, çıkar.
- Uygulama simgeleri Colloid-Grey-Gruvbox-Dark temasından (`shell.qml` → `//@ pragma IconTheme`;
  NixOS'ta `nix/home.nix` → `colloid-icon-theme`).

## Pencere değiştirici

**Alt+Tab** (macOS'taki gibi): Alt basılıyken ekranın ortasında açık pencerelerin uygulama simgeleri çıkar, son
kullanılan başta. Tab ilerler, Shift+Tab geri gider, Alt'ı bırakınca seçilen pencereye geçilir (başka alandaysa o
alana). Esc vazgeçer. Fareyle üstüne gelmek seçer, tıklamak geçer. Başka alandaki pencerenin köşesinde alan numarası
var; seçilenin altında uygulamanın adı ve pencerenin başlığı.

Hızlı bir Alt+Tab değiştiriciyi göstermeden bir önceki pencereye geçer. Hyprland tarafı `keybinds.lua`'da: Alt+Tab
desk'e haber verir ve "switcher" tuş takımına girer; Alt'ı bırakmak ya da Esc oradan çıkarır. desk çalışmıyorsa
Alt+Tab eskisi gibi sıradaki pencereye geçer (`services/Switcher.qml`, `modules/switcher`).

## Kontrol merkezi

Super+S ya da bardaki simge. Barın altında, sağda açılan panel: Wi-Fi, Bluetooth, güç modu, rahatsız etme, gece ışığı,
pano; parlaklık ve ses sürgüleri (ses başlığında çıkış aygıtı), çalan müzik; altta pil, duvar kâğıdı, Ayarlar ve güç.
Bardaki her simge kendi sayfasıyla açar (ses → ses sayfası, Wi-Fi → ağ listesi…); sayfalar üst üste açılır, Esc ve geri
oku bir öncekine döner. Açıkken klavye bu panelde: tuşlar yukarıda (Kısayollar).

Yeniden başlat ve kapat güç sayfasında ikinci basışla onaylanır (Super+Shift+Esc doğrudan bu sayfayı açar).

## Arama

Super+Boşluk, bardaki büyüteç ya da Nix logosunun menüsündeki "Arama" açar.

- Uygulamalar, ayarlar ("wifi", "ses", "pil" kontrol merkezinin sayfasını açar) ve hızlı işlemler ("gece ışığı",
  "kilitle", "uyku", "güç modu", "düzen"). Yeniden başlatma ve kapatma onay isteyen güç sayfasını açar.
- Hesap makinesi: işlem yazınca sonuç çıkar (`2+3*4`, `sqrt(2)`, `5!`, `80'in %15'i`); Enter sonucu kopyalar.
- Dosyalar: `/` ile başla (`/vize`); ev klasöründe `fd` ile aranır. Enter açar, Ctrl+Enter klasöründe gösterir.
- Harf atlayarak ve Türkçe harflere duyarsız eşleşir; sık açtıkların öne geçer (`~/.local/state/desk/search.json`).
- Esc önce yazıyı siler, sonra kapatır.

## Bildirimler

desk bir bildirim sunucusudur (`services/Notifications.qml`). Sistemde tek sunucu olabilir: dunst, mako
gibi başka bir bildirim programı çalışmamalı. Kontrol: `busctl --user status org.freedesktop.Notifications`.

- Yeni bildirim barın altında, sağ üstte bir kart olarak açılır (`modules/notifications/NoticePopup.qml`); süresi
  Ayarlar → Bildirimler'de (varsayılan 5 sn), fare üstündeyken bekler. Ardışık gelenler sırayla gösterilir (sırada en
  çok 3; fazlası yalnızca merkezde kalır).
- Tıklayınca uygulamanın kendi eylemi çalışır (yoksa penceresine gidilir). Destekleyen uygulamalarda **Yanıtla**
  ile yanıt kartın içinde yazılır; Enter gönderir, Esc ya da dışarı tıklamak bırakır. **Sustur** o uygulamayı
  1 saat kartta göstermez (merkezde görünür; merkezde "Susturuldu · aç" ile geri açılır).
- Acil bildirimler kapatılana kadar kalır ve rahatsız etme modunu deler. Rahatsız etme açıkken ya da tam ekran bir
  pencere odaktayken bildirimler kart olarak çıkmaz, doğrudan merkeze gider; barda saatin önünde ay görünür.
- Bildirim merkezi: Super+N ya da saate tıkla. Üstte ay takvimi ve seçili günün etkinlikleri, altında uygulamaya göre
  gruplu bildirimler. Gruba tıklayınca açılır; tek bildirime tıklayınca uygulamaya gidilir. × ya da Delete siler
  (kapalı grupta bütün grubu).
- Geçmiş `~/.local/state/desk/notifications.json` dosyasında saklanır (son 50); ses yok.
- Pil %20 ve %10'da uyarır (tıklayınca tasarruf modu), %5'te acil uyarır; şarja takınca uyarı kalkar.
- Rahatsız etme: Super+Shift+N, kontrol merkezi ya da `qs ipc -c desk call notifications dnd`.

## Takvim

Bildirim merkezindeki takvim (Super+N ya da saate tıkla). Etkinlikler yalnızca bu bilgisayarda:
`~/.local/state/desk/calendar.json` (`services/Events.qml`). Telefondaki takvimle bağı yok.

- Bir güne tıkla (ya da oklarla gelip Enter): altında o günün etkinlikleri. Etkinliği olan günlerin altında nokta var.
- **+** yeni etkinlik: ad, saat (boşsa tüm gün; `14:30`, `1430`, `9` gibi), tarih (`24.11.2026`, `24.11`),
  tekrar (yok, her hafta, her ay, her yıl), hatırlatma (vaktinde, 10 dk, 1 sa, 1 gün önce; tüm gün etkinliğinde
  o gün ya da bir gün önce 09:00). Enter kaydeder, Esc vazgeçer.
- Etkinliğe tıkla: düzenle ya da sil. Tekrarlanan etkinlikte "Yalnızca bu gün" (o hafta yok) ya da "Hepsi".
- Hatırlatma vakti gelince bildirim gelir ("Takvim"); tıklayınca takvim o günde açılır. desk kapalıyken kaçan
  hatırlatma, etkinlik henüz bitmediyse açılınca gelir; geçmişe yazılan etkinlik hatırlatma göndermez.

## Kilit ekranı

Super+Esc, kapak, uykudan önce ve boşta kalınca. Hepsi `loginctl lock-session` der; hypridle da
`lock.qml`'i açar (`~/nixos-config/hypr/hypridle.conf`). Kilit, bar ile dock'un çalıştığı örnekten ayrıdır:
desk düzenlenirken ya da çökerken etkilenmez, kilitliyken dosya değişikliğiyle yeniden yüklenmez.

- Üstte duvar kâğıdı: net, %30 karartılmış (`Colors.lockDimMin`). Altta opak bir şerit, ince çizgilerle bölünmüş:
  saat ve tarih · kişi, şifre kutusu ve uyarı satırı · klavye düzeni, ağ, pil ve çalan müzik · uyku, yeniden başlat,
  kapat (son ikisi iki kez basınca).
- Yanlış şifrede kutu sallanır ve kenarı kırmızı olur; Caps Lock açıksa uyarı satırı söyler.
- Şifre PAM ile doğrulanır: `/etc/pam.d/desk-lock` (`nix/nixos.nix` → `security.pam.services.desk-lock`);
  yoksa ya da hata verirse sistemin giriş ayarı (`login`).
- Kişi resmi: `~/.face` (varsa); yoksa adın baş harfi.
- Boşta (hypridle + `hypr/scripts/idle.sh`): süreler Ayarlar → Pil ve güç'te (pilde ve prizde ayrı). Video
  oynarken hiçbiri olmaz.
- Yazılanlar hep şifre kutusuna gider: pencere etkinleşince ya da kutu odağı kaybedince odak geri verilir.
  Uykudan ve ekran kapanmasından dönünce `idle.sh resume`/`wake` imleci yerinde kıpırdatır; Hyprland klavyeyi
  kilit ekranına yeniden bağlar (tıklamak gerekmez).
- Kilit çökerse Hyprland düz renkli bir ekran gösterir; kurtarma: plan → Sorun 26.

## Giriş ekranı (SDDM)

Kilit ekranıyla aynı düzen: net ve karartılmış duvar kâğıdı, altta şerit (saat ve tarih · kişi ve şifre · klavye
düzeni ve oturum seçici · uyku, yeniden başlat, kapat). Birden çok kullanıcı varsa ada tıklayınca sıradakine geçilir.

- Tema `sddm/` (Qt 6, kendi başına; desk'in parçalarını kullanamaz, renkleri kendi içinde yazılı). `nix/nixos.nix`
  kurar (`desk.loginScreen`, varsayılan açık); temanın kendisinde değişiklik updatenix ister. Vurgu rengini
  bilemediği için seçili şifre kutusunun kenarı açık gri.
- SDDM ev klasörünü okuyamaz: duvar kâğıdının karartılmış hâli ve kişi resmi (`~/.face`) `/var/lib/desk`'e konur
  (`scripts/login_screen.py`; duvar kâğıdı değişince colors.sh, ayrıca her updatenix).
- Çıkış yapmadan denemek: `sddm-greeter-qt6 --test-mode --theme /run/current-system/sw/share/sddm/themes/desk`

İmleç teması `desk.cursor` (varsayılan Bibata-Modern-Classic, `nix/nixos.nix`); NixOS onu yalnızca Breeze temasında
kendisi verir. Giriş ekranını KWin çizer (`desk.loginCompositor`): NixOS'un varsayılanı Weston bu bilgisayarda
imleci göstermiyordu (fare çalışıyor, imleç yok). Klavye düzeni `services.xserver.xkb`'den gelir.

## Duvar kâğıdı

Super+W (ya da aramada "duvar"): ekranın ortasında bir ızgara (oklar gezinir, Enter seçer). Seçince yumuşak bir
geçişle değişir; renkler kendiliğinden güncellenir (`scripts/colors.sh`).

- Seçim `~/.local/state/desk/wallpaper.json` dosyasında. Klasör: oradaki `"directory"` yazılıysa o; yoksa şu anki
  duvar kâğıdının klasörü; o da yoksa Resimler'deki "Duvar Kağıtları" ya da "Wallpapers".
- Seçici açmadan: `qs ipc -c desk call wallpaper set /yol/resim.jpg`

## Pano

Super+V aramayı pano geçmişiyle açar (kontrol merkezindeki "Pano" da). Kopyalananları cliphist kaydeder
(`nix/home.nix` → `services.cliphist`). Yazınca süzülür; Enter kopyalar, Delete siler (imleç yazının sonundayken).
En çok 8 satır görünür, gerisi oklarla ve tekerlekle kayar. Resimlerin küçük hâli `$XDG_RUNTIME_DIR` içinde
(bellekte; kapanınca silinir).

## Ekran görüntüsü ve kaydı

**Print** ekranı dondurur ve seçim ekranını açar (`modules/screenshot`, `services/Screenshot.qml`). Açılır
menüler de çekilebilir. Altta araç çubuğu:

- **Görüntü / Kayıt** (kamera, video).
- **Alan:** sürükleyerek seç, bırakınca çekilir (boyutu yanında yazar). **Pencere:** üstüne gelinen pencere
  aydınlanır, tıklayınca çekilir. **Ekran:** tıkla ya da Enter.
- **Bekleme:** Hemen, 3 sn, 10 sn (geri sayım barda; menü açmaya vakit kalır, ekranın o anki hâli çekilir).
- Kayıtta **Ses:** bilgisayarın sesi kayda girsin mi (mikrofon değil).
- Klavye: Boşluk alan ↔ pencere, Enter bütün ekran, Esc vazgeç (ya da Print'e yeniden bas).

**Shift+Print** bütün ekranı hemen çeker. desk çalışmıyorsa iki kısayol da eski betiğe döner (`scripts/screenshot.sh`,
slurp ile alan).

Görüntü Resimler/Ekran görüntüleri'ne kaydedilir ve panoya kopyalanır; sağ altta küçük önizleme çıkar:

- Tıkla: **Satty**'de düzenle (ok, kutu, yazı, bulanıklaştırma, kırpma; renkler ve yazı tipi desk'inkiler). Enter
  kaydeder (aynı dosyanın üstüne) ve kopyalar, Esc vazgeçer.
- Üstüne gel: Düzenle, Klasörde göster, Sil (çöpe). Sürükleyip bir uygulamaya bırakılabilir.
- 6 sn sonra kendiliğinden gider; fare üstündeyken bekler.

**Kayıt** (Super+Print ya da seçim ekranında Kayıt) Videolar/Ekran kayıtları'na (mp4). Kayıt sürerken barda kırmızı
nokta ve süre; noktaya tıkla, Print ya da Super+Print'e bas, durur. Kayıt `gpu-screen-recorder` ile ekran kartında
kodlanır (pili az yorar; ekranı okuma izni `nix/nixos.nix` → `programs.gpu-screen-recorder`). Başlayamazsa
`wf-recorder`'a geçer (işlemcide kodlar, ses yok). Aramada "Ekran görüntüsü" ve "Ekran kaydı" da var.
Elle: `qs ipc -c desk call screenshot start|screen|record|stop`.

## Uygulamalar

`scripts/apps_theme.py` (colors.sh sonunda ve her updatenix'te çalışır) desk'in görünümünü uygulamalara yazar;
ayrıntılar betiğin başında:

- **kitty:** `~/.config/kitty/desk-colors.conf` (`kitty.conf`'un sonunda `include desk-colors.conf`).
  Yazı tipi, boşluklar, imleç, sekmeler `theme/kitty/settings.conf`'ta (JetBrains Mono 11.5, ince imleç, üstte sade
  sekmeler). Zemin opak, vurgu imleçte ve seçimde; açık pencereler renk değişince kendiliğinden yenilenir.
  İstem (prompt): Starship (`home.nix` → `programs.starship`).
- **Dolphin:** Kvantum teması `~/.config/Kvantum/Desk` (şablonlar `theme/kvantum/`), renk şeması
  `~/.local/share/color-schemes/Desk.colors` ve `~/.config/kdeglobals` (stil `kvantum`, şema Desk). Bar gibi tek
  şeritli araç çubuğu (`theme/dolphin/dolphinui.rc`), seçim vurgunun koyu tonunda. Renk değişince Dolphin yeniden
  açılınca güncellenir.
- **Dolphin'in kullanımı:** `scripts/dolphin_setup.py` (updatenix'te kendiliğinden; Dolphin açıksa o sefer atlanır).
  Ayrıntılı liste, klasörler önce ve `›` ile yerinde açılır; Colloid simgeleri; çift tıkla açma; sade kenar çubuğu;
  resim, video, PDF önizlemeleri; Shift+F4 bulunduğun klasörde kitty.
- **GTK3 programları:** `~/.config/gtk-3.0/desk.css` (`theme/gtk/`), temel tema adw-gtk3.
- **Obsidian:** her kasada `.obsidian/snippets/desk.css` (`theme/obsidian/`); bir kez açılır: Ayarlar → Görünüm →
  CSS parçacıkları → desk.
- **Zen:** profildeki `chrome/desk.css` (`theme/zen/`) ve `user.js`'teki desk bölümü; Zen yeniden açılınca değişir.

16 terminal rengi ve Dolphin'in yazıları (seçim dâhil) okunur kalır; `scripts/contrast.py` denetler.

## Bluetooth eşleşme

Kontrol merkezi → Bluetooth (ya da kontrol merkezi açıkken B) → Yakındaki cihazlar: seçince eşleşir, güvenilir
işaretlenir ve bağlanır. Cihaz bir şey isterse soru Bluetooth sayfasının üstünde çıkar (kontrol merkezi kapalıysa
o sayfada açılır):

- kod onayı ("033 412 · Eşleştir"; telefonda da aynı kod görünmeli), PIN ya da 6 haneli kod yazma,
  klavyede yazılacak kodu gösterme, eşleşme ya da bağlantı izni (eşleşmiş cihazlara sorulmaz).
- Bunu `scripts/bt_agent.py` yapar: BlueZ'e eşleşme yardımcısı (agent) olarak kaydolur, soruları desk'e iletir
  (Python + dbus-next; `nix/home.nix` → `DESK_PYTHON`). Yardımcı olmadan onay isteyen cihazlar ya hiç eşleşmiyor
  ya da anahtar saklanmadan yarım eşleşiyordu (plan: Sorun 52, 79).
- bluetoothctl açıkken onun yardımcısı öne geçer; sorular oraya gider. Kapatınca desk'e döner.
- Eşleşirken çevredeki cihaz araması durur (arama sürerken bağlantı "meşgul" hatası veriyor), sonra sürer.

## Pilde

Fiş çekilince (3 sn bekledikten sonra) animasyonlar %20 kısalır; takınca geri gelir (Ayarlar → Pil ve güç →
"Pilde hafif görünüm" ile kapatılabilir). desk Hyprland'e söyler (`services/Theming.qml` → `hypr/config/desk.lua` →
`desk.set_power`).

## Tasarım kuralları

**Okunabilirlik.**

| Ne | En az kontrast |
|---|---|
| yazı, gri yazı (`text`, `textMuted`) | 4.5 |
| soluk yazı, simgeler (`textFaint`: süre, ipucu, bölüm başlığı) | 3.0 |
| üstüne gelince değişen zeminlerde gri yazı | 3.0 |

Bir rengi değiştirince:

```
python3 scripts/contrast.py
```

Betik `theme/Colors.qml`'deki renkleri okuyup bütün yüzeyleri, her vurgu tonunu ve uygulamaların renklerini denetler,
kuralı bozan her şeyi listeler ve 1 ile çıkar. Ayrıca `modules/` ve `components/` içinde elle yazılmış renk arar:
**bütün renkler `theme/Colors.qml`'den gelmeli**, yoksa denetim onları göremez (giriş ekranı `sddm/` hariç).
Barda `Colors.text` değil `Colors.barText`, `barTextMuted`, `barAccent` kullanılır.

**Klavye.** Tıklanabilir her yeni öğeye bir `NavTarget` konur (`onActivated` tıklamayla aynı işi yapar); sürgüde
`horizontal: true` ve `onStepped`, yazı kutusunda `field`. Panel tuşları `KeyNav.handle(panel, event, sink)`'e verir.

**Akıcılık ve pil.**

- Değişen bir listeyi `Repeater`'a doğrudan JS dizisi olarak verme; `ScriptModel { values: … }` içine koy.
  Yoksa listedeki her küçük değişiklikte bütün satırlar silinip baştan kurulur. Wi-Fi menüsünün geç açılmasının
  nedeni buydu: tarama sırasında her sinyal güncellemesi listeyi baştan kuruyordu.
- Uzun ya da kaydırılan listeler `ListView` (yalnızca görünen satırları kurar).
- Tıklanabilir satırlar içerik değişince baştan kurulmaz. Kurulursa fare basılıyken satır değişir ve tıklama kaybolur
  (dock menüsünde böyle oldu). Menüler bu yüzden satır sayısını model alır, satırlar yerinde güncellenir.
- Sıralama sık değişen bir değere (sinyal gücü gibi) göre yapılmaz; kaba düzeylere göre yapılır ki satırlar zıplamasın.
- Sayfa açılınca yapılacak ağır işler (Wi-Fi taraması, Bluetooth araması, `nmcli`) panel ekrana geldikten sonra başlar.
- Barda sürekli çalışan animasyon olmaz. Gerekiyorsa düşük kare hızında bir `Timer` ve yalnızca görünürken.
- Açılış/kapanış animasyonlarını Hyprland yapar (`rules.lua`); QML yalnızca panelin içindeki geçişleri yapar
  (kontrol merkezinde sayfa değişimi, sürgünün kayması).

## Yapı

| Klasör | İçerik |
|---|---|
| `shell.qml` | giriş noktası |
| `theme/` | renkler, ölçüler, yazı tipleri, simgeler (tek yerden yönetilir); uygulamaların şablonları (kitty, Kvantum, Dolphin, GTK, Obsidian, Zen) |
| `components/` | her yerde kullanılan parçalar (simgeler, Nix logosu, kapak resmi, sürgü, anahtar, `NavTarget`) |
| `services/` | sistemden bilgi okuyan ve ortak işleri yapan tekil nesneler (pil, ağ, ses, Hyprland, müzik, `KeyNav`) |
| `modules/bar/` | üst bar, sistem (Nix logosu) / uygulama / Pencere / Düzen menüleri, müzik paneli, sistem tepsisi |
| `modules/menu/` | açılır menü bileşeni (bar, tepsi ve dock kullanır) |
| `modules/controlcenter/` | kontrol merkezi: Wi-Fi, Bluetooth, güç modu, sürgüler, müzik, güç |
| `modules/osd/` | ses ve parlaklık göstergesi |
| `modules/dock/` | dock: uygulamalar, İndirilenler, çöp kutusu, akıllı gizleme, sıralama, rozet, dosya bırakma |
| `modules/search/` | arama (Super+Boşluk): uygulamalar, ayarlar, hesap makinesi, dosyalar |
| `modules/notifications/` | bildirim merkezi: takvim ve etkinlikler, gruplu bildirimler, açılır bildirim kartı (`NoticePopup.qml`) |
| `modules/wallpaper/` | duvar kâğıdı katmanı ve seçici (Super+W) |
| `modules/screenshot/` | ekran görüntüsü ve kaydı: seçim ekranı, köşedeki önizleme (Print) |
| `modules/switcher/` | pencere değiştirici (Alt+Tab) |
| `modules/settings/` | Ayarlar penceresi (Super+Virgül): sayfalar ve form parçaları |
| `settings/` | ayarların kendisi (`Settings.qml`: varsayılanlar, okuma, yazma); tema ve servisler buradan okur |
| `modules/lock/` | kilit ekranı (`lock.qml` ayrı örnek olarak açar) |
| `lock.qml` | kilit ekranının giriş noktası |
| `matugen/` | renk üretim ayarı ve şablonu |
| `nix/` | Home Manager ve NixOS modülleri (programlar, servisler, ilk kurulum, PAM) |
| `sddm/` | giriş ekranı teması (SDDM, kilit ekranıyla aynı düzen) |
| `scripts/` | yardımcı betikler |

Kod İngilizce, açıklamalar Türkçe.

Başkalarından alınanlar: simgelerin çoğu Lucide'den (ISC, `LICENSE-lucide`); Nix logosu NixOS/nixos-artwork'ten
(CC BY 4.0, `LICENSE-nix-logo`). Logo dosyaya kopyalanmaz: kurulumda nixpkgs'in `nixos-icons` paketinden alınıp
iki parçaya ayrılır (`scripts/split_nix_logo.py`, `nix/home.nix` → `nixLogo`).

## Hyprland tarafı

Bazı parçalar `~/nixos-config/hypr` içindeki ayara dayanıyor:

- `keybinds.lua` → kısayollar (yukarıdaki tablo); desk'e IPC ile ulaşanlar `qs ipc -c desk call …` der:
  `search toggle|clipboard`, `controlcenter toggle|open <sayfa>`, `notifications toggle|dnd`, `media toggle`,
  `wallpaper toggle`, `settings toggle|open <bölüm>`, `osd volume|brightness`, `screenshot start|screen|record`,
  `switcher next|previous|commit|cancel`. Kısayolların `description`'ı Ayarlar → Kısayollar'da görünür
  ("Grup: ne yapar").
- `layouts.lua` → düzenler; `desk.set_layout` ve `desk.cycle_layout` (Düzen menüsü bunları çağırır).
- `autostart.lua` → desk ve hypridle burada değil, servis (`nix/home.nix`).
- `desk.lua` → desk'in çalışırken çağırdığı: `desk.set_power` (pilde hafif görünüm), `desk.apply_settings` (Ayarlar);
  `appearance.lua` → `desk.apply_animations`. Elle: `hyprctl eval 'desk.set_power(true)'`
- `input.lua` → klavye ve dokunmatik yüzey; `mouse_refocus = false` (alan değişince odak imlecin altındaki pencereye
  kendiliğinden geçmez).
- `hypridle.conf` ve `scripts/idle.sh` → boşta kalınca karartma, kilit, uyku; `loginctl lock-session` gelince kilit.
  Ayarlar'da süre değişince desk `~/.local/state/desk/hypridle.conf` yazar, hypridle onunla başlar.
- `scripts/lid.sh` → kapak (Ayarlar'daki seçim `~/.local/state/desk/lid.env`'de)
- `appearance.lua` → bulanıklık kapalı, köşeler 0, animasyonların hızı.
- `rules.lua` → `desk-popin`: menüler, kontrol merkezi, bildirim merkezi, müzik paneli, bildirim kartı, arama ve duvar
  kâğıdı seçici hafifçe büyüyerek açılır; `no-anim-panels`: bar, dock, duvar kâğıdı, ekran görüntüsü ve pencere
  değiştirici animasyonsuz (dock kendisi kayıyor, duvar kâğıdı kendi geçişini yapıyor). Katman adları
  `hyprctl layers` ile görülebilir (`desk-bar`, `desk-dock`, `desk-menu`, `desk-control-center` …).

NixOS tarafı: `nix/nixos.nix` → kilit için PAM (`security.pam.services.desk-lock`, yedek `hyprlock`);
`nix/home.nix` → `services.cliphist` (pano), `imagemagick` (giriş ekranının duvar kâğıdı, pencere kırpma),
`colloid-icon-theme`.
