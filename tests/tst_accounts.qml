// SPDX-License-Identifier: BSD-3-Clause
import QtQuick
import QtTest

import "../src/accounts.js" as ACC

TestCase {
    name: "Accounts"

    function test_formatIcon_data() {
        return [
            { tag: "no icon", icon: "", expected: "image://theme/envelope" },
            { tag: "Sailfish mail", icon: "image://theme/graphic-service-generic-mail", expected: "image://theme/envelope" },
            { tag: "theme name", icon: "icon-s-common-jabber", expected: "image://theme/icon-s-common-jabber" },
            { tag: "file", icon: "file:///usr/share/icon.png", expected: "file:///usr/share/icon.png" }
        ]
    }

    function test_formatIcon(data) {
        compare(ACC.formatIcon(data.icon), data.expected)
    }
}
