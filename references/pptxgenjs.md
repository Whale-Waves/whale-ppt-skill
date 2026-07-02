# PptxGenJS Path

Use PptxGenJS for deterministic `.pptx` generation when a scriptable deck is enough or when Granola/Presentations is unavailable.

## Setup Check

```powershell
powershell -ExecutionPolicy Bypass -File C:\Users\whale\.codex\skills\whale-pptx\scripts\env_check.ps1
```

Install only if needed and allowed:

```powershell
npm install --prefix C:\Users\whale\.codex\skills\whale-pptx pptxgenjs
```

Prefer local project dependencies over global installs.

When running Node scripts outside the skill directory, make the skill's dependency visible:

```powershell
$env:NODE_PATH = "C:\Users\whale\.codex\skills\whale-pptx\node_modules;$env:NODE_PATH"
```

## Minimal Pattern

```javascript
const pptxgen = require("pptxgenjs");

const pptx = new pptxgen();
pptx.layout = "LAYOUT_WIDE";
pptx.author = "Codex";
pptx.subject = "Generated presentation";
pptx.title = "Presentation";
pptx.company = "";
pptx.lang = "en-US";
pptx.theme = {
  headFontFace: "Aptos Display",
  bodyFontFace: "Aptos",
  lang: "en-US"
};

const slide = pptx.addSlide();
slide.background = { color: "FFFFFF" };
slide.addText("Title", {
  x: 0.6, y: 0.45, w: 11.8, h: 0.55,
  fontFace: "Aptos Display",
  fontSize: 30,
  bold: true,
  color: "111827",
  margin: 0
});

pptx.writeFile({ fileName: "output.pptx" });
```

## Hard Rules

- Use colors as six-character hex without `#`.
- Use fresh option objects. PptxGenJS mutates nested objects.
- Use real bullets (`bullet: true` or `bullet: { type: "number" }`), not unicode bullet characters.
- Set `margin: 0` when aligning text with shapes or visual guides.
- Reserve slack for text wrapping; PptxGenJS layout is not a text measurement engine.
- Keep charts and tables native when possible.
- Use PNG/JPG for broad compatibility. Treat SVG support as viewer-dependent unless the user explicitly targets modern Microsoft 365.
- Do not create full-slide images as a substitute for editable content.

## Common Layout Sizes

PptxGenJS coordinates are inches.

| Layout | Size |
|---|---|
| `LAYOUT_WIDE` | 13.333 x 7.5 |
| `LAYOUT_16X9` | 10 x 5.625 |
| `LAYOUT_4X3` | 10 x 7.5 |

Use one coordinate system consistently. For widescreen decks, prefer `LAYOUT_WIDE`.

## QA

After writing the file:

```powershell
powershell -ExecutionPolicy Bypass -File C:\Users\whale\.codex\skills\whale-pptx\scripts\render_pptx.ps1 -InputPath output.pptx -OutputDir scratch\pptx-render
```

Fix overflows, collisions, poor contrast, blank slides, and placeholder text before delivery.
