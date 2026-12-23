# flashtype extension attributes & elements (x2y / FO)

flashtype implements XSL-FO 1.1 plus a set of extensions. Extension properties and elements use the **standard `fo:` namespace and local names** — there is **no `ft:` prefix** for layout extensions (for example `border-complete="true"`, not `ft:border-complete`). The `ft:` namespace is reserved for editor identity metadata such as `ft:oid`, `ft:text`, `ft:name`; do not rely on those for plain x2y output.

Check the x2y JSON `warnings` array and rendered PNGs after using any extension — unknown/unsupported attributes are ignored silently.

## 1. Tables and page breaks

### 1.1 `border-complete` — close borders at page breaks

Hosts: `fo:table` and `fo:block`. Values: `true` | `false` (default `false`).

```xml
<fo:table table-layout="fixed" width="180mm" border-collapse="collapse"
          border-complete="true">
  <fo:table-column column-width="20mm"/>
  <fo:table-column column-width="160mm"/>
  <fo:table-header>
    <fo:table-row>
      <fo:table-cell border="0.5pt solid #333" padding="1.5mm"><fo:block font-weight="bold">No.</fo:block></fo:table-cell>
      <fo:table-cell border="0.5pt solid #333" padding="1.5mm"><fo:block font-weight="bold">Item</fo:block></fo:table-cell>
    </fo:table-row>
  </fo:table-header>
  <fo:table-body>
    <!-- many rows (or rows with number-rows-spanned) -->
  </fo:table-body>
</fo:table>
```

- Default `false`: a split table/block draws its outer `before` border only on its first fragment and `after` border only on its last fragment, so page-break edges can look open.
- `true`: **every page fragment draws all four sides** (first-page bottom and continuation-page top are closed). For tables with `number-rows-spanned` cells continuing across pages, it also closes the break on the rowspan continuation fragment.
- Only affects drawing; layout/page breaks/heights are unchanged. Combine with `border-collapse="collapse"` so shared cell borders stay single.
- `fo:block` host works the same for a multi-page bordered block.

### 1.2 `omit-on-first-page` / `omit-on-last-page` — continuation hint rows

Hosts: `fo:table-row` (row-level, private extension; not inherited). Values: `true` | `false`.

```xml
<fo:table table-layout="fixed" width="180mm" border-collapse="collapse"
          border-complete="true">
  <fo:table-column column-width="15mm"/>
  <fo:table-column column-width="105mm"/>
  <fo:table-column column-width="60mm"/>
  <fo:table-header>
    <!-- shown only on continuation pages; hidden on the table's first page -->
    <fo:table-row omit-on-first-page="true">
      <fo:table-cell number-columns-spanned="3" border="0.5pt solid #333" padding="1.2mm">
        <fo:block font-size="8pt">接上表</fo:block>
      </fo:table-cell>
    </fo:table-row>
    <fo:table-row>
      <fo:table-cell border="0.5pt solid #333" padding="1.5mm"><fo:block font-weight="bold">No.</fo:block></fo:table-cell>
      <fo:table-cell border="0.5pt solid #333" padding="1.5mm"><fo:block font-weight="bold">Item</fo:block></fo:table-cell>
      <fo:table-cell border="0.5pt solid #333" padding="1.5mm"><fo:block font-weight="bold">Amount</fo:block></fo:table-cell>
    </fo:table-row>
  </fo:table-header>
  <fo:table-body>
    <!-- body rows -->
  </fo:table-body>
  <fo:table-footer>
    <!-- shown on non-final pages; hidden on the table's last page -->
    <fo:table-row omit-on-last-page="true">
      <fo:table-cell number-columns-spanned="3" border="0.5pt solid #333" padding="1.2mm">
        <fo:block font-size="8pt">接下表</fo:block>
      </fo:table-cell>
    </fo:table-row>
  </fo:table-footer>
</fo:table>
```

- The omitted row takes **zero height** on that page (no blank strip).
- Typical use: `接上表` row first inside `fo:table-header`; `接下表` row inside `fo:table-footer`. Keep the hint row's cells styled as needed (often no border or light border).

## 2. Text, line breaking and page numbers

### 2.1 `break-after-punctuation` (inherited)

Value: a string of characters, for example `",;"`. Each listed character becomes a legal line-break point after it. Default empty (standard UAX #14 only).

```xml
<fo:block margin-right="150mm" break-after-punctuation=",;">
  abc,efg,12356;445
</fo:block>
```

- Useful for punctuation-separated data strings that otherwise overflow as one token.
- No numeric protection: listing `,` also allows breaking `1,234`.
- Can be set on `fo:page-sequence`, `fo:block`, or any ancestor that inherits it.

### 2.2 `text-orientation`

Values: `mixed` | `upright` | `sideways` — controls orientation of non-CJK characters (Latin/digits) in vertical writing (`writing-mode="tb-rl"` etc.). Put on the vertical block/ancestor.

### 2.3 `slot` on `fo:page-number`

```xml
<fo:block>Page <fo:page-number slot="4"/></fo:block>
```

Reserves the width of N digits (`0` advances at current font) in **body-flow** page-number elements so a growing folio does not reflow the line. Header/footer static content is re-laid out with the real folio and does not need it.

## 3. TOC / bookmarks (extension elements)

A TOC is built from the bookmark tree, and the TOC page-sequence is deferred to the **first** `fo:page-sequence` so real body page numbers are known.

```xml
<fo:root xmlns:fo="http://www.w3.org/1999/XSL/Format">
  <fo:layout-master-set>...</fo:layout-master-set>

  <!-- TOC sequence: must be the first page-sequence -->
  <fo:page-sequence master-reference="A4" deferred="true" initial-page-number="1">
    <fo:flow flow-name="xsl-region-body">
      <fo:block font-size="16pt" font-weight="bold">Contents</fo:block>
      <fo:toc break-before="page"/>
    </fo:flow>
  </fo:page-sequence>

  <!-- Body sequence: folio starts at 1 independently -->
  <fo:page-sequence master-reference="A4" id="doc-body" initial-page-number="1">
    <fo:flow flow-name="xsl-region-body">...</fo:flow>
  </fo:page-sequence>
</fo:root>
```

- `deferred` on the first page-sequence suspends it until body pagination finishes; TOC page numbers are actual body folios; body folio numbers are not shifted by TOC pages.
- Put bookmark entries in `<fo:bookmark-tree>` (e.g. inside the TOC sequence or `fo:declarations` as your document allows) with `fo:bookmark internal-destination`; `fo:toc` is block-level, EMPTY, and expands into one row per bookmark.
- `<fo:bookmark-tree preset="technical">` applies a built-in multi-level numbering/TOC style. Explicit `<fo:outline-level outline-level="1" ...>` wins over `preset`; optional `max-level` and `toc-level-indent` tune depth/indent.
- `fo:toc` accepts normal block pagination props (`break-before`, `space-*`) and can span multiple pages.
- TOC sequence can draw its own folio via `<fo:page-number/>` in its flow (its own folio domain, e.g. `format="i"`).

## 4. Inserting external PDF/OFD pages: `fo:external-pages`

Only valid as a **block-level child of `fo:flow`**. The current page-sequence keeps generating headers/footers/page numbers for the inserted pages.

```xml
<fo:flow flow-name="xsl-region-body">
  <fo:external-pages layout="page"
    crop-top="12mm" crop-bottom="12mm" crop-left="0mm" crop-right="0mm"
    fit="contain" align="center" cleanup="clip" compress="auto"
    page-number-policy="count" keep-annots="false">
    <fo:external-source src="ft-doc:doc_xxx" pages="1-3"/>
  </fo:external-pages>
  <fo:block>Following text...</fo:block>
</fo:flow>
```

Parent `fo:external-pages` attributes:

| Attribute | Default | Meaning |
|---|---|---|
| `layout` | `page` | `page`: each source page occupies its own full page (default; keeps page mapping). `stack`: explicit N-up vertical stacking only. |
| `crop-top/bottom/left/right` | `0` | Crop the source page; children may override. |
| `fit` | `contain` | Fit source page inside the body box. |
| `align` | `center` | Alignment when fitting. |
| `cleanup` | `clip` | Content cleanup mode (e.g. `clip`, `remove-outside`). |
| `compress` | `auto` | Flate compression of imported content (`none` keeps stream raw). |
| `gap` | `0` | Gap in `stack` layout. |
| `page-number-policy` | `count` | `count` or `skip` for folio progression. |
| `keep-annots` | `false` | Keep source annotations/links where supported. |

Child `fo:external-source`: required `src="ft-doc:<key>"`; `pages` supports `all`, single, range `1-3`, list, `odd`/`even`, open ranges (`2-`, `-3`); optional `crop-*`, `content-height` (stack only), `fit`, `cleanup`, `compress` override the parent.

## 5. Signatures and seals

### 5.1 `fo:signature` — ordinary seal anchor (inside `fo:block`)

```xml
<fo:block text-align="end">
  <fo:signature width="40mm" height="40mm"
                relative-position="relative" left="-30mm" top="-6mm" rotate="-5"/>
</fo:block>
```

- Inline, zero-size anchor: does not consume line width or height; width/height are display size for the seal image/preview.
- `relative-position="relative"` is required for `left`/`right`/`top`/`bottom` offsets to take effect.
- `rotate` (degrees, clockwise positive) rotates the seal image around the anchor center.
- The actual signature value is produced by the signing/export layer using the anchor (host editor workflow adds `ft:oid` for binding); plain x2y FO does not embed a cryptographic signature by itself.

### 5.2 `fo:straddle-seal` — cross-page (straddle) seal in `fo:declarations`

```xml
<fo:root xmlns:fo="http://www.w3.org/1999/XSL/Format">
  <fo:declarations>
    <fo:straddle-seal id="straddle-main" src="url(ft-asset:demo.seal)"
      width="40mm" height="40mm"
      edge="right" edge-inset="0mm" align="center"
      pages="all" overlap="0mm"/>
  </fo:declarations>
  <fo:layout-master-set>...</fo:layout-master-set>
  <fo:page-sequence master-reference="A4">...</fo:page-sequence>
</fo:root>
```

- Document-level declaration, not flow content; requires multi-page documents (single page should use `fo:signature`).
- Attributes: `id`, `src`, `width`/`height`, `edge` (`left/right/top/bottom/alternate`), `edge-inset`, `align`, `pages` (same range syntax plus `first`/`last`/`last-N`), `sequences`, `slice-width`/`slice-width-min`/`slice-width-max`, `overlap`, `edge-angle`, `z`, offsets (`offset-along`, `offset-across`, `offset-step-*`, `offset-mode`), `slice-overflow`, `clip`.
- Slice width defaults to full seal extent / selected page count; `overlap` expands adjacent slices without scaling the seal.

## 6. Document permissions: `fo:doc-permissions`

Inside `fo:declarations`; at most one per export format. Values must be literals after XSLT evaluation (no unresolved `{...}`).

```xml
<fo:declarations>
  <fo:doc-permissions format="pdf" encryption="AES-256"
    open-password="open-secret" owner-password="owner-secret"
    print="true" print-high-res="false" copy="false" edit="false"
    annotate="false" forms="false" accessibility="true" assemble="false"/>
  <fo:doc-permissions format="ofd" print="false" copy="false"/>
</fo:declarations>
```

- Attributes: `format` (`pdf` | `ofd`, required), `encryption`, `open-password`, `owner-password`, and the 8 permission bits `print`, `print-high-res`, `copy`, `edit`, `annotate`, `forms`, `accessibility`, `assemble`.
- Omitting a bit leaves it allowed; `false` denies. Dynamic passwords/permissions should be written as XSLT AVTs that resolve to final literals in the FO.

## 7. Deferred block-container (fixed-height island)

```xml
<fo:block-container deferred="true" height="120mm" line-height="1.4">
  <fo:block>Index entries with page numbers generated after pagination...</fo:block>
</fo:block-container>
```

- `deferred` is only for `fo:block-container`; `height` must be explicit and > 0; content is laid out in a second pass after global page numbers are known.
- No nested deferred containers; not allowed inside the deferred TOC page-sequence; horizontal writing only.
- Useful for index page citation lists whose final page numbers/width are unknown in pass 1; ordinary body must keep the reserved slot fixed.

## 8. Editor-only identity attributes (not layout)

`ft:oid`, `ft:text`, `ft:name`, `ft:source-*`, `ft:version` belong to the visual editor / workspace workflow. They are stripped from published output or have no layout effect; standalone x2y FO/XSL templates do not need them. Extension properties listed above are written **without** the `ft:` prefix.

## 9. Quick verification checklist

```bash
x2y doc.fo doc.pdf --json
x2y doc.pdf p1.png --page 1 --dpi 120 --force
x2y doc.pdf doc.txt --force
x2y doc.pdf doc.json --to json --force
```

- Inspect `warnings` and exit code; unsupported attributes/elements may be ignored without an error.
- For page-break borders: render every page around the break and check top/bottom horizontal lines (especially rowspan cells).
- For TOC: verify TOC pages stay before body and body folio starts as configured.
- For external pages: check page count/crop/fit and that following blocks resumed correctly.
- For seals/signatures: verify anchor placement on the exported PDF/OFD, not only the template preview.
