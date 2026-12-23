---
name: x2y-fo
description: Author XSL-FO (FO) and XSLT-generated XSL-FO templates that render cleanly with the x2y CLI / flashtype engine: page masters, headers/footers, page numbers, tables, images, CJK and multi-font fallback, rare glyphs, line breaking/hyphenation, flashtype extension attributes (border-complete, omit rows, ft:*, TOC, signatures, permissions), XSL data loops, PDF/OFD export and visual/text verification.
---

# x2y FO / XSLT-FO Authoring

Use this skill when creating or editing XSL-FO (.fo) documents or XSLT stylesheets (.xsl) that generate XSL-FO and will be converted to PDF/OFD with x2y. For CLI installation/options only, use the x2y skill (skills/x2y/SKILL.md).

## Mental model

- Static FO: a complete fo:root XML document.
- XSLT-FO: an XSLT stylesheet whose template match="/" emits fo:root; data XML is supplied separately.
- Layout skeleton: layout-master-set (page size/margins/regions) -> page-sequence (one per page style) -> static-content (header/footer, repeated every page) + flow (body content).
- Content flows top-to-bottom; let pagination happen naturally instead of inserting empty blocks for spacing.
- Use mm for page/region/table/image dimensions; pt for font sizes, leading, borders, spacing.

## Minimal static FO

```xml
<?xml version="1.0" encoding="UTF-8"?>
<fo:root xmlns:fo="http://www.w3.org/1999/XSL/Format">
  <fo:layout-master-set>
    <fo:simple-page-master master-name="A4" page-width="210mm" page-height="297mm"
      margin="18mm 15mm 18mm 15mm">
      <fo:region-body margin="18mm 15mm 18mm 15mm"/>
      <fo:region-before extent="12mm"/>
      <fo:region-after extent="10mm"/>
    </fo:simple-page-master>
  </fo:layout-master-set>
  <fo:page-sequence master-reference="A4" id="doc-body"
    font-family="Noto Sans CJK SC" font-size="10pt" line-height="1.5">
    <fo:static-content flow-name="xsl-region-before">
      <fo:block font-size="8pt">Company / 公司名</fo:block>
    </fo:static-content>
    <fo:static-content flow-name="xsl-region-after">
      <fo:block font-size="8pt" text-align="center">
        <fo:inline>第 </fo:inline>
        <fo:page-number/>
        <fo:inline> 页 / 共 </fo:inline>
        <fo:page-number-citation-last ref-id="doc-body"/>
        <fo:inline> 页</fo:inline>
      </fo:block>
    </fo:static-content>
    <fo:flow flow-name="xsl-region-body">
      <fo:block font-size="18pt" font-weight="bold" text-align="center" space-after="6mm">Title</fo:block>
      <fo:block>Body text.</fo:block>
    </fo:flow>
  </fo:page-sequence>
</fo:root>
```

## Minimal XSLT-FO (with data)

```xml
<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:fo="http://www.w3.org/1999/XSL/Format">
  <xsl:template match="/">
    <fo:root>
      <fo:layout-master-set>
        <fo:simple-page-master master-name="A4" page-width="210mm" page-height="297mm"
          margin="18mm 15mm 18mm 15mm">
          <fo:region-body/>
        </fo:simple-page-master>
      </fo:layout-master-set>
      <fo:page-sequence master-reference="A4" id="body"
        font-family="Noto Sans CJK SC" font-size="10pt">
        <fo:flow flow-name="xsl-region-body">
          <fo:block font-size="16pt" font-weight="bold">Policy <xsl:value-of select="/policy/no"/></fo:block>
          <fo:table table-layout="fixed" width="180mm">
            <fo:table-column column-width="15mm"/>
            <fo:table-column column-width="110mm"/>
            <fo:table-column column-width="55mm"/>
            <fo:table-header>
              <fo:table-row>
                <fo:table-cell border="0.6pt solid #333" padding="1.5mm"><fo:block font-weight="bold">No.</fo:block></fo:table-cell>
                <fo:table-cell border="0.6pt solid #333" padding="1.5mm"><fo:block font-weight="bold">Item</fo:block></fo:table-cell>
                <fo:table-cell border="0.6pt solid #333" padding="1.5mm"><fo:block font-weight="bold" text-align="end">Amount</fo:block></fo:table-cell>
              </fo:table-row>
            </fo:table-header>
            <fo:table-body>
              <xsl:for-each select="/policy/items/item">
                <fo:table-row>
                  <fo:table-cell border="0.6pt solid #333" padding="1.5mm"><fo:block><xsl:value-of select="position()"/></fo:block></fo:table-cell>
                  <fo:table-cell border="0.6pt solid #333" padding="1.5mm"><fo:block><xsl:value-of select="name"/></fo:block></fo:table-cell>
                  <fo:table-cell border="0.6pt solid #333" padding="1.5mm"><fo:block text-align="end"><xsl:value-of select="amount"/></fo:block></fo:table-cell>
                </fo:table-row>
              </xsl:for-each>
            </fo:table-body>
          </fo:table>
        </fo:flow>
      </fo:page-sequence>
    </fo:root>
  </xsl:template>
</xsl:stylesheet>
```

Render and verify:

```bash
x2y doc.fo out.pdf --json
x2y tpl.xsl data.xml out.ofd --json
x2y out.pdf out.png --page 1 --dpi 120
x2y out.pdf out.txt
```

Always inspect exit code, JSON warnings, rendered PNGs, and extracted text before delivering.

## Hard rules that prevent most rework

1. Page geometry: printable width = page-width - left - right margins; printable height = page-height - top - bottom. Every fixed table width, image width and footer/header table must fit inside it (leave 1-3% safety margin).
2. If region-before/after exist, region-body top/bottom margins must be at least their extents so body text does not overlap header/footer.
3. Put recurring headers/footers in fo:static-content, never in fo:flow. flow-name values are xsl-region-body, xsl-region-before, xsl-region-after, xsl-region-start, xsl-region-end.
4. Inheritance: set common font-family / font-size / line-height / color ONCE on fo:page-sequence — it is the common ancestor of both fo:static-content and fo:flow. Do not repeat font-family on every block/cell. Do NOT rely on fo:root for font inheritance (flashtype does not propagate font attributes from fo:root), and remember fo:flow does not reach sibling fo:static-content; if you put fonts only on fo:flow, set font-family/font-size explicitly on header/footer blocks.
5. Use explicit table widths and borders on cells. For strict grids use table-layout="fixed", explicit table width, fo:table-column widths, cell border/padding on every cell. Cell content should be wrapped in fo:block. Prefer border-collapse="collapse" on tables whose cell edges share borders.
6. Header rows go in fo:table-header; footer rows in fo:table-footer. Do not rely on ordinary body rows to repeat across pages. Do not merge cells across header/body boundary.
7. Cell vertical alignment: display-align="center" on fo:table-cell. Horizontal alignment: text-align on inner fo:block or cell.
8. Page numbers: use fo:page-number (never typed numbers). Total pages: fo:page-number-citation-last with ref-id matching the fo:page-sequence id. citation-last is per referenced sequence; prefer one page sequence for whole-document "Page X of N". For body-flow page-number slots whose width changes across pages, use slot="N" (flashtype extension).
9. Pagination control: keep-with-next="always" (only auto|always, not true/false), keep-together="always", widows="2", orphans="2", break-before="page". Spacing: use space-before/space-after/margin, not repeated empty fo:block.
10. Fonts: CJK text requires a font that exists in the environment or in --font-dir. Set a comma-separated fallback list at the common ancestor (e.g. font-family="Noto Sans CJK SC, DejaVu Sans"): the engine falls back per character when the first family lacks a glyph. Include a font that covers rare/symbol characters; missing glyphs can disappear from the text layer without warnings (--strict-fonts only checks family names, not glyph coverage). Do not assume a font is installed; verify with x2y fonts match "Family" --json and inspect warnings/TXT/PNG.
11. XSLT loops: loop only homogeneous body rows; keep header outside the loop; totals/grand totals outside the loop; use relative XPath inside xsl:for-each and xsl:value-of.
12. Images: use fo:external-graphic src="url(...)" with an absolute path or a path resolvable from the working directory; specify width in mm and let height follow aspect ratio when possible. For seals/overlays, keep them in a relative-positioned block rather than occupying flow space.
13. Prefer tables for key/value grids and tabular data; use fo:block/fo:inline for headings, paragraphs and inline emphasis. Avoid space-padding columns for alignment.
14. Line breaking: default is UAX #14 + CJK kinsoku. For narrow columns with long English words set hyphenate="true" language="en" country="US" (built-in en-US dictionary; ASCII alphabetic words only) and tune hyphenation-character / hyphenation-push-character-count / hyphenation-remain-character-count. For unbreakable codes/numbers use wrap-option="no-wrap" on fo:block, insert zero-width spaces (&#x200B;) for optional break points, or use flashtype's break-after-punctuation=",;" for punctuation-separated data strings. keep-with-next / widows / orphans are page-break controls, not text wrapping.
15. flashtype extensions are non-standard attributes/elements written in the fo: namespace without an ft: prefix (the ft: prefix is for editor identity such as ft:oid/ft:text; do not invent ft: attributes). Key ones: border-complete="true" on fo:table/fo:block closes borders at page-break fragments; omit-on-first-page / omit-on-last-page on fo:table-row hide continuation hint rows; text-orientation; fo:toc; fo:external-pages; fo:signature; fo:straddle-seal; fo:doc-permissions; deferred; slot; break-after-punctuation. See references/ft-extensions.md for attributes and examples.

## Fonts: set once at the common ancestor

Set base font/size/leading on <fo:page-sequence> so both header/footer and body inherit it; override only exceptions (title, table header, amount column, notes):

```xml
<fo:page-sequence master-reference="A4" id="doc-body"
  font-family="Source Han Sans CN, DejaVu Sans" font-size="10pt" line-height="1.45">
  <fo:static-content flow-name="xsl-region-after">
    <fo:block font-size="8pt" text-align="center">...</fo:block>
  </fo:static-content>
  <fo:flow flow-name="xsl-region-body">
    <fo:block font-size="18pt" font-weight="bold">Title</fo:block>
    <fo:table table-layout="fixed" width="180mm">
      <fo:table-column column-width="40mm"/><fo:table-column column-width="140mm"/>
      <fo:table-body>
        <fo:table-row>
          <fo:table-cell border="0.5pt solid #333" padding="1.5mm"><fo:block font-weight="bold">Label</fo:block></fo:table-cell>
          <fo:table-cell border="0.5pt solid #333" padding="1.5mm"><fo:block text-align="end">1,234.00</fo:block></fo:table-cell>
        </fo:table-row>
      </fo:table-body>
    </fo:table>
  </fo:flow>
</fo:page-sequence>
```

- Verified inheritance rules in flashtype: font attrs on fo:page-sequence reach both static-content and flow; font attrs on fo:flow do NOT reach sibling static-content; font attrs on fo:root are not propagated (body silently falls back).
- Multi-font list is per glyph: font-family="Main CJK Font, Symbol/Latin Font" — each character is rendered by the first family that contains that glyph. Supply every listed family via system fonts or --font-dir.
- Rare characters (CJK Extension B/C/D, ancient scripts, uncommon symbols, IPA): pick a font that actually covers them and put it in the list (or in a dedicated fo:inline font-family for that phrase). Verify with x2y out.pdf out.txt (character must appear in extracted text) and a rendered PNG; x2y --strict-fonts reports missing families only, and missing glyphs may vanish with an empty warnings array.
- Font availability check: x2y fonts match "Family" --json. For deterministic jobs use --no-system-fonts --font-dir <dir> (repeatable), and --strict-fonts to fail fast on missing families.
- Bold/italic need real faces in the font; when absent the engine may synthesize or fall back — verify visually for CJK.

## Line breaking, hyphenation and unbreakable strings

```xml
<!-- Long English word in a narrow column: hyphenate with embedded en-US dictionary -->
<fo:block margin-right="150mm" language="en" country="US"
  hyphenate="true" hyphenation-push-character-count="2" hyphenation-remain-character-count="2">
  ab characteristically
</fo:block>

<!-- Punctuation-separated data strings: allow breaks after listed characters -->
<fo:block margin-right="150mm" break-after-punctuation=",;">abc,efg,12356;445</fo:block>

<!-- Optional break points without forcing a break; zero-width and invisible -->
<fo:block>ABCDEFG&#x200B;HIJKLMN</fo:block>

<!-- Must stay on one line (may overflow; widen or shrink font) -->
<fo:block wrap-option="no-wrap">INV-2026-000123456789</fo:block>
```

- hyphenate="true" uses the built-in en-US dictionary and only hyphenates ASCII alphabetic words; set language="en" country="US". Do not expect CJK words to be dictionary-hyphenated. Observed result: "ab charac-" / "teristically".
- break-after-punctuation is inherited and flashtype-specific; it has no numeric-string protection (listing "," also allows breaking 1,234).
- break-before/break-after (page/column), keep-together, keep-with-next/keep-with-previous, orphans/widows control page/column breaks; valid keep values are auto|always.
- For table-cell content apply these attributes to the inner fo:block, not to fo:table-cell.

## flashtype extensions in practice

Standard FO subset plus flashtype extensions; extension properties use normal attribute names (no ft: prefix). Editor-only identity attributes (ft:oid, ft:text, ft:name) are not needed in standalone x2y FO and should not be relied on for layout.

| Need | Use | Where / notes |
|---|---|---|
| Close table borders at page breaks / rowspan breaks | border-complete="true" | On fo:table (also fo:block for multi-page boxed blocks); closes first-page bottom / continuation top; pair with border-collapse="collapse" |
| "接上表" only on continuation pages | omit-on-first-page="true" on the hint fo:table-row | Put hint row first in fo:table-header, spanning all columns; row hidden on first page and its height removed |
| "接下表" only on non-final pages | omit-on-last-page="true" on the hint fo:table-row | Put hint row in fo:table-footer; row hidden on last page |
| Break long data strings at punctuation | break-after-punctuation=",;" | Inherited; page-sequence/block/table ancestor |
| Vertical text Latin/digit orientation | text-orientation="mixed|upright|sideways" | On vertical (writing-mode) block/ancestor |
| Auto TOC with real page numbers | first page-sequence deferred="true" + <fo:toc/> | Put bookmark-tree + fo:toc in the first sequence; body folios unaffected; see references/ft-extensions.md |
| Insert external PDF/OFD pages | fo:external-pages (layout="page") in fo:flow + fo:external-source src="ft-doc:key" pages="1-3" | Only block child of fo:flow; crop-*, fit, align, cleanup, compress, page-number-policy, keep-annots |
| Signature/seal anchor | fo:signature inside fo:block | 0x0 inline anchor; width/height/rotate/relative-position/left/top; signing layer attaches at anchor |
| Cross-page straddle seal | fo:declarations/fo:straddle-seal | id/edge/pages/sequences/width/slice-width/overlap/etc.; document-level, not flow content |
| PDF/OFD permission bits | fo:declarations/fo:doc-permissions format="pdf" or "ofd" | Literal values only; 8 permission attrs + encryption/open-password/owner-password; max one per format |
| Fixed-height deferred region (index page refs) | <fo:block-container deferred="true" height="120mm"> | Explicit height, no nesting, horizontal only |
| Reserve page-number width in body | <fo:page-number slot="4"/> | Body flow only; header/footer are re-laid out with real folio |

Full attribute tables and runnable snippets: references/ft-extensions.md. Pattern gallery: references/fo-patterns.md.

## Common failure symptoms and fixes

- Chinese text missing/tofu: wrong or unavailable font-family. Provide a CJK font via --font-dir or system font; set font-family on page-sequence (covers header/footer + body) or explicitly on static-content blocks.
- Header/footer renders Latin only while body Chinese works: font-family was only set on fo:flow, which does not inherit into sibling fo:static-content; move it to fo:page-sequence or set it on header/footer blocks.
- Repeated font-family on every cell/block makes templates noisy: move common font/size/line-height to fo:page-sequence (or flow for body-only documents), override only the exceptions.
- Rare character/symbol missing with no warning: family list lacks a covering font; add a fallback family that contains the glyph, put it in font-family list, and verify the character in extracted TXT + PNG.
- Long English word overflows narrow cell: enable hyphenate="true" language="en" country="US"; or add U+200B optional break points; for codes use wrap-option="no-wrap" and widen/shrink.
- Unbreakable punctuation-separated data string overflows: add break-after-punctuation=",;" with the actual separators.
- Table border missing/gapped where table splits across pages or rowspan continues: set border-complete="true" on the fo:table (keep collapse borders consistent).
- Continuation hint appears on first/last page: add omit-on-first-page / omit-on-last-page to that hint fo:table-row.
- Table overflows page or columns shift: switch to table-layout="fixed", set exact table width and column widths; include border+padding in budget.
- Only first page has header/footer: content was placed in fo:flow instead of fo:static-content.
- "Page X of N" wrong or blank: missing/mismatched page-sequence id and citation ref-id, or multiple page-sequences used as if one.
- Heading stranded at bottom: add keep-with-next="always" on heading block.
- Table header missing on later pages: header row not wrapped in fo:table-header.
- Extra blank page: content height exceeds page after fixed heights/margins/spacing; measure and reduce heights/font size/margins.
- Unsupported or ignored FO element/path: read x2y warnings/errors from --json and simplify to supported blocks/tables/inlines. Do not ship with unreviewed warnings.
- Footer/table cells look vertically off: set display-align="center" on cells / check line-height and padding.
- Keep-with-next setting ignored: write always/auto, not true/false.

## Authoring workflow

1. Read the sample/document requirements and measure page size, margins, columns and font sizes in mm/pt.
2. Build the page skeleton first (master + sequence + header/footer + flow); set base font on fo:page-sequence.
3. Add body in reading order: title, key/value grids, tables, notes, signatures/seals.
4. For dynamic templates, replace only body values/rows with xsl:value-of / xsl:for-each; keep layout structure identical.
5. Render with x2y to PDF and OFD; check JSON warnings and exit code.
6. Render PNG pages at DPI 120+ and extract text (x2y out.pdf out.txt / .json) to verify content, wrapping, pagination, page numbers, fonts and seals.
7. Fix discrepancies at the layout source (widths, margins, nowrap, keep-with-next, font size, border-complete), not by adding filler blocks.
8. Deliver source + command used + any missing fonts/assets/fields assumptions.

See references/fo-patterns.md for page/header/page-number, table, XSL loop, seal/image and scenario patterns; see references/ft-extensions.md for flashtype extension attributes and elements.
