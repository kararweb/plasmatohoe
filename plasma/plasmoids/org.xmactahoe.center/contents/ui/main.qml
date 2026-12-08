/*
    XMacTahoe Notification Center.

    In the menu bar it shows the date and the time, like macOS. Clicking it opens one panel with the
    notifications on top, then the month, then the weather - the Notification Center of macOS, built
    on Plasma's own notification service and calendar.
*/
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2

import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami
import org.kde.kitemmodels as KItemModels
import org.kde.notificationmanager as NotificationManager

PlasmoidItem {
    id: root

    property date now: new Date()
    property date today: new Date()

    preferredRepresentation: compactRepresentation
    toolTipMainText: i18n("Bildirim Merkezi")
    toolTipSubText: notificationFilter.count > 0
        ? i18np("%1 bildirim", "%1 bildirim", notificationFilter.count)
        : i18n("Yeni bildirim yok")

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            root.now = new Date();
            if (root.now.getDate() !== root.today.getDate()) {
                root.today = new Date();   // the month view only needs the day, not the minute
            }
        }
    }

    NotificationManager.Notifications {
        id: notifications
        showExpired: true
        showDismissed: true
        showJobs: false
        sortMode: NotificationManager.Notifications.SortByDate
        groupMode: NotificationManager.Notifications.GroupDisabled
        limit: Plasmoid.configuration.notificationLimit
    }

    // macOS keeps a notification in the Notification Center after its popup is gone.
    // When the time of a notification is up, Plasma only *marks* it as expired - the
    // notification server keeps it in the history (reason "expired"), so the list below
    // has to show the expired ones too. Only a notification the user dismissed himself
    // leaves the list.
    KItemModels.KSortFilterProxyModel {
        id: notificationFilter
        sourceModel: notifications
        filterRowCallback: function(sourceRow, sourceParent) {
            var idx = notifications.index(sourceRow, 0, sourceParent);
            if (!idx || !idx.valid) return true;
            var dismissed = notifications.data(idx, NotificationManager.Notifications.DismissedRole);
            return !dismissed;
        }
    }

    // The dot next to the clock (and the dot on the cards) marks the notifications the
    // user has not looked at yet. It goes off as soon as the Notification Center is
    // opened - like macOS. The ids are kept here instead of the model's "read" role,
    // because that one is never touched by Plasma itself.
    property var knownNotificationIds: ({})
    property var unseenNotificationIds: ({})
    property int unseenNotificationCount: 0

    function collectNotificationIds() {
        var ids = [];
        for (var i = 0; i < notifications.rowCount(); i++) {
            var idx = notifications.index(i, 0);
            if (!idx || !idx.valid) continue;
            ids.push(String(notifications.data(idx, NotificationManager.Notifications.IdRole)));
        }
        return ids;
    }

    // Picks up the notifications that arrived since the last look.
    function trackNotifications() {
        var known = Object.assign({}, root.knownNotificationIds);
        var unseen = Object.assign({}, root.unseenNotificationIds);
        var ids = root.collectNotificationIds();
        var changed = false;

        for (var i = 0; i < ids.length; i++) {
            if (!(ids[i] in known)) {
                known[ids[i]] = true;
                unseen[ids[i]] = true;
                changed = true;
            }
        }

        // Rows that are gone (dismissed or cleared) must not come back as "new".
        for (var key in known) {
            if (ids.indexOf(key) === -1) {
                delete known[key];
                delete unseen[key];
                changed = true;
            }
        }

        if (!changed) return;

        root.knownNotificationIds = known;
        root.unseenNotificationIds = unseen;
        root.unseenNotificationCount = Object.keys(unseen).length;
    }

    function markAllNotificationsSeen() {
        root.unseenNotificationIds = ({});
        root.unseenNotificationCount = 0;
    }

    function isNotificationUnseen(notificationId) {
        return String(notificationId) in root.unseenNotificationIds;
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.trackNotifications()
    }

    // The Repeater is fed by the filter model, so `index` is a *proxy* row. Every
    // call into the notifications model needs the *source* index, or the wrong
    // notification gets acted on. One helper keeps every caller consistent.
    function sourceIndexFor(proxyRow) {
        var proxyIndex = notificationFilter.index(proxyRow, 0);
        if (!proxyIndex || !proxyIndex.valid) return null;
        var sourceIndex = notificationFilter.mapToSource(proxyIndex);
        return (sourceIndex && sourceIndex.valid) ? sourceIndex : null;
    }

    function dismissNotification(proxyRow) {
        var sourceIndex = sourceIndexFor(proxyRow);
        if (sourceIndex) {
            notifications.close(sourceIndex);
        }
    }

    function invokeAction(proxyRow, actionId) {
        var sourceIndex = sourceIndexFor(proxyRow);
        if (sourceIndex) {
            notifications.invokeAction(sourceIndex, actionId,
                                       NotificationManager.Notifications.None);
        }
    }

    function invokeNotification(proxyRow) {
        var sourceIndex = sourceIndexFor(proxyRow);
        if (sourceIndex) {
            notifications.invokeDefaultAction(sourceIndex,
                                              NotificationManager.Notifications.Close);
        }
    }

    function clearAllNotifications() {
        // Collect first: expiring resets the model while we walk it.
        var indexes = [];
        for (var i = 0; i < notifications.rowCount(); i++) {
            var idx = notifications.index(i, 0);
            if (idx && idx.valid) indexes.push(idx);
        }
        for (var j = 0; j < indexes.length; j++) {
            var idx = indexes[j];
            if (!notifications.data(idx, NotificationManager.Notifications.ExpiredRole)) {
                notifications.expire(idx);
            }
        }
        // The expired ones are the history of the Notification Center - they have to go
        // as well, otherwise "clear" would leave the list full.
        notifications.clear(NotificationManager.Notifications.ClearExpired);
        notificationFilter.invalidateFilter();
        root.markAllNotificationsSeen();
    }

    // Opening the Notification Center means the notifications have been seen.
    onExpandedChanged: {
        if (expanded) root.markAllNotificationsSeen();
    }

    compactRepresentation: MouseArea {
        id: compact

        Layout.minimumWidth: label.implicitWidth + Kirigami.Units.largeSpacing * 2
        Layout.preferredWidth: Layout.minimumWidth
        hoverEnabled: true
        onClicked: root.expanded = !root.expanded

        Text {
            id: label
            anchors.centerIn: parent
            text: Qt.formatDateTime(root.now, Plasmoid.configuration.timeFormat)
            color: Kirigami.Theme.textColor
            font: Kirigami.Theme.defaultFont
            opacity: compact.containsMouse ? 0.75 : 1
        }

        Rectangle {        // the dot macOS puts next to the clock when something is waiting
            // `unreadNotificationsCount` counts old and dismissed notifications too, so the dot
            // stayed lit after everything was cleared. Base it on what the user has not seen yet.
            visible: root.unseenNotificationCount > 0
            anchors { right: parent.right; top: parent.top; topMargin: Kirigami.Units.smallSpacing }
            width: Kirigami.Units.smallSpacing
            height: width
            radius: width / 2
            color: Kirigami.Theme.highlightColor
        }
    }

    fullRepresentation: Item {
        id: center

        readonly property int cardWidth: width - Kirigami.Units.largeSpacing * 2

        // Plasma sizes the popup from the implicit size; the Layout hints alone leave it at zero
        implicitWidth: Kirigami.Units.gridUnit * 21
        implicitHeight: Kirigami.Units.gridUnit * 32

        Layout.minimumWidth: Kirigami.Units.gridUnit * 20
        Layout.preferredWidth: Kirigami.Units.gridUnit * 20
        Layout.maximumWidth: Kirigami.Units.gridUnit * 24
        Layout.minimumHeight: Kirigami.Units.gridUnit * 20
        Layout.preferredHeight: Kirigami.Units.gridUnit * 32
        Layout.maximumHeight: Kirigami.Units.gridUnit * 36

        RowLayout {
            id: header
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: Kirigami.Units.largeSpacing
            }

            Kirigami.Heading {
                level: 4
                text: Qt.formatDateTime(root.now, "dddd d MMMM")
                Layout.fillWidth: true
            }

            PlasmaComponents3.ToolButton {
                icon.name: "edit-clear-history"
                display: PlasmaComponents3.AbstractButton.IconOnly
                visible: notificationFilter.count > 0
                text: i18n("Bildirimleri temizle")
                onClicked: clearAllNotifications()
                PlasmaComponents3.ToolTip.text: text
                PlasmaComponents3.ToolTip.visible: hovered
                PlasmaComponents3.ToolTip.delay: Kirigami.Units.toolTipDelay
            }
        }

        QQC2.ScrollView {
            id: scroll
            anchors {
                top: header.bottom
                left: parent.left
                right: parent.right
                bottom: parent.bottom
                margins: Kirigami.Units.largeSpacing
                topMargin: 0
            }
            contentWidth: availableWidth
            clip: true

            ColumnLayout {
                width: scroll.availableWidth
                spacing: Kirigami.Units.largeSpacing

                // ---- notifications ------------------------------------------------------------
                Card {
                    visible: notificationFilter.count === 0

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.topMargin: Kirigami.Units.largeSpacing
                        Layout.bottomMargin: Kirigami.Units.largeSpacing
                        spacing: Kirigami.Units.largeSpacing

                        Kirigami.Icon {
                            source: "preferences-desktop-notification"
                            opacity: 0.5
                            Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                            Layout.preferredHeight: Kirigami.Units.iconSizes.medium
                        }
                        Text {
                            text: i18n("Bildirim yok")
                            color: Kirigami.Theme.textColor
                            opacity: 0.6
                            font: Kirigami.Theme.smallFont
                            Layout.fillWidth: true
                        }
                    }
                }

                Repeater {
                    model: notificationFilter

                    Card {
                        id: item

                        required property int index
                        required property var model

                        // unread badge: a small blue dot, like the one on the clock.
                        // Lives in the card's RowLayout, so it positions with
                        // Layout.alignment rather than anchors.
                        Rectangle {
                            visible: root.isNotificationUnseen(item.model.notificationId)
                            width: Kirigami.Units.smallSpacing
                            height: width
                            radius: width / 2
                            color: Kirigami.Theme.highlightColor
                            Layout.alignment: Qt.AlignRight | Qt.AlignTop
                            Layout.topMargin: Kirigami.Units.smallSpacing / 2
                        }

                        TapHandler {
                            enabled: item.model.hasDefaultAction === true
                            onTapped: invokeNotification(item.index)
                        }

                        HoverHandler { id: itemHover }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Kirigami.Units.largeSpacing

                            Kirigami.Icon {
                                source: item.model.applicationIconName || "dialog-information"
                                Layout.alignment: Qt.AlignTop
                                Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                                Layout.preferredHeight: Kirigami.Units.iconSizes.medium
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 0

                                RowLayout {
                                    Layout.fillWidth: true

                                    Text {
                                        text: item.model.applicationName || ""
                                        color: Kirigami.Theme.textColor
                                        opacity: 0.6
                                        font: Kirigami.Theme.smallFont
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                    Text {
                                        text: item.model.created ? Qt.formatTime(item.model.created, "h:mm AP") : ""
                                        color: Kirigami.Theme.textColor
                                        opacity: 0.5
                                        font: Kirigami.Theme.smallFont
                                    }
                                }

                                Text {
                                    text: item.model.summary || ""
                                    color: Kirigami.Theme.textColor
                                    font.bold: true
                                    elide: Text.ElideRight
                                    visible: text !== ""
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: (item.model.body || "").replace(/<[^>]*>/g, "").trim()
                                    color: Kirigami.Theme.textColor
                                    opacity: 0.8
                                    font: Kirigami.Theme.smallFont
                                    wrapMode: Text.WordWrap
                                    maximumLineCount: 3
                                    elide: Text.ElideRight
                                    visible: text !== ""
                                    Layout.fillWidth: true
                                }

                                // macOS shows the notification's own buttons ("Yanıtla",
                                // "Sonra", ...). Only render them when there are any.
                                RowLayout {
                                    visible: (item.model.actionNames && item.model.actionNames.length > 0)
                                    Layout.fillWidth: true
                                    spacing: Kirigami.Units.smallSpacing

                                    Repeater {
                                        model: item.model.actionNames
                                        delegate: PlasmaComponents3.Button {
                                            required property int index
                                            required property string modelData
                                            text: (item.model.actionLabels && item.model.actionLabels[index])
                                                  || modelData
                                            Layout.fillWidth: true
                                            onClicked: invokeAction(item.index, modelData)
                                        }
                                    }
                                }
                            }

                            PlasmaComponents3.ToolButton {
                                icon.name: "window-close"
                                display: PlasmaComponents3.AbstractButton.IconOnly
                                Layout.alignment: Qt.AlignTop
                                opacity: itemHover.hovered ? 1 : 0
                                Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
                                onClicked: dismissNotification(item.index)
                            }
                        }
                    }
                }

                // ---- month --------------------------------------------------------------------
                Card {
                    visible: Plasmoid.configuration.showCalendar
                    title: Qt.formatDateTime(root.today, "MMMM yyyy")

                    MiniMonth {
                        today: root.today
                        Layout.fillWidth: true
                    }
                }

                // ---- weather ------------------------------------------------------------------
                Card {
                    visible: Plasmoid.configuration.showWeather
                    title: i18n("Hava Durumu")

                    WeatherCard {
                        id: weatherContent
                        latitude: Plasmoid.configuration.latitude
                        longitude: Plasmoid.configuration.longitude
                        Layout.fillWidth: true
                        Layout.preferredHeight: Kirigami.Units.gridUnit * 3
                    }
                }
            }
        }
    }
}
