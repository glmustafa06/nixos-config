# desk'in Home Manager modülü: desk'in kullandığı programlar, desk ve hypridle servisleri,
# ~/.config/quickshell/desk bağlantısı ve ilk kurulum adımları.
#
# home.nix'te:
#   imports = [ ./desk/nix/home.nix ];
#   desk.enable = true;
#
# Sistem tarafı (kilit ekranının şifre denetimi, pil, güç modu, yazı tipleri) ayrı: nixos.nix.
{ config, lib, pkgs, ... }:

let
  cfg = config.desk;

  # desk'in ve betiklerinin çağırdığı programlar. Servisler bunları PATH'in başına ekler;
  # hyprctl, nmcli, systemctl, uwsm sistemden gelir (Hyprland'in hyprctl'ı çalışan Hyprland'le aynı
  # sürüm olmalı, o yüzden buraya konmaz).
  runtime = with pkgs; [
    quickshell
    matugen # duvar kâğıdından vurgu rengi
    imagemagick # giriş ekranının duvar kâğıdı (login_screen.py), ekran görüntüsünde pencere kırpma
    python3 # scripts/*.py
    procps # pgrep, pkill
    cliphist # pano geçmişi (Super+V)
    wl-clipboard
    grim # ekran görüntüsü
    slurp
    satty # ekran görüntüsünü düzenleme (ok, yazı, bulanıklaştırma)
    gpu-screen-recorder # ekran kaydı (ekran kartında kodlar; izni nixos.nix verir)
    wf-recorder # ekran kaydının yedeği (gpu-screen-recorder başlayamazsa)
    brightnessctl
    playerctl
    libnotify # notify-send
    xdg-utils # xdg-open: dock'taki İndirilenler, aramadaki dosyalar
    fd # aramada dosyalar
    glib # gio trash: dock'taki çöp kutusuna bırakılan dosyalar
    hyprsunset # gece ışığı
    hypridle
  ];

  # Bluetooth eşleşme yardımcısının Python'u (scripts/bt_agent.py, D-Bus için dbus-next). Yalnızca
  # servislerin içinde; profile konmaz (home.nix'teki python3'le çakışmasın).
  agentPython = pkgs.python3.withPackages (ps: [ ps.dbus-next ]);

  # Nix logosu: barın sol üstü ve Ayarlar → Hakkında (components/NixLogo.qml).
  # Kaynak: nixpkgs'teki nixos-icons (NixOS/nixos-artwork, CC BY 4.0; bkz. desk/LICENSE-nix-logo).
  # scripts/split_nix_logo.py logoyu koyu ve açık kollar diye iki beyaz SVG'ye ayırır; desk onları
  # vurgu renginin iki tonuna boyar. Ne zaman: updatenix sırasında, bir kez.
  # Ayırma başarısız olursa (ileride logo dosyası değişirse) kurulum durmaz: klasör boş kalır,
  # bar logonun yerine eski dört noktayı gösterir.
  nixLogo = pkgs.runCommand "desk-nix-logo" { nativeBuildInputs = [ pkgs.python3 ]; } ''
    mkdir -p $out
    python3 ${../scripts/split_nix_logo.py} \
      ${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg $out \
      || echo "desk: Nix logosu ayrılamadı; bar dört noktayı gösterecek" >&2
  '';

  # Ayarlar penceresinin dosyası: desk'in klasörünün yanında (~/nixos-config/desk-ayarlar.json),
  # git'te durur. desk (settings/Settings.qml) ve betikler DESK_SETTINGS'ten okur.
  settingsFile = "${dirOf cfg.source}/desk-ayarlar.json";

  withRuntime = name: command: pkgs.writeShellScript name ''
    export PATH=${lib.makeBinPath runtime}:$PATH
    export DESK_PYTHON=${agentPython}/bin/python3
    export DESK_SETTINGS=${lib.escapeShellArg settingsFile}
    export DESK_NIX_LOGO=${nixLogo}
    exec ${command}
  '';

  # hypridle: Ayarlar'daki süreler desk'in yazdığı dosyada (services/PowerSettings.qml);
  # o dosya yoksa (desk hiç açılmadıysa) ~/.config/hypr/hypridle.conf
  hypridleStart = pkgs.writeShellScript "desk-hypridle-start" ''
    config="''${XDG_STATE_HOME:-$HOME/.local/state}/desk/hypridle.conf"
    if [ -s "$config" ]; then
      exec hypridle -c "$config"
    fi
    exec hypridle
  '';

  # Grafik oturumla başlayıp biten, çökünce kendini yeniden açan servis
  sessionService = name: description: command: {
    Unit = {
      Description = description;
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
      ConditionEnvironment = "WAYLAND_DISPLAY";
    };
    Service = {
      ExecStart = "${withRuntime "desk-${name}" command}";
      Restart = "on-failure";
      RestartSec = 2;
      # Yeniden başlarken yalnızca kendisi kapanır; açtıkları (kilit ekranı, uwsm'siz açılan
      # uygulamalar) yaşamaya devam eder.
      KillMode = "process";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
in
{
  options.desk = {
    enable = lib.mkEnableOption "desk: Hyprland + Quickshell masaüstü";

    source = lib.mkOption {
      type = lib.types.str;
      default = "${config.home.homeDirectory}/nixos-config/desk";
      description = ''
        desk'in klasörü. Nix deposuna kopyalanmaz, buradan çalışır: kaydettiğin an değişir.
        ~/.config/quickshell/desk buraya bağlanır; kısayollar ve kilit o yolu kullanır.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = runtime ++ (with pkgs; [
      hyprlock # yedek kilit (plan: Sorun 26)
      (colloid-icon-theme.override { schemeVariants = [ "gruvbox" ]; colorVariants = [ "grey" ]; }) # dock'un ve Dolphin'in simgeleri (Colloid-Grey-Gruvbox-Dark)
      qt6Packages.qtstyleplugin-kvantum # Dolphin'in teması (Desk)
      # Dolphin'de önizlemeler (scripts/dolphin_setup.py açar)
      kdePackages.kdegraphics-thumbnailers # PDF, RAW
      kdePackages.ffmpegthumbs # video
      kdePackages.kimageformats # AVIF, HEIC, JXL, PSD…
      kdePackages.qtimageformats # WebP, TIFF
      xdg-terminal-exec # terminalde açılan uygulamalar (btop, nvim…) kitty'de açılsın
    ]);

    xdg.configFile."quickshell/desk".source = config.lib.file.mkOutOfStoreSymlink cfg.source;
    xdg.configFile."xdg-terminals.list".text = "kitty.desktop\n";

    # Pano geçmişi: kopyalananları cliphist'e kaydeder
    services.cliphist = {
      enable = true;
      allowImages = true;
    };

    # Günlük: journalctl --user -u desk -f      Yeniden başlat: systemctl --user restart desk
    systemd.user.services.desk = sessionService "qs" "desk: bar, dock, bildirimler, arama" "qs -c desk";

    # Boşta karartma, kilit, uyku (süreler Ayarlar → Pil ve güç'te). Kilidi bu açar; çökerse kilit
    # ekranı açık kalır, hypridle birkaç saniyede geri gelir.
    systemd.user.services.hypridle = sessionService "hypridle" "hypridle: boşta karartma, kilit, uyku" "${hypridleStart}";

    # Aramada "Ayarlar" (Super+Virgül de açar). desk'in penceresinin kimliği de bu: dock ve bar
    # onu "Ayarlar" adıyla ve bu simgeyle gösterir (shell.qml → AppId).
    xdg.desktopEntries.desk-settings = {
      name = "Ayarlar";
      genericName = "desk ayarları";
      comment = "Görünüm, bar, dock, bildirimler, güç, klavye";
      icon = "preferences-system";
      exec = "qs ipc -c desk call settings show";
      terminal = false;
      categories = [ "Settings" ];
      settings.Keywords = "settings;preferences;tercihler;ayarlar;desk;";
    };

    # İlk kurulum (her updatenix'te; yalnızca eksik olanı tamamlar, kendi anahtarları dışında bir şeye
    # dokunmaz). Dolphin açıksa dolphin_setup.py kendini atlar; bir sonraki updatenix'te yapar.
    home.activation.desk = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      desk=${lib.escapeShellArg cfg.source}
      if [ -d "$desk/scripts" ]; then
        export PATH=${lib.makeBinPath (with pkgs; [ python3 procps coreutils gnugrep imagemagick ])}:$PATH
        export DESK_SETTINGS=${lib.escapeShellArg settingsFile}
        kitty=${lib.escapeShellArg "${config.xdg.configHome}/kitty/kitty.conf"}
        if ! grep -qx 'include desk-colors.conf' "$kitty" 2>/dev/null; then
          run mkdir -p "$(dirname "$kitty")"
          run sh -c 'printf "\n# desk: renkler, yazı tipi, imleç (sonda kalsın; scripts/apps_theme.py)\ninclude desk-colors.conf\n" >> "$1"' sh "$kitty"
        fi
        run python3 "$desk/scripts/apps_theme.py" || echo "desk: apps_theme.py çalışmadı" >&2
        run python3 "$desk/scripts/dolphin_setup.py" || true
        # Giriş ekranı: duvar kâğıdı ve kişi resmi /var/lib/desk'e (ImageMagick gerekir)
        run python3 "$desk/scripts/login_screen.py" || true
      else
        echo "desk: $desk bulunamadı; ilk kurulum atlandı (desk.source)" >&2
      fi
    '';
  };
}
