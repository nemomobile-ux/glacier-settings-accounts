// SPDX-License-Identifier: BSD-3-Clause
import QtQuick
import QtTest

// Glacier.Accounts is built in this repository; the email page of glacier-mail uses it too
TestCase {
    name: "GlacierAccounts"

    function test_moduleLoads() {
        const manager = Qt.createQmlObject("import Glacier.Accounts 1.0; AccountManager {}", this)
        verify(manager)
        manager.destroy()
    }
}
