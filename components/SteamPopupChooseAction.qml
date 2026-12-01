import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Popup {
    id: popup

    // то, что задаётся снаружи
    property real scaleFactor: 1.0
    property string showcase: ""   // "artwork" или "workshop"

    // сигнал вместо прямого вызова контроллера: компонент не знает про Steam_contrlr
    signal actionSelected(string action, string showcase)

    function openFor(type) {
        showcase = type
        open()
    }

    function choose(action) {
        actionSelected(action, showcase)
    }

    // палитра (общая с главным экраном): один оттенок, меняется только яркость
    readonly property color deepColor: "#000333"   // 10% — фон
    readonly property color neonColor: "#000DFF"   // 50% — рамка

    width: 700 * scaleFactor
    height: Math.max(240 * scaleFactor, content.implicitHeight + 2 * padding)
    padding: 36 * scaleFactor

    modal: true
    focus: true
    anchors.centerIn: parent
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    background: Rectangle {
        color: popup.deepColor
        border.color: popup.neonColor
        border.width: 5 * popup.scaleFactor
    }

    contentItem: ColumnLayout {
        id: content
        spacing: 32 * popup.scaleFactor

        // кнопки
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Item { Layout.fillWidth: true }

            NyafButton {
                text: "UPLOAD"
                scaleFactor: popup.scaleFactor
                Layout.alignment: Qt.AlignCenter
                changable_width: 260 * popup.scaleFactor

                hoverColor: "black"
                baseColor: "white"
                borderColor: "white"
                buttonGlow: 1

                onClicked: popup.choose("upload")
            }

            Item { Layout.fillWidth: true }

            NyafButton {
                text: "CREATE"
                scaleFactor: popup.scaleFactor
                Layout.alignment: Qt.AlignCenter
                changable_width: 260 * popup.scaleFactor

                hoverColor: "black"
                baseColor: "white"
                borderColor: "white"
                buttonGlow: 1

                onClicked: popup.choose("create")
            }

            Item { Layout.fillWidth: true }
        }
    }
}