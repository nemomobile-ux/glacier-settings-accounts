// SPDX-FileCopyrightText: 2014 - 2023 Jolla Ltd.
// SPDX-FileCopyrightText: 2025 Jolla Mobile Ltd
//
// SPDX-License-Identifier: BSD-3-Clause

import QtQuick 2.0
import Nemo
import Nemo.Controls

Item {
    id: providerDelegate

    property bool highlighted: mouseArea.pressed
    signal clicked()

    width: parent ? parent.width : implicitWidth
    height: visible ? Theme.itemHeightMedium : 0

    AccountIcon {
        id: icon

        x: Theme.itemSpacingLarge
        anchors.verticalCenter: parent.verticalCenter
        source: model.providerIcon
    }

    Label {
        anchors {
            left: icon.right
            right: parent.right
            leftMargin: Theme.itemSpacingLarge
            rightMargin: Theme.itemSpacingLarge
            verticalCenter: parent.verticalCenter
        }
        elide: Text.ElideRight
        text: model.providerDisplayName
        color: providerDelegate.highlighted ? Theme.accentColor : Theme.textColor
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        onClicked: providerDelegate.clicked()
    }
}
