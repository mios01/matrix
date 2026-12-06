# Community catalog preparation

**Status: prepared, not submitted.** Nothing in this file has been committed,
pushed, or opened as a pull request against
[`rorygallagher2024/glasshouse-catalog`](https://github.com/rorygallagher2024/glasshouse-catalog).

## Release

- **Version:** 1.1.0
- **Release:** https://github.com/mios01/matrix/releases/tag/v1.1.0
- **Asset:** `Matrix-1.1.0.zip`
- **SHA-256:** `613ee84ba1c14c0afb327e684aec34e71cc8c6b11770632f80226d8b142ee6a1`
- **Size:** 6,306 bytes
- **Preview:** https://raw.githubusercontent.com/mios01/matrix/v1.1.0/preview.png
- **3D perspective:** columns at different depths scale and zoom toward the viewer; fall baseline is 50% faster than 1.0.0

The release zip is deliberately minimal:

```text
saver.json
main.qml
Scene.qml
RainColumn.qml
LICENSE
LICENSE-GLASSHOUSE
```

`README.md`, `CREDITS.md`, `preview.png`, `preview/` and `tools/` are not in
the zip. The catalog's capability scan treats `https://` text in packaged
files as network access, so only the runtime files and licenses are shipped.

## Registry entry

This is the object prepared for `registry.json`, to be inserted after the
`music-highway` screensaver entry:

```json
{
  "kind": "screensaver",
  "id": "matrix",
  "repo": "mios01/matrix",
  "tag": "v1.1.0",
  "downloadUrl": "https://github.com/mios01/matrix/releases/download/v1.1.0/Matrix-1.1.0.zip",
  "sha256": "613ee84ba1c14c0afb327e684aec34e71cc8c6b11770632f80226d8b142ee6a1",
  "author": "Mikael Österlund",
  "license": "MIT",
  "version": "1.1.0",
  "name": {
    "en": "Matrix"
  },
  "description": {
    "en": "Green digital rain in 3D perspective: columns of katakana and code zoom toward the viewer. A fan-made Matrix homage with palette, speed and density presets. Support: buymeacoffee.com/mickestare"
  },
  "previewUrl": "https://raw.githubusercontent.com/mios01/matrix/v1.1.0/preview.png",
  "requires": {
    "webos": 4
  },
  "size": 6306
}
```

## Local catalog validation

Validated against a throwaway local clone of the catalog. **No catalog branch,
commit, or pull request was created.**

```sh
# in the throwaway clone, with the Matrix entry added locally
python3 scripts/build-catalog.py
python3 scripts/inspect-pr.py --all --out-md /tmp/matrix-pr-report.md
```

Result:

- `build-catalog.py`: **OK** — catalog built with 8 items including Matrix
- `inspect-pr.py --all`: **PASS**
- SHA-256 verified — `6,306 B`
- 6 files / **14.2 KB**
- Flags: **clean**
- `uses: level, choice`
- No network, audio, `stats`, `art`, `news`, or TV-service capabilities

## TV test

The catalog asks contributors to test an unlisted saver on a TV before
submitting. That test is **still pending** for Matrix.

Target TV: **LG OLED65B6ELC — 2026 model year (B6E series), webOS 26**.

Once the TV test is confirmed, update the PR body's “Tested on” line and
submit the entry. Until then, do not open the catalog PR.

## Future PR body

```markdown
## Add Matrix

**Matrix** is a fan-made 3D Matrix digital-rain screen saver for Glasshouse.

- **Source:** https://github.com/mios01/matrix
- **Release:** https://github.com/mios01/matrix/releases/tag/v1.1.0
- **Version:** 1.1.0
- **License:** MIT
- **Uses:** `level`, `choice`
- **3D perspective:** columns at different depths scale and zoom toward the viewer
- **Options:** classic green, green slow/fast/dense/sparse, amber, blue
- **No network, audio or TV services**
- **Tested on:** <TV model and webOS version>
- **SHA-256:** `613ee84ba1c14c0afb327e684aec34e71cc8c6b11770632f80226d8b142ee6a1`
- **Preview:** https://raw.githubusercontent.com/mios01/matrix/v1.1.0/preview.png

### Credits

Matrix is a fork of [Rezmason/matrix](https://github.com/Rezmason/matrix), Rezmason's web-based green code rain. It is also inspired by [jcubic/cmatrix](https://github.com/jcubic/cmatrix) and [mattrogers587-source/matrix-rain-screensaver](https://github.com/mattrogers587-source/matrix-rain-screensaver). The Matrix is a Warner Bros. trademark; this is an unaffiliated fan homage with no film assets.
```

## Screen size note

Glasshouse gives QML screen savers a 1920×1080 window on every TV, including
4K panels. Matrix sizes its glyph grid from the actual window and was checked
locally at both 1920×1080 and 3840×2160. The preview renderer accepts
`--width` and `--height` when a different inspection size is wanted.

## Tip jar

https://buymeacoffee.com/mickestare
