// SPDX-License-Identifier: BSD-3-Clause
import QtQuick
import QtTest
import Nemo
import Glacier.Accounts 1.0

// Theme icons are white files and the theme may be light: the icon asks for the text color of the theme
TestCase {
    name: "EmailIcon"

    Provider {
        id: provider
    }

    function findItem(item, test) {
        if (test(item)) {
            return item
        }
        for (let i = 0; i < item.children.length; i++) {
            const found = findItem(item.children[i], test)
            if (found) {
                return found
            }
        }
        return null
    }

    function test_envelopeColor() {
        const component = Qt.createComponent(Qt.resolvedUrl("../providers/email/qml/email.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const page = component.createObject(null, { provider: provider })
        const icon = findItem(page, function(item) {
            return item.source !== undefined && item.source.toString().indexOf("envelope-o") >= 0
        })
        verify(icon, "the page shows the envelope icon")
        compare(icon.source.toString(), "image://theme/envelope-o?" + Theme.textColor)
        page.destroy()
    }
}
