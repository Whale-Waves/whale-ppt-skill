---
name: whale-pptx
description: Create, edit, inspect, convert, render, and QA PowerPoint presentations. Use when Codex needs to work with PPTX/PPT files, decks, slides, presentations, templates, speaker notes, charts, tables, images, or rendered slide previews; supports OpenXML/OOXML package edits, PptxGenJS generation, Granola/Presentations authoring, and LibreOffice headless validation/rendering.
---

# whale-pptx

General-purpose PPTX workflow for editable PowerPoint decks. Use native presentation objects whenever possible; use LibreOffice only for opening/conversion/render QA, not as the primary editing engine.

## Operating Model

Choose the smallest reliable engine for the task:

| Task | Primary path | Read |
|---|---|---|
| Read or summarize a deck | `markitdown`, package inspection, rendered previews | `references/qa.md` |
| Create a polished new deck | `Presentations` / Granola JSX when available | `references/granola.md` |
| Create a simple scriptable deck | PptxGenJS | `references/pptxgenjs.md` |
| Edit an existing template | OpenXML package edit or PptxGenJS template workflow | `references/ooxml-editing.md` |
| Verify output visually | LibreOffice PDF export + PNG render | `references/qa.md` |

Do not add a domain-specific story layer in this skill. Keep it generic: deck quality, editability, validation, and rendering.

## First Checks

Run the environment check once per session before PPTX work:

```powershell
powershell -ExecutionPolicy Bypass -File C:\Users\whale\.codex\skills\whale-pptx\scripts\env_check.ps1
```

If `soffice` is missing, generation/editing may still work, but final rendered QA is incomplete. If `pdftoppm` is missing, export PDF and inspect that instead of claiming slide PNG inspection.

## Workflow

1. Classify the request:
   - `read`: extract text, slide count, notes, comments, images, or visual overview.
   - `create`: new deck from prompt/source material.
   - `template-edit`: adapt an existing `.pptx` while preserving layout and branding.
   - `surgical-edit`: replace text/images/charts on specific slides.
   - `merge/split/convert`: package-level operations.

2. Preserve editability:
   - Prefer native text boxes, shapes, charts, tables, images, and speaker notes.
   - Do not rasterize a whole slide unless the user explicitly asks for image-only output.
   - Do not use screenshots of tables/charts when native table/chart objects are feasible.

3. Use the right engine:
   - Use Granola/Presentations for high-quality authored decks, complex layouts, and rendered layout inspection.
   - Use PptxGenJS for straightforward programmatic generation and deterministic deck scripts.
   - Use OpenXML package edits for template preservation, slide duplication/deletion/reordering, relationship fixes, notes, and small text/image changes.
   - Use LibreOffice only for `ppt` conversion, openability checks, PDF export, and full-slide image renders.

4. Validate after every write:
   - Inspect extracted text for missing content and placeholders.
   - Render the saved `.pptx` to PDF/PNG with LibreOffice.
   - Inspect individual slide images, not only a montage/contact sheet.
   - Fix and rerender affected slides before delivering.

## Creation Rules

For new decks, create a short deck contract before coding:

```text
audience, purpose, slide count, format, tone, source materials,
theme tokens, type scale, image/data needs, QA constraints
```

Keep each slide to one main job. Use visible hierarchy and enough whitespace. Split dense content instead of shrinking text or stuffing paragraphs into boxes.

## Editing Rules

For existing decks:

1. Save output as a new file; never overwrite the user's source.
2. Render or thumbnail the source first to understand layouts.
3. Extract text to find placeholders and slide order.
4. Complete structural operations before editing slide content.
5. Keep relationship IDs, slide IDs, media files, chart parts, and notes consistent.
6. Remove unused placeholder shapes when source item counts shrink.
7. Render after edits because text wrapping and font substitution are the real failure modes.

## QA Gate

Run the bundled renderer on final output when possible:

```powershell
powershell -ExecutionPolicy Bypass -File C:\Users\whale\.codex\skills\whale-pptx\scripts\render_pptx.ps1 -InputPath output.pptx -OutputDir scratch\pptx-render
```

Final delivery should report:

```text
input/output deck path
generation/editing engine used
render command
PDF path and PNG preview directory if produced
whether saved-PPTX render was inspected
known unresolved issues or missing optional dependencies
```

Never claim PowerPoint parity unless the deck was actually opened or rendered through a PowerPoint-compatible path available in the environment. LibreOffice rendering is a useful QA signal, not proof that Microsoft PowerPoint will be pixel-identical.

