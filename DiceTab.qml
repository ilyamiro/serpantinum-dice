import QtQuick
import qs.sdk

QuickActionTab {
    id: root

    property real preferredWidth: plugin.s(340)
    property real preferredExtraLength: plugin.s(170)

    readonly property var kinds: [4, 6, 8, 10, 12, 20, 100]
    readonly property int maxCount: 6
    readonly property int sides: plugin.setting("sides", 6)
    readonly property var values: plugin.setting("values", [3, 5])
    readonly property int count: values.length
    readonly property int total: values.reduce((sum, value) => sum + value, 0)
    property bool rolling: false

    function draw(sides, count) {
        return Array.from({ length: count }, () => 1 + Math.floor(Math.random() * sides));
    }

    function roll() {
        plugin.setSetting("values", draw(sides, count));
        for (let i = 0; i < dice.count; i++) dice.itemAt(i).roll();
    }

    function pick(kind) {
        if (kind === sides) return;
        plugin.setSetting("values", values.map(value => Math.min(value, kind)));
        plugin.setSetting("sides", kind);
    }

    function resize(by) {
        const next = count + by;
        if (next < 1 || next > maxCount) return;
        plugin.setSetting("values", by > 0 ? values.concat(draw(sides, 1)) : values.slice(0, next));
    }

    Row {
        id: kindRow

        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: plugin.s(12)
        spacing: plugin.s(4)

        Repeater {
            model: root.kinds

            PluginButton {
                required property int modelData

                readonly property bool picked: modelData === root.sides

                width: (root.width - plugin.s(24) - kindRow.spacing * (root.kinds.length - 1)) / root.kinds.length
                horizontalPadding: 0
                text: "d" + modelData
                textFontSize: plugin.s(12)
                accentColor: picked ? plugin.theme.mauve : plugin.theme.surface0
                textColor: picked ? plugin.theme.crust : plugin.theme.text
                onClicked: root.pick(modelData)
            }
        }
    }

    MouseArea {
        id: tray

        anchors.top: kindRow.bottom
        anchors.bottom: controls.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: plugin.s(12)
        cursorShape: Qt.PointingHandCursor
        onClicked: root.roll()

        readonly property int columns: root.count < 4 ? root.count : Math.ceil(root.count / 2)
        readonly property int rows: Math.ceil(root.count / columns)
        readonly property real gap: plugin.s(14)
        readonly property real dieSize: Math.min(plugin.s(96), (width - gap * (columns - 1)) / columns, (height - gap * (rows - 1)) / rows)

        Repeater {
            id: dice

            model: root.count

            Die {
                required property int index

                readonly property int row: Math.floor(index / tray.columns)
                readonly property int inRow: Math.min(tray.columns, root.count - row * tray.columns)

                x: tray.width / 2 + (index % tray.columns - inRow / 2) * (width + tray.gap) + tray.gap / 2
                y: tray.height / 2 + (row - tray.rows / 2) * (height + tray.gap) + tray.gap / 2
                width: tray.dieSize
                height: width
                plugin: root.plugin
                sides: root.sides
                value: root.values[index] || 1
                order: index
                onRollingChanged: if (index === root.count - 1) root.rolling = rolling
            }
        }
    }

    Item {
        id: controls

        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: plugin.s(12)
        height: plugin.s(36)

        Rectangle {
            id: stepperBox

            anchors.left: parent.left
            width: stepper.width
            height: parent.height
            radius: plugin.theme.borderRadius
            color: plugin.theme.surface0

            Row {
                id: stepper

                height: parent.height

                PluginIconButton {
                    size: controls.height
                    icon: "󰍴"
                    enabled: root.count > 1 && !root.rolling
                    opacity: enabled ? 1 : 0.4
                    onClicked: root.resize(-1)
                }

                PluginText {
                    width: plugin.s(20)
                    height: parent.height
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: root.count
                    font.pixelSize: plugin.s(16)
                    font.bold: true
                }

                PluginIconButton {
                    size: controls.height
                    icon: "󰐕"
                    enabled: root.count < root.maxCount && !root.rolling
                    opacity: enabled ? 1 : 0.4
                    onClicked: root.resize(1)
                }
            }
        }

        PluginText {
            anchors.left: stepperBox.right
            anchors.right: rollButton.left
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignHCenter
            text: root.rolling ? "…" : root.total
            font.pixelSize: plugin.s(20)
            font.bold: true
        }

        PluginButton {
            id: rollButton

            anchors.right: parent.right
            height: parent.height
            horizontalPadding: plugin.s(18)
            textFontSize: plugin.s(14)
            text: plugin.t("roll", "Roll")
            accentColor: plugin.theme.mauve
            textColor: plugin.theme.crust
            onClicked: root.roll()
        }
    }
}
