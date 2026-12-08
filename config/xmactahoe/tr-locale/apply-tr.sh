#!/usr/bin/env bash
# XMacTahoe Türkçe çevirisini (güncelleme sonrası) yeniden uygular.
set -euo pipefail
SRC="$HOME/.config/xmactahoe/tr-locale"
apply() { # po target-dir mo-name
  mkdir -p "$2"; msgfmt -c -o "$2/$3" "$1";
}
apply "$SRC/center-tr.po" \
  "$HOME/.local/share/plasma/plasmoids/org.xmactahoe.center/contents/locale/tr/LC_MESSAGES" \
  "plasma_applet_org.xmactahoe.center.mo"
apply "$SRC/laf-dark.po" \
  "$HOME/.local/share/plasma/look-and-feel/XMacTahoe.Dark/contents/locale/tr/LC_MESSAGES" \
  "plasma_lookandfeel_XMacTahoe.Dark.mo"
apply "$SRC/laf-light.po" \
  "$HOME/.local/share/plasma/look-and-feel/XMacTahoe.Light/contents/locale/tr/LC_MESSAGES" \
  "plasma_lookandfeel_XMacTahoe.Light.mo"
echo "Türkçe kataloglar kuruldu. plasmashell'i yenilemek için: plasmashell --replace &"

# Flex Hub (Plasma.Flex.Hub widget'ı) — tema ile gelmeyen ayrı bir eklentidir
apply "$SRC/flexhub-tr.po" \
  "$HOME/.local/share/plasma/plasmoids/Plasma.Flex.Hub/contents/locale/tr/LC_MESSAGES" \
  "plasma_applet_Plasma.Flex.Hub.mo"

# QML kaynak metinlerini de Türkçeleştir (catalog yüklenmese bile garanti)
python3 - "$SRC" <<'PYEOF'
import re,glob,os,sys
def load_po(path):
    d={}; mid=None
    for line in open(path,encoding='utf-8'):
        line=line.rstrip('\n')
        if line.startswith('msgid "'): mid=line[7:-1].replace('\\"','"')
        elif line.startswith('msgstr "') and mid is not None:
            v=line[8:-1].replace('\\"','"')
            if mid and v and mid!=v: d[mid]=v
            mid=None
    return d
base="${HOME}/.local/share/plasma/plasmoids"
for name,po in (('Plasma.Flex.Hub','flexhub-tr.po'),('org.xmactahoe.center','center-tr.po')):
    tr=load_po(os.path.join(sys.argv[1],po))
    for qml in glob.glob(f'{base}/{name}/contents/**/*.qml',recursive=True):
        src=open(qml,encoding='utf-8').read(); orig=src
        for en in sorted(tr,key=len,reverse=True):
            for q in ('"',"'"):
                src=src.replace(f'i18n({q}{en}{q}', f'i18n({q}{tr[en]}{q}')
        if src!=orig: open(qml,'w',encoding='utf-8').write(src)
print("QML kaynaklar Türkçeleştirildi")
PYEOF
