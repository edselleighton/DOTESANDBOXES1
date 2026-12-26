# -*- mode: python ; coding: utf-8 -*-
import os
import sys


a = Analysis(
    ['main.py'],
    pathex=[],
    binaries=[],
    # Python's own license file also covers the OpenSSL, Tcl/Tk and libffi it includes.
    datas=[('assets', 'assets'), (os.path.join(sys.base_prefix, 'LICENSE.txt'), 'licenses/python')],
    hiddenimports=[],
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=[],
    noarchive=False,
    optimize=0,
)

# The game draws with Qt Widgets only. PyInstaller also collects these Qt parts,
# which it never uses; Qt Virtual Keyboard is GPL, so it must not be shipped.
UNUSED = ('virtualkeyboard', 'qt6qml', 'qt6quick', 'qt6pdf', 'qpdf', 'opengl32sw')
a.binaries = [item for item in a.binaries
              if not any(name in item[0].lower() for name in UNUSED)]

pyz = PYZ(a.pure)

exe = EXE(
    pyz,
    a.scripts,
    [],
    exclude_binaries=True,
    name='DotsAndBoxes',
    debug=False,
    bootloader_ignore_signals=False,
    strip=False,
    upx=False,
    console=False,
    disable_windowed_traceback=False,
    argv_emulation=False,
    target_arch=None,
    codesign_identity=None,
    entitlements_file=None,
    icon='assets/icon.ico',
    version='installer/version_info.txt',
)

# A folder build starts faster than a single file, which unpacks on every launch.
coll = COLLECT(
    exe,
    a.binaries,
    a.datas,
    strip=False,
    upx=False,
    name='DotsAndBoxes',
)
