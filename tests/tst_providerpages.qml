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

    function openPage(page) {
        const component = Qt.createComponent(Qt.resolvedUrl(page))
        return component.createObject(null, { provider: provider })
    }

    function fill(page, fields) {
        for (const name in fields) {
            findChild(page, name).text = fields[name]
        }
    }

    // A filled email page, then one field changed
    function test_emailSave_data() {
        return [
            { tag: "filled", field: "", value: "", canSave: true },
            { tag: "empty address", field: "incomingUsernameField", value: "", canSave: false },
            { tag: "address without @", field: "incomingUsernameField", value: "user.example.org", canSave: false },
            { tag: "address without domain", field: "incomingUsernameField", value: "user@example", canSave: false },
            { tag: "empty password", field: "incomingPasswordField", value: "", canSave: false },
            { tag: "server with a space", field: "incomingServerField", value: "imap example.org", canSave: false },
            { tag: "letters in the port", field: "incomingPortField", value: "99x", canSave: false },
            { tag: "port too large", field: "smtpPortField", value: "70000", canSave: false },
            { tag: "empty outgoing server", field: "smtpServerField", value: "", canSave: false }
        ]
    }

    function test_emailSave(data) {
        const page = openPage("../providers/email/qml/email.qml")
        fill(page, { incomingUsernameField: "user@example.org", incomingPasswordField: "secret",
                     incomingServerField: "imap.example.org", incomingPortField: "993",
                     smtpServerField: "smtp.example.org", smtpPortField: "465" })
        if (data.field) {
            fill(page, { [data.field]: data.value })
        }
        compare(page.canSave, data.canSave)
        page.destroy()
    }

    function test_jabberSave_data() {
        return [
            { tag: "filled", id: "user@jabber.org", password: "secret", canSave: true },
            { tag: "user name only", id: "user", password: "secret", canSave: false },
            { tag: "no user", id: "@jabber.org", password: "secret", canSave: false },
            { tag: "empty password", id: "user@jabber.org", password: "", canSave: false }
        ]
    }

    function test_jabberSave(data) {
        const page = openPage("../providers/jabber/qml/jabber.qml")
        fill(page, { incomingUsernameField: data.id, incomingPasswordField: data.password })
        compare(page.canSave, data.canSave)
        page.destroy()
    }
}
