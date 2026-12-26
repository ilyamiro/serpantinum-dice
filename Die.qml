import QtQuick
import QtQuick.Shapes
import qs.sdk

Item {
    id: root

    required property var plugin
    property int sides: 6
    property int value: 1
    property int order: 0

    readonly property bool rolling: spin.running
    readonly property int step: Math.floor(progress * 9)
    readonly property bool tumbling: step > 0 && step < 8
    readonly property int face: tumbling ? 1 + (step * 7 + order * 5 + value) % sides : (step === 0 ? previous : value)
    readonly property bool best: sides === 20 && face === 20 && !tumbling
    readonly property bool worst: sides === 20 && face === 1 && !tumbling
    readonly property color body: best ? plugin.theme.green : (worst ? plugin.theme.red : plugin.theme.mauve)
    readonly property color ink: plugin.theme.crust

    property real progress: 1
    property int previous: 1

    readonly property var outlines: ({
        4: "M 50 10 L 94 86 L 6 86 Z",
        8: "M 50 6 L 90 50 L 50 94 L 10 50 Z",
        10: "M 50 6 L 92 58 L 50 94 L 8 58 Z",
        12: "M 50 7 L 94 39 L 77 91 L 23 91 L 6 39 Z",
        20: "M 50 5 L 89 27 L 89 73 L 50 95 L 11 73 L 11 27 Z"
    })
    readonly property var pips: ({
        1: [4],
        2: [2, 6],
        3: [2, 4, 6],
        4: [0, 2, 6, 8],
        5: [0, 2, 4, 6, 8],
        6: [0, 2, 3, 5, 6, 8]
    })

    function roll() {
        previous = face;
        spin.restart();
    }

    SequentialAnimation {
        id: spin

        PropertyAction { target: root; property: "progress"; value: 0 }
        PauseAnimation { duration: root.order * 60 }
        NumberAnimation {
            target: root
            property: "progress"
            to: 1
            duration: 650
            easing.type: Easing.OutCubic
        }
    }

    Item {
        width: 100
        height: 100
        anchors.centerIn: parent
        scale: Math.min(root.width, root.height) / 100 * (1 - 0.3 * Math.sin(Math.PI * root.progress))
        rotation: (root.order % 2 ? -360 : 360) * (1 - root.progress)

        Rectangle {
            visible: root.sides === 6 || root.sides === 100
            anchors.fill: parent
            anchors.margins: 7
            radius: root.sides === 6 ? 20 : width / 2
            color: root.body
            antialiasing: true
        }

        Shape {
            visible: root.outlines[root.sides] !== undefined
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                fillColor: root.body
                strokeColor: root.body
                strokeWidth: 10
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: root.outlines[root.sides] || "" }
            }
        }

        Repeater {
            model: root.sides === 6 ? root.pips[root.face] : []

            Rectangle {
                required property int modelData

                x: 27 + (modelData % 3) * 23 - width / 2
                y: 27 + Math.floor(modelData / 3) * 23 - height / 2
                width: 16
                height: 16
                radius: 8
                color: root.ink
                antialiasing: true
            }
        }

        PluginText {
            visible: root.sides !== 6
            anchors.centerIn: parent
            anchors.verticalCenterOffset: root.sides === 4 ? 12 : 0
            text: root.face
            font.pixelSize: root.sides === 4 || root.face > 99 ? 32 : 40
            font.bold: true
            color: root.ink
        }
    }
}
