#!/usr/bin/env python3
"""XMacTahoe: menü çubuğundaki zil apletini kaldırır, gizli bir sol panele taşır.

Plasma 6'da geçici bildirim balonu, benimsemiş olduğu bildirim apletinden çizilir;
yalnızca bir PANEL içinde duran apletin ekran dikdörtgeni vardır (tepsideki kopya
popupları sol üst köşeye yapıştırır). macOS'ta bildirim balonu menü çubuğunda zil
göstermez, bu yüzden aplet gizli (auto-hide) bir sol panele konur.
"""
import sys
import os

BASE = os.path.expanduser("~/.local/share/plasma/look-and-feel/")

APPLET_BLOCK = """                {
                    "config": {
                        "/": {
                            "popupHeight": "451",
                            "popupWidth": "525"
                        }
                    },
                    "plugin": "org.kde.plasma.notifications"
                },
"""

LEFT_PANEL = """        {
            "alignment": "center",
            "applets": [
                {
                    "config": {
                        "/": {
                            "popupHeight": "433",
                            "popupWidth": "324"
                        }
                    },
                    "plugin": "org.kde.plasma.notifications"
                }
            ],
            "config": {
                "/": {
                    "formfactor": "2",
                    "immutability": "1",
                    "lastScreen": "0",
                    "wallpaperplugin": "org.kde.image"
                }
            },
            "height": 32,
            "hiding": "autohide",
            "lengthMode": "fit",
            "location": "left",
            "maximumLength": 32,
            "minimumLength": 32,
            "offset": 0,
            "opacity": "translucent"
        },
"""

OLD_FILTER = """                for (var a = 0; a < p.applets.length; a++) {
                    if (p.applets[a].plugin != "dev.xarbit.appgrid") keep.push(p.applets[a]);
                }"""

NEW_FILTER = """                for (var a = 0; a < p.applets.length; a++) {
                    if (p.applets[a].plugin == "dev.xarbit.appgrid") continue;
                    // the notification applet draws the popups: only one of them may exist
                    if (p.applets[a].plugin == "org.kde.plasma.notifications") continue;
                    keep.push(p.applets[a]);
                }"""


def patch(path):
    with open(path) as fh:
        s = fh.read()
    if "org.kde.plasma.notifications" not in s:
        return f"{path}: bildirim apleti yok, atlandı"
    if APPLET_BLOCK in s:
        s = s.replace(APPLET_BLOCK, "")
        removed = True
    else:
        removed = False
    marker = '    ],\n    "serializationFormatVersion": "1"'
    if '"location": "left"' not in s:
        if marker not in s:
            return f"{path}: panel sonu bulunamadı"
        s = s.replace(marker, LEFT_PANEL + marker)
    if OLD_FILTER in s:
        s = s.replace(OLD_FILTER, NEW_FILTER)
    with open(path, "w") as fh:
        fh.write(s)
    return f"{path}: güncellendi (menü çubuğundan kaldırıldı={removed}, gizli sol panel eklendi)"


if __name__ == "__main__":
    for variant in ("XMacTahoe.Dark", "XMacTahoe.Light"):
        print(patch(BASE + variant + "/contents/layouts/org.kde.plasma.desktop-layout.js"))
