"""Draw the original Dots and Boxes icon as a multi-size Windows .ico file.

Run with Python/PySide6 from the repository root. Small sizes use fewer, bolder
shapes so the icon stays readable in the taskbar and title bar.
"""
from pathlib import Path
import struct

from PySide6.QtCore import QBuffer, QByteArray, QIODevice, QPointF, QRectF, Qt
from PySide6.QtGui import QColor, QImage, QPainter, QPen

SIZES = (16, 20, 24, 32, 40, 48, 64, 128, 256)
PAPER, EDGE, INK = "#FFF9EC", "#D7CCB7", "#233D3A"
BLUE, CORAL, FILL = "#2F86B7", "#E0694F", "#C9E2EE"


def draw(size):
    """Return one frame: a sheet of paper with a box claimed in two colors."""
    image = QImage(size, size, QImage.Format.Format_ARGB32)
    image.fill(Qt.GlobalColor.transparent)
    small = size < 40
    painter = QPainter(image)
    painter.setRenderHint(QPainter.RenderHint.Antialiasing)
    painter.scale(size / 256, size / 256)
    painter.setPen(Qt.PenStyle.NoPen)
    if not small:
        painter.setBrush(QColor(35, 61, 58, 60))
        painter.drawRoundedRect(QRectF(14, 20, 228, 228), 48, 48)
    painter.setBrush(QColor(PAPER))
    painter.setPen(QPen(QColor(INK if small else EDGE), 12 if small else 5))
    painter.drawRoundedRect(QRectF(8, 8, 240, 240) if small else QRectF(14, 10, 228, 228),
                            44 if small else 48, 44 if small else 48)
    low, high = (70, 186) if small else (68, 188)
    top, bottom = (70, 186) if small else (64, 184)
    painter.fillRect(QRectF(low, top, high - low, bottom - top), QColor(FILL))
    width = 28 if small else 20
    corners = [QPointF(low, top), QPointF(high, top), QPointF(high, bottom), QPointF(low, bottom)]
    for index, color in enumerate((BLUE, CORAL, BLUE, CORAL)):
        painter.setPen(QPen(QColor(color), width, Qt.PenStyle.SolidLine, Qt.PenCapStyle.FlatCap))
        painter.drawLine(corners[index], corners[(index + 1) % 4])
    painter.setPen(Qt.PenStyle.NoPen)
    painter.setBrush(QColor(INK))
    radius = 27 if small else 21
    for corner in corners:
        painter.drawEllipse(corner, radius, radius)
    painter.end()
    return image


def png(image):
    data = QByteArray()
    buffer = QBuffer(data)
    buffer.open(QIODevice.OpenModeFlag.WriteOnly)
    image.save(buffer, "PNG")
    return bytes(data)


def generate(path):
    frames = [(size, png(draw(size))) for size in SIZES]
    offset = 6 + 16 * len(frames)
    header = struct.pack("<HHH", 0, 1, len(frames))
    for size, data in frames:
        header += struct.pack("<BBBBHHII", size % 256, size % 256, 0, 0, 1, 32, len(data), offset)
        offset += len(data)
    path.write_bytes(header + b"".join(data for _, data in frames))


if __name__ == "__main__":
    generate(Path(__file__).resolve().parents[1] / "assets" / "icon.ico")
