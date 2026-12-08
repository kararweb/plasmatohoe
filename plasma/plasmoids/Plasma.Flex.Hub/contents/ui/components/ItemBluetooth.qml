import QtQuick
import "../lib" as Lib
import "../js/funcs.js" as Funcs
import org.kde.bluezqt as BluezQt

Item {
    property var btManager : BluezQt.Manager
    property bool mouseAreaActive: (parent && parent.mouseAreaActive) ? true : false

    Lib.Item {
        id: item
        width: parent.width
        height: parent.height
        activeSub: true
        smallMode: false
        isMaskIcon: true
        title: i18n("Bluetooth")
        sub: Funcs.getBtDevice(btManager)
        itemIcon: {
            var status = Funcs.getBtDevice(btManager);
            if (status === "Devre dışı" || status === "Kullanılamıyor" || status === "Çevrimdışı")
                return "network-bluetooth-inactive-symbolic";
            if (status === "Bağlı değil")
                return "network-bluetooth-symbolic";
            return "network-bluetooth-activated";
        }
        MouseArea {
            anchors.fill: parent
            onClicked: {
                page = Qt.resolvedUrl("../pages/bluetooth.qml")
            }
        }
    }
}
