import QtQuick
import "../lib" as Lib
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as Plasma5Support

Item {

    property bool mouseAreaActive:  false

    function isColorLight(color) {
        if (!color) return false
        const luminance = 0.299 * color.r + 0.587 * color.g + 0.114 * color.b;
        return luminance < 0.3157; // 80.5 / 255
    }

    property bool isDark: true
    property string theme: !isDark ? Plasmoid.configuration.darkTheme : Plasmoid.configuration.lightTheme
    property string command: "plasma-apply-lookandfeel -a " + theme

    Connections {
        target: Kirigami.Theme
        function onBackgroundColorChanged() {
            isDark = isColorLight(Kirigami.Theme.backgroundColor)
        }
    }

    Lib.Card {
        width: parent.width
        height: parent.height

        Lib.MiniButton {
            width: parent.width
            height: parent.height
            bashExe: true
            cmd: command
            exeDual: true
            title: i18n("Görünüm")
            itemIcon: "edit-select-invert"
            onIconClicked: {
                isDark = !isDark
            }
        }
    }
    Component.onCompleted: {
        isDark = isColorLight(Kirigami.Theme.backgroundColor)
    }
}
