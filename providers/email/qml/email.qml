/*
 * Copyright (C) 2013 Jolla Ltd. <robin.burchell@jollamobile.com>
 * Copyright (C) 2017-2026 Chupligin Sergey <neochapay@gmail.com>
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
        title: qsTr("Email")
        showBackButton: true
    }

    property var accountModel
    property var provider
    property int accountId: 0

    property string __defaultServiceName: (provider && provider.serviceNames && provider.serviceNames.length > 0)
                                           ? provider.serviceNames[0] : "email"

    property bool smtpUsernameEdited: false
    property bool smtpPasswordEdited: false

    // Save needs the required fields filled and well formed; there is no network check
    readonly property bool canSave: isEmailAddress(incomingUsernameField.text) && incomingPasswordField.text.length > 0
                                    && isHostName(incomingServerField.text) && isPort(incomingPortField.text)
                                    && isHostName(smtpServerField.text) && isPort(smtpPortField.text)

    function isEmailAddress(text) {
        return /^[^@\s]+@[^@\s]+\.[^@\s.]+$/.test(text)
    }

    function isHostName(text) {
        return /^[^\s\/:@]+$/.test(text)
    }

    function isPort(text) {
        return /^[0-9]+$/.test(text) && Number(text) > 0 && Number(text) < 65536
    }

    AccountManager {
        id: accountManager
        onAccountCreated: function(accountId, providerName) {
            if (providerName !== "email") {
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
                console.log("Email account error:", errorMessage)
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

    function applyAccount() {
        var serviceName = __defaultServiceName

        newAccount.displayName = incomingUsernameField.text
        newAccount.enabled = true
        newAccount.enableWithService(serviceName)

        newAccount.setConfigurationValue("", "emailaddress", incomingUsernameField.text)
        newAccount.setConfigurationValue(serviceName, "type", "8")
        newAccount.setConfigurationValue(serviceName, "emailaddress", incomingUsernameField.text)
        newAccount.setConfigurationValue(serviceName, "fullName", nameField.text)

        if (serverType.currentIndex === 0) {
            newAccount.setConfigurationValue(serviceName, "imap4/password", incomingPasswordField.text)
            newAccount.setConfigurationValue(serviceName, "imap4/username", incomingUsernameField.text)
            newAccount.setConfigurationValue(serviceName, "imap4/server", incomingServerField.text)
            newAccount.setConfigurationValue(serviceName, "imap4/port", incomingPortField.text)
            newAccount.setConfigurationValue(serviceName, "imap4/encryption", incomingSecureConnection.currentIndex)
            newAccount.setConfigurationValue(serviceName, "imap4/pushCapable", 0)
            newAccount.setConfigurationValue(serviceName, "imap4/checkInterval", 0)
            newAccount.setConfigurationValue(serviceName, "imap4/servicetype", "source")
        } else {
            newAccount.setConfigurationValue(serviceName, "pop3/password", incomingPasswordField.text)
            newAccount.setConfigurationValue(serviceName, "pop3/username", incomingUsernameField.text)
            newAccount.setConfigurationValue(serviceName, "pop3/server", incomingServerField.text)
            newAccount.setConfigurationValue(serviceName, "pop3/port", incomingPortField.text)
            newAccount.setConfigurationValue(serviceName, "pop3/encryption", incomingSecureConnection.currentIndex)
            newAccount.setConfigurationValue(serviceName, "pop3/servicetype", "source")
        }

        newAccount.setConfigurationValue(serviceName, "smtp/smtppassword", smtpPasswordField.text)
        newAccount.setConfigurationValue(serviceName, "smtp/smtpusername", smtpUsernameField.text)
        newAccount.setConfigurationValue(serviceName, "smtp/address", smtpUsernameField.text)
        newAccount.setConfigurationValue(serviceName, "smtp/server", smtpServerField.text)
        newAccount.setConfigurationValue(serviceName, "smtp/port", smtpPortField.text)
        newAccount.setConfigurationValue(serviceName, "smtp/encryption", smtpSecureConnection.currentIndex)
        newAccount.setConfigurationValue(serviceName, "smtp/authentication", smtpAuthentication.currentIndex)
        newAccount.setConfigurationValue(serviceName, "smtp/servicetype", "sink")

        newAccount.sync()
    }

    Flickable {
        id: flickable

        anchors.fill: parent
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
                    source: provider && provider.iconName ? provider.iconName
                                                          : "image://theme/envelope-o?" + Theme.textColor
                }
                Label {
                    anchors.left: icon.right
                    anchors.leftMargin: Theme.itemSpacingMedium
                    anchors.verticalCenter: parent.verticalCenter
                    text: provider && provider.displayName ? provider.displayName : qsTr("Email")
                }
            }

            TextField {
                id: nameField
                width: parent.width
                placeholderText: qsTr("Your name")
            }

            GlacierRoller {
                id: serverType
                label: qsTr("Incoming server type")
                width: parent.width

                model: ListModel {
                    ListElement { name: qsTr("IMAP4") }
                    ListElement { name: qsTr("POP3") }
                }
                delegate: GlacierRollerItem{
                    Text{
                        height: serverType.itemHeight
                        verticalAlignment: Text.AlignVCenter
                        text: name
                        color: Theme.textColor
                        font.pixelSize: Theme.fontSizeMedium
                        font.bold: (serverType.activated && serverType.currentIndex === index)
                    }
                }
            }

            TextField {
                id: incomingUsernameField
                objectName: "incomingUsernameField"
                color: text.length > 0 && !root.isEmailAddress(text) ? Theme.destructiveColor : Theme.textColor
                width: parent.width
                inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhEmailCharactersOnly
                placeholderText: qsTr("Email address")
                onTextChanged: {
                    if (!smtpUsernameEdited) {
                        smtpUsernameField.text = text
                    }
                }
            }

            TextField {
                id: incomingPasswordField
                objectName: "incomingPasswordField"
                width: parent.width
                inputMethodHints: Qt.ImhNoPredictiveText
                echoMode: TextInput.Password
                placeholderText: qsTr("Password")
                onTextChanged: {
                    if (!smtpPasswordEdited) {
                        smtpPasswordField.text = text
                    }
                }
            }

            TextField {
                id: incomingServerField
                objectName: "incomingServerField"
                color: text.length > 0 && !root.isHostName(text) ? Theme.destructiveColor : Theme.textColor
                width: parent.width
                inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhUrlCharactersOnly
                placeholderText: qsTr("Incoming server address")
            }

            GlacierRoller {
                id: incomingSecureConnection
                label: qsTr("Secure connection")
                width: parent.width

                model: ListModel {
                    ListElement { name: qsTr("None") }
                    ListElement { name: qsTr("SSL") }
                    ListElement { name: qsTr("TLS") }
                }
                delegate: GlacierRollerItem{
                    Text{
                        height: incomingSecureConnection.itemHeight
                        verticalAlignment: Text.AlignVCenter
                        text: name
                        color: Theme.textColor
                        font.pixelSize: Theme.fontSizeMedium
                        font.bold: (incomingSecureConnection.activated && incomingSecureConnection.currentIndex === index)
                    }
                }
            }

            TextField {
                id: incomingPortField
                objectName: "incomingPortField"
                color: text.length > 0 && !root.isPort(text) ? Theme.destructiveColor : Theme.textColor
                width: parent.width
                inputMethodHints: Qt.ImhDigitsOnly
                placeholderText: qsTr("Incoming server port")
            }

            TextField {
                id: smtpUsernameField
                width: parent.width
                inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhEmailCharactersOnly
                placeholderText: qsTr("Outgoing server username")
                onTextChanged: {
                    if (focus) {
                        smtpUsernameEdited = true
                    }
                }
            }

            TextField {
                id: smtpPasswordField
                width: parent.width
                inputMethodHints: Qt.ImhNoPredictiveText
                echoMode: TextInput.Password
                placeholderText: qsTr("Outgoing server password")
                onTextChanged: {
                    if (focus) {
                        smtpPasswordEdited = true
                    }
                }
            }

            TextField {
                id: smtpServerField
                objectName: "smtpServerField"
                color: text.length > 0 && !root.isHostName(text) ? Theme.destructiveColor : Theme.textColor
                width: parent.width
                inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhUrlCharactersOnly
                placeholderText: qsTr("Outgoing server address")
            }

            GlacierRoller  {
                id: smtpSecureConnection
                label: qsTr("Secure connection")
                width: parent.width

                model: ListModel {
                    ListElement { name: qsTr("None") }
                    ListElement { name: qsTr("SSL") }
                    ListElement { name: qsTr("TLS") }
                }

                delegate: GlacierRollerItem{
                    Text{
                        height: smtpSecureConnection.itemHeight
                        verticalAlignment: Text.AlignVCenter
                        text: name
                        color: Theme.textColor
                        font.pixelSize: Theme.fontSizeMedium
                        font.bold: (smtpSecureConnection.activated && smtpSecureConnection.currentIndex === index)
                    }
                }
            }

            TextField {
                id: smtpPortField
                objectName: "smtpPortField"
                color: text.length > 0 && !root.isPort(text) ? Theme.destructiveColor : Theme.textColor
                width: parent.width
                inputMethodHints: Qt.ImhDigitsOnly
                placeholderText: qsTr("Outgoing server port")
            }

            GlacierRoller {
                id: smtpAuthentication
                label: qsTr("Authentication")
                width: parent.width

                model: ListModel {
                    ListElement { name: qsTr("None") }
                    ListElement { name: qsTr("Password") }
                    ListElement { name: qsTr("Encrypted Password") }
                }
                delegate: GlacierRollerItem{
                    Text{
                        height: smtpAuthentication.itemHeight
                        verticalAlignment: Text.AlignVCenter
                        text: name
                        color: Theme.textColor
                        font.pixelSize: Theme.fontSizeMedium
                        font.bold: (smtpAuthentication.activated && smtpAuthentication.currentIndex === index)
                    }
                }
            }

            Button {
                width: parent.width
                text: qsTr("Save")
                enabled: root.canSave
                onClicked: {
                    accountManager.createAccount("email")
                }
            }
        }
    }
}
