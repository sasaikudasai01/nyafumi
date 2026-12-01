import sys

from PySide6.QtGui import QFontDatabase
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtQuickControls2 import QQuickStyle

from backend.changes_controller import ChangesController
from backend.UIStateController import UIState_resize
from backend.ImageController import image
from backend.CropController import UIState_crop
from backend.FormatController import FormatChange

from view_changer import SetView

from config import cfg
from backend.Steam import stm



def main():
    QQuickStyle.setStyle("Fusion") # dark theme

    app = QGuiApplication(sys.argv)

    fonts_dir = cfg.base_dir / "fonts"

    for font_file in fonts_dir.glob("*.ttf"):
        font_id = QFontDatabase.addApplicationFont(str(font_file))

        if font_id == -1:
            print(f"Failed to load font: {font_file.name}")
        else:
            print(f"Loaded font: {font_file.name}")
            print("Family:", QFontDatabase.applicationFontFamilies(font_id))

    engine = QQmlApplicationEngine()

    controller = ChangesController(engine, UIState_resize)
    engine.rootContext().setContextProperty("changesController", controller)

    engine.rootContext().setContextProperty("cfg", cfg)

    engine.rootContext().setContextProperty("image", image)

    engine.rootContext().setContextProperty("Steam_contrlr", stm)

    set_view = SetView(engine, image)
    engine.rootContext().setContextProperty("setView", set_view)

    state = UIState_resize(image, set_view)
    engine.rootContext().setContextProperty("uiStateResize", state)

    crop_state = UIState_crop(image)
    engine.rootContext().setContextProperty("uiStateCrop", crop_state)

    format_sate = FormatChange(image)
    engine.rootContext().setContextProperty("formatState", format_sate)

    # main qml file
    engine.load(cfg.base_dir / "main.qml")

    if not engine.rootObjects():
        sys.exit(-1)

    sys.exit(app.exec())


if __name__ == "__main__":
    main()