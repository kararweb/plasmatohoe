#!/bin/bash
# =============================================================================
#  PlasmaTahoe kurulum paketi (XMacTahoe tabanlı) - macOS Tahoe görünümlü KDE Plasma 6
# =============================================================================
#  Bu paket, bu makinede yapılan tüm düzeltmeleri içerir:
#    * yuvarlatılmış köşeler efekti (çalışan KWin sürümüne göre derlenmiş)
#    * bildirim balonları (sağ üstte görünür) ve Bildirim Merkezi geçmişi
#    * açık/koyu tema senkronizasyonu (Kvantum, GTK2/3/4, ikonlar, Konsole,
#      Kate, OpenCode TUI)
#    * menü çubuğu + dock yerleşimi, her ekran için kendi paneli
#    * Flex.Hub / kppleMenu / Notification Center QML düzeltmeleri
#    * Plymouth açılış teması ve giriş ekranı teması
#
#  Kullanım:
#    ./install.sh                kurar (koyu tema)
#    ./install.sh --light        açık tema ile kurar
#    ./install.sh --root         ayrıca sistem geneli adımları yapar (Plymouth,
#                               giriş ekranı) - gerekli komutlar için sudo kullanılır
#    ./install.sh --mac-keys     macOS klavye kısayollarını da uygular
#    ./install.sh --dry-run      ne yapılacağını gösterir, değişiklik yapmaz
#    ./install.sh --no-restart   plasmashell'i yeniden başlatmaz
#
#  Sıfırdan bir sistemde: önce Arch/CachyOS için plasma + kwin kurulu olmalı.
# =============================================================================
set -uo pipefail
D="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
LS="$HOME/.local/share"
CFG="$HOME/.config"
RT="$LS/xmactahoe/package"

VARIANT=dark; ROOT=0; DRY=0; RESTART=1; APPLY=1; UPDATE=0; MACKEYS=0
for a in "$@"; do
  case "$a" in
    --light) VARIANT=light;; --dark) VARIANT=dark;;
    --root) ROOT=1;; --dry-run) DRY=1;; --no-restart) RESTART=0;;
    --no-apply) APPLY=0; RESTART=0;;
    --update) UPDATE=1; APPLY=0; RESTART=0;;
    --mac-keys) MACKEYS=1;;
    -h|--help) sed -n '2,25p' "$0" | sed 's/^# \{0,1\}//'; exit 0;;
    *) echo "bilinmeyen seçenek: $a (--help)"; exit 1;;
  esac
done

step() { echo; echo "▸ $*"; }
run() { if [ "$DRY" = 1 ]; then echo "  [kuru çalışma] $*"; else "$@"; fi; }
copy() { if [ "$DRY" = 1 ]; then echo "  [kuru çalışma] kopyala: $*"; else cp -a "$@"; fi; }

# Sandbox: a test run with a fake HOME must never apply the theme to the live session.
[ "${XMACTAHOE_SANDBOX:-0}" = 1 ] && { APPLY=0; RESTART=0; }
# Safety: applying a look-and-feel and restarting plasmashell ignore $HOME. With a fake home
# that would wreck the running desktop, so refuse unless the caller opted into the sandbox.
REAL_HOME=$(getent passwd "$(id -un)" 2>/dev/null | cut -d: -f6)
if [ "${XMACTAHOE_SANDBOX:-0}" != 1 ] && [ -n "$REAL_HOME" ] && [ "$HOME" != "$REAL_HOME" ]; then
  echo "✗ HOME ($HOME) gerçek kullanıcı ev dizini değil ($REAL_HOME)." >&2
  echo "  Bu betik panel/tema gibi oturum geneli ayarlara dokunur." >&2
  echo "  Test için:  XMACTAHOE_SANDBOX=1 ./install.sh --no-apply" >&2
  exit 1
fi
# Root olarak çalıştırmak temayı /root içine kurar; sistem adımları için --root kullanılır.
if [ "$(id -u)" = 0 ] && [ "${XMACTAHOE_ALLOW_ROOT:-0}" != 1 ]; then
  echo "✗ Bu betiği sudo/root olarak değil, kendi kullanıcınla çalıştır." >&2
  echo "  Sistem geneli adımlar için:  ./install.sh --root  (betik sudo'yu kendi çağırır)" >&2
  exit 1
fi

echo "══════════════════════════════════════════════════════════════"
echo " PlasmaTahoe kurulumu  ($D)"
echo "══════════════════════════════════════════════════════════════"

# ------------------------------------------------------------------ ön koşullar
step "Ön koşullar"
missing=""
for c in plasmashell plasma-apply-lookandfeel kwriteconfig6 gdbus; do
  command -v "$c" >/dev/null 2>&1 || missing="$missing $c"
done
if [ -n "$missing" ]; then
  echo "✗ Şu komutlar yok: $missing"
  echo "  Arch/CachyOS: sudo pacman -S plasma-workspace kwriteconfig6"
  exit 1
fi
echo "✓ Plasma bulundu"

# ------------------------------------------------------------------ ikonlar
# 422 MB / 90k dosya olduğu için ikonlar git deposunda değil, release asset olarak
# dağıtılır. Tam çevrimdışı pakette icons/ zaten vardır.
if [ ! -d "$D/icons/XMacTahoe-Night" ]; then
  step "İkon teması indiriliyor"
  if [ "$DRY" = 1 ]; then
    echo "  [kuru çalışma] $D/fetch-icons.sh"
  elif [ -x "$D/fetch-icons.sh" ]; then
    "$D/fetch-icons.sh" || exit 1
  else
    echo "✗ icons/ eksik ve fetch-icons.sh bulunamadı." >&2
    echo "  Releases sayfasından icons.tar.zst indirip bu klasöre aç." >&2
    exit 1
  fi
fi

# ------------------------------------------------------------------ geri alma noktası
if [ "$UPDATE" = 0 ]; then
step "Geri alma noktası"
RP="$LS/xmactahoe/restore"
if [ "$DRY" = 1 ]; then
  echo "  [kuru çalışma] $RP oluşturulacak"
elif [ ! -d "$RP" ]; then
  mkdir -p "$RP"
  for f in kdeglobals kwinrc kwinrulesrc plasmarc plasmashellrc plasma-org.kde.plasma.desktop-appletsrc kscreenlockerrc plasmanotifyrc kglobalshortcutsrc konsolerc dolphinrc katerc kwriterc; do
    [ -f "$CFG/$f" ] && cp "$CFG/$f" "$RP/"
  done
  for d in kdedefaults gtk-3.0 gtk-4.0 Kvantum; do [ -d "$CFG/$d" ] && cp -r "$CFG/$d" "$RP/"; done
  echo "✓ kurulum öncesi ayarlar $RP içine kaydedildi (xmactahoe restore)"
elif [ -d "$D/config/restore-fallback" ]; then
  cp -a "$D/config/restore-fallback/." "$RP/" 2>/dev/null && echo "✓ yedek geri alma noktası kullanıldı"
fi
else
  step "Geri alma noktası (güncelleme modu: korunuyor)"
fi

# ------------------------------------------------------------------ tema dosyaları
step "Tema dosyaları kopyalanıyor"
mkdir -p "$LS"/{plasma,color-schemes,icons,aurorae,wallpapers,fonts,konsole,applications,kio,org.kde.syntax-highlighting} "$HOME/.themes" "$CFG/Kvantum" "$HOME/.local/bin"
copy "$D"/plasma/look-and-feel "$LS/plasma/"
copy "$D"/plasma/plasmoids     "$LS/plasma/"
copy "$D"/plasma/desktoptheme  "$LS/plasma/"
copy "$D"/color-schemes/.      "$LS/color-schemes/"
copy "$D"/icons/.              "$LS/icons/"
copy "$D"/aurorae/themes       "$LS/aurorae/"
copy "$D"/wallpapers/.         "$LS/wallpapers/"
copy "$D"/fonts/.              "$LS/fonts/"
if [ "$DRY" = 0 ] && command -v fc-cache >/dev/null 2>&1; then fc-cache -f >/dev/null 2>&1 && echo "✓ yazı tipi önbelleği güncellendi"; fi
copy "$D"/konsole/.            "$LS/konsole/"
copy "$D"/applications/.       "$LS/applications/"
copy "$D"/kio/servicemenus     "$LS/kio/"
copy "$D"/org.kde.syntax-highlighting/themes/. "$LS/org.kde.syntax-highlighting/themes/"
copy "$D"/themes/MacTahoe-Dark "$D"/themes/MacTahoe-Light "$HOME/.themes/"
copy "$D"/Kvantum/XMacTahoe    "$CFG/Kvantum/"

# ------------------------------------------------------------------ komutlar (runtime paket)
step "Komutlar hazırlanıyor"
if [ "$DRY" = 1 ]; then
  echo "  [kuru çalışma] çalışma kopyası: $RT"
else
  rm -rf "$RT"; mkdir -p "$RT"
  cp -a "$D/uninstall.sh" "$D/VERSION" "$D/bin" "$D/extra" "$D/tools" "$D/patches" "$RT/" 2>/dev/null
  # xmactahoe update calls $RT/install.sh, which must stay the *upstream* network installer;
  # our snapshot installer goes in beside it as install.sh.xmactahoe.
  cp -a "$D/install.sh" "$RT/install.sh.xmactahoe" 2>/dev/null
  if [ -f "$D/extra/upstream-install.sh" ]; then
    cp -a "$D/extra/upstream-install.sh" "$RT/install.sh"
  fi
  chmod +x "$RT/install.sh" "$RT/install.sh.xmactahoe" 2>/dev/null
  mkdir -p "$RT/plasma"; cp -a "$D/plasma/desktoptheme" "$RT/plasma/" 2>/dev/null
  cp -a "$D/wallpapers/XMacTahoe-Dynamic" "$RT/wallpapers/" 2>/dev/null || true
  mkdir -p "$CFG/xmactahoe"; echo "$RT" > "$CFG/xmactahoe/package-dir"
  cp "$D/bin/xmactahoe" "$HOME/.local/bin/"
  for s in "$D"/extra/xmactahoe-* "$D/extra/kde-desktop-repair"; do
    # eski "*.pre-plasma-guard-*" yedekleri komut değildir, kurulmaz
    case "$s" in *.conf|*.pre-plasma-guard-*) ;; *) cp "$s" "$HOME/.local/bin/";; esac
  done
  chmod +x "$HOME/.local/bin/xmactahoe" "$HOME/.local/bin"/xmactahoe-* "$HOME/.local/bin/kde-desktop-repair"
fi
echo "✓ xmactahoe komutları hazır"

# ------------------------------------------------------------------ global menu
step "Küresel menü (Firefox, Thunderbird, KiCad, VS Code)"
if [ "$DRY" = 1 ]; then
  echo "  [kuru çalışma] $HOME/.local/bin/xmactahoe-globalmenu --install"
elif [ "${XMACTAHOE_SANDBOX:-0}" = 1 ]; then
  "$HOME/.local/bin/xmactahoe-globalmenu" --quiet || true
else
  # libdbusmenu-* and appmenu-gtk-module are the menu transport; installing
  # them is the only step of a normal install that may ask for the sudo
  # password. It fails softly: the theme still installs without them.
  "$HOME/.local/bin/xmactahoe-globalmenu" --install || true
fi
echo "✓ küresel menü hazırlandı"

# ------------------------------------------------------------------ yerel yamalar
step "Yerel düzeltmeler uygulanıyor (bildirim merkezi, panel, Flex.Hub, kppleMenu)"
copy "$D"/patches/plasmoids/.     "$LS/plasma/plasmoids/"
copy "$D"/patches/look-and-feel/. "$LS/plasma/look-and-feel/"
# yama anlık görüntüsü kalıcı yere: "xmactahoe update" sonrasında xmactahoe-patches bunu geri yükler
if [ "$DRY" = 1 ]; then
  echo "  [kuru çalışma] yama anlık görüntüsü: $LS/xmactahoe/patches"
else
  rm -rf "$LS/xmactahoe/patches"
  mkdir -p "$LS/xmactahoe"
  cp -a "$D/patches" "$LS/xmactahoe/patches"
  echo "✓ yama anlık görüntüsü $LS/xmactahoe/patches içine yazıldı (xmactahoe-patches)"
fi

# ------------------------------------------------------------------ systemd
step "Arka plan servisleri"
mkdir -p "$CFG/systemd/user"
copy "$D"/extra/systemd/xmactahoe-variant.* "$D"/extra/systemd/xmactahoe-panels.* "$CFG/systemd/user/"
if [ "${XMACTAHOE_SANDBOX:-0}" = 1 ]; then
  echo "  [sandbox] systemctl çağrıları atlandı"
else
  run systemctl --user daemon-reload
  run systemctl --user enable --now xmactahoe-variant.path
  run systemctl --user enable --now xmactahoe-panels.path
fi
echo "✓ tema değişimi ve yeni ekran servisleri etkin"

# ------------------------------------------------------------------ kullanıcı ayarları
if [ "$UPDATE" = 0 ]; then
step "Kullanıcı ayarları geri yükleniyor"
# Kuru çalıştırmada da yedek alınmaz: hiçbir şey değiştirilmez.
backup_cfg() { [ "$DRY" = 1 ] && return 0; [ -f "$1" ] && cp "$1" "$1.xmactahoe.bak"; return 0; }
# Yalnızca tema ile ilgili dosyalar; kullanıcının kısayolları, pencere kuralları ve
# ekran/panel geometrisi (kglobalshortcutsrc, kwinrulesrc, kwinrc, plasmashellrc) korunur.
for f in kdeglobals plasmanotifyrc konsolerc katerc kwriterc dolphinrc; do
  [ -f "$D/config/$f" ] || continue
  backup_cfg "$CFG/$f"
  copy "$D/config/$f" "$CFG/$f"
done
[ -f "$D/config/gtk-2.0/.gtkrc-2.0" ] && { backup_cfg "$HOME/.gtkrc-2.0"; copy "$D/config/gtk-2.0/.gtkrc-2.0" "$HOME/.gtkrc-2.0"; }
for v in gtk-3.0 gtk-4.0; do
  [ -f "$D/config/$v/settings.ini" ] || continue
  mkdir -p "$CFG/$v"; backup_cfg "$CFG/$v/settings.ini"; copy "$D/config/$v/settings.ini" "$CFG/$v/settings.ini"
done
# GTK3: keep wxWidgets windows (KiCad) opaque; xmactahoe-sync-variant re-applies
# the rule after a variant switch in case KDE rewrites gtk.css.
[ -f "$D/config/gtk-3.0/gtk.css" ] && { mkdir -p "$CFG/gtk-3.0"; backup_cfg "$CFG/gtk-3.0/gtk.css"; copy "$D/config/gtk-3.0/gtk.css" "$CFG/gtk-3.0/gtk.css"; }
[ -f "$D/config/Kvantum/kvantum.kvconfig" ] && { mkdir -p "$CFG/Kvantum"; copy "$D/config/Kvantum/kvantum.kvconfig" "$CFG/Kvantum/"; }
# temanın kendi durumu: vurgu rengi, cam, logo, Bildirim Merkezi, konum, kısayollar
mkdir -p "$CFG/xmactahoe"
for f in accent appearance-event buttons center dynamic-slot glass glass-last glass-level keys-backup.json location logo preset; do
  [ -f "$D/config/xmactahoe/$f" ] && copy "$D/config/xmactahoe/$f" "$CFG/xmactahoe/$f"
done
echo "✓ ayarlar geri yüklendi"
else
  step "Kullanıcı ayarları (güncelleme modu: korunuyor)"
fi

# ------------------------------------------------------------------ KWin yuvarlak köşe efekti
step "Yuvarlatılmış köşeler efekti"
if command -v pacman >/dev/null 2>&1; then
  KWIN_VER=$(pacman -Q kwin 2>/dev/null | awk '{print $2}' | cut -d- -f1)
elif command -v rpm >/dev/null 2>&1; then
  KWIN_VER=$(rpm -q --qf '%{VERSION}\n' kwin 2>/dev/null | head -1)
else
  KWIN_VER=""
fi
EFFECT_DIR="$HOME/.local/lib/plugins/kwin/effects"
mkdir -p "$EFFECT_DIR/plugins" "$EFFECT_DIR/configs"
if [ -f "$D/kwin-effect/effects/plugins/kwin4_effect_shapecorners.so" ]; then
  # hazır derlenmiş efekt yalnızca aynı KWin sürümünde çalışır (arayüz kimliği sürümü içerir)
  # not: "strings | grep -q" pipefail ile SIGPIPE verebilir; çıktı önce toplanır
  EFFECT_IDS=$(strings "$D/kwin-effect/effects/plugins/kwin4_effect_shapecorners.so" 2>/dev/null \
               | grep -o 'EffectPluginFactory[0-9][0-9.]*' | sort -u | tr '\n' ' ')
  case "$EFFECT_IDS" in
    *"EffectPluginFactory${KWIN_VER}"*)
      copy "$D/kwin-effect/effects/plugins/kwin4_effect_shapecorners.so" "$EFFECT_DIR/plugins/"
      copy "$D/kwin-effect/effects/configs/kwin_shapecorners_config.so" "$EFFECT_DIR/configs/"
      if [ "$DRY" = 0 ]; then
        kwriteconfig6 --file kwinrc --group Plugins --key kwin4_effect_shapecornersEnabled true
        if [ "${XMACTAHOE_SANDBOX:-0}" != 1 ] && [ -x "$HOME/.local/bin/xmactahoe-round-corners" ]; then
          "$HOME/.local/bin/xmactahoe-round-corners" >/dev/null 2>&1 || true
        fi
      fi
      echo "✓ efekt kuruldu (KWin $KWIN_VER)"
      ;;
    *)
      echo "⚠ hazır efekt KWin $KWIN_VER için derlenmemiş (bulunan: ${EFFECT_IDS:-hiç})."
      echo "  Yeniden derlemek için:  $D/tools/build-rounded-corners.sh"
      ;;
  esac
else
  echo "⚠ hazır efekt yok. Yeniden derleyin: $D/tools/build-rounded-corners.sh"
fi

# ------------------------------------------------------------------ OpenCode TUI
step "OpenCode TUI teması"
if [ -d "$CFG/opencode" ] || command -v opencode >/dev/null 2>&1; then
  mkdir -p "$CFG/opencode"
  [ -f "$CFG/opencode/cli.json" ] || printf '{\n  "$schema": "https://opencode.ai/v2/cli.json",\n  "theme": {\n    "name": "opencode",\n    "mode": "dark"\n  }\n}\n' > "$CFG/opencode/cli.json"
  echo "✓ ~/.config/opencode/cli.json hazır (tema modu aşağıda eşitleniyor)"
else
  echo "· OpenCode kurulu değil, atlandı"
fi

# ------------------------------------------------------------------ temayı uygula
if [ "$APPLY" = 1 ]; then
  step "Tema uygulanıyor ($VARIANT)"
  LNF="XMacTahoe.$( [ "$VARIANT" = light ] && echo Light || echo Dark )"
  run plasma-apply-lookandfeel -a "$LNF" --resetLayout
  sleep 3
  run "$HOME/.local/bin/xmactahoe-sync-variant"
  run "$HOME/.local/bin/xmactahoe-thunderbird"
  run "$HOME/.local/bin/xmactahoe-notification-popups"
  # Bildirim Merkezi menü çubuğunda (saatin yerine) - tema tercihine göre
  if [ "$(cat "$CFG/xmactahoe/center" 2>/dev/null)" = on ]; then
    run "$HOME/.local/bin/xmactahoe-center" on
  fi
  run "$HOME/.local/bin/xmactahoe-panels" clone
  # Menü çubuğu: CPU/GPU sıcaklıkları + tray yinelenenlerini gizleme (şablon zaten ayarlı;
  # bu adım eski bir yapılandırma üzerine kurulumda da düzeltir)
  run "$HOME/.local/bin/xmactahoe-menubar"
  # Menü çubuğuna "↻ Tazele" düğmesi + Alt+Shift+R: açık Qt/Kvantum pencereleri
  # varyant geçişinden sonra bu düğmeyle yenilenir (KVantum canlı geçiş yapamaz)
  run "$HOME/.local/bin/xmactahoe-refresh" --install
  if [ "$MACKEYS" = 1 ] && [ -x "$HOME/.local/bin/xmactahoe-keys" ]; then
    run "$HOME/.local/bin/xmactahoe-keys" mac
  fi
  echo "✓ $LNF uygulandı"
else
  step "Tema uygulanmadı (--no-apply)"
  echo "  Dosyalar kuruldu. Temayı elle uygulamak için:  xmactahoe dark  (veya light)"
fi

# ------------------------------------------------------------------ sistem adımları
if [ "$ROOT" = 1 ]; then
  step "Sistem adımları (Plymouth + giriş ekranı)"
  if ! command -v sudo >/dev/null 2>&1; then
    echo "⚠ Bu adım için sudo gerekli (paket: sudo)."
  else
    run sudo rm -rf /usr/share/plymouth/themes/xmactahoe
    run sudo cp -r "$D/extra/plymouth/xmactahoe" /usr/share/plymouth/themes/
    run sudo plymouth-set-default-theme -R xmactahoe
    run sudo mkdir -p /etc/plasmalogin.conf.d
    run sudo cp "$D/extra/apps/plasmalogin-theme.conf" /etc/plasmalogin.conf.d/theme.conf
    echo "✓ Plymouth ve giriş ekranı teması kuruldu"
  fi
fi

# ------------------------------------------------------------------ bitiş
if [ "$RESTART" = 1 ] && [ "$DRY" = 0 ]; then
  step "Plasma yeniden başlatılıyor"
  systemctl --user restart plasma-plasmashell.service 2>/dev/null || true
  sleep 12
fi

echo
echo "══════════════════════════════════════════════════════════════"
echo " ✓ Kurulum tamam"
echo "══════════════════════════════════════════════════════════════"
echo "   xmactahoe light|dark      tema değiştir"
echo "   xmactahoe doctor          kurulumu denetle"
echo "   xmactahoe panels clone    yeni ekrana menü çubuğu ve dock ekle"
echo "   xmactahoe restore         kurulum öncesi ayarlara dön"
if [ "$DRY" = 1 ]; then echo "   (kuru çalışma: hiçbir şey değiştirilmedi)"; fi
