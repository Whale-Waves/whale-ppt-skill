# Granola / Presentations Path

Use this path for polished decks when the local `presentations:Presentations` skill and `@oai/artifact-tool` runtime are available.

## When To Use

- New decks where visual quality matters.
- Decks with charts, designed tables, image crops, and reusable slide components.
- Work that benefits from layout metrics, text overflow checks, and native PPTX export.
- Complex slide design where PptxGenJS would require fragile manual coordinates.

## How To Use

1. Trigger the local `presentations:Presentations` skill.
2. Use its workspace setup and JSX/TSX authoring flow.
3. Keep final content editable: text as text, charts/tables as presentation objects where supported, images as resolved raster assets.
4. Export the saved `.pptx`.
5. Run `whale-pptx/scripts/render_pptx.ps1` on the saved PPTX as an independent LibreOffice render check when allowed.

## Boundaries

- Do not bypass the Presentations skill's own QA requirements.
- Do not use LibreOffice to edit a Granola-authored deck; use it only to render/check the saved file.
- If Granola runtime is missing, fall back to PptxGenJS for creation or OpenXML for template edits.

