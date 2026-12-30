import QtQuick

Item {
    Timer {
        interval: 100
        running: true
        repeat: false
        onTriggered: Qt.quit()
    }

    Component.onCompleted: {
        try {
            Qt.createQmlObject('import Glacier.Accounts 1.0; import QtQuick; Item {}', this)
            console.log("IMPORT_OK")
        } catch (e) {
            console.log("IMPORT_FAIL:" + e)
            Qt.exit(1)
        }
    }
}
