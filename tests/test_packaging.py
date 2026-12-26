"""Keep the icon, Windows installer and Microsoft Store files consistent."""
import os
import json
from pathlib import Path
import re
import struct
import unittest
import xml.etree.ElementTree as ElementTree

os.environ.setdefault('QT_QPA_PLATFORM', 'offscreen')

from PySide6.QtGui import QIcon
from PySide6.QtWidgets import QApplication

from tools.generate_store_images import package_images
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

    def test_store_manifest_points_to_icons_and_an_app_that_get_built(self):
        QApplication.instance() or QApplication([])
        foundation = '{http://schemas.microsoft.com/appx/manifest/foundation/windows10}'
        uap = '{http://schemas.microsoft.com/appx/manifest/uap/windows10}'
        manifest = ElementTree.parse(ROOT / 'store/AppxManifest.xml').getroot()
        app = manifest.find(f'.//{foundation}Application')
        self.assertIn(f"name='{app.get('Executable').removesuffix('.exe')}'",
                      (ROOT / 'DotsAndBoxes.spec').read_text(encoding='utf-8'))
        visuals = app.find(f'{uap}VisualElements')
        images = package_images()
        for path, base in ((manifest.findtext(f'.//{foundation}Logo'), 50),
                           (visuals.get('Square150x150Logo'), 150),
                           (visuals.get('Square44x44Logo'), 44)):
            stem = path.removeprefix('Images\\').removesuffix('.png')
            for scale in (100, 200, 400):
                image = images[f'{stem}.scale-{scale}.png']
                self.assertEqual((image.width(), image.height()), (base * scale // 100,) * 2)

    def test_store_identity_lists_every_value_the_build_needs(self):
        identity = json.loads((ROOT / 'store/identity.json').read_text(encoding='utf-8'))
        self.assertEqual(set(identity), {'displayName', 'name', 'publisher', 'publisherDisplayName'})
        self.assertTrue(all(identity.values()))


if __name__ == '__main__':
    unittest.main()
