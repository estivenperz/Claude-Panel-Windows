import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window

import com.claude.panel.prototype 1.0

ApplicationWindow {
    id: root

    width: 760
    height: 560
    visible: true
    title: "Claude Panel — Windows host"

    color: "#17191f"

    PanelController {
        id: controller
    }

    ColumnLayout {
        anchors.centerIn: parent
        width: Math.min(parent.width - 48, 620)
        spacing: 16

        Label {
            Layout.alignment: Qt.AlignHCenter
            text: "Claude Panel"
            color: "#f1eee8"
            font.pixelSize: 30
            font.bold: true
        }

        Label {
            Layout.alignment: Qt.AlignHCenter
            text: "Native Windows host · Rust + Qt Quick"
            color: "#aaaeb8"
            font.pixelSize: 14
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: "#343741"
        }

        Label {
            Layout.alignment: Qt.AlignHCenter
            text: controller.appStatus
            color: "#9bd5ae"
            font.pixelSize: 14
        }

        Label {
            Layout.fillWidth: true
            text: "Application data"
            color: "#aaaeb8"
            font.pixelSize: 12
        }

        Label {
            Layout.fillWidth: true
            text: controller.dataDir
            color: "#f1eee8"
            font.pixelSize: 13
            wrapMode: Text.WrapAnywhere
        }

        Label {
            Layout.fillWidth: true
            text: "Application log"
            color: "#aaaeb8"
            font.pixelSize: 12
        }

        Label {
            Layout.fillWidth: true
            text: controller.logFile
            color: "#f1eee8"
            font.pixelSize: 13
            wrapMode: Text.WrapAnywhere
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: "#343741"
        }

        Label {
            Layout.alignment: Qt.AlignHCenter
            text: "Rust ↔ QML controller check: " + controller.counter
            color: "#f1eee8"
            font.pixelSize: 16
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 12

            Button {
                text: "Call Rust backend"
                onClicked: controller.increment()
            }

            Button {
                text: "Reset"
                onClicked: controller.resetCounter()
            }
        }

        Button {
            Layout.alignment: Qt.AlignHCenter
            text: "Exit application"
            onClicked: Qt.quit()
        }
    }
}
