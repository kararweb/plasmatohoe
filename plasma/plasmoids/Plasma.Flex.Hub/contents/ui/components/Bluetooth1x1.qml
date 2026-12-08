import QtQuick
import QtQuick.Controls
import org.kde.kirigami as Kirigami
import "../lib" as Lib
import org.kde.ksvg as KSvg
import Qt5Compat.GraphicalEffects
import "../js/funcs.js" as Funcs
import org.kde.bluezqt as BluezQt

Item {
    id: root
    property var btManager : BluezQt.Manager
    property bool mouseAreaActive:  false

    readonly property bool btOn: btManager && !btManager.bluetoothBlocked && btManager.bluetoothOperational

    Lib.Card {
        width: parent.width
        height: parent.height
        enabledColor: true
        elementBackgroundColor: root.btOn ? Kirigami.Theme.highlightColor : Kirigami.Theme.textColor
        backgroundColorOpacity: 1

        Kirigami.Icon {
            id: iconVolume
            width: Kirigami.Units.iconSizes.mediumSmall
            height: width
            isMask: true
            color: Kirigami.Theme.highlightColor
            anchors.centerIn: parent
            source: root.btOn ? "network-bluetooth-activated-symbolic" : "network-bluetooth-inactive-symbolic"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: Funcs.toggleBluetooth(root.btManager)
        }
    }
}
