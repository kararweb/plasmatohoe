import QtQuick
import QtQuick.Layouts
import "components" as Components
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    readonly property bool isVertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical

    property var elements: Plasmoid.configuration.elements
    property var yElements: Plasmoid.configuration.yElements
    property var xElements: Plasmoid.configuration.xElements

    property bool activeWeather: false

    property var weatherData: if (weatherLoader.item) weatherLoader.item

    Loader {
        id: weatherLoader
        active: activeWeather
        sourceComponent:  weatherDataRob
    }

    Component { id: weatherDataRob;    Components.WeatherData {} }

    compactRepresentation: MouseArea {
        id: compactRoot

        readonly property bool tooSmall: Plasmoid.formFactor === PlasmaCore.Types.Horizontal && Math.round(2 * (compactRoot.height / 5)) <= Kirigami.Theme.smallFont.pixelSize

        Layout.minimumWidth: isVertical ? 0 : logoPlasmoid.implicitWidth
        Layout.maximumWidth: isVertical ? Infinity : Layout.minimumWidth
        Layout.preferredWidth: isVertical ? undefined : Layout.minimumWidth

        Layout.minimumHeight: isVertical ? logoPlasmoid.implicitHeight : Kirigami.Theme.smallFont.pixelSize
        Layout.maximumHeight: isVertical ? Layout.minimumHeight : Infinity
        Layout.preferredHeight: isVertical ? Layout.minimumHeight : Kirigami.Units.iconSizes.medium

        property bool wasExpanded
        onPressed: wasExpanded = root.expanded
        onClicked: root.expanded = !wasExpanded

        Kirigami.Icon {
            id: logoPlasmoid
            width: Kirigami.Units.iconSizes.smallMedium
            height: Kirigami.Units.iconSizes.smallMedium
            source: Plasmoid.icon
            anchors.centerIn: parent
        }
    }
    fullRepresentation: FullRepresentation {
    }
}

