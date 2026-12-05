import QtQuick
import QtQuick.Controls
import QtQuick.Window

import com.claude.panel.prototype 1.0

ApplicationWindow {
    id: root

    width: 720
    height: 480
    visible: true
    title: "Claude Panel — Windows prototype"

    color: "#17191f"

    PanelBackend {
        id: backend
    }

    Column {
        anchors.centerIn: parent
        spacing: 18

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Claude Panel"
            color: "#f1eee8"
            font.pixelSize: 28
            font.bold: true
        }

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Native Windows host · Rust + Qt Quick"
            color: "#aaaeb8"
            font.pixelSize: 14
        }

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Rust backend counter: " + backend.counter
            color: "#f1eee8"
            font.pixelSize: 18
        }

        Button {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Call Rust backend"
            onClicked: backend.increment()
        }
    }
}
