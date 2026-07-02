# PPTX QA and Rendering

Use this reference whenever a deck is read, edited, converted, or delivered.

## Text and Package Inspection

Try text extraction first:

```powershell
py -3.11 -m markitdown output.pptx
```

If `markitdown` is unavailable, inspect the package directly or use a small XML extractor. Check for:

- missing slide text
- wrong slide order
- leftover placeholders (`lorem`, `ipsum`, `TODO`, `xxxx`, `Slide Title`, template hints)
- unexpected speaker notes
- missing citations/captions when they are part of the requested content

## Render With LibreOffice

Run:

```powershell
powershell -ExecutionPolicy Bypass -File C:\Users\whale\.codex\skills\whale-pptx\scripts\render_pptx.ps1 -InputPath output.pptx -OutputDir scratch\pptx-render
```

The script:

1. Locates `soffice`.
2. Converts PPT/PPTX to PDF.
3. Uses `pdftoppm` to convert PDF pages to PNG when available.
4. Writes `qa-summary.json`.

LibreOffice render is a practical saved-file check. It is not Microsoft PowerPoint parity.

## Visual Inspection Checklist

Inspect individual rendered slides at readable size:

- blank or missing slides
- clipped text or title wrapping
- text overlapping shapes, charts, images, or footers
- low contrast
- images stretched, cropped badly, or missing
- charts with unreadable labels
- tables with cramped cells
- inconsistent margins and alignment
- placeholder text
- page numbers, dates, footers, and logos in the wrong place

If any issue is found, patch the source deck or generation script and rerender affected slides.

## Conversion Notes

- Use LibreOffice for `.ppt` to `.pptx` conversion when needed.
- Do not use LibreOffice round-trip save as a normal editing step; it can alter formatting.
- If `pdftoppm` is missing, keep the PDF and state that PNG slide inspection was not available.
