/*
 * Copyright (C) 2022-2025 Chupligin Sergey (NeoChapay) <neochapay@gmail.com>
 * SPDX-License-Identifier: BSD-3-Clause
 */

import QtQuick
import Nemo
import Nemo.Controls

import Glacier.Accounts 1.0
import org.nemomobile.glacier.accounts.google 1.0

Page {
    id: googleAccountPage

    property AccountModel accountModel
    property Provider provider
    property int accountId: 0
    property string userEmail: ""
    property string pendingAccessToken: ""
    property string pendingRefreshToken: ""

    property string clientId: "655026403226-6o9kccntu8eu4kpjcnnir8tbblincfhs.apps.googleusercontent.com"
    property string clientSecret: ""
    property string redirectUri: "http://127.0.0.1"
    property string scope: "openid email profile https://mail.google.com/ https://www.googleapis.com/auth/calendar https://www.googleapis.com/auth/contacts https://www.googleapis.com/auth/contacts.other.readonly"

    headerTools: HeaderToolsLayout {
        title: qsTr("Google")
        showBackButton: true
    }

    AccountManager {
        id: accountManager
        onAccountCreated: function(accountId, providerName) {
            if (providerName !== "google")
                return
            googleAccountPage.accountId = accountId
            if (userEmail.length > 0)
                applyAccount()
        }
    }

    Account {
        id: newAccount
        identifier: googleAccountPage.accountId
        onStatusChanged: {
            if (status == Account.Synced)
                pageStack.pop()
            else if (status == Account.Error)
                statusLabel.text = qsTr("Account error: %1").arg(errorMessage)
        }
    }

    GoogleAuthHelper { id: authHelper }

    function loadConfig() {
        var cfg = authHelper.readConfig()
        if (cfg && cfg.client_id)
            clientId = cfg.client_id
        if (cfg && cfg.client_secret)
            clientSecret = cfg.client_secret
        if (cfg && cfg.scope)
            scope = cfg.scope
        startAuth()
    }

    function startAuth() {
        if (clientId.length === 0) {
            statusLabel.text = qsTr("Google OAuth client_id is not configured")
            busy.visible = false
            return
        }
        var url = "https://accounts.google.com/o/oauth2/v2/auth"
                + "?client_id=" + encodeURIComponent(clientId)
                + "&redirect_uri=" + encodeURIComponent(redirectUri)
                + "&response_type=code"
                + "&scope=" + encodeURIComponent(scope)
                + "&access_type=offline"
                + "&prompt=consent"
        statusLabel.text = qsTr("Opening Google sign-in...")
        webLoader.active = true
        webLoader.item.openUrl(url)
    }

    function handleAuthCode(code) {
        webLoader.active = false
        busy.visible = true
        statusLabel.text = qsTr("Exchanging code for token...")

        var xhr = new XMLHttpRequest()
        xhr.open("POST", "https://oauth2.googleapis.com/token")
        xhr.setRequestHeader("Content-Type", "application/x-www-form-urlencoded")
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return
            if (xhr.status !== 200) {
                var err = xhr.responseText
                try {
                    var eobj = JSON.parse(xhr.responseText)
                    err = (eobj.error || "") + " " + (eobj.error_description || "")
                } catch (e) { }
                statusLabel.text = qsTr("Token exchange failed: %1 %2").arg(xhr.status).arg(err)
                busy.visible = false
                return
            }
            var data = JSON.parse(xhr.responseText)
            pendingAccessToken = data.access_token || ""
            pendingRefreshToken = data.refresh_token || ""
            fetchUserInfo(pendingAccessToken)
        }
        var body = "code=" + encodeURIComponent(code)
                + "&client_id=" + encodeURIComponent(clientId)
                + "&redirect_uri=" + encodeURIComponent(redirectUri)
                + "&grant_type=authorization_code"
        if (clientSecret.length > 0)
            body += "&client_secret=" + encodeURIComponent(clientSecret)
        xhr.send(body)
    }

    function fetchUserInfo(accessToken) {
        statusLabel.text = qsTr("Fetching account info...")
        var xhr = new XMLHttpRequest()
        xhr.open("GET", "https://openidconnect.googleapis.com/v1/userinfo")
        xhr.setRequestHeader("Authorization", "Bearer " + accessToken)
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return
            if (xhr.status !== 200) {
                statusLabel.text = qsTr("Failed to fetch user info: %1").arg(xhr.status)
                busy.visible = false
                return
            }
            var data = JSON.parse(xhr.responseText)
            userEmail = data["email"] || ""
            if (userEmail === "") {
                statusLabel.text = qsTr("Email is empty")
                busy.visible = false
                return
            }
            statusLabel.text = qsTr("Signed in as %1").arg(userEmail)
            applyAccount()
        }
        xhr.send()
    }

    function applyAccount() {
        if (newAccount.identifier === 0) {
            accountManager.createAccount("google")
            return
        }

        newAccount.enabled = true
        newAccount.displayName = userEmail
        newAccount.enableWithService("google-gmail")
        newAccount.enableWithService("google-calendars")
        newAccount.enableWithService("google-contacts")
        newAccount.setConfigurationValue("", "default_credentials_username", userEmail)
        newAccount.setConfigurationValue("google-gmail", "emailaddress", userEmail)
        newAccount.setConfigurationValue("google-gmail", "imap4/username", userEmail)
        // Incoming mail is synced via glacier-gsync (Gmail API); disable QMF native
        // IMAP retrieval to avoid duplicate sync and XOAUTH2 signon prompts.
        newAccount.setConfigurationValue("google-gmail", "imap4/enabled", false)
        newAccount.setConfigurationValue("google-gmail", "smtp/enabled", true)
        newAccount.setConfigurationValue("google-gmail", "smtp/smtpusername", userEmail)

        if (pendingAccessToken.length > 0)
            newAccount.setConfigurationValue("", "access_token", pendingAccessToken)
        if (pendingRefreshToken.length > 0)
            newAccount.setConfigurationValue("", "refresh_token", pendingRefreshToken)

        newAccount.sync()
        authHelper.storeTokens(newAccount.identifier, "google-gmail", clientId, clientSecret, pendingAccessToken, pendingRefreshToken)
    }

    Column {
        id: statusColumn
        anchors.top: parent.top
        anchors.topMargin: Theme.itemSpacingLarge
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width - Theme.itemSpacingLarge * 2
        spacing: Theme.itemSpacingMedium
        z: 2

        Label {
            id: statusLabel
            width: parent.width
            wrapMode: Text.Wrap
            horizontalAlignment: Text.AlignHCenter
            text: qsTr("Preparing Google sign-in...")
        }

        Spinner {
            id: busy
            anchors.horizontalCenter: parent.horizontalCenter
            visible: true
        }
    }

    Loader {
        id: webLoader
        anchors.top: statusColumn.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.topMargin: Theme.itemSpacingSmall
        active: false
        source: Qt.resolvedUrl("AccountSetup.qml")
        onLoaded: {
            item.redirectUri = googleAccountPage.redirectUri
            item.authCodeReceived.connect(handleAuthCode)
            item.authFailed.connect(function(err) {
                webLoader.active = false
                busy.visible = false
                statusLabel.text = qsTr("Auth failed: %1").arg(err)
            })
        }
    }

    Component.onCompleted: loadConfig()
}
