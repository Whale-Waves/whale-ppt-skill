# OpenXML / OOXML Editing Path

Use package-level editing when preserving an existing `.pptx` template matters more than redesigning from scratch.

## PPTX Package Basics

A `.pptx` is a zip package. Important paths:

| Path | Role |
|---|---|
| `ppt/presentation.xml` | slide order and slide IDs |
| `ppt/_rels/presentation.xml.rels` | relationships from presentation to slides/masters |
| `ppt/slides/slideN.xml` | slide shape tree and text |
| `ppt/slides/_rels/slideN.xml.rels` | media/chart/notes links from a slide |
| `ppt/slideLayouts/` | layout definitions |
| `ppt/slideMasters/` | master definitions |
| `ppt/media/` | images and videos |
| `ppt/charts/` | chart XML and embedded workbooks |
| `[Content_Types].xml` | package content type declarations |

## Safe Editing Sequence

1. Copy the input deck to a working output path.
2. Unzip to a scratch directory.
3. Pretty-print XML only if the packer can preserve namespaces and relationships.
4. Make structural edits first: duplicate/delete/reorder slides.
5. Make content edits: text, images, notes, chart data.
6. Remove orphaned slide/media/chart parts only after relationship checks.
7. Zip back to `.pptx`.
8. Render the saved PPTX with LibreOffice and inspect.

## Text Replacement

- Parse XML with namespace-aware tooling.
- Preserve run properties (`a:rPr`) and paragraph properties (`a:pPr`) unless intentionally restyling.
- Escape XML characters.
- Use separate paragraphs for separate bullets/items.
- Avoid replacing whole XML files with string templates unless the slide is simple and fully understood.

## Image Replacement

- Prefer replacing the target media file while preserving dimensions and relationship IDs.
- If changing format, update `[Content_Types].xml`.
- Keep aspect ratio unless a deliberate crop is required.
- Render after replacement to catch broken links and bad crops.

## Slide Duplication

Manual slide copying is fragile. A correct duplicate must update:

- slide part filename
- slide relationship entry
- `ppt/presentation.xml` slide ID list
- notes relationships if present
- chart/media relationships
- content type overrides

If a proven helper script exists in the active repo, use it. Otherwise prefer PptxGenJS or Granola for newly authored slides.

## XML Safety

- Do not use regex for broad XML rewriting.
- Do not drop unknown namespaces or extension lists.
- Do not rewrite master/layout parts unless the user asked for template-level changes.
- Do not remove empty-looking shapes until rendered output confirms they are not design elements.

