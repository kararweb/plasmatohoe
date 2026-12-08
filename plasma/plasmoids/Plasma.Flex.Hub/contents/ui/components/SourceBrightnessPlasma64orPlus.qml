import QtQuick
import QtQuick.Layouts

import org.kde.coreaddons as KCoreAddons
import org.kde.kcmutils // KCMLauncher
import org.kde.config as KConfig  // KAuthorized.authorizeControlModule
import org.kde.notification
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.kitemmodels as KItemModels

import org.kde.plasma.private.brightnesscontrolplugin
import org.kde.plasma.workspace.dbus as DBus

Item {
    id: root

    // Plasma 6.8 replaced NightLightControl with NightLightInhibitor
    property bool activeNightLight: nightLightControl.inhibited


    property int realValueSlider: 0
    property int cnValue: mainScreen ? mainScreen.brightness : 0
    // Plasma 6.4 yolu da aynı bozuk rol aramasını kullanıyordu; Repeater
    // rol adlarını doğrudan çözdüğü için okuma bu yolla yapılıyor.
    // 0..10000 normalleştirilmiş ölçek 0..500 bandına indirilir.
    property var valueSlider: mainScreen ? mainScreen.brightness / 20 : 0
    property var maxSlider: mainScreen ? mainScreen.maxBrightness / 20 : 0
    property bool readyData: false
    readonly property int brightnessMin: (maxSlider > 5 ? 1 : 0)

    property bool runningNightToggle: nightLightControl.inhibited

    signal nightMode

    ScreenBrightnessControl {
        id: screenBrightnessControl
        //isSilent: brightnessAndColorControl.expanded
    }

    // Displays modeli asenkron dolar; Repeater sayesinde hem ilk dolum hem
    // sonraki güncellemeler otomatik yansır (model dolmadan önce bağlanan
    // Connections sinyalleri hiç ateşlenmeyip slider'ı 0'da bırakıyordu).
    Repeater {
        id: displaysRepeater
        model: screenBrightnessControl.displays
        Item {
            property string displayName: model.displayName ?? ""
            // powerdevil parlaklığı 0..10000 normalleştirilmiş ölçekte tutar
            property real brightness: Number(model.brightness ?? 0)
            property real maxBrightness: Number(model.maxBrightness ?? 0)
            property string label: model.label ?? ""
        }
    }

    property var mainScreen: displaysRepeater.count > 0 ? displaysRepeater.itemAt(0) : null

    onRealValueSliderChanged: {
        var delta = realValueSlider - valueSlider
        screenBrightnessControl.adjustBrightnessStep(
            delta < 0 ? ScreenBrightnessControl.Decrease : ScreenBrightnessControl.Increase) ;
    }

    DBus.Properties {
        id: nightLightControl
        busType: DBus.BusType.Session
        service: "org.kde.KWin.NightLight"
        path: "/org/kde/KWin/NightLight"
        iface: "org.kde.KWin.NightLight"

        // This property holds a value to indicate if Night Light is available.
        readonly property bool available: Boolean(properties.available)
        // This property holds a value to indicate if Night Light is enabled.
        readonly property bool enabled: Boolean(properties.enabled)
        // This property holds a value to indicate if Night Light is running.
        readonly property bool running: Boolean(properties.running)
        // This property holds a value to indicate whether night light is currently inhibited.
        readonly property bool inhibited: Boolean(properties.inhibited)
        // This property holds a value to indicate whether night light is currently inhibited from the applet can be uninhibited through it.
        readonly property bool inhibitedFromApplet: NightLightInhibitor.inhibited
        // This property holds a value to indicate which mode is set for transitions (0 - automatic location, 1 - manual location, 2 - manual timings, 3 - constant)

        readonly property bool transitioning: currentTemperature != targetTemperature
        readonly property bool hasSwitchingTimes: mode != 3
        readonly property bool togglable: !inhibited || inhibitedFromApplet
    }

    onNightMode: {
        NightLightInhibitor.toggleInhibition()
    }
}
