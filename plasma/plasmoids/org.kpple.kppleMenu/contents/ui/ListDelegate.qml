/*
 *  Copyright 2020 Kpple <info.kpple@gmail.com>
 *
 *  This program is free software; you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation; either version 2 of the License, or
 *  (at your option) any later version.
 *
 *  This program is distributed in the hope that it will be useful,
 *  but WITHOUT ANY WARRANTY; without even the implied warranty of
 *  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 *  GNU General Public License for more details.
 *
 *  You should have received a copy of the GNU General Public License
 *  along with this program; if not, write to the Free Software
 *  Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  2.010-1301, USA.
 */

import QtQuick
import org.kde.kirigami as Kirigami
import QtQuick.Layouts
import QtQuick.Controls
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents3

Item {
    id: item

    signal clicked

    property Component highlight
    property Item highlightItem: null
    property alias text: label.text

    Layout.fillWidth: true
    height: row.height

    function updateHighlight() {
        if (!highlight || highlightItem) {
            return
        }
        highlightItem = highlight.createObject(item)
        if (highlightItem) {
            highlightItem.z = -1
            highlightItem.visible = false
        }
    }

    Component.onCompleted: updateHighlight()
    onHighlightChanged: {
        if (highlightItem) {
            highlightItem.destroy()
            highlightItem = null
        }
        updateHighlight()
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onClicked: item.clicked()
        // detect the mouse on the item
        onContainsMouseChanged: {
            
            if (!highlightItem) {
                return
            }
            
            if (area.containsMouse) {
                highlightItem.parent = item
                highlightItem.width = item.width
                highlightItem.height = item.height
            }
            // if the mouse is in the area, the condition will return a bool "true" to >> highlightItem.visible
            highlightItem.visible = area.containsMouse
        }
    }

    RowLayout {
        id: row

        // set space before the text item with a empty icon
        Item {
            id: emptySpace
            Layout.minimumWidth: 1 * Kirigami.Units.gridUnit
            Layout.maximumWidth: 1 * Kirigami.Units.gridUnit
        }

        Item {
            height: 24
            Label {
                id: label
                anchors.fill: parent
            }
        }
    }
}
 
