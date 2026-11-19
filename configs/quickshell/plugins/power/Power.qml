import QtQuick
import Quickshell
import Quickshell.Io
import "../../Commons"
import "../../Commons" as Commons
import "../../Ui"

// Power menu. Opens with `qs ipc call power toggle`.
// The actions match the session row in the bar's desktop panel.
Item {
    id: root

    property bool opened: false
    property int selected: 0

    readonly property var logoutCommand: Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE")
        ? ["sh", "-c", "command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"]
        : ["niri", "msg", "action", "quit"]

    readonly property var actions: [
        { icon: "󰌾", label: "Lock", command: ["qs", "ipc", "call", "lock", "lock"] },
        { icon: "󰍃", label: "Log out", command: logoutCommand },
        { icon: "󰜉", label: "Reboot", command: ["systemctl", "reboot"] },
        { icon: "󰒲", label: "Suspend", command: ["systemctl", "suspend"] },
        { icon: "󰐥", label: "Power off", command: ["systemctl", "poweroff"] }
    ]

    function run(command) {
        if (!command) return
        Quickshell.execDetached(command)
        opened = false
    }

    function toggle() {
        opened = !opened
    }

    onOpenedChanged: if (opened) {
        selected = 0
        Qt.callLater(function () { if (keys) keys.forceActiveFocus() })
    }

    IpcHandler {
        target: "power"
        function toggle(): string {
            root.toggle()
            return root.opened ? "open" : "closed"
        }
        function show(): string { root.opened = true; return "open" }
        function hide(): string { root.opened = false; return "closed" }
    }

    CenterOverlay {
        shown: root.opened
        panelNamespace: "power"
        cardWidth: 440
        cardHeight: 150
        cardSpacing: 10
        onDismissed: root.opened = false

        Item {
            id: keys
            width: parent.width
            height: 0
            focus: true
            Keys.onEscapePressed: root.opened = false
            Keys.onLeftPressed: root.selected = Math.max(0, root.selected - 1)
            Keys.onRightPressed: root.selected = Math.min(root.actions.length - 1, root.selected + 1)
            Keys.onReturnPressed: root.run(root.actions[root.selected].command)
            Keys.onEnterPressed: root.run(root.actions[root.selected].command)
        }

        IconText {
            text: "Session"
            size: Style.font.heading
            font.bold: true
        }

        Row {
            width: parent.width
            spacing: 8

            Repeater {
                model: root.actions

                delegate: Rectangle {
                    required property var modelData
                    required property int index

                    readonly property bool armed: index === root.selected || actionMouse.containsMouse

                    width: (parent.width - 32) / 5
                    height: 64
                    color: armed ? Commons.Color.surface : "transparent"
                    border.color: modelData.label === "Power off" ? Commons.Color.urgent : (armed ? Commons.Color.text : Commons.Color.border)
                    border.width: 1

                    Column {
                        anchors.centerIn: parent
                        spacing: 4

                        IconText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: modelData.icon
                            color: modelData.label === "Power off" ? Commons.Color.urgent : Commons.Color.text
                            size: Style.font.iconLarge
                        }

                        IconText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: modelData.label
                            color: modelData.label === "Power off" ? Commons.Color.urgent : Commons.Color.text
                            size: Style.font.caption
                        }
                    }

                    MouseArea {
                        id: actionMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: root.selected = index
                        onClicked: root.run(modelData.command)
                    }
                }
            }
        }
    }
}
