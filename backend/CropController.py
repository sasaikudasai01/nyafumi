from PySide6.QtCore import QObject, Property, Signal, Slot, QUrl
from config import cfg
from backend.Steam import stm
import subprocess
from pathlib import Path

# Workshop showcase - Horizontal slices, default 5 parts x 150px, 1 row
# $J('#ConsumerAppID').val(480),$J('[name=file_type]').val(0),$J('[name=visibility]').val(0);

# Featured Artwork
# Artwork Showcase  - Fixed two-part split (506px + 100px from 606px)
# $J('#image_width').val(1000).attr('id',''),$J('#image_height').val(1).attr('id','');

class UIState_crop(QObject):
    widthChanged = Signal()
    heightChanged = Signal()
    imageChanged = Signal()
    xChanged = Signal()
    yChanged = Signal()
    rowsChanged = Signal()
    upload_button_visibleChanged = Signal()

    def __init__(self, image):
        super().__init__()

        self.image = image

        # отслеживание изменения картинки
        image.imageChanged.connect(self.update_info)

        self._width = 0
        self._height = 0

        self._x_coord = 0
        self._y_coord = 0

        # steam
        self._rows = 3

        # visible upload button
        self._upload_button_visible = False

        # images for uoload
        self.images = []
    
    @Slot()
    def update_info(self):
        self._width = 300
        self._height = 300

        self._x_coord = 0
        self._y_coord = 0

        self.widthChanged.emit()
        self.heightChanged.emit()
        self.xChanged.emit()
        self.yChanged.emit()
    


    # получить ширину
    def getWidth(self):
        return self._width

    # изменить ширину
    # value это int из width = Property(int, ...)
    def setWidth(self, value):
        self._width = value
        self.widthChanged.emit()



    # получить высоту
    def getHeight(self):
        return self._height

    # изменить высоту
    def setHeight(self, value):
        self._height = value
        self.heightChanged.emit()
    


    def setXCoord(self, coord):
        self._x_coord = coord
        self.xChanged.emit()

    def getXCoord(self):
        return self._x_coord



    def setYCoord(self, coord):
        self._y_coord = coord
        self.yChanged.emit()

    def getYCoord(self):
        return self._y_coord



    def setRows(self, num):
        # ограничение до цифр от 1 до 3
        if num in [1, 2, 3]:
            self._rows = num
            self.rowsChanged.emit()
        else:
            self._rows = 3
            self.rowsChanged.emit()
    
    def getRows(self):
        # protection against repeated openings
        # hide upload to steam button
        self._upload_button_visible = False
        self.upload_button_visibleChanged.emit()

        return self._rows



    def getVisible(self):
        return self._upload_button_visible

    width = Property(int, getWidth, setWidth, notify=widthChanged)
    height = Property(int, getHeight, setHeight, notify=heightChanged)
    x_coord = Property(int, getXCoord, setXCoord, notify=xChanged)
    y_coord = Property(int, getYCoord, setYCoord, notify=yChanged)
    rows = Property(int, getRows, setRows, notify=rowsChanged)
    upload_button_visible = Property(bool, getVisible, notify=upload_button_visibleChanged)

    @Slot()
    def change_visibility(self):
        self._upload_button_visible = False

    @Slot(int, int, int, int, QUrl)
    def crop(self, crop_width, crop_height, x, y, save_path):
        file_original_format = self.image.img_path.suffix

        # из url в локальный файл
        local_path = Path(QUrl(save_path).toLocalFile())

        subprocess.run([cfg.ffmpeg_path, "-i", self.image.img_path, "-vf", f"crop={crop_width}:{crop_height}:{x}:{y}", "-y", f'{local_path}{file_original_format}'])

    @Slot(QUrl)
    def crop_steam(self, save_path):
        # clear images list
        self.images = []

        max_counter = {1: 5, 2: 10, 3: 15} # количество кусков изображения зависит от количества rows

        local_path = Path(QUrl(save_path).toLocalFile())

        img = self.image.img_path

        # стим принимает только jpg, автоматический конверт
        # исключение гифки
        frmts = {".gif": "gif"}
        frmt = frmts.get(img.suffix.lower(),  "jpg")

        for i in range(max_counter[self._rows]):
            # размеры кусков которые строят всю картинку
            part_width = self.image.original_width / 5
            part_height = self.image.original_height / self._rows

            row = i // 5
            col = i % 5

            x = col * part_width
            y = row * part_height

            img_path = local_path / f"{img.stem} steam {i + 1}.{frmt}"
            self.images.append(img_path)

            subprocess.run(
                [cfg.ffmpeg_path, "-i", img, "-vf", f"crop={part_width}:{part_height}:{x}:{y}", "-y", img_path],
                stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL # очистить весь вывод ffmpeg
            )

            # редактирование байтов
            data = bytearray(Path(img_path).read_bytes())
            data[-1] = 0x21 # замена последнего байта. это нужно чтобы стим нормально скушал картинку
            Path(img_path).write_bytes(data)

        self._upload_button_visible = True
        self.upload_button_visibleChanged.emit()
        print("images are created in:", local_path)

        stm.imgs = self.images
        stm.imgs.reverse()

    @Slot(QUrl)
    def crop_steamArtwork(self, save_path):
        # clear images list
        self.images = []

        local_path = Path(QUrl(save_path).toLocalFile())

        img = self.image.img_path

        # стим принимает только jpg, автоматический конверт
        # исключение гифки
        frmt = ".gif" if img.suffix.lower() == ".gif" else ".jpg"

        name = {0: "l", 1: "r"}
        proportion = {0: 83.5, 1: 16.5}

        for i in range(2):
            img_path = local_path / f"{img.stem} steam {name[i]}.{frmt}"
            self.images.append(img_path)

            part_width = (proportion[i] * self.image.original_width) / 100
            crop = f"crop={part_width}:{self.image.original_height}:{(self.image.original_width - part_width) * i}"

            if frmt == "gif":
                # палитра строится по уже обрезанному кадру
                vf = f"{crop},split[a][b];[a]palettegen=stats_mode=diff[p];[b][p]paletteuse"
                extra = ["-loop", "0"]  # бесконечный цикл
            else:
                vf = crop
                extra = ["-q:v", "2", "-pix_fmt", "yuvj444p"]

            subprocess.run(
                [cfg.ffmpeg_path, "-i", img, "-vf", vf, *extra, "-y", img_path],
                stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL
            )

        self._upload_button_visible = True
        self.upload_button_visibleChanged.emit()
        print("images are created in:", local_path)
    
        stm.imgs = self.images
        stm.imgs.reverse()