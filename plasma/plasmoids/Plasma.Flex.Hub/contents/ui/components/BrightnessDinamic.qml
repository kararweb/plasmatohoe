import QtQuick
import QtQuick.Controls
import org.kde.kirigami as Kirigami
import "../lib" as Lib
import org.kde.ksysguard.sensors as Sensors

Item {

    property bool mouseAreaActive:  false

    property string code: ""
    property var control

    property string sourceBrightnessPlasma64orPlusQml: `
    import QtQuick
    SourceBrightnessPlasma64orPlus {
        id: dynamic
    }
    `
    property string sourceBrightnessQML: `
    import QtQuick
    SourceBrightness {
        id: dynamic
    }
    `

    Sensors.SensorDataModel {
        id: plasmaVersionModel
        sensors: ["os/plasma/plasmaVersion"]
        enabled: true

        onDataChanged: {
            const value = data(index(0, 0), Sensors.SensorDataModel.Value);
            if (value !== undefined && value !== null) {
                if (value.indexOf("6.4") >= 0) {
                    code = sourceBrightnessPlasma64orPlusQml;
                } else {
                    code = sourceBrightnessQML;
                }

                // Crea el nuevo componente
                control = Qt.createQmlObject(code, root, "control");
            }
        }
    }

    Lib.Card {
        width: parent.width
        height: parent.height



        Column {
            width:  parent.width - generalMargin - (miniIconsSize/2)
            height: parent.height - 20
            anchors.centerIn: parent
            spacing: 10

            Kirigami.Heading {
                id: name
                text: i18n("Parlaklık")
                font.weight: Font.DemiBold
                level: 5
                topPadding: Kirigami.Units.gridUnit /2
            }

            Slider {
                id: slider
                width: parent.width - Kirigami.Units.gridUnit
                height: 24
                //anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.topMargin: ((parent.height - height)/2) + name.implicitHeight/2
                // ÖNEMLİ: from/to SABİT kalmalı. control'a bağlı from/to
                // kullanıldığında control oluştuğunda `value` yazısı `to`
                // hâlâ 0 iken geliyor ve QQuickSlider değeri 0'a kırpıyor;
                // `to` sonra 10000 olsa bile kırpma tek yönlü olduğu için
                // slider ilk açılışta 0/from'da takılı kalıyordu.
                from: 0
                value: control && control.maxSlider ? Math.round(control.valueSlider * 100 / control.maxSlider) : 0
                to: 100
                snapMode: Slider.SnapAlways
                // XMacTahoe: Tahoe-style pill slider (white fill, no handle)
                background: Rectangle {
                    x: slider.leftPadding; y: slider.topPadding + slider.availableHeight / 2 - height / 2
                    width: slider.availableWidth; height: 22; radius: 11; color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.22)
                    Rectangle { width: Math.max(22, slider.visualPosition * parent.width); height: parent.height; radius: 11; color: Kirigami.Theme.textColor }
                }
                handle: Item { }
                // one `enabled` binding carrying both conditions
                enabled: !!control && !!mouseAreaActive
                onMoved: {
                    // Yüzde -> ham 0..10000 değeri; `value`a atama yapılmaz,
                    // aksi halde control.valueSlider binding'i kopar.
                    control.realValueSlider = Math.round(value * control.maxSlider / 100)
                }
            }
        }

    }

}
