import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window

import com.claude.panel.prototype 1.0

Window {
    id: root

    // Full-screen transparent surface. It intentionally remains input-active:
    // transparent pixels are visual only and must NOT pass input to the desktop.
    screen: Qt.application.screens.length > 0 ? Qt.application.screens[0] : null

    x: screen ? screen.virtualX : 0
    y: screen ? screen.virtualY : 0
    width: screen ? screen.width : 1280
    height: screen ? screen.height : 720

    visible: true
    visibility: Window.FullScreen
    title: "Claude Panel"
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint

    PanelController {
        id: controller
    }

    // Visible panel card. The rest of the fullscreen window stays visually
    // transparent but continues to own input, matching the requested behavior.
    Rectangle {
        id: panelCard
        width: Math.min(1380, Math.max(640, root.width - 80))
        height: Math.min(770, Math.max(520, root.height - 80))
        anchors.centerIn: parent
        radius: 20
        color: "#0A0807"
        border.width: 1
        border.color: "#4CE2774A"
        clip: true

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 22
            spacing: 16

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Label {
                        text: "Claude Panel"
                        color: "#f1eee8"
                        font.pixelSize: 26
                        font.bold: true
                    }

                    Label {
                        text: "Native Windows host · Rust + Qt Quick"
                        color: "#aaaeb8"
                        font.pixelSize: 12
                    }
                }

                Button {
                    text: "Exit"
                    onClicked: Qt.quit()
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: "#343741"
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Label {
                    text: "WINDOW"
                    color: "#aaaeb8"
                    font.pixelSize: 10
                    font.bold: true
                }

                Label {
                    text: "Borderless"
                    color: "#9bd5ae"
                    font.pixelSize: 12
                }

                Label {
                    text: "Fullscreen transparent surface · Input captured"
                    color: "#9bd5ae"
                    font.pixelSize: 12
                }

                Item { Layout.fillWidth: true }

                Label {
                    text: controller.appStatus
                    color: "#9bd5ae"
                    font.pixelSize: 12
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 14
                color: "#14110f"
                border.width: 1
                border.color: "#29231f"

                ColumnLayout {
                    anchors.centerIn: parent
                    width: Math.min(parent.width - 48, 620)
                    spacing: 16

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Windows host validation"
                        color: "#f1eee8"
                        font.pixelSize: 22
                        font.bold: true
                    }

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Transparent outside the card · Desktop input remains blocked"
                        color: "#aaaeb8"
                        font.pixelSize: 13
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 1
                        color: "#343741"
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Application data"
                        color: "#aaaeb8"
                        font.pixelSize: 11
                    }

                    Label {
                        Layout.fillWidth: true
                        text: controller.dataDir
                        color: "#f1eee8"
                        font.pixelSize: 12
                        wrapMode: Text.WrapAnywhere
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Application log"
                        color: "#aaaeb8"
                        font.pixelSize: 11
                    }

                    Label {
                        Layout.fillWidth: true
                        text: controller.logFile
                        color: "#f1eee8"
                        font.pixelSize: 12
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
                        font.pixelSize: 15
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
                }
            }

            Label {
                Layout.fillWidth: true
                text: "Hito 4 · Superficie fullscreen transparente e input-activa. Las zonas transparentes no permiten interactuar con el escritorio."
                color: "#817a74"
                font.pixelSize: 10
                wrapMode: Text.Wrap
            }
        }
    }

}
