import QtQuick
import "../js/funcs.js" as Funcs
import "../lib" as Lib
import org.kde.kirigami as Kirigami
import org.kde.notificationmanager as NotificationManager

Item {

    NotificationManager.Settings {
        id: notificationSettings
    }

    Lib.Card {
        width: parent.width
        height: parent.height
        Lib.Item {
            width: parent.width
            height: parent.height
            activeSub: false
            smallMode: false
            isMaskIcon: true
            backgroundColor: Funcs.checkInhibition() ? "#0a84ff" : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.16) // XMacTahoe
            title: textConstants.fullDnd
            itemIcon: Funcs.checkInhibition() ? "notifications-disabled" : "notifications"
            onIconClicked: Funcs.toggleDnd
        }

    }
}
