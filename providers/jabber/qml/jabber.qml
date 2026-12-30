/*
 * Copyright (C) 2013 Jolla Ltd. <robin.burchell@jollamobile.com>
 *
 * You may use this file under the terms of the BSD license as follows:
 *
 * "Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions are
 * met:
 *   * Redistributions of source code must retain the above copyright
 *     notice, this list of conditions and the following disclaimer.
 *   * Redistributions in binary form must reproduce the above copyright
 *     notice, this list of conditions and the following disclaimer in
 *     the documentation and/or other materials provided with the
 *     distribution.
 *   * Neither the name of Nemo Mobile nor the names of its contributors
 *     may be used to endorse or promote products derived from this
 *     software without specific prior written permission.
 *
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
 * "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
 * LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR
 * A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
 * OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
 * SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT
 * LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
 * DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
 * THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
 * (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
 * OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE."
 */

import QtQuick
import Nemo
import Nemo.Controls

import Glacier.Accounts 1.0

Page {
    id: root

    headerTools: HeaderToolsLayout {
        title: qsTr("Jabber")
        showBackButton: true
    }

    property var accountModel
    property var provider
    property int accountId: 0

    // Save needs a Jabber ID (user@domain) and a password; there is no network check
    readonly property bool canSave: isJabberId(incomingUsernameField.text) && incomingPasswordField.text.length > 0

    function isJabberId(text) {
        return /^[^@\s\/]+@[^@\s\/]+$/.test(text)
    }

    AccountManager {
        id: accountManager
        onAccountCreated: function(accountId, providerName) {
            if (providerName !== "jabber") {
                return
            }
            root.accountId = accountId
            newAccount.identifier = accountId
            applyAccount()
        }
    }

    Account {
        id: newAccount
        identifier: root.accountId

        onStatusChanged: {
            if (status === Account.Synced) {
                accountSaved()
            } else if (status === Account.Error) {
                console.log("Jabber account error:", errorMessage)
            }
        }
    }

    function accountSaved() {
        if (pageStack.depth > 2) {
            pageStack.pop()
            pageStack.pop()
        } else {
            pageStack.pop()
        }
    }

    // As the email page: the user name is the display name, the credentials are settings of each service
    function applyAccount() {
        newAccount.displayName = incomingUsernameField.text
        newAccount.enabled = true
        var serviceNames = provider && provider.serviceNames ? provider.serviceNames : ["jabber"]
        for (var i = 0; i < serviceNames.length; i++) {
            newAccount.enableWithService(serviceNames[i])
            newAccount.setConfigurationValue(serviceNames[i], "username", incomingUsernameField.text)
            newAccount.setConfigurationValue(serviceNames[i], "password", incomingPasswordField.text)
        }
        newAccount.sync()
    }

    Flickable {
        id: flickable

        anchors.fill: parent
        anchors.margins: Theme.itemSpacingMedium
        contentHeight: contentColumn.height

        Column {
            id: contentColumn

            spacing: Theme.itemSpacingMedium
            width: parent.width

            Item {
                width: parent.width
                height: Theme.itemHeightSmall
                x: Theme.itemSpacingMedium

                Image {
                    id: icon
                    width: Theme.itemHeightSmall
                    height: Theme.itemHeightSmall
                    anchors.verticalCenter: parent.verticalCenter
                    source: provider && provider.iconName ? provider.iconName : ""
                }
                Label {
                    anchors.left: icon.right
                    anchors.leftMargin: Theme.itemSpacingMedium
                    anchors.verticalCenter: parent.verticalCenter
                    text: provider && provider.displayName ? provider.displayName : qsTr("Jabber")
                }
            }

            TextField {
                id: incomingUsernameField
                objectName: "incomingUsernameField"
                color: text.length > 0 && !root.isJabberId(text) ? Theme.destructiveColor : Theme.textColor
                width: parent.width
                inputMethodHints: Qt.ImhNoAutoUppercase
                placeholderText: qsTr("Username")
            }

            TextField {
                id: incomingPasswordField
                objectName: "incomingPasswordField"
                width: parent.width
                inputMethodHints: Qt.ImhNoPredictiveText
                echoMode: TextInput.Password
                placeholderText: qsTr("Password")
            }

            /* TODO: server address and port customisation
             * mostly just need to figure out how to tell the identity about it
             */

            Button {
                width: parent.width
                text: qsTr("Save")
                enabled: root.canSave
                onClicked: {
                    accountManager.createAccount("jabber")
                }
            }
        }
    }
}
