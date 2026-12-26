"""Draw the package icons and Store listing artwork from the game icon.

Run with Python/PySide6 from the repository root:
    python tools/generate_store_images.py package <folder>
    python tools/generate_store_images.py listing <folder>
"""
import os
from pathlib import Path
import sys

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from PySide6.QtCore import QPointF, QRectF, Qt
from PySide6.QtGui import QColor, QFont, QGuiApplication, QImage, QPainter, QPixmap

from tools.generate_icon import draw
from ui.paper_style import INK, load_heading_font
from utils.assets import asset_path

SCALES = (100, 200, 400)
TARGETS = (16, 20, 24, 30, 32, 36, 40, 44, 48, 60, 64, 72, 80, 96, 256)


def tile(size, fill):
    """The icon centred on a transparent square, covering `fill` of its width."""
    image = QImage(size, size, QImage.Format.Format_ARGB32)
    image.fill(Qt.GlobalColor.transparent)
    icon = draw(round(size * fill))
    painter = QPainter(image)
    offset = (size - icon.width()) // 2
    painter.drawImage(offset, offset, icon)
    painter.end()
    return image


def package_images():
    """Every icon the package manifest refers to, by file name."""
    images = {}
    for scale in SCALES:
        for name, base, fill in (("StoreLogo", 50, 1), ("Square44x44Logo", 44, 1),
                                 ("Square150x150Logo", 150, 0.66)):
            images[f"{name}.scale-{scale}.png"] = tile(base * scale // 100, fill)
    for size in TARGETS:
        # The unplated forms stop Windows putting a coloured plate behind the taskbar icon.
        for form in ("", "_altform-unplated", "_altform-lightunplated"):
            images[f"Square44x44Logo.targetsize-{size}{form}.png"] = draw(size)
    return images


def artwork(width, height):
    """The icon and title on the game's paper table, for the listing."""
    image = QImage(width, height, QImage.Format.Format_RGB32)
    painter = QPainter(image)
    painter.setRenderHints(QPainter.RenderHint.Antialiasing | QPainter.RenderHint.SmoothPixmapTransform)
    table = QPixmap(asset_path("paper-tabletop.png"))
    scale = max(width / table.width(), height / table.height())
    painter.save()
    painter.translate((width - table.width() * scale) / 2, (height - table.height() * scale) / 2)
    painter.scale(scale, scale)
    painter.drawPixmap(QPointF(0, 0), table)
    painter.restore()
    side = round(width * 0.56)
    top = round(height * 0.5 - side * 0.72)
    painter.drawImage((width - side) // 2, top, draw(side))
    font = QFont(load_heading_font())
    font.setPixelSize(round(width * 0.115))
    font.setWeight(QFont.Weight.DemiBold)
    painter.setFont(font)
    painter.setPen(QColor(INK))
    painter.drawText(QRectF(0, top + side * 1.06, width, width * 0.17),
                     Qt.AlignmentFlag.AlignCenter, "Dots and Boxes")
    painter.end()
    return image


def listing_images():
    return {"app-tile-300x300.png": tile(300, 1),
            "box-art-1080x1080.png": artwork(1080, 1080),
            "poster-art-1440x2160.png": artwork(1440, 2160)}


def main(arguments):
    kinds = {"package": package_images, "listing": listing_images}
    if len(arguments) != 2 or arguments[0] not in kinds:
        raise SystemExit(__doc__)
    app = QGuiApplication.instance() or QGuiApplication([])
    folder = Path(arguments[1])
    folder.mkdir(parents=True, exist_ok=True)
    for name, image in kinds[arguments[0]]().items():
        if not image.save(str(folder / name), "PNG"):
            raise SystemExit(f"Could not write {folder / name}")
    del app


if __name__ == "__main__":
    main(sys.argv[1:])
