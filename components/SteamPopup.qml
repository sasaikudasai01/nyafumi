import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Popup {
    id: popup

    // то, что задаётся снаружи
    property real scaleFactor: 1.0
    property string message: ""

    // сигнал вместо прямого вызова контроллера: компонент не знает про Steam_contrlr
    signal browserSelected(string browser)

    width: 650 * scaleFactor
    height: 200 * scaleFactor

    modal: true
    focus: true
    anchors.centerIn: parent
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    background: Rectangle {
        color: "black"
    }

    ColumnLayout {
        anchors.fill: parent

        Text {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            text: popup.message

            font.pixelSize: 50 * popup.scaleFactor
            font.family: "Inter"
            font.weight: Font.Black

            color: "white"
        }

        Item { Layout.fillWidth: true }

        // кнопки
        RowLayout {
            spacing: 10

            Item { Layout.fillWidth: true }

            NyafButton {
                text: "CHROME"
                scaleFactor: popup.scaleFactor
                Layout.alignment: Qt.AlignCenter
                changable_width: 260 * popup.scaleFactor

                hoverColor: "white"
                baseColor: "black"
                borderColor: "white"
                textGlow: 1

                onClicked: popup.browserSelected("chrome")
            }

            Item { Layout.fillWidth: true }

            NyafButton {
                text: "EDGE"
                scaleFactor: popup.scaleFactor
                Layout.alignment: Qt.AlignCenter
                changable_width: 260 * popup.scaleFactor

                hoverColor: "white"
                baseColor: "black"
                borderColor: "white"
                textGlow: 1

                onClicked: popup.browserSelected("edge")
            }

            Item { Layout.fillWidth: true }
        }
    }
}