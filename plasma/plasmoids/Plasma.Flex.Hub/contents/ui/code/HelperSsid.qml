import QtQuick
import "../code"
import networknameplugin 1.0

Item {
    id: helperSsid

    property var ssidName: net.currentNetworkName

    NetworkNameProvider {
        id: net
    }

    Component.onCompleted: {
    }
}
