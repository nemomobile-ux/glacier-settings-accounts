// SPDX-License-Identifier: BSD-3-Clause
import QtQuick
import QtTest
import Glacier.Accounts 1.0

// CreateAccountSheet opens a provider page with a Glacier.Accounts Provider
TestCase {
    name: "ProviderPages"

    Provider {
        id: provider
    }

    function test_pageOpens_data() {
        return [
            { tag: "email", page: "../providers/email/qml/email.qml" },
            { tag: "jabber", page: "../providers/jabber/qml/jabber.qml" }
        ]
    }

    function test_pageOpens(data) {
        const component = Qt.createComponent(Qt.resolvedUrl(data.page))
        compare(component.status, Component.Ready, component.errorString())
        const page = component.createObject(null, { provider: provider })
        verify(page, "the page takes the provider")
        page.destroy()
    }
}
