# XSL-FO / XSLT-FO patterns for x2y

## 1. Page master / regions

```xml
<fo:layout-master-set>
  <fo:simple-page-master master-name="receipt" page-width="210mm" page-height="140mm"
    margin="8mm 10mm 8mm 10mm">
    <fo:region-body margin="12mm 0mm 8mm 0mm"/>
    <fo:region-before extent="10mm"/>
    <fo:region-after extent="8mm"/>
  </fo:simple-page-master>
</fo:layout-master-set>
```

- A4 portrait: 210x297mm; A4 landscape: 297x210mm; bank receipts: 210x140mm / 241x140mm; measure the sample.
- One page style = one master + one page-sequence. Different page styles use different masters/sequences.
- Whole-document page totals should use one sequence; with multiple sequences citation-last only counts the referenced sequence.

## 2. Header / footer with explicit page numbers

```xml
<fo:page-sequence master-reference="A4" id="doc-body">
  <fo:static-content flow-name="xsl-region-before">
    <fo:block font-family="Noto Sans CJK SC" font-size="8pt">Company name</fo:block>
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
  <fo:flow flow-name="xsl-region-body" font-family="Noto Sans CJK SC" font-size="10pt">...</fo:flow>
</fo:page-sequence>
```

Notes:

- Put page-sequence id in the XML attribute id and match citation-last ref-id exactly.
- Use explicit fo:inline text around page numbers to avoid folio-prefix/suffix warnings.
- format examples on fo:page-number: format="1", "01", "0001", "i", "I", "a", "A".
- initial-page-number on a later page-sequence restarts numbering; omit it to continue.

### 2.1 Font inheritance, multi-font and rare glyphs

```xml
<!-- Put base font on page-sequence: it covers BOTH static-content and flow -->
<fo:page-sequence master-reference="A4" id="doc-body"
  font-family="Source Han Sans CN, DejaVu Sans" font-size="10pt" line-height="1.45">
  <fo:static-content flow-name="xsl-region-after">
    <fo:block font-size="8pt" text-align="center">第 <fo:page-number/> 页</fo:block>
  </fo:static-content>
  <fo:flow flow-name="xsl-region-body">
    <fo:block font-size="18pt" font-weight="bold">标题 Title</fo:block>
    <!-- ordinary blocks/cells inherit font-family + font-size + line-height -->
    <fo:block>正文段落 with symbols ⚡ and 生僻字 𠀀 if covered by a listed font.</fo:block>
  </fo:flow>
</fo:page-sequence>
```

- Prefer `fo:page-sequence` as the common font root: setting font-family/font-size/line-height once removes repeating them on every block/cell and still covers the sibling `fo:static-content`.
- `fo:root` font attributes are not propagated by flashtype; `fo:flow` does not inherit into `fo:static-content` (set header/footer explicitly if fonts live on flow).
- `font-family="A, B"` is a per-character fallback list: the first family that has the glyph draws it. Include a symbol/Latin font (for example DejaVu Sans) for symbols/IPA/Greek and a CJK Ext font for rare hanzi when the main CJK font lacks them.
- `--strict-fonts` verifies that requested families exist, not glyph coverage. A missing glyph can disappear from TXT with empty JSON warnings — verify the extracted text (and PNG) for rare characters/symbols.
- Deterministic runs: `x2y doc.fo out.pdf --font-dir <fonts> --no-system-fonts --strict-fonts --json`; check availability with `x2y fonts match "Family" --json`.

## 3. Key/value information grid (borderless table)

```xml
<fo:table table-layout="fixed" width="180mm">
  <fo:table-column column-width="24mm"/>
  <fo:table-column column-width="66mm"/>
  <fo:table-column column-width="24mm"/>
  <fo:table-column column-width="66mm"/>
  <fo:table-body>
    <fo:table-row>
      <fo:table-cell padding="1.5mm"><fo:block font-weight="bold">投保人</fo:block></fo:table-cell>
      <fo:table-cell padding="1.5mm"><fo:block>...</fo:block></fo:table-cell>
      <fo:table-cell padding="1.5mm"><fo:block font-weight="bold">保单号</fo:block></fo:table-cell>
      <fo:table-cell padding="1.5mm"><fo:block>...</fo:block></fo:table-cell>
    </fo:table-row>
  </fo:table-body>
</fo:table>
```

- Labels bold/fixed width; values use remaining width; long addresses span multiple columns via number-columns-spanned="2".
- Use cell padding around 1.5-2.5mm; do not use spaces for alignment.
- For underlined fill-in blanks use fo:inline text-decoration="underline" or a bottom-bordered inline container; keep line-height consistent.

## 4. Data table with repeated header and XSL loop

```xml
<fo:table table-layout="fixed" width="180mm">
  <fo:table-column column-width="15mm"/>
  <fo:table-column column-width="100mm"/>
  <fo:table-column column-width="65mm"/>
  <fo:table-header>
    <fo:table-row>
      <fo:table-cell border="0.6pt solid #333" padding="1.5mm"><fo:block font-weight="bold">No.</fo:block></fo:table-cell>
      <fo:table-cell border="0.6pt solid #333" padding="1.5mm"><fo:block font-weight="bold">Item</fo:block></fo:table-cell>
      <fo:table-cell border="0.6pt solid #333" padding="1.5mm"><fo:block font-weight="bold" text-align="end">Amount</fo:block></fo:table-cell>
    </fo:table-row>
  </fo:table-header>
  <fo:table-body>
    <xsl:for-each select="/invoice/items/item">
      <fo:table-row>
        <fo:table-cell border="0.4pt solid #555" padding="1.5mm"><fo:block><xsl:value-of select="position()"/></fo:block></fo:table-cell>
        <fo:table-cell border="0.4pt solid #555" padding="1.5mm"><fo:block><xsl:value-of select="name"/></fo:block></fo:table-cell>
        <fo:table-cell border="0.4pt solid #555" padding="1.5mm" text-align="end"><fo:block><xsl:value-of select="amount"/></fo:block></fo:table-cell>
      </fo:table-row>
    </xsl:for-each>
  </fo:table-body>
</fo:table>
```

- You can use fo:table-footer for repeated continuation/total notice; set explicit cell border/padding and row height on footer rows.
- For multi-level headers use rowSpan/column-span (number-rows-spanned / number-columns-spanned) on table-cell and verify every grid slot is covered exactly once.
- Amount/number columns: text-align="end"; vertical centering: display-align="center" on fo:table-cell.
- Totals: place outside the xsl:for-each loop.

### 4.1 Cross-page table borders and continuation hint rows

```xml
<fo:table table-layout="fixed" width="180mm" border-collapse="collapse"
          border-complete="true">
  <fo:table-column column-width="15mm"/>
  <fo:table-column column-width="105mm"/>
  <fo:table-column column-width="60mm"/>
  <fo:table-header>
    <fo:table-row omit-on-first-page="true">
      <fo:table-cell number-columns-spanned="3" border="0.5pt solid #333" padding="1.2mm">
        <fo:block font-size="8pt">接上表</fo:block>
      </fo:table-cell>
    </fo:table-row>
    <fo:table-row>
      <fo:table-cell border="0.5pt solid #333" padding="1.5mm"><fo:block font-weight="bold">No.</fo:block></fo:table-cell>
      <fo:table-cell border="0.5pt solid #333" padding="1.5mm"><fo:block font-weight="bold">Item</fo:block></fo:table-cell>
      <fo:table-cell border="0.5pt solid #333" padding="1.5mm"><fo:block font-weight="bold" text-align="end">Amount</fo:block></fo:table-cell>
    </fo:table-row>
  </fo:table-header>
  <fo:table-body>
    <xsl:for-each select="/invoice/items/item">
      <fo:table-row>
        <fo:table-cell border="0.3pt solid #666" padding="1.5mm"><fo:block><xsl:value-of select="position()"/></fo:block></fo:table-cell>
        <fo:table-cell border="0.3pt solid #666" padding="1.5mm"><fo:block><xsl:value-of select="name"/></fo:block></fo:table-cell>
        <fo:table-cell border="0.3pt solid #666" padding="1.5mm"><fo:block text-align="end"><xsl:value-of select="amount"/></fo:block></fo:table-cell>
      </fo:table-row>
    </xsl:for-each>
  </fo:table-body>
  <fo:table-footer>
    <fo:table-row omit-on-last-page="true">
      <fo:table-cell number-columns-spanned="3" border="0.5pt solid #333" padding="1.2mm">
        <fo:block font-size="8pt">接下表</fo:block>
      </fo:table-cell>
    </fo:table-row>
  </fo:table-footer>
</fo:table>
```

- `border-complete="true"` on the table closes the border at every page-break fragment (including rowspan continuation breaks). It is also valid on `fo:block` for multi-page bordered blocks.
- `omit-on-first-page="true"` suppresses the hint row on the first page; `omit-on-last-page="true"` suppresses it on the last page; hidden rows consume zero height.
- Keep the hint row spanning all columns and (usually) without side borders; validate every page of the rendered output around the page break.

## 5. Text, blocks and pagination controls

```xml
<fo:block font-size="18pt" font-weight="bold" text-align="center" space-after="6mm"
  keep-with-next="always">Title</fo:block>
<fo:block space-before="2mm" space-after="2mm" orphans="2" widows="2" line-height="1.5">
  A paragraph with <fo:inline font-weight="bold">bold</fo:inline> text.
</fo:block>
<fo:block break-before="page">Starts a new page</fo:block>
```

- keep-with-next/keep-together: always or auto, never true/false.
- space-before/space-after/margin control spacing; avoid blank blocks.
- Use border-top/border-bottom on a block for divider lines; use background-color for highlight.
- Fixed-height blocks with background use fo:block-container with height.

### 5.1 Line breaking, hyphenation and unbreakable strings

```xml
<!-- Hyphenate a long English word in a narrow column (built-in en-US dictionary) -->
<fo:block margin-right="150mm" language="en" country="US"
  hyphenate="true" hyphenation-push-character-count="2" hyphenation-remain-character-count="2">
  ab characteristically
</fo:block>

<!-- Allow breaks after listed punctuation for data strings without spaces -->
<fo:block margin-right="150mm" break-after-punctuation=",;">abc,efg,12356;445</fo:block>

<!-- Optional invisible break opportunity (zero-width space) -->
<fo:block>ABCDEFG&#x200B;HIJKLMN</fo:block>

<!-- Keep one line (may overflow; widen column or reduce font) -->
<fo:block wrap-option="no-wrap">INV-2026-000123456789</fo:block>
```

- `hyphenate` only applies to ASCII alpha words with en-US patterns; set `language="en" country="US"`. Tune `hyphenation-character` (default `-`), `hyphenation-push-character-count`, `hyphenation-remain-character-count`.
- `break-after-punctuation` is an inherited flashtype extension; it does not protect numeric strings (a listed comma also breaks `1,234`).
- U+200B (`&#x200B;`) is zero-width/invisible and only creates a break opportunity; useful at CJK/Latin boundaries or between code chunks.
- These properties belong on the inner `fo:block` inside table cells. Page/column break control is separate: `keep-with-next`, `keep-together`, `widows`, `orphans`, `break-before`.

## 6. Images and seal overlays

```xml
<fo:block text-align="end">
  <fo:external-graphic src="url(/abs/path/logo.png)" width="20mm"/>
</fo:block>
```

- For CLI use, prefer absolute paths or paths resolvable from the current working directory (or run x2y from the project root).
- For right-aligned seal/stamp positioned over a signature area: relative block with a negative left offset (e.g. position="relative" left="-30mm" top="-6mm"); verify bbox stays inside the printable area and does not cover key values.
- fo:signature and fo:straddle-seal are flashtype extensions; use them only when the target engine/host supports them, and validate with x2y warnings and rendered PNG pages.

## 7. Scenario checklists

Invoice/receipt:

- Exact paper size (receipt 210x140mm or measured); small margins 6-10mm; body 8-9pt, table 7.5-8.5pt, title 14-16pt bold.
- Header: logo/title/receipt-number table; key/value grid; items table with repeated header; uppercase amount; bank/signature block.
- Verify it stays one page when receipt height is tight; reduce heights/font sizes/margins instead of adding a second page.

Insurance policy:

- A4 portrait; header/footer repeated; policy number and insurer header; applicant/insured grid; coverage table with repeated header; premium total outside loop; clauses with heading keep-with-next and widows/orphans; signature/seal block at end; multiple pages with page numbers.

General long document:

- Single master + sequence; use fo:table-header for long tables; keep headings with following content; don't fake page breaks with empty blocks.

## 8. CLI verification loop

```bash
x2y doc.fo out.pdf --json
x2y template.xsl data.xml out.ofd --json
x2y out.pdf page.png --page 1 --dpi 120
x2y out.pdf out.txt
x2y out.pdf out.json
x2y info doc.fo --json
x2y fonts match "Noto Sans CJK SC" --json
```

Always check:

1. process exit code 0; warnings array should be reviewed;
2. page count matches expectation;
3. rendered PNG visually matches sample (fonts, table lines, alignment, page numbers, seals);
4. extracted text has expected content and order;
5. output is actually PDF/OFD readable by the target consumer.
