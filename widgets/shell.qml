import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root

    // ==========================================
    // 1. Live-Reload File Reader (From Snippet)
    // ==========================================
    FileView {
        id: colorFile
        // Change this path to exactly where your wallpaper app saves colors.json!
        path: Quickshell.env("HOME") + "/.config/quickshell/colors.json"
        watchChanges: true
        onFileChanged: colorFile.reload()
        blockLoading: true
    }

    // ==========================================
    // 2. Reactive JSON Parser
    // ==========================================
    readonly property var rawColors: {
        try {
            let data = colorFile.text();
            if (!data) return {};
            let parsed = JSON.parse(data);
            // Supports standard JSON or Matugen-style nested "colors" object
            return parsed.colors || parsed;
        } catch(e) {
            return {};
        }
    }

    // ==========================================
    // 3. Fallback Mapping (Matches your colors.json)
    // ==========================================
    property color accent:       rawColors.accent       || "#ffb3b2"
    property color accentDim:    rawColors.accentDim    || "#733334"
    property color accentOnDim:  rawColors.accentOnDim  || "#ffdad8"
    property color bgElevated:   rawColors.bgElevated   || "#271d1d"
    property color bgHover:      rawColors.bgHover      || "#524343"
    property color textPrimary:  rawColors.textPrimary  || "#f0dedd"
    property color outline:      rawColors.outline      || "#a08c8b"

    // ==========================================
    // 4. System Clock
    // ==========================================
    SystemClock {
        id: mainClock
        precision: SystemClock.Minutes
    }

    // ==========================================
    // 5. Multi-Monitor Spawner
    // ==========================================
    Variants {
        model: Quickshell.screens

        delegate: Component {
            PanelWindow {
                id: window
                required property var modelData
                screen: modelData

                anchors {
                    top: true
                    right: true
                }
                margins {
                    top: 60
                    right: 60
                }

                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.layer: WlrLayer.Bottom

                width: 240
                height: 180
                color: "transparent"

                mask: Region {
                    item: mainWidgetCard
                }

                // ==========================================
                // 6. Android 16 Expressive Widget Card
                // ==========================================
                Rectangle {
                    id: mainWidgetCard
                    anchors.fill: parent

                    radius: 28
                    color: Qt.alpha(root.bgElevated, 0.8)
                    border.color: Qt.alpha(root.outline, 0.35)
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 300 } }
                    Behavior on border.color { ColorAnimation { duration: 300 } }

                    property bool isHovered: mouseArea.containsMouse
                    scale: isHovered ? 1.02 : 1.0
                    Behavior on scale {
                        NumberAnimation { duration: 200; easing.type: Easing.OutBack }
                    }

                    MouseArea {
                        id: mouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                    }

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 12

                        RowLayout {
                            spacing: 10
                            Layout.alignment: Qt.AlignHCenter

                            // Hour Block
                            Rectangle {
                                implicitWidth: 96
                                implicitHeight: 96
                                radius: 24
                                color: mouseArea.containsMouse ? Qt.alpha(root.bgHover, 0.9) : Qt.alpha(root.accentDim, 0.9)
                                border.color: Qt.alpha(root.accent, 0.4)
                                border.width: 1

                                Behavior on color { ColorAnimation { duration: 300 } }

                                Text {
                                    anchors.centerIn: parent
                                    text: Qt.formatDateTime(mainClock.date, "hh")
                                    color: root.accent
                                    font.pixelSize: 52
                                    font.weight: Font.Black
                                    font.family: "Inter, Roboto, sans-serif"

                                    Behavior on color { ColorAnimation { duration: 300 } }
                                }
                            }

                            // Minute Block
                            Rectangle {
                                implicitWidth: 96
                                implicitHeight: 96
                                radius: 24
                                color: Qt.alpha(root.bgHover, 0.8)
                                border.color: Qt.alpha(root.outline, 0.3)
                                border.width: 1

                                Behavior on color { ColorAnimation { duration: 300 } }

                                Text {
                                    anchors.centerIn: parent
                                    text: Qt.formatDateTime(mainClock.date, "mm")
                                    color: root.textPrimary
                                    font.pixelSize: 52
                                    font.weight: Font.Black
                                    font.family: "Inter, Roboto, sans-serif"

                                    Behavior on color { ColorAnimation { duration: 300 } }
                                }
                            }
                        }

                        // Date Badge
                        Rectangle {
                            Layout.alignment: Qt.AlignHCenter
                            implicitWidth: dateContent.implicitWidth + 24
                            implicitHeight: 32
                            radius: 16
                            color: Qt.alpha(root.accentDim, 0.9)

                            Behavior on color { ColorAnimation { duration: 300 } }

                            RowLayout {
                                id: dateContent
                                anchors.centerIn: parent
                                spacing: 8

                                Rectangle {
                                    implicitWidth: 6
                                    implicitHeight: 6
                                    radius: 3
                                    color: root.accent

                                    Behavior on color { ColorAnimation { duration: 300 } }
                                }

                                Text {
                                    text: Qt.formatDateTime(mainClock.date, "dddd, MMM d")
                                    color: root.accentOnDim
                                    font.pixelSize: 13
                                    font.weight: Font.Bold
                                    font.family: "Inter, Roboto, sans-serif"

                                    Behavior on color { ColorAnimation { duration: 300 } }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
