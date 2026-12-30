// SPDX-FileCopyrightText: 2013 - 2023 Jolla Ltd.
// SPDX-FileCopyrightText: 2025 Jolla Mobile Ltd
//
// SPDX-License-Identifier: BSD-3-Clause

import QtQuick 2.0
import Nemo
import Nemo.Controls
import Glacier.Accounts 1.0

ListView {
    id: root

    //-------------- api

    property alias filterType: accountModel.filterType
    property alias filter: accountModel.filter
    property bool entriesInteractive

    signal accountClicked(int accountId, string providerName)
    signal accountRemoveRequested(int accountId)
    signal accountSyncRequested(int accountId)

    //-------------- impl

    property bool _hideJollaAccount
    property var _accountSyncManager: null

    model: AccountModel { id: accountModel }

    delegate: AccountsListDelegate {
        id: delegateItem

        enabled: root.entriesInteractive
        visible: !root._hideJollaAccount || model.providerName !== "jolla"
        entriesInteractive: root.entriesInteractive
        accountSyncManager: root._accountSyncManager

        onAccountSyncRequested: root.accountSyncRequested(accountId)
        onAccountRemoveRequested: root.accountRemoveRequested(accountId)
        onAccountClicked: root.accountClicked(accountId, providerName)
    }

    Component.onCompleted: {
        try {
            _accountSyncManager = Qt.createQmlObject(
                'import Glacier.Accounts 1.0; AccountSyncManager {}', root)
        } catch (e) {
            // AccountSyncManager not available (built without buteo)
        }
    }

    AccountManager { id: accountManager }

    ScrollDecorator {
        flickable: root
    }
}
