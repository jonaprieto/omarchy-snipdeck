import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import QtQuick.Shapes

ApplicationWindow {
    id: win
    width: 600
    height: 450
    minimumWidth: 540
    minimumHeight: 420
    visible: !backend.busy
    onClosing: Qt.quit()
    Connections { target: backend; function onDone() { Qt.quit() } }
    title: "Snipdeck"
    color: theme.background

    Material.theme: theme.light ? Material.Light : Material.Dark
    Material.accent: theme.accent
    Material.background: theme.background
    Material.foreground: theme.foreground

    readonly property bool rightToLeft: Qt.application.layoutDirection === Qt.RightToLeft

    property int mode: 0
    property int delayIndex: 0
    readonly property var delays: [0, 3, 5, 10]
    readonly property var modes: [qsTr("Smart"), qsTr("Region"), qsTr("Window"), qsTr("Screen"), qsTr("Scroll")]
    function cycle() { delayIndex = (delayIndex + 1) % delays.length }
    function start() { backend.capture(mode, delays[delayIndex], edit.checked) }
    Shortcut { sequence: "?"; onActivated: help.visible ? help.close() : help.open() }
    Shortcut { sequence: "Q"; onActivated: Qt.quit() }
    Shortcut { sequence: "Space"; enabled: !help.visible; onActivated: win.start() }
    Shortcut { sequence: "T"; enabled: !help.visible; onActivated: win.cycle() }
    Shortcut { sequence: "E"; enabled: !help.visible && edit.enabled; onActivated: backend.setEditFirst(!backend.editFirst) }
    Shortcut { sequence: "Ctrl+V"; enabled: !help.visible; onActivated: backend.capture(5, 0, false) }
    Shortcut { sequence: "1"; enabled: !help.visible; onActivated: win.mode = 0 }
    Shortcut { sequence: "2"; enabled: !help.visible; onActivated: win.mode = 1 }
    Shortcut { sequence: "3"; enabled: !help.visible; onActivated: win.mode = 2 }
    Shortcut { sequence: "4"; enabled: !help.visible; onActivated: win.mode = 3 }
    Shortcut { sequence: "5"; enabled: !help.visible; onActivated: win.mode = 4 }

    Item {
        anchors.fill: parent
        LayoutMirroring.enabled: win.rightToLeft
        LayoutMirroring.childrenInherit: true
        ColumnLayout {
            anchors.centerIn: parent
            width: Math.min(parent.width - 48, 580)
            spacing: 10
            RowLayout {
                Label { text: "Snipdeck"; font.pixelSize: 26; font.bold: true; Layout.fillWidth: true }
                Button { text: "?"; flat: true; Material.roundedScale: theme.radius; onClicked: help.open(); focusPolicy: Qt.NoFocus }
            }
            RowLayout {
                spacing: 8
                Repeater {
                    model: win.modes
                    delegate: Button {
                        id: tile
                        padding: 0; topInset: 0; bottomInset: 0
                        required property int index
                        required property string modelData
                        Layout.fillWidth: true
                        Layout.preferredWidth: 100
                        Layout.preferredHeight: 84
                        focusPolicy: Qt.NoFocus
                        Material.roundedScale: theme.radius
                        onClicked: win.mode = index
                        background: Rectangle {
                            radius: theme.radius
                            border.color: win.mode === tile.index ? theme.accent : Qt.alpha(theme.foreground, 0.22)
                            color: Qt.alpha(theme.accent, win.mode === tile.index ? 0.16 : tile.hovered ? 0.09 : 0)
                        }
                        contentItem: Column {
                            spacing: 2; topPadding: 9
                            Item {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 28; height: 36
                                Shape {
                                    preferredRendererType: Shape.CurveRenderer
                                    anchors.centerIn: parent
                                    width: 24; height: 24
                                    ShapePath {
                                        strokeWidth: 1.8
                                        strokeColor: win.mode === tile.index ? theme.accent : theme.foreground
                                        fillColor: "transparent"
                                        capStyle: ShapePath.RoundCap
                                        joinStyle: ShapePath.RoundJoin
                                        PathSvg {
                                            path: [
                                                "M3 8V4H8 M16 4H21V8 M3 16V20H8 M11 10L21 14L17 15L20 20L18 21L15 16L13 19Z",
                                                "M3 7V3H7 M10 3H14 M17 3H21V7 M21 10V14 M21 17V21H17 M14 21H10 M7 21H3V17 M3 14V10 M12 9V15 M9 12H15",
                                                "M3 4H21V20H3Z M3 9H21 M6 6.5H6.3 M9 6.5H9.3",
                                                "M2 4H22V17H2Z M12 17V21 M8 21H16",
                                                "M4 3H20 M4 21H20 M12 6V18 M8 10L12 6L16 10 M8 14L12 18L16 14"
                                            ][tile.index]
                                        }
                                    }
                                }
                            }
                            Label { anchors.horizontalCenter: parent.horizontalCenter; text: tile.modelData }
                        }
                    }
                }
            }
            RowLayout {
                Button {
                    objectName: "timerButton"
                    text: { const language = translator.language; return win.delayIndex === 0 ? qsTr("No delay") : qsTr("%1 s").arg(win.delays[win.delayIndex].toLocaleString(Qt.locale(language), 'f', 0)) }
                    Material.roundedScale: theme.radius
                    focusPolicy: Qt.NoFocus
                    onClicked: win.cycle()
                }
                Item { Layout.fillWidth: true }
                Switch {
                    id: edit
                    objectName: "editSwitch"
                    enabled: win.mode !== 4
                    checked: backend.editFirst
                    onToggled: {
                        backend.setEditFirst(checked)
                        checked = Qt.binding(() => backend.editFirst)
                    }
                    text: qsTr("Edit immediately")
                    focusPolicy: Qt.NoFocus
                }
            }
            Label {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                color: backend.failed ? theme.accent : theme.foreground
                text: backend.saveFailed ? qsTr("Could not save the edit setting.")
                    : backend.failed ? qsTr("Check Omasnap and the clipboard image, then retry.")
                    : win.mode === 4 ? qsTr("Select an area, then choose a scrolling direction.")
                    : edit.checked ? qsTr("Edit before copying or saving.") : qsTr("Copy and preview with Omasnap settings.")
            }
            Button {
                id: capture
                objectName: "captureButton"
                Layout.fillWidth: true
                highlighted: true
                background: Rectangle { color: theme.accent; radius: theme.radius; opacity: capture.down ? 0.8 : 1 }
                Material.roundedScale: theme.radius
                focusPolicy: Qt.NoFocus
                onClicked: win.start()
                contentItem: Label {
                    text: qsTr("Capture") + "    ·    Space"
                    font.bold: true
                    color: theme.accentForeground
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
            Button {
                text: qsTr("Edit clipboard image") + "    Ctrl+V"
                flat: true
                Layout.fillWidth: true
                Material.roundedScale: theme.radius
                focusPolicy: Qt.NoFocus
                onClicked: backend.capture(5, 0, false)
            }
        }
    }

    Label {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 12
        text: "v" + Qt.application.version
        opacity: 0.5
        font.pixelSize: 11
    }

    Popup {
        id: help
        objectName: "help"
        anchors.centerIn: Overlay.overlay
        modal: true
        focus: true
        padding: 24
        background: Rectangle {
            color: theme.background
            border.color: theme.colors.selection
            radius: theme.radius
        }

        ColumnLayout {
            spacing: 8
            // A popup is not an Item and doesn't inherit the window's
            // mirroring, so its content opts in.
            LayoutMirroring.enabled: win.rightToLeft
            LayoutMirroring.childrenInherit: true

            Repeater {
                model: [
                    { keys: "Space", action: qsTr("Capture") },
                    { keys: "1–5", action: qsTr("Choose mode") },
                    { keys: "T", action: qsTr("Cycle delay") },
                    { keys: "E", action: qsTr("Edit immediately") },
                    { keys: "Ctrl+V", action: qsTr("Edit clipboard image") },
                    { keys: "?", action: qsTr("Show or hide the shortcuts") },
                    { keys: "Q", action: qsTr("Quit") }
                ]
                delegate: RowLayout {
                    required property var modelData
                    spacing: 24

                    Label {
                        Layout.preferredWidth: 64
                        text: modelData.keys
                        color: theme.accent
                        font.bold: true
                    }
                    Label { text: modelData.action }
                }
            }
        }
    }
}
