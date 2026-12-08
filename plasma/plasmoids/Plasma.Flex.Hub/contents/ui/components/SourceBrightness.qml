import org.kde.plasma.private.brightnesscontrolplugin
import QtQuick
import org.kde.plasma.plasmoid
import QtQuick.Controls
import org.kde.kirigami as Kirigami
import org.kde.kitemmodels as KItemModels

Item {

    ScreenBrightnessControl {
        id: systemBrightnessControl
        isSilent: false
    }
    // Plasma 6.8 removed NightLightControl and exposes NightLightInhibitor as a
    // non-creatable singleton, so reference it on the type rather than instantiate it.
    property bool runningNightToggle: NightLightInhibitor.inhibited

    signal nightMode

    onNightMode: {
        NightLightInhibitor.toggleInhibition()
    }

    property bool active: systemBrightnessControl.isBrightnessAvailable

    // ─── Displays okuma yolu ───────────────────────────────────────────────
    // ÖNEMİ (Plasma 6.8): bu model için `model.KItemModels.KRoleNames` QML
    // tarafından çözülemiyor — her rol undefined dönüyor ve data() her rol
    // için Qt::DisplayRole değerini (ekran etiketi metnini) veriyordu. Sonuç:
    // "ViewSonic ..." gibi bir metin `| 0` ile 0'a çevriliyordu ve slider ilk
    // açılışta gerçek değer yerine 0'da kalıyordu. Repeater rol adlarını
    // doğrudan çözebildiği için okuma bu yolla yapılıyor.
    Repeater {
        id: displaysRepeater
        model: systemBrightnessControl.displays
        Item {
            property string displayName: model.displayName ?? ""
            // powerdevil parlaklığı 0..10000 normalleştirilmiş ölçekte tutar
            property real brightness: Number(model.brightness ?? 0)
            property real maxBrightness: Number(model.maxBrightness ?? 0)
            property string label: model.label ?? ""
        }
    }

    property int realValueSlider: 0
    // Model asenkron doluyor; veri gelene kadar güvenli varsayılanlar.
    property var mainScreen: displaysRepeater.count > 0 ? displaysRepeater.itemAt(0) : null
    property int cnValue: mainScreen ? mainScreen.brightness : 0
    property int valueSlider: mainScreen ? mainScreen.brightness : 0
    property int maxSlider: mainScreen ? mainScreen.maxBrightness : 0
    property bool disableBrightnessUpdate: true
    readonly property int brightnessMin: (maxSlider > 100 ? 1 : 0)


    onRealValueSliderChanged: {
        // KDE's ScreenBrightnessControl uses a normalised 0..10000 scale: `maxBrightness`
        // is 10000, so the slider's own value already is the value setBrightness wants.
        if (mainScreen) {
            systemBrightnessControl.setBrightness(
                mainScreen.displayName,
                Math.max(brightnessMin, Math.min(maxSlider, realValueSlider))
            );
        }
    }
}