import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../lib" as Lib
import org.kde.bluezqt as BluezQt
import org.kde.kirigami as Kirigami

Item {
    id: main

    readonly property var bt: BluezQt.Manager
    readonly property bool btBlocked: bt ? bt.bluetoothBlocked : false
    readonly property int adapterCount: (bt && bt.adapters) ? bt.adapters.length : 0
    readonly property bool hasAdapter: adapterCount > 0

    function action() { page = "" }

    function setBluetoothEnabled(enable) {
        console.log("FlexHub BT toggle:", enable, "bt=", bt, "blocked=", bt ? bt.bluetoothBlocked : "no-bt", "adapters=", adapterCount)
        if (!bt) return;
        bt.bluetoothBlocked = !enable;
        if (bt.adapters) {
            for (var i = 0; i < bt.adapters.length; ++i) {
                if (bt.adapters[i]) bt.adapters[i].powered = enable;
            }
        }
        console.log("FlexHub BT after:", "blocked=", bt.bluetoothBlocked)
    }

    function openSettings() {
        Qt.openUrlExternally("systemsettings://kcm_bluetooth");
    }

    function pairedCount() {
        if (!bt || !bt.devices) return 0;
        var n = 0;
        for (var i = 0; i < bt.devices.length; ++i) {
            if (bt.devices[i] && bt.devices[i].paired) n++;
        }
        return n;
    }

    Lib.Pages {
        id: btPage
        width: parent.width
        height: parent.height
        actionArrow: action
        enabledFooter: false

        headerContent: Item {
            anchors.fill: parent
            Kirigami.Heading {
                anchors.fill: parent
                level: 3
                verticalAlignment: Text.AlignVCenter
                text: "Bluetooth"
            }
            Row {
                spacing: Kirigami.Units.smallSpacing
                height: parent.height
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter

                Switch {
                    id: btSwitch
                    anchors.verticalCenter: parent.verticalCenter
                    checked: main.bt ? !main.bt.bluetoothBlocked : false
                    enabled: main.bt !== null
                    onClicked: main.setBluetoothEnabled(!main.btBlocked)
                }
                Kirigami.Icon {
                    source: "settings-configure"
                    width: Kirigami.Units.iconSizes.smallMedium
                    height: width
                    anchors.verticalCenter: parent.verticalCenter
                    MouseArea {
                        anchors.fill: parent
                        onClicked: main.openSettings()
                    }
                }
            }
        }

        mainContent: Item {
            width: parent.width
            height: parent.height

            Kirigami.PlaceholderMessage {
                anchors.centerIn: parent
                width: parent.width - Kirigami.Units.largeSpacing * 4
                visible: !main.bt || main.btBlocked || main.pairedCount() === 0
                icon.name: (main.btBlocked || !main.bt) ? "network-bluetooth-inactive" : "network-bluetooth"
                text: {
                    if (!main.bt) return "Bluetooth kullanılamıyor";
                    if (main.btBlocked) return "Bluetooth kapalı";
                    return "Eşleştirilmiş aygıt yok";
                }
                helpfulAction: Kirigami.Action {
                    icon.name: "configure"
                    text: "Bluetooth Ayarlarını Aç"
                    onTriggered: main.openSettings()
                }
            }

            ListView {
                id: deviceList
                anchors.fill: parent
                anchors.margins: Kirigami.Units.smallSpacing
                clip: true
                spacing: Kirigami.Units.smallSpacing
                visible: main.bt && !main.btBlocked
                model: (main.bt && main.bt.devices) ? main.bt.devices : null

                delegate: ItemDelegate {
                    id: row
                    required property var modelData
                    readonly property var dev: modelData
                    width: ListView.view ? ListView.view.width : 0
                    visible: dev && dev.paired
                    height: visible ? Math.max(implicitHeight, Kirigami.Units.gridUnit * 2) : 0

                    onClicked: {
                        if (!dev) return;
                        if (dev.connected) dev.disconnectFromDevice();
                        else dev.connectToDevice();
                    }

                    contentItem: RowLayout {
                        spacing: Kirigami.Units.smallSpacing

                        Kirigami.Icon {
                            source: row.dev && row.dev.icon ? row.dev.icon : "network-bluetooth"
                            Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                            Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0
                            Label {
                                Layout.fillWidth: true
                                text: row.dev ? (row.dev.name || "Bilinmeyen aygıt") : ""
                                elide: Text.ElideRight
                            }
                            Label {
                                Layout.fillWidth: true
                                text: row.dev ? (row.dev.connected ? "Bağlı" : "Bağlı değil") : ""
                                font: Kirigami.Theme.smallFont
                                opacity: 0.7
                                elide: Text.ElideRight
                            }
                        }

                        Label {
                            visible: row.dev && row.dev.battery !== null && row.dev.battery !== undefined
                            text: (row.dev && row.dev.battery) ? (row.dev.battery.percentage + "%") : ""
                            opacity: 0.7
                        }
                    }
                }
            }
        }
    }
}
