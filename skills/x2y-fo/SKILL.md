---
name: x2y-fo
description: Author XSL-FO (FO) and XSLT-generated XSL-FO templates that render cleanly with the x2y CLI / flashtype engine: page masters, headers/footers, page numbers, tables, images, CJK fonts, XSL data loops, PDF/OFD export and visual/text verification.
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
  <fo:page-sequence master-reference="A4" id="doc-body">
    <fo:static-content flow-name="xsl-region-before">
      <fo:block font-family="Noto Sans CJK SC" font-size="8pt">Company / 公司名</fo:block>
    </fo:static-content>
    <fo:static-content flow-name="xsl-region-after">
      <fo:block font-family="Noto Sans CJK SC" font-size="8pt" text-align="center">
        <fo:inline>第 </fo:inline>
        <fo:page-number/>
        <fo:inline> 页 / 共 </fo:inline>
        <fo:page-number-citation-last ref-id="doc-body"/>
        <fo:inline> 页</fo:inline>
      </fo:block>
    </fo:static-content>
    <fo:flow flow-name="xsl-region-body" font-family="Noto Sans CJK SC" font-size="10pt" line-height="1.5">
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
      <fo:page-sequence master-reference="A4" id="body">
        <fo:flow flow-name="xsl-region-body" font-family="Noto Sans CJK SC" font-size="10pt">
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
4. fo:static-content is NOT inside fo:flow inheritance: set font-family/font-size explicitly on header/footer blocks.
5. Use explicit table widths and borders on cells. For strict grids use table-layout="fixed", explicit table width, fo:table-column widths, cell border/padding on every cell. Cell content should be wrapped in fo:block.
6. Header rows go in fo:table-header; footer rows in fo:table-footer. Do not rely on ordinary body rows to repeat across pages. Do not merge cells across header/body boundary.
7. Cell vertical alignment: display-align="center" on fo:table-cell. Horizontal alignment: text-align on inner fo:block or cell.
8. Page numbers: use fo:page-number (never typed numbers). Total pages: fo:page-number-citation-last with ref-id matching the fo:page-sequence id. citation-last is per referenced sequence; prefer one page sequence for whole-document "Page X of N".
9. Pagination control: keep-with-next="always" (only auto|always, not true/false), keep-together="always", widows="2", orphans="2", break-before="page". Spacing: use space-before/space-after/margin, not repeated empty fo:block.
10. Fonts: CJK text requires a font that exists in the environment or in --font-dir. Set font-family on the flow/table ancestors, and separately on static-content. Do not assume a font is installed; verify with x2y fonts match "Family" or inspect warnings.
11. XSLT loops: loop only homogeneous body rows; keep header outside the loop; totals/grand totals outside the loop; use relative XPath inside xsl:for-each and xsl:value-of.
12. Images: use fo:external-graphic src="url(...)" with an absolute path or a path resolvable from the working directory; specify width in mm and let height follow aspect ratio when possible. For seals/overlays, keep them in a relative-positioned block rather than occupying flow space.
13. Prefer tables for key/value grids and tabular data; use fo:block/fo:inline for headings, paragraphs and inline emphasis. Avoid space-padding columns for alignment.

## Common failure symptoms and fixes

- Chinese text missing/tofu: wrong or unavailable font-family. Provide a CJK font via --font-dir or system font; set font-family on flow and static-content.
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
2. Build the page skeleton first (master + sequence + header/footer + flow).
3. Add body in reading order: title, key/value grids, tables, notes, signatures/seals.
4. For dynamic templates, replace only body values/rows with xsl:value-of / xsl:for-each; keep layout structure identical.
5. Render with x2y to PDF and OFD; check JSON warnings and exit code.
6. Render PNG pages at DPI 120+ and extract text (x2y out.pdf out.txt / .json) to verify content, wrapping, pagination, page numbers, fonts and seals.
7. Fix discrepancies at the layout source (widths, margins, nowrap, keep-with-next, font size), not by adding filler blocks.
8. Deliver source + command used + any missing fonts/assets/fields assumptions.

See references/fo-patterns.md for page/header/page-number, table, XSL loop, seal/image and scenario patterns.

## ft:oid / editor identity

- Plain x2y CLI rendering does NOT require ft:oid or the ft namespace: standard XSL-FO/XSLT without ft extensions converts normally.
- If the template will be opened/edited in the Flashtype visual editor or used with template.* authoring tools, nodes need stable unique ft:oid identities:
  - declare xmlns:ft="http://flashtype/editor/oid" on the root;
  - every layout element (fo:block, fo:table, fo:table-row, fo:table-cell, fo:inline, ...) gets a unique ft:oid;
  - text runs and xsl:value-of content are identity-wrapped as fo:inline ft:text="1" ft:oid="..." so the editor can select them (inline span editing); the inner value itself must not repeat the same ft:oid;
  - duplicates or missing ids break selection/undo/object references; let the SDK normalize them (ensureNodeOids / serializeStylesheet with withOids:true) rather than hand-generating ids when possible.
- Editor identity is metadata only: it does not change layout or PDF/OFD content. Delivery/export serialization strips ft:oid and ft:text wrappers (withOids:false); do not rely on ft:oid attributes appearing in published output.
- When generating a one-off .fo/.xsl for CLI only, omit ft:oid to keep the source clean; when handing a template to the editor, keep the ft identity form.

