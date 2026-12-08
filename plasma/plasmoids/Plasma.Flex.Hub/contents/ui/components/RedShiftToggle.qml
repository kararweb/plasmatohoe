import QtQuick
import "../lib" as Lib
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support

Item {
    property bool mouseAreaActive:  false

    P5Support.DataSource {
        id: nightDs
        engine: "executable"
        connectedSources: []
        onNewData: function(source, data) {
            var out = (data["stdout"] || "").trim();
            if (out === "true" || out === "false") nightLight.running = (out === "true");
            disconnectSource(source);
        }
        function run(cmd) { connectSource(cmd); }
    }

    QtObject {
        id: nightLight
        property bool running: false
    }

    function refresh() {
        nightDs.run("qdbus6 org.kde.KWin /org/kde/KWin/NightLight org.kde.KWin.NightLight.running");
    }
    function toggle() {
        nightDs.run("qdbus6 org.kde.kglobalaccel /component/kwin invokeShortcut 'Toggle Night Color'");
        // refresh after a moment
        refreshTimer.restart();
    }

    Timer {
        id: refreshTimer
        interval: 600
        repeat: false
        onTriggered: refresh()
    }
    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: refresh()
    }
    Component.onCompleted: refresh()

    Lib.Card {
        width: parent.width
        height:parent.height

        Lib.MiniButton {
            width: parent.width
            height: parent.height
            title: "Gece Işığı"
            active: nightLight.running
            itemIcon: nightLight.running ? "redshift-status-on" : "redshift-status-off"
            onIconClicked: toggle()
        }
    }
}
