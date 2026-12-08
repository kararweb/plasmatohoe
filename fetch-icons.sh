#!/bin/bash
# Downloads the icon themes that are too large to keep in the git repository.
# They are published as a release asset (see the Releases page) and are unpacked
# into ./icons, where install.sh expects them.
#
# The installer calls this automatically when icons/ is missing. You can also run
# it by hand:
#   ./fetch-icons.sh
set -uo pipefail
D="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
V=$(cat "$D/VERSION" 2>/dev/null | tr -d '[:space:]')
REPO="${PLASMATOHOE_REPO:-kararweb/plasmatohoe}"
URL="https://github.com/${REPO}/releases/download/v${V}/icons.tar.zst"

if [ -d "$D/icons/XMacTahoe-Night" ]; then
  echo "✓ ikon teması zaten var"
  exit 0
fi

fetcher=""
command -v curl >/dev/null 2>&1 && fetcher=curl
[ -z "$fetcher" ] && command -v wget >/dev/null 2>&1 && fetcher=wget
if [ -z "$fetcher" ]; then
  echo "✗ indirmek için curl veya wget gerekli" >&2
  exit 1
fi
if ! command -v zstd >/dev/null 2>&1; then
  echo "✗ açmak için zstd gerekli (Arch: sudo pacman -S zstd)" >&2
  exit 1
fi

echo "→ İkon teması indiriliyor: $URL"
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
if [ "$fetcher" = curl ]; then
  curl -fL --retry 3 --progress-bar -o "$tmp/icons.tar.zst" "$URL" || {
    echo "✗ indirme başarısız. İnternet bağlantısını kontrol et veya" >&2
    echo "  Releases sayfasından icons.tar.zst dosyasını indirip şuraya aç:" >&2
    echo "  $D" >&2
    exit 1
  }
else
  wget -O "$tmp/icons.tar.zst" "$URL" || exit 1
fi

echo "→ Arşiv açılıyor…"
zstd -dc "$tmp/icons.tar.zst" | tar -C "$D" -xf - || { echo "✗ arşiv açılamadı" >&2; exit 1; }
[ -d "$D/icons/XMacTahoe-Night" ] || { echo "✗ arşivde icons/ bulunamadı" >&2; exit 1; }
echo "✓ İkon teması hazır: $D/icons"
