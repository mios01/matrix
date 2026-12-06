#!/usr/bin/env python3
"""Render preview/Preview.qml to a PNG without a display.

Development only. Glasshouse always gives the QML screen saver a 1920x1080
window, even on a 4K panel; use --width/--height to preview a different
window size.

    pip install PySide6-Essentials
    python3 tools/render_preview.py --width 1920 --height 1080 --no-hud
    python3 tools/render_preview.py --width 3840 --height 2160 --no-hud
"""
import argparse
import os
import sys
from pathlib import Path

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")
os.environ.setdefault("QT_QUICK_BACKEND", "software")

from PySide6.QtCore import QTimer, QUrl  # noqa: E402
from PySide6.QtGui import QGuiApplication  # noqa: E402
from PySide6.QtQuick import QQuickView  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--width", type=int, default=1920)
    parser.add_argument("--height", type=int, default=1080)
    parser.add_argument("--choice", default="palette=green&speed=1&density=0.72")
    parser.add_argument("--level", type=int, choices=[0, 1], default=1,
                        help="1 bright, 0 dim (Glasshouse's level)")
    parser.add_argument("--no-hud", action="store_true", help="hide the preview overlay")
    parser.add_argument("--wait", type=int, default=1800, help="ms to render before grabbing")
    parser.add_argument("--out", default=str(ROOT / "preview.png"))
    args = parser.parse_args()

    app = QGuiApplication(sys.argv)
    view = QQuickView()
    view.setResizeMode(QQuickView.SizeRootObjectToView)
    view.setSource(QUrl.fromLocalFile(str(ROOT / "preview" / "Preview.qml")))
    if view.status() == QQuickView.Status.Error:
        for error in view.errors():
            print(error.toString(), file=sys.stderr)
        return 1

    root = view.rootObject()
    root.setProperty("choice", args.choice)
    root.setProperty("level", args.level)
    root.setProperty("showHud", not args.no_hud)
    view.resize(args.width, args.height)
    view.show()

    def grab():
        image = view.grabWindow()
        out = Path(args.out)
        out.parent.mkdir(parents=True, exist_ok=True)
        if image.save(str(out)):
            print("saved %s (%dx%d)" % (out, image.width(), image.height()))
        else:
            print("could not save %s" % out, file=sys.stderr)
        app.quit()

    QTimer.singleShot(args.wait, grab)
    return app.exec()


if __name__ == "__main__":
    sys.exit(main())
