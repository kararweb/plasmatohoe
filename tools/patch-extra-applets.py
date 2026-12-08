#!/usr/bin/env python3
"""XMacTahoe: menü çubuğuna bu makinedeki iki ek apleti ekler.

com.adweb.dermaga (duvar kağıdı/deri değiştirici) ve org.kde.plasma.systemmonitor
(CPU/GPU göstergesi) tema şablonunda yoktu; masaüstü hazırlandığında elle eklenmişti.
Paket, yeni bir sistemde aynı masaüstünü kurabilsin diye şablona da ekliyoruz.
"""
import sys
import os

BASE = os.path.expanduser("~/.local/share/plasma/look-and-feel/")

ANCHOR = """                {
                    "config": {
                        "/General": {
                            "extraItems": "org.kde.plasma.clipboard,org.kde.plasma.battery,org.kde.plasma.brightness,org.kde.plasma.networkmanagement,org.kde.plasma.bluetooth,org.kde.plasma.volume,org.kde.plasma.mediacontroller,org.kde.plasma.devicenotifier,org.kde.plasma.printmanager,org.kde.plasma.keyboardlayout,org.kde.plasma.keyboardindicator,org.kde.plasma.cameraindicator,org.kde.plasma.manage-inputmethod",
                            "iconSpacing": "3",
                            "scaleIconsToFit": "false"
                        }
                    },
                    "plugin": "org.kde.plasma.systemtray"
                },
"""

EXTRA = """                {
                    "config": {},
                    "plugin": "com.adweb.dermaga"
                },
                {
                    "config": {},
                    "plugin": "org.kde.plasma.systemmonitor"
                },
"""


def patch(path):
    with open(path) as fh:
        s = fh.read()
    if '"plugin": "com.adweb.dermaga"' in s:
        return f"{path}: ek apletler zaten var"
    if ANCHOR not in s:
        return f"{path}: sistem tepsisi bloğu bulunamadı"
    s = s.replace(ANCHOR, ANCHOR + EXTRA)
    with open(path, "w") as fh:
        fh.write(s)
    return f"{path}: dermaga + systemmonitor eklendi"


if __name__ == "__main__":
    for variant in ("XMacTahoe.Dark", "XMacTahoe.Light"):
        print(patch(BASE + variant + "/contents/layouts/org.kde.plasma.desktop-layout.js"))
