import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    readonly property bool isVertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    property int anchoDeSepardor: isVertical ? (width < 40) ? thickness : (width < 60) ? thickness*1.5 : thickness*2 : (height < 40) ? thickness : (height < 60) ? thickness*1.5 : thickness*2
    property int margins: Plasmoid.configuration.lengthMargin
    property bool customColorCheck: Plasmoid.configuration.checkColorCustom
    property string customColor: Plasmoid.configuration.customColors
    property int lengthPorcent: Plasmoid.configuration.lengthSeparator
    property int thickness: Plasmoid.configuration.thicknessSeparator
    property bool pointDesing: Plasmoid.configuration.pointDesing

    preferredRepresentation: fullRepresentation

    fullRepresentation: Item {
        Layout.minimumWidth: isVertical ? root.width : anchoDeSepardor + margins
        Layout.minimumHeight: isVertical ? anchoDeSepardor + margins : root.height
        Layout.preferredWidth: isVertical ? root.width : anchoDeSepardor + margins
        Layout.preferredHeight: isVertical ? anchoDeSepardor + margins : root.height

        Rectangle {
            id: separator
            anchors.centerIn: parent
            width: pointDesing ? root.width/100*lengthPorcent : isVertical ? root.width/100*lengthPorcent : anchoDeSepardor
            height: pointDesing ? root.width/100*lengthPorcent : isVertical ? anchoDeSepardor : root.height/100*lengthPorcent
            color: customColorCheck ? customColor : Kirigami.Theme.textColor
            opacity: Plasmoid.configuration.opacity/100
            radius: pointDesing ? height/2 : 0
        }
    }
}
