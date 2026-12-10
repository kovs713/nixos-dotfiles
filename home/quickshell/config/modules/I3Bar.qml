pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

import "../core" as Core

Variants {
    id: root

    model: Quickshell.screens

    property var blocks: []

    property SystemClock fallbackClock: SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    property Process status: Process {
        command: ["i3status", "-c", Core.Paths.shell + "/i3status.conf"]
        running: true

        stdout: SplitParser {
            // i3status writes one complete snapshot per line after the stream header.
            onRead: line => {
                const frame = line.trim().replace(/^,/, "");
                if (!frame.startsWith("[") || !frame.endsWith("]"))
                    return;
                root.blocks = JSON.parse(frame).filter(block => block.full_text);
            }
        }
    }

    PanelWindow {
        id: bar

        required property var modelData
        screen: modelData

        anchors {
            left: true
            right: true
            bottom: true
        }

        implicitHeight: Math.ceil(metrics.height) + 6
        exclusiveZone: implicitHeight
        color: "#000000"

        WlrLayershell.namespace: "shell-i3bar"
        WlrLayershell.layer: WlrLayer.Bottom

        readonly property var monitor: Hyprland.monitorFor(screen)

        FontMetrics {
            id: metrics
            font.family: "DejaVu Sans Mono"
            font.pixelSize: 11
        }

        Row {
            id: workspaces

            y: 1
            height: parent.height - 2
            spacing: 1

            Repeater {
                model: Hyprland.workspaces.values
                    .filter(ws => ws.id > 0 && ws.monitor === bar.monitor)
                    .sort((a, b) => a.id - b.id)

                delegate: Rectangle {
                    id: button

                    required property var modelData
                    readonly property bool active: modelData === bar.monitor?.activeWorkspace
                    readonly property bool focused: active && bar.monitor === Hyprland.focusedMonitor

                    width: name.implicitWidth + 10
                    height: workspaces.height
                    color: modelData.urgent ? "#900000" : focused ? "#285577" : active ? "#333333" : "#222222"
                    border.width: 1
                    border.color: modelData.urgent ? "#2f343a" : focused ? "#4c7899" : "#333333"

                    Label {
                        id: name
                        anchors.centerIn: parent
                        color: button.active || button.modelData.urgent ? "#ffffff" : "#888888"
                        text: button.modelData.name
                    }

                    TapHandler {
                        onTapped: Hyprland.dispatch(`hl.dsp.focus({ workspace = "${button.modelData.id}" })`)
                    }
                }
            }
        }

        Tray {
            id: tray

            anchors.right: parent.right
            width: bar.screen === Quickshell.screens[0] ? implicitWidth : 0
            height: bar.implicitHeight
            visible: width > 0
            barWindow: bar
        }

        Item {
            anchors.left: workspaces.right
            anchors.right: tray.left
            anchors.margins: 4
            anchors.verticalCenter: parent.verticalCenter
            height: bar.implicitHeight
            clip: true

            Row {
                anchors.right: parent.right
                height: parent.height

                Label {
                    visible: root.blocks.length === 0
                    anchors.verticalCenter: parent.verticalCenter
                    color: "#ffffff"
                    text: Qt.formatDateTime(clock.date, "yyyy-MM-dd HH:mm:ss")
                }

                Repeater {
                    model: root.blocks

                    delegate: Row {
                        id: block

                        required property var modelData
                        required property int index
                        height: bar.implicitHeight

                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            color: block.modelData.color || "#ffffff"
                            text: block.modelData.name === "memory"
                                ? block.modelData.full_text.replace(/\s*\|\s*/, "/")
                                : block.modelData.full_text
                        }

                        Item {
                            visible: block.index < root.blocks.length - 1
                            width: block.modelData.separator_block_width ?? 9
                            height: parent.height

                            Rectangle {
                                anchors.centerIn: parent
                                visible: block.modelData.separator !== false
                                width: 1
                                height: bar.implicitHeight - 8
                                color: "#666666"
                            }
                        }
                    }
                }
            }
        }
    }

    component Label: Text {
        font.family: "DejaVu Sans Mono"
        font.pixelSize: 11
        textFormat: Text.PlainText
    }
}
