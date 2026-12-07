---
name: excalidraw-export
description: Export a .excalidraw file to PNG. Opens Chromium with Playwright, renders SVG with exportToSvg from the official @excalidraw/utils, and saves it as PNG
argument-hint: <input.excalidraw> [output / options]
---

Export a `.excalidraw` file (Excalidraw scene JSON) to PNG.

## Steps

1. Identify the target file. Without an argument, infer it from the conversation or `*.excalidraw` in the current directory, and ask the user if it is ambiguous
2. Run the bundled script

```bash
~/.claude/skills/excalidraw-export/scripts/export.sh <input.excalidraw> [options]
```

| Option | Default | Description |
| --- | --- | --- |
| `-o, --output <path>` | `<name>.png` next to the input | PNG output path |
| `--scale <n>` | `2` | Resolution scale |
| `--padding <px>` | `10` | Padding around the drawing |
| `--dark` | off | Export with the dark theme |
| `--transparent` | off | Transparent background |
| `--svg <path>` | none | Also save the intermediate SVG |

3. Open the PNG with Read to check the rendering (missing text, fonts, or images), then report the output path and size

## How it works

- The first run installs `playwright` and `@excalidraw/utils` into `~/.cache/claude-excalidraw-export` and downloads Chromium. This takes a few minutes, so use a long Bash timeout
- `page.route` serves the local `@excalidraw/utils`, and `exportToSvg` runs in the browser. Fonts are subset and embedded in the SVG
- The SVG is inserted into the DOM, fonts are awaited, and an element screenshot with `deviceScaleFactor` set to the scale produces the PNG
- Library versions are pinned at the top of `export.sh`. Edit them there to update
