// SPDX-FileCopyrightText: 2015 - 2023 Jolla Ltd.
// SPDX-FileCopyrightText: 2024 - 2025 Jolla Mobile Ltd
//
// SPDX-License-Identifier: BSD-3-Clause

import QtQuick 2.0
import Nemo
import Nemo.Controls
import Glacier.Accounts 1.0

ListViewItemWithActions {
    id: delegateItem

    property bool entriesInteractive
    property bool allowRemoveOnly
    property var accountSyncManager: null
    property bool hidden: false

    readonly property bool notSignedIn: model.accountError === AccountModel.AccountNotSignedInError
    readonly property bool valid: notSignedIn || model.accountError === AccountModel.NoAccountError

    signal accountRemoveRequested(int accountId)
    signal accountSyncRequested(int accountId)
    signal accountClicked(int accountId, string providerName)

    icon: model.accountIcon
    label: model.accountDisplayName
    description: model.performingInitialSync
                 ? qsTrId("component_accounts-la-setting_up_account")
                 : (model.accountUserName || "")
    showNext: !allowRemoveOnly

    height: (visible && !hidden) ? Theme.itemHeightLarge : 0
    opacity: hidden ? 0 : 1

    onClicked: {
        if (allowRemoveOnly) {
            delegateItem.accountRemoveRequested(model.accountId)
        } else {
            delegateItem.accountClicked(model.accountId, model.providerName)
        }
    }

    actions: entriesInteractive ? actionList : []

    property list<ActionButton> actionList: [
        ActionButton {
            iconSource: model.accountEnabled ? "image://theme/pause" : "image://theme/play"
            visible: model.providerName !== "jolla"
                     && !model.accountReadOnly
                     && !model.accountLimited
                     && !delegateItem.allowRemoveOnly
            onClicked: {
                accountModel.setAccountEnabled(model.accountId, !model.accountEnabled)
            }
        },
        ActionButton {
            iconSource: "image://theme/refresh"
            visible: !delegateItem.notSignedIn && model.accountEnabled
                     && !model.accountReadOnly && !model.accountLimited
                     && !delegateItem.allowRemoveOnly
            onClicked: {
                delegateItem.accountSyncRequested(model.accountId)
            }
        },
        ActionButton {
            iconSource: "image://theme/times"
            visible: !model.accountReadOnly && !model.accountLimited
            onClicked: {
                delegateItem.accountRemoveRequested(model.accountId)
            }
        }
    ]

    function removeAccount() {
        delegateItem.accountRemoveRequested(model.accountId)
    }
}
