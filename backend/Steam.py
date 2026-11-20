from PySide6.QtCore import QObject, Property, Signal, Slot, QUrl
from playwright.sync_api import sync_playwright, TimeoutError as PWTimeout
from config import cfg
import threading
from pathlib import Path

browsers = {"edge": "msedge", "chrome": "chrome"}

class Steam_contrlr(QObject):
    popuptextChanged = Signal()

    def __init__(self):
        super().__init__()

        self.imgs = []

        for imag in self.imgs:
            print(imag)

        self.popup_text_str = "Upload via:"
        self.PROFILE = None

    @Slot("QVariantList")
    def set_images(self, urls):
        self.popup_text_str = "Upload via:"
        self.popuptextChanged.emit()
        self.imgs.clear()
        self.imgs = [Path(QUrl(u).toLocalFile()) for u in urls]
        self.imgs.reverse()

    def ctx_create(self, p, browser, headless):
        ctx = p.chromium.launch_persistent_context(
            user_data_dir = self.PROFILE,
            channel = browsers[browser],    # выбор браузера. edge: msedge
            headless = headless,            # headless=False: окно видно
            viewport = None,
            locale="en-EN",
        )
        return ctx

    # check whether an element exists
    def is_there_element(self, locator, timeout_secs) -> bool:
        try:
            locator.wait_for(timeout=timeout_secs)
            return True
        except:
            return False

    @Slot(str)
    def login(self, browser):
        print("Log in...")
        with sync_playwright() as p:
            ctx = self.ctx_create(p, browser, False)
            page = ctx.pages[0] if ctx.pages else ctx.new_page()
            page.goto("https://steamcommunity.com/login/home/")
            self.is_there_element(page.get_by_role("link", name="Edit Profile"), 120_000)
            ctx.close()

    @Slot(str)
    def upload_workshop_showcase(self, browser):
        self.popup_text_str = "Checking authorization..."
        self.popuptextChanged.emit()
        threading.Thread(target=self._authorization_check, args=[browser], daemon=True).start()

    def _authorization_check(self, browser):
        print("Checking authorization...")
        # create a profile here because authorization verification must always be done first 
        self.PROFILE = (cfg.base_dir / f"steam_profile_{browsers[browser]}").resolve()
        logged_in = False
        if self.PROFILE.exists():
            with sync_playwright() as p:
                ctx = self.ctx_create(p, browser, True)

                try:
                    page = ctx.pages[0] if ctx.pages else ctx.new_page()
                    page.goto("https://steamcommunity.com/login/home/")
                    logged_in = self.is_there_element(page.get_by_role("link", name="Edit Profile"), 10_000)
                except PWTimeout:
                    pass
                finally:
                    ctx.close()

        if not logged_in:
            self.login(browser)
        
        self.popup_text_str = "Uploading..."
        self.popuptextChanged.emit()
        threading.Thread(target=self._upload, args=[browser], daemon=True).start()

    # the upload process runs in a separate thread so that nyafumi doesn't freeze
    def _upload(self, browser):
        print("Uploading...")
        with sync_playwright() as p:
            ctx = self.ctx_create(p, browser, True)

            page = ctx.pages[0] if ctx.pages else ctx.new_page()
            #page.set_default_timeout(10_000)

            msg = "Done!"

            for image in self.imgs:
                try:
                    page.goto("https://steamcommunity.com/sharedfiles/edititem/767/3/")
                    page.locator("#title").click()
                    page.locator("#title").fill("⠀⠀⠀⠀⠀⠀")
                    page.get_by_role("button", name="Choose File").set_input_files(image)
                    page.get_by_role("checkbox", name="I certify that I created this").check()
                    page.evaluate("$J('#ConsumerAppID').val(480),$J('[name=file_type]').val(0),$J('[name=visibility]').val(0);")
                    page.get_by_role("link", name="Save and Continue").click()

                    print(f"uploaded: {image}")

                    # wait for the item to load before loading the next one
                    #page.get_by_text("This item is awaiting analysis by our automated content check system. It will be temporarily hidden until we verify that it does not contain harmful content (e.g. links to websites that attempt to steal information).").wait_for()
                    page.get_by_text("Delete").wait_for()
                except Exception as e:
                    msg = "Check the console."
                    print(e)

            self.popup_text_str = msg
            self.popuptextChanged.emit()
            ctx.close()

    def getPopupText(self):
        return self.popup_text_str

    def setPopupText(self, text):
        self.popup_text_str = text
        self.popuptextChanged.emit()

    popup_text = Property(str, getPopupText, setPopupText, notify=popuptextChanged)

stm = Steam_contrlr()