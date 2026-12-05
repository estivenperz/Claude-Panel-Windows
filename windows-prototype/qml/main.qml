import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window

import com.claude.panel.prototype 1.0

Window {
    id: root

    // First Windows windowing slice: a borderless, centered, always-on-top panel.
    // The original full-screen click-through overlay will be added after Win32 hit-testing.
    property var availableScreens: Qt.application.screens
    property string selectedScreenName: screen ? screen.name : "Default"

    width: screen ? Math.min(1380, Math.max(640, screen.geometry.width - 80)) : 1000
    height: screen ? Math.min(770, Math.max(520, screen.geometry.height - 80)) : 700
    x: screen ? screen.geometry.x + Math.round((screen.geometry.width - width) / 2) : 100
    y: screen ? screen.geometry.y + Math.round((screen.geometry.height - height) / 2) : 100

    visible: true
    title: "Claude Panel"
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.Tool

    PanelController {
        id: controller
    }

    Rectangle {
        anchors.fill: parent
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

                Label {
                    text: "MONITOR"
                    color: "#aaaeb8"
                    font.pixelSize: 10
                    font.bold: true
                }

                ComboBox {
                    id: screenSelector
                    Layout.preferredWidth: 190
                    model: root.availableScreens
                    textRole: "name"
                    currentIndex: 0

                    onActivated: function(index) {
                        if (index < 0 || index >= root.availableScreens.length)
                            return
                        root.screen = root.availableScreens[index]
                        root.x = root.screen.geometry.x
                            + Math.round((root.screen.geometry.width - root.width) / 2)
                        root.y = root.screen.geometry.y
                            + Math.round((root.screen.geometry.height - root.height) / 2)
                    }
                }

                Button {
                    text: "Hide"
                    onClicked: root.visible = false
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
                    text: "Always on top"
                    color: "#9bd5ae"
                    font.pixelSize: 12
                }

                Label {
                    text: root.screen
                        ? root.screen.name + " · "
                          + root.screen.geometry.width + " × "
                          + root.screen.geometry.height
                        : "Screen unavailable"
                    color: "#aaaeb8"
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
                        text: "Monitor selection · Frameless window · Always on top"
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
                text: "Hito 4 · Primera prueba de ventana. El overlay transparente con zonas click-through se implementará con integración Win32."
                color: "#817a74"
                font.pixelSize: 10
                wrapMode: Text.Wrap
            }
        }
    }

    Shortcut {
        sequence: "Escape"
        onActivated: root.visible = false
    }

    Shortcut {
        sequence: "Ctrl+Shift+C"
        onActivated: root.visible = !root.visible
    }

    Component.onCompleted: {
        if (root.availableScreens.length > 0) {
            root.screen = root.availableScreens[0]
            screenSelector.currentIndex = 0
        }
    }
}
