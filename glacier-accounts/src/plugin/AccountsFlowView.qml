// SPDX-FileCopyrightText: 2015 - 2023 Jolla Ltd.
// SPDX-FileCopyrightText: 2025 Jolla Mobile Ltd
//
// SPDX-License-Identifier: BSD-3-Clause

import QtQuick 2.0
import Nemo
import Nemo.Controls
import Glacier.Accounts 1.0

Flow {
    id: root

    //-------------- api

    property alias filterType: accountModel.filterType
    property alias filter: accountModel.filter
    property alias model: accountModel
    property bool entriesInteractive
    property real itemWidth: width
    property int deletingAccountId

    signal accountClicked(int accountId, string providerName)
    signal accountRemoveRequested(int accountId)
    signal accountSyncRequested(int accountId)

    //-------------- impl

    property bool _hideJollaAccount

    // We don't want the height to change when the Page is hidden, so
    // latch the height when visible
    property real _visibleHeight
    onImplicitHeightChanged: if (visible) _visibleHeight = implicitHeight
    height: _visibleHeight

    Repeater {
        model: AccountModel { id: accountModel }

        delegate: AccountsListDelegate {
            id: delegateItem

            hidden: deletingAccountId === model.accountId
            width: root.itemWidth

            enabled: root.entriesInteractive

            visible: !root._hideJollaAccount || model.providerName !== "jolla"
            entriesInteractive: root.entriesInteractive
            allowRemoveOnly: !model.providerValid
            accountSyncManager: root._accountSyncManager

            onAccountSyncRequested: root.accountSyncRequested(accountId)
            onAccountRemoveRequested: root.accountRemoveRequested(accountId)
            onAccountClicked: root.accountClicked(accountId, providerName)
        }
    }

    property var _accountSyncManager: null

    Component.onCompleted: {
        try {
            _accountSyncManager = Qt.createQmlObject(
                'import Glacier.Accounts 1.0; AccountSyncManager {}', root)
        } catch (e) {
            // AccountSyncManager not available (built without buteo)
        }
    }

    AccountManager { id: accountManager }
}
