import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.theme
import qs.services

Row {
    id: root

    readonly property int activeId: WindowManager.workspace?.id ?? 1
    readonly property var ids: {
        const list = [1, 2, 3, 4, 5];
        for (const ws of Hyprland.workspaces.values) {
            if (ws.id > 5 && !list.includes(ws.id))
                list.push(ws.id);
        }
        return list.sort((a, b) => a - b);
    }

    function workspace(id) {
        return Hyprland.workspaces.values.find(ws => ws.id === id) ?? null;
    }

    // Bulunduğun alana tıklamak bir şey yapmaz (yoksa Hyprland önceki alana döner: keybinds.lua)
    function activate(id) {
        if (Hyprland.focusedWorkspace?.id === id)
            return;
        const ws = workspace(id);
        if (ws)
            ws.activate();
        else
            WindowManager.dispatch(`hl.dsp.focus({ workspace = ${id} })`);
    }

    height: Metrics.barHeight

    Repeater {
        model: ScriptModel {
            values: root.ids
        }

        delegate: Item {
            id: cell

            required property int modelData
            readonly property var ws: root.workspace(modelData)
            readonly property bool isActive: modelData === root.activeId
            readonly property bool occupied: (ws?.toplevels?.values?.length ?? 0) > 0

            width: Metrics.barCellWidth
            height: root.height

            Rectangle {
                anchors {
                    fill: parent
                    bottomMargin: 1
                }
                color: mouse.containsMouse ? Colors.barHover : "transparent"
            }

            Text {
                anchors.centerIn: parent
                text: cell.modelData
                color: cell.isActive || cell.occupied ? Colors.barText : Colors.barTextMuted
                opacity: cell.isActive || cell.occupied ? 1 : 0.6
                font.family: Typography.mono
                font.pixelSize: Typography.small + 1
                font.weight: cell.isActive ? Font.DemiBold : Font.Normal
            }

            Rectangle {
                anchors {
                    left: parent.left
                    right: parent.right
                    bottom: parent.bottom
                }
                height: 2
                visible: cell.isActive
                color: Colors.barAccent
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.activate(cell.modelData)
            }
        }
    }
}
