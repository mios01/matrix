# Matrix — Glasshouse screen saver

A fan-made **Matrix digital rain** screen saver for Glasshouse on LG webOS
TVs, written in pure QML. The rain is a 3D field: columns sit at different
depths, scale in perspective, and zoom toward the viewer.

This repository is a fork of [Rezmason/matrix](https://github.com/Rezmason/matrix),
Rezmason's web-based green code rain. The upstream WebGL project remains in the
repository for provenance — see [README-upstream.md](README-upstream.md) and
the upstream [LICENSE](LICENSE). The Glasshouse saver is the original QML at
the repository root, not a copy of the upstream renderer.

![Matrix digital rain](preview.png)

*Classic green, 3D perspective, 1920×1080.*

## Support

If Matrix makes your TV happier, you can
[buy me a coffee](https://buymeacoffee.com/mickestare). ☕

## Options

Glasshouse offers one dropdown, so palette, speed and density are presets.
The default is **Classic green**.

| Preset | Palette | Speed | Density |
| :--- | :--- | :--- | :--- |
| Classic green | Green | ×1.00 | 0.72 |
| Green, slow | Green | ×0.65 | 0.72 |
| Green, fast | Green | ×1.45 | 0.72 |
| Green, dense | Green | ×1.00 | 0.90 |
| Green, sparse | Green | ×1.00 | 0.45 |
| Amber | Amber | ×1.00 | 0.72 |
| Blue | Blue | ×1.00 | 0.72 |

The values are ordinary choice strings:

```text
palette=green&speed=1&density=0.72
```

## Install on a TV

Copy these files to `/var/lib/tvweb/screensavers/matrix/`, then pick **Matrix**
under **Screensaver** and press **Start screen saver**:

```sh
ssh root@<tv-ip> 'mkdir -p /var/lib/tvweb/screensavers/matrix'
scp saver.json main.qml Scene.qml RainColumn.qml LICENSE LICENSE-GLASSHOUSE \
  root@<tv-ip>:/var/lib/tvweb/screensavers/matrix/
```

Or install the release zip through **Screensaver → Community screen savers →
Install from a GitHub link or .zip URL**.

The saver uses `QtQuick 2.4` and `Eos.Window 0.1`, asks only for `level` and
`choice`, and uses no network, sound, images or TV services.

## Screen size

Glasshouse gives QML screen savers a **1920×1080 window**, even on a 4K panel.
The rain grid is derived from that window size and scales with height, so the
composition stays the same from 720p through 4K.

For previewing at another size, give the renderer explicit dimensions:

```sh
python3 tools/render_preview.py --width 1920 --height 1080 --no-hud
python3 tools/render_preview.py --width 3840 --height 2160 --no-hud
```

The preview HUD also shows the current resolution, column count and 3D depth.

## 3D depth

Columns live at different depths in a perspective field. Farther columns are
smaller and dimmer; nearer columns are larger and brighter. New drops emerge
near the vanishing point and zoom outward as they approach, while still falling
as vertical trails.

The default fall baseline is **135 px/s at depth 1**, 50% faster than the
1.0.0 rain. The `speed` presets multiply both the fall and the forward zoom.

## OLED care

- **Every 120 seconds** every column is shifted to a new horizontal position
  and glides there over 1.8 seconds, so no fixed line stays lit.
- The 3D zoom continuously sweeps columns across the panel between shifts.
- Density stays below 1.0, leaving dark gaps between columns.
- At `level 0` (65% brightness and below) the whole rain is dimmed to 55%.
- The background is true black; glyphs are small and continuously mutating.
- Column depths, lengths, speeds and offsets are random on every start.
- One 30 fps timer drives the rain.

## Preview on a computer

Open the harness with Qt 5's `qmlscene` or Qt 6's `pyside6-qml`:

```sh
qmlscene preview/PreviewWindow.qml
# or
pip install PySide6-Essentials
pyside6-qml preview/PreviewWindow.qml
```

Preview controls:

- Left/Right: density
- Up/Down: speed
- `P`: cycle green / amber / blue
- `L`: bright / dim
- `S`: shift every column to a new horizontal position immediately

Render a still without a display:

```sh
python3 tools/render_preview.py --width 1920 --height 1080 --no-hud --out preview.png
python3 tools/render_preview.py --width 3840 --height 2160 --no-hud --out /tmp/matrix-4k.png
```

## Parameters

The manifest presets are the easiest customization. The QML also exposes:

- `Scene.shuffleInterval` — horizontal shift interval, default `120000` ms
- `Scene.nearDepth` / `farDepth` — perspective depth range
- `Scene.fallSpeed` / `forwardSpeed` — fall and zoom-toward-viewer speed
- `Scene.cellWidth` / `cellHeight` — glyph grid, scaled from height
- `Scene.density` — number of columns
- `RainColumn.trailLength` — 10–24 glyphs per column
- `Scene.palettes` — head, trail and glow colours

## Status

Local Qt previews of the 3D field have been checked at 1920×1080 and
3840×2160. A TV test on the LG OLED65B6ELC (2026 B6E, webOS 26) is pending.

The community-catalog entry is prepared in [CATALOG.md](CATALOG.md) and
`catalog-entry.json`, but **has not been submitted** to
`rorygallagher2024/glasshouse-catalog`.

## Credits

- [Rezmason/matrix](https://github.com/Rezmason/matrix) — main inspiration and
  fork; MIT, Copyright © 2018 Rezmason.
- [jcubic/cmatrix](https://github.com/jcubic/cmatrix) — backup inspiration.
- [mattrogers587-source/matrix-rain-screensaver](https://github.com/mattrogers587-source/matrix-rain-screensaver)
  — backup inspiration.
- *The Matrix* (1999), the Wachowskis and Warner Bros. — the original visual
  language this fan homage celebrates.

The Matrix is a trademark of Warner Bros. Entertainment Inc. This project is
unaffiliated and includes no film assets.

See [CREDITS.md](CREDITS.md) for the full attribution and upstream terms.

## License

The Glasshouse QML added here is MIT © 2026 Matrix screen saver contributors;
see [LICENSE-GLASSHOUSE](LICENSE-GLASSHOUSE). The upstream Rezmason/matrix code
and assets remain under the upstream MIT [LICENSE](LICENSE).

## Files

| File | Purpose |
| :--- | :--- |
| `saver.json` | Manifest, presets, author, license |
| `main.qml` | The TV's screen saver `WebOSWindow` |
| `Scene.qml` | 3D field, palette, depth, shuffle, 30 fps timer |
| `RainColumn.qml` | Depth-scaled falling glyph column and trail |
| `preview/` | Development harness |
| `tools/render_preview.py` | Offscreen PNG renderer |
| `preview.png` | Catalog-style preview |
| `README-upstream.md` | Preserved upstream documentation |
| `CREDITS.md` | Attribution |
| `LICENSE` | Upstream MIT license |
| `LICENSE-GLASSHOUSE` | MIT license for this QML |
| `CATALOG.md` | Prepared, unsubmitted catalog notes |
| `catalog-entry.json` | Prepared registry entry |
