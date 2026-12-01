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
            uiStateCrop.crop_steamArtwork(selectedFolder)
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // left side
        Item {
            id: imageSide

            Layout.fillWidth: true
            Layout.fillHeight: true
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

                    // Масштабируем изображение относительно области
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

                    // Разделительная линия
                    // правая часть 1/6 изображения
                    Rectangle {
                        width: 5 * root.scaleFactor
                        height: parent.height

                        x: parent.width * 5 / 6

                        color: "#000780"
                    }
                }
            }
        }

        // ПРАВАЯ ОБЛАСТЬ
        Rectangle {
            id: rightPanel

            Layout.fillWidth: false
            Layout.fillHeight: true

            Layout.preferredWidth: 320 * root.scaleFactor
            Layout.minimumWidth: 320 * root.scaleFactor
            Layout.maximumWidth: 320 * root.scaleFactor

            color: "#B3000000"

            // КНОПКИ
            ColumnLayout {
                anchors.centerIn: parent

                width: parent.width * 0.8

                spacing: 20 * root.scaleFactor

                // кнопка CROP
                UI.NyafButton {
                    Layout.fillWidth: true

                    text: "CROP"
                    scaleFactor: root.scaleFactor
                    buttonGlow: 1

                    hoverColor: "black"
                    baseColor: "#000DFF"
                    glowColor: "#AB000DFF"
                    borderColor: "#000DFF"

                    onClicked: saveDialog.open()
                }

                // кнопка UPLOAD
                UI.NyafButton {
                    visible: uiStateCrop.upload_button_visible
                    Layout.fillWidth: true

                    text: "UPLOAD"
                    scaleFactor: root.scaleFactor
                    buttonGlow: 1

                    onClicked: popup.openFor("artwork")
                }

                // кнопка CANCEL
                UI.NyafButton {
                    Layout.fillWidth: true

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