import QtQuick
import "../lib" as Lib
import "../js/funcs.js" as Funcs
import org.kde.bluezqt as BluezQt

Item {
    property QtObject btManager : BluezQt.Manager

    property bool mouseAreaActive:  parent.mouseAreaActive

    Lib.Item {
        id: item
        width: parent.width
        height: parent.height
        activeSub: true
        smallMode: false
        isMaskIcon: true
        title: usageNetwork.bluetooth
        sub: Funcs.getBtDevice(btManager)
        itemIcon:  Funcs.getBtDevice(btManager) === "Devre dışı" || Funcs.getBtDevice(btManager) === "Kullanılamıyor"  ? "network-bluetooth-inactive-symbolic" : Funcs.getBtDevice(btManager) === "Bağlı değil" ? "network-bluetooth-symbolic" : Funcs.getBtDevice(btManager) === "Çevrimdışı" ? "network-bluetooth-inactive-symbolic" : "network-bluetooth-activated"
        MouseArea {
            anchors.fill: parent
            onClicked: {
                page = Qt.resolvedUrl("../pages/bluetooth.qml")
            }
        }
    }
}
