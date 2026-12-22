# PageViewer

An interactive book viewer built with **Qt 6 / QML**. It renders an open book and lets you flip pages with a realistic, GPU-accelerated **page-curl (corner bending) effect** implemented with custom GLSL shaders. The project builds as a native desktop application and as a **WebAssembly** web app.

## Features

- **Open-book rendering** — a two-page spread composed from book artwork: background, page mask, and spine shading textures.
- **Realistic page curl** — the page bends around a cylindrical axis. A vertex shader deforms a `120×120` mesh, and fragment shaders render front/back sides, curl shadows and highlights, and shading near the spine.
- **Interactive navigation**
  - Press and drag from a page corner to grab and bend the page; release past the threshold to complete the flip (release early and the page springs back).
  - Double-click a page for an animated automatic flip.
  - An idle animation demonstrates the effect after a period of inactivity.
- **Mixed content** — pages can be images (any `Image` fill mode), text (title + body), or blank.
- **Page numbers** — optional, auto-numbered, positioned on the outer bottom corner of each page.
- **Configurable** — page aspect ratio, text/number paddings, curl radius, text-page background color or image.
- **Runs in the browser** via Qt for WebAssembly (a deployed build is included in [`web/`](web/)).

## Project Structure

```
pageviewer/
├── main.cpp                  # Application entry point (QQmlApplicationEngine)
├── main.qml                  # Application window
├── pageviewer.pro            # qmake project file
├── qml.qrc                   # Qt resource file (QML, images, shaders)
├── qml/
│   ├── Panel.qml             # Top-level demo panel: page model + book sizing/aspect ratio
│   ├── PageViewer.qml        # Core component: page indices, layers, mouse handling, idle animation
│   ├── CurlEffect.qml        # Curl overlay: states/transitions, ShaderEffect on GridMesh, drop shadow
│   ├── PageShader.qml        # Renders one page half via pageshader.frag (mask + spine shading)
│   ├── PageViewerImagePage.qml  # Image page content + page number
│   ├── PageViewerTextPage.qml   # Text page (title/body) + page number
│   └── PageNumText.qml       # Page number label style
├── shaders/
│   ├── curleffect1.vert/.frag   # Cylindrical projection + curl shading (vertex/fragment)
│   ├── curleffect2.frag         # Mask applied to the curl drop shadow
│   ├── pageshader.frag          # Page compositing: background, mask, spine shading
│   └── *.qsb                    # Precompiled shader binaries (compiled with qsb)
├── images/                   # Book artwork (cover, mask, shading) and sample page images
├── web/                      # Deployed WebAssembly build (pageviewer.html/.js/.wasm, qtloader.js)
└── build/                    # Local build output (not tracked by git)
```

## Requirements

- **Qt 6.10.x** with the `qtdeclarative` (QML/Quick) and `qt5compat` modules
  (`CurlEffect.qml` uses `Qt5Compat.GraphicalEffects` for `DropShadow`).
- **qmake** (bundled with Qt) — the project uses a `.pro` file.
- **qsb** (Qt Shader Baker, ships with Qt) — only needed if you modify the shaders.
- For the WebAssembly target: **emsdk** (the deployed build targets Qt 6.10.1 with emsdk 4.0.7).

## Building

### Desktop

```sh
qmake pageviewer.pro
make            # or nmake / mingw32-make depending on your kit
```

Open the generated project in Qt Creator if you prefer; the repository was set up with Qt 6.10.1 and MSVC 2022 64-bit.

### WebAssembly

Create a WebAssembly kit (Qt 6.10.x + emsdk), build as usual, and serve the generated output. A prebuilt deployment is included in [`web/`](web/) — serve that folder with any static web server (a WASM app must be served over HTTP, not opened via `file://`):

```sh
# e.g. with Python
python -m http.server --directory web
```

### Shaders

The `.qsb` files are compiled shader binaries loaded by the app. If you change a shader source (`.frag` / `.vert`), recompile it with `qsb` and make sure the new `.qsb` is listed in `qml.qrc`. Note that the WebAssembly target requires the **300 ES** profile, so compile with the full profile set:

```sh
qsb --glsl 100es,300es,120,150 --hlsl 50 --msl 12 -b -o curleffect1.vert.qsb curleffect1.vert
qsb --glsl 100es,300es,120,150 --hlsl 50 --msl 12 -o curleffect1.frag.qsb curleffect1.frag
```

## Usage

- **Drag** from a page corner inward to bend the page; flick past the middle to flip, or release early to snap back.
- **Double-click** on the left/right half to flip backward/forward automatically.
- Page numbers appear on the outer bottom corner when `usePageNumbers` is enabled.

## Configuration

### Page content

Edit the `model` in [`qml/Panel.qml`](qml/Panel.qml). Each entry describes one page:

| Page type   | Entry format                                            |
| ----------- | ------------------------------------------------------- |
| Image page  | `[imagePath, fillMode, undefined, undefined]`            |
| Text page   | `[undefined, undefined, bodyText, title]`                |
| Empty page  | `["", undefined, undefined, undefined]`                  |

```qml
property variant model: [
    ["qrc:/images/image1.jpg", Image.PreserveAspectFit, undefined, undefined],
    ["", undefined, undefined, undefined],                  // empty page
    [undefined, undefined, "Long text...", "Page title"],   // text page
]
```

### Panel / viewer properties

`Panel.qml` exposes the main `PageViewer` settings:

| Property                     | Description                                        | Default |
| ---------------------------- | -------------------------------------------------- | ------- |
| `aspectRatio`                | Book aspect ratio: `0`=4:3, `1`=3:4, `2`=1:1, `3`=3:2, `4`=2:3, `5`=16:9, `6`=9:16 | `4` (2:3) |
| `cylRadius`                  | Maximum curl radius                                | `0.2`   |
| `startRadius`                | Initial curl radius when the drag starts           | `0.04`  |
| `lowRadiusLimit` / `highRadiushLimit` | Position range where the curl stays at max radius | `0.15` / `0.5` |
| `usePageNumbers`             | Show page numbers                                  | `true`  |
| `textPageBackgroundColor`    | Background color of text pages                     | `#f7f7f7` |
| `textPageBackgroundImage`    | Background image of text pages (overrides color)   | `""`    |
| `leftTextPagePadding`, `rightTextPagePadding`, `topTextPagePadding`, `bottomTextPagePadding` | Text margins on text pages | `50` |
| `sidePageNumberPadding`, `bottomPageNumberPadding` | Page number position | `50` / `35` |
| `pageLeftRightPadding`       | Horizontal margin around the whole book            | `5`     |

## How It Works (briefly)

- The book is drawn as layered halves: a *back* page and a *top* page on the left, and the same on the right (`PageShader.qml` composites content, background, mask, and spine shading in `pageshader.frag`).
- During a flip, a `CurlEffect` overlay takes over. Its state machine (`ready → move → turn/stopMove → ready`) drives the curl position, and the curl itself is computed on the GPU: the vertex shader wraps mesh vertices around a cylinder defined by the curl direction, radius, and corner position; fragment shaders add curl shadows/highlights and blend front/back pages.
- Indices advance in steps of two (one physical leaf = two pages), with fictive blank pages at the start/end of the book.

## License

No license file is currently specified in this repository.