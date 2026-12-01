import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs
import Qt5Compat.GraphicalEffects
import "components" as UI

Item {
    id: root

    property real scaleFactor: Math.min(width / 1920, height / 1080)

    readonly property color bgColor: "#000780" // 25%
    readonly property color deepColor: "#000333" // 10%
    readonly property color panelColor: "#80000333"   // #000333 на 50%
    readonly property color neonColor: "#000DFF" // 50%
    readonly property color neonGlow: "#AB000DFF"
    readonly property color textColor: "white"

    component ShowcaseCard: Item {
        id: card

        property real s: 1
        property string title: ""
        readonly property color fg: "white"
        default property alias icon: iconSlot.data
        signal clicked()

        // template of a template
        ColumnLayout {
            anchors.centerIn: parent
            spacing: 40 * card.s

            Item {
                id: iconSlot
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 200 * card.s
                Layout.preferredHeight: 220 * card.s

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: card.clicked()
                }
            }

            UI.NyafButton {
                Layout.alignment: Qt.AlignHCenter
                text: card.title
                scaleFactor: card.s
                changable_width: 350 * card.s

                hoverColor: "black"
                baseColor: "white"
                borderColor: "white"
                buttonGlow: 1

                onClicked: card.clicked()
            }
        }
    }

    // background
    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // большой декоративный NYAFUMI: лежит под верхней полосой и ничем не перекрывается
    Text {
        x: -74 * root.scaleFactor
        y: 240 * root.scaleFactor
        text: "NYAFUMI"
        color: "black"
        font.family: "Inter"
        font.pixelSize: 1010 * root.scaleFactor
        font.weight: Font.Black
        renderType: Text.NativeRendering
        wrapMode: Text.NoWrap
        z: 0
    }

    // ───────────── Основная раскладка: одна верхняя полоса ─────────────
    RowLayout {
        id: topBar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 33.5 * root.scaleFactor
        height: 425 * root.scaleFactor
        spacing: 32 * root.scaleFactor
        z: 1

        // drag & drop
        Rectangle {
            id: dropFrame
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: root.panelColor
            border.color: root.neonColor
            border.width: 5 * root.scaleFactor

            Text {
                id: dropLabel
                anchors.centerIn: parent
                text: "DRAG & DROP HERE"
                color: root.textColor
                font.family: "Inter"
                font.pixelSize: 40 * root.scaleFactor
                font.weight: Font.Black
                renderType: Text.NativeRendering
            }

            // неоновое свечение надписи
            DropShadow {
                anchors.fill: dropLabel
                source: dropLabel
                radius: 40 * root.scaleFactor
                samples: 50
                spread: 0
                color: root.neonColor
            }

            DropArea {
                anchors.fill: parent
                onDropped: function(drop) {
                    if (drop.urls.length > 0)
                        popup.show(drop.urls[0])
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: fileDialog.open()
            }
        }

        // Workshop Showcase
        ShowcaseCard {
            id: workshopCard
            Layout.fillHeight: true
            Layout.preferredWidth: 340 * root.scaleFactor
            s: root.scaleFactor
            title: "WORKSHOP"
            onClicked: popupChooseAction.openFor("workshop")

            Item {
                id: grid
                readonly property real line: 5 * root.scaleFactor
                width: 140 * root.scaleFactor
                height: 220 * root.scaleFactor
                anchors.centerIn: parent

                Rectangle {
                    anchors.fill: parent
                    color: "transparent"
                    border.color: workshopCard.fg
                    border.width: grid.line
                }
                Repeater {
                    model: 4   // вертикальные разделители
                    Rectangle {
                        x: (index + 1) * grid.width / 5 - grid.line / 2
                        width: grid.line
                        height: grid.height
                        color: workshopCard.fg
                    }
                }
                Repeater {
                    model: 2   // горизонтальные разделители
                    Rectangle {
                        y: (index + 1) * grid.height / 3 - grid.line / 2
                        width: grid.width
                        height: grid.line
                        color: workshopCard.fg
                    }
                }
            }
        }

        // Artwork Showcase
        ShowcaseCard {
            id: artworkCard
            Layout.fillHeight: true
            Layout.preferredWidth: 340 * root.scaleFactor
            s: root.scaleFactor
            title: "ARTWORK"
            onClicked: popupChooseAction.openFor("artwork")

            Item {
                id: book
                readonly property real line: 5 * root.scaleFactor
                width: 162 * root.scaleFactor
                height: 220 * root.scaleFactor
                anchors.centerIn: parent

                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: 140 * root.scaleFactor
                    color: "transparent"
                    border.color: artworkCard.fg
                    border.width: book.line
                }
                Rectangle {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: 22 * root.scaleFactor + book.line
                    color: "transparent"
                    border.color: artworkCard.fg
                    border.width: book.line
                }
            }
        }
    }

    Popup {
        id: popup
        width: 400 * root.scaleFactor
        height: 400 * root.scaleFactor
        modal: true
        focus: true
        anchors.centerIn: parent
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        property url imageUrl

        function show(url) {
            imageUrl = url
            open()
        }

        background: Rectangle {
            color: root.deepColor
            border.color: root.neonColor
            border.width: 5 * root.scaleFactor
        }

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 10

            UI.NyafButton {
                text: "RESIZE"
                scaleFactor: root.scaleFactor
                Layout.alignment: Qt.AlignCenter
                changable_width: 300 * root.scaleFactor
                hoverColor: "black"
                baseColor: "white"
                borderColor: "white"
                buttonGlow: 1
                onClicked: setView.set_new_view("resize.qml", popup.imageUrl)
            }

            UI.NyafButton {
                text: "CROP"
                scaleFactor: root.scaleFactor
                Layout.alignment: Qt.AlignCenter
                changable_width: 300 * root.scaleFactor
                hoverColor: "black"
                baseColor: "white"
                borderColor: "white"
                buttonGlow: 1
                onClicked: setView.set_new_view("crop.qml", popup.imageUrl)
            }

            UI.NyafButton {
                text: "FORMAT"
                scaleFactor: root.scaleFactor
                Layout.alignment: Qt.AlignCenter
                changable_width: 300 * root.scaleFactor
                hoverColor: "black"
                baseColor: "white"
                borderColor: "white"
                buttonGlow: 1
                onClicked: setView.set_new_view("ChangeFormat.qml", popup.imageUrl)
            }
        }
    }

    UI.SteamPopup {
        id: steampopup
        scaleFactor: root.scaleFactor
        message: Steam_contrlr.popup_text

        onBrowserSelected: function(browser, showcase) {
            Steam_contrlr.upload_showcase(browser, showcase)
        }
    }

    UI.SteamPopupChooseAction {
        id: popupChooseAction
        scaleFactor: root.scaleFactor

        onActionSelected: function(action, showcase) {
            popupChooseAction.close()
            if (action === "upload") {
                if (showcase === "workshop")
                    fileDialogSteam.open()
                else
                    artworkfileDialogSteam.open()
            } else if (action === "create") {
                if (showcase === "workshop")
                    workshopCreateDialog.open()
                else
                    artworkCreateDialog.open()
            }
        }
    }

    FileDialog {
        id: fileDialog
        title: "Select image"
        nameFilters: ["Images (*.png *.jpg *.jpeg *.webp *.gif)"]
        fileMode: FileDialog.OpenFile
        onAccepted: popup.show(selectedFile)
    }

    FileDialog {
        id: fileDialogSteam
        title: "Workshop Showcase"
        nameFilters: ["Images (*.jpg *.gif)"]
        fileMode: FileDialog.OpenFiles

        onAccepted: {
            Steam_contrlr.set_images(selectedFiles)
            steampopup.openFor("workshop")
        }
    }

    FileDialog {
        id: artworkfileDialogSteam
        title: "Artwork Showcase"
        nameFilters: ["Images (*.jpg *.gif)"]
        fileMode: FileDialog.OpenFiles

        onAccepted: {
            Steam_contrlr.set_images(selectedFiles)
            steampopup.openFor("artwork")
        }
    }

    // CREATE: выбор картинки для создания artwork
    FileDialog {
        id: artworkCreateDialog
        title: "Select image"
        nameFilters: ["Images (*.png *.jpg *.jpeg *.webp *.gif)"]
        fileMode: FileDialog.OpenFile

        onAccepted: setView.set_new_view("ArtworkShowcase.qml", selectedFile)
    }

    // CREATE: выбор картинки для создания workshop
    FileDialog {
        id: workshopCreateDialog
        title: "Select image"
        nameFilters: ["Images (*.png *.jpg *.jpeg *.webp *.gif)"]
        fileMode: FileDialog.OpenFile

        onAccepted: setView.set_new_view("SteamWorkshopShowcase.qml", selectedFile)
    }
}