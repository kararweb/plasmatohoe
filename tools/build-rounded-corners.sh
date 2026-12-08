#!/bin/bash
# =============================================================================
#  "Yuvarlatılmış köşeler" KWin efektini BU makinedeki KWin sürümüne göre
#  yeniden derler.
# =============================================================================
#  Neden gerekir? KWin eklentisinin arayüz kimliği KWin sürümünü içerir
#  (ör. org.kde.kwin.EffectPluginFactory6.8.4). Paketteki efekt 6.8.4 için
#  derlenmişti; KWin güncellenince efekt sessizce yok sayılır. Bu betik
#  kaynağı indirip o anki KWin'e göre derler ve kullanıcı dizinine koyar
#  (sistem dizinine yazmadan, sudo gerekmez).
#
#  Kullanım:  ./build-rounded-corners.sh
#  Gerekenler (Arch/CachyOS):
#      sudo pacman -S --needed base-devel cmake ninja extra-cmake-modules \
#                         vulkan-headers git
#  KWin'in geliştirme dosyaları "kwin" paketiyle gelir (KWinConfig.cmake).
# =============================================================================
set -euo pipefail
URL=https://github.com/matinlotfali/KDE-Rounded-Corners.git
COMMIT=72d9eb60ca9cc27e05bb65d87cfe827c52dac6fb
BUILD=${1:-/tmp/opencode/kwin-rounded-corners}
DEST="$HOME/.local/lib/plugins/kwin/effects"

echo "▸ KWin sürümü: $(pacman -Q kwin 2>/dev/null || echo 'bilinmiyor')"

for c in git cmake ninja; do
  command -v "$c" >/dev/null 2>&1 || { echo "✗ $c yok. Kur: sudo pacman -S --needed base-devel cmake ninja git"; exit 1; }
done
for p in extra-cmake-modules vulkan-headers; do
  pacman -Q "$p" >/dev/null 2>&1 || echo "⚠ $p paketi yok (derleme başarısız olabilir): sudo pacman -S $p"
done

mkdir -p "$(dirname "$BUILD")"
if [ -d "$BUILD/.git" ]; then
  echo "▸ Kaynak güncelleniyor: $BUILD"
  git -C "$BUILD" fetch --depth 1 origin "$COMMIT"
  git -C "$BUILD" checkout -q FETCH_HEAD
else
  echo "▸ Kaynak indiriliyor: $BUILD"
  rm -rf "$BUILD"
  git clone --depth 1 "$URL" "$BUILD"
  git -C "$BUILD" checkout -q "$COMMIT"
fi

# Qt6'yı zorunlu kıl (AUR paketinin yaptığı yamalar)
sed -E -e 's&\bQUIET\b&REQUIRED&' -i "$BUILD/cmake/qtversion.cmake"

echo "▸ Derleniyor (birkaç dakika sürebilir) ..."
cmake -B "$BUILD/build" -S "$BUILD" -G Ninja -Wno-dev
cmake --build "$BUILD/build"

mkdir -p "$DEST/plugins" "$DEST/configs"
install -Dm755 "$BUILD/build/bin/kwin4_effect_shapecorners.so" "$DEST/plugins/kwin4_effect_shapecorners.so"
install -Dm755 "$BUILD/build/bin/kwin_shapecorners_config.so"  "$DEST/configs/kwin_shapecorners_config.so"

KV=$(pacman -Q kwin 2>/dev/null | awk '{print $2}' | cut -d- -f1)
# not: "strings | grep -q" pipefail ile SIGPIPE verebilir; çıktı önce toplanır
EFFECT_IDS=$(strings "$DEST/plugins/kwin4_effect_shapecorners.so" | grep -o 'EffectPluginFactory[0-9][0-9.]*' | sort -u | tr '\n' ' ')
case "$EFFECT_IDS" in
  *"EffectPluginFactory${KV}"*)
    echo "✓ Efekt KWin $KV için derlendi: $DEST/plugins/kwin4_effect_shapecorners.so"
    ;;
  *)
    echo "⚠ Derlenen efektin arayüz kimliği KWin $KV ile eşleşmiyor (bulunan: ${EFFECT_IDS:-hiç})."
    exit 1
    ;;
esac

kwriteconfig6 --file kwinrc --group Plugins --key kwin4_effect_shapecornersEnabled true
kwriteconfig6 --file kwinrc --group Round-Corners --key InactiveCornerRadius 12
gdbus call --session --dest org.kde.KWin --object-path /KWin --method org.kde.KWin.reconfigure >/dev/null 2>&1 || true
echo "✓ Etkinleştirildi. Etkiyi görmek için bir pencere açıp köşeleri kontrol edin."
