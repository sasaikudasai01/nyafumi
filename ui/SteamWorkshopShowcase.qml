import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs
import "../components" as UI

Item {
    id: root

    property real scaleFactor: Math.min(width / 1920, height / 1080)

    Rectangle {
        anchors.fill: parent
        color: "#000780"
    }

    // background BIG text
    Text {
        text: "CROP"

        renderType: Text.NativeRendering

        // это нужно прописать чтобы центрирование работало
        height: parent.height

        color: "black"

        font.pixelSize: 1200 * root.scaleFactor
        font.family: "Inter"
        font.weight: Font.Black

        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter

        anchors.verticalCenter: parent.verticalCenter
        leftPadding: -37 * root.scaleFactor // без этого расстояние между текстом и левым краем больше
    }

    UI.SteamPopup {
        id: popup

        scaleFactor: root.scaleFactor
        message: Steam_contrlr.popup_text

        onBrowserSelected: function(browser, showcase) {
            Steam_contrlr.upload_showcase(browser, showcase)
        }
    }

    FolderDialog {
        id: saveDialog

        onAccepted: {
            uiStateCrop.crop_steam(selectedFolder)
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // ЛЕВАЯ ОБЛАСТЬ — ВСЕГДА КВАДРАТ
        Item {
            id: imageSide

            Layout.fillHeight: true
            Layout.fillWidth: false

            Layout.preferredWidth: Math.min(
                root.height,
                root.width * 0.5625
            )

            Layout.maximumWidth: Math.min(
                root.height,
                root.width * 0.5625
            )

            Layout.minimumWidth: 0

            // Область изображения
            Item {
                id: imageStage

                anchors.fill: parent

                Item {
                    id: imageFrame

                    anchors.centerIn: parent

                    property real sourceWidth: image.width > 0
                                            ? image.width
                                            : picture.implicitWidth

                    property real sourceHeight: image.height > 0
                                                ? image.height
                                                : picture.implicitHeight

                    // Масштабируем изображение относительно квадратной области
                    property real fitScale: {
                        if (sourceWidth <= 0 || sourceHeight <= 0)
                            return 0

                        return Math.min(
                            imageStage.width / sourceWidth,
                            imageStage.height / sourceHeight
                        )
                    }

                    width: sourceWidth * fitScale
                    height: sourceHeight * fitScale

                    // Изображение
                    Image {
                        id: picture

                        anchors.fill: parent

                        source: image.image
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        asynchronous: true
                    }

                    // Вертикальные 4
                    Repeater {
                        model: 4

                        Rectangle {
                            width: 5 * root.scaleFactor
                            height: parent.height
                            border.width: 3 * root.scaleFactor

                            x: (index + 1) * parent.width / 5

                            color: "#000780"
                            border.color: "#000780"
                        }
                    }

                    // Горизонтальные линии
                    Repeater {
                        model: uiStateCrop.rows - 1

                        Rectangle {
                            width: parent.width
                            height: 5 * root.scaleFactor
                            border.width: 3 * root.scaleFactor

                            y: (index + 1) * parent.height / uiStateCrop.rows

                            color: "#000780"
                            border.color: "#000780"
                        }
                    }
                }
            }
        }

        // ПРАВАЯ ОБЛАСТЬ
        Rectangle {
            id: rightPanel

            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumWidth: 0

            color: "#B3000000" // Чёрный с прозрачностью 70%

            ColumnLayout {
                anchors.fill: parent

                anchors.margins: parent.width * 0.055

                spacing: parent.height * 0.035

                // ПРЕСЕТЫ
                Repeater {
                    model: [
                        { label: "5x3", rowCount: 3 },
                        { label: "5x2", rowCount: 2 },
                        { label: "5x1", rowCount: 1 }
                    ]

                    delegate: Item {
                        id: preset

                        property int gridRows: modelData.rowCount

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.minimumHeight: 0

                        RowLayout {
                            anchors.fill: parent

                            spacing: parent.width * 0.12

                            // Иконка сетки
                            Item {
                                Layout.fillHeight: false
                                Layout.preferredWidth: 235 * root.scaleFactor
                                Layout.preferredHeight: 235 * root.scaleFactor

                                GridLayout {
                                    anchors.fill: parent

                                    columns: 5
                                    rows: preset.gridRows

                                    rowSpacing: 0
                                    columnSpacing: 0

                                    Repeater {
                                        model: 5 * preset.gridRows

                                        Rectangle {
                                            Layout.fillWidth: true
                                            Layout.fillHeight: true

                                            Layout.row: Math.floor(index / 5)
                                            Layout.column: index % 5

                                            color: "transparent"
                                            border.color: "white"
                                            border.width: 2 * root.scaleFactor
                                        }
                                    }
                                }
                            }

                            // Название пресета
                            Text {
                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                text: modelData.label

                                color: "white"

                                font.family: "Inter"
                                font.weight: Font.Black
                                font.pixelSize: 240 * root.scaleFactor
                                fontSizeMode: Text.Fit
                                minimumPixelSize: 12

                                verticalAlignment: Text.AlignVCenter
                            }
                        }

                        MouseArea {
                            anchors.fill: parent

                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                uiStateCrop.rows = modelData.rowCount
                            }
                        }
                    }
                }

                // КНОПКИ
                RowLayout {
                    Layout.fillWidth: true

                    // кнопка CROP
                    UI.NyafButton {
                        text: "CROP"
                        scaleFactor: root.scaleFactor
                        buttonGlow: 1

                        hoverColor: "black"
                        baseColor: "#000DFF"
                        glowColor: "#AB000DFF"
                        borderColor: "#000DFF"

                        onClicked: saveDialog.open()
                    }

                    Item { Layout.fillWidth: true } // заполнить пустым пространством

                    // кнопка UPLOAD
                    UI.NyafButton {
                        visible: uiStateCrop.upload_button_visible
                        text: "UPLOAD"
                        scaleFactor: root.scaleFactor
                        buttonGlow: 1

                        onClicked: popup.openFor("workshop")
                    }
                    
                    Item { Layout.fillWidth: true } // заполнить пустым пространством

                    // кнопка cancel
                    UI.NyafButton {
                        text: "CANCEL"
                        scaleFactor: root.scaleFactor
                        buttonGlow: 1

                        hoverColor: "black"
                        baseColor: "white"
                        borderColor: "white"

                        onClicked: {
                            setView.set_new_view("dragndrop.qml", "")
                            uiStateCrop.change_visibility()
                        }
                    }
                }
            }
        }
    }
}