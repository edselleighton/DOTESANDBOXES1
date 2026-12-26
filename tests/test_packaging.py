"""Keep the icon and the Windows installer files consistent."""
import os
from pathlib import Path
import re
import struct
import unittest

os.environ.setdefault('QT_QPA_PLATFORM', 'offscreen')

from PySide6.QtGui import QIcon
from PySide6.QtWidgets import QApplication

from utils.assets import asset_path

ROOT = Path(__file__).resolve().parents[1]


class PackagingTests(unittest.TestCase):
    def test_icon_loads_and_covers_the_sizes_windows_uses(self):
        QApplication.instance() or QApplication([])
        self.assertFalse(QIcon(asset_path('icon.ico')).isNull())
        data = Path(asset_path('icon.ico')).read_bytes()
        reserved, kind, count = struct.unpack_from('<HHH', data)
        self.assertEqual((reserved, kind), (0, 1))
        sizes = {data[6 + 16 * index] or 256 for index in range(count)}
        self.assertLessEqual({16, 24, 32, 48, 256}, sizes)

    def test_installer_and_executable_share_one_version(self):
        script = (ROOT / 'installer/DotsAndBoxes.iss').read_text(encoding='utf-8')
        info = (ROOT / 'installer/version_info.txt').read_text(encoding='utf-8')
        version = re.search(r'#define AppVersion "([\d.]+)"', script).group(1)
        self.assertEqual(set(re.findall(r"'(?:File|Product)Version', '([\d.]+)'", info)), {version})
        numbers = ', '.join(version.split('.')) + ', 0'
        self.assertEqual(info.count(f'({numbers})'), 2)
        self.assertIn(f'DotsAndBoxes-Setup-{version}.exe', (ROOT / 'README.md').read_text(encoding='utf-8'))


if __name__ == '__main__':
    unittest.main()
