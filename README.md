# x2y

English | [简体中文](README.zh-CN.md)

**One static binary for PDF ↔ OFD, PNG / TXT / JSON extraction, and XSL-FO → print-ready PDF / OFD.**

No JVM, no browser runtime, no LibreOffice: content-based input detection, automatic output naming,
structured JSON results with elapsed timing, page progress, and on-demand fonts with bundled OFL fallback.
Built for scripts, CI pipelines, and AI agents (install skills are included under skills/).

![x2y demo](docs/demo.gif)

One-line install:

~~~bash
curl -fsSL https://raw.githubusercontent.com/doc2hub/x2y/main/install.sh | sh
~~~

Windows PowerShell:

~~~powershell
irm https://raw.githubusercontent.com/doc2hub/x2y/main/install.ps1 | iex
~~~

## Why x2y (vs pdftotext / LibreOffice / Apache FOP)

| Task / constraint | x2y | pdftotext / Poppler | LibreOffice headless | Apache FOP |
|---|---|---|---|---|
| PDF ↔ OFD | Yes — auto-detected, one command | No | No | No |
| PDF / OFD → PNG, TXT, structured JSON | Yes — page/span/bbox/font JSON, progress, timing | PDF text/PNG via separate tools, no rich JSON | Not the primary workflow | No (PNG is an FO render output, not PDF/OFD input) |
| XSL-FO (FO) or XSLT + XML → PDF / OFD | Yes — PDF and OFD output | No | No native XSL-FO pipeline | XSL-FO → PDF/PS/PNG/RTF etc.; no OFD; XSLT usually external |
| Deployment | One static binary; no JVM/browser/office runtime | Multiple native CLI tools | Large office suite runtime | JVM + FOP distribution + font/config setup |
| Script / CI / AI agent ergonomics | Stable exit codes, --json, deterministic naming, progress, elapsed, offline licenses | Varies per tool | Heavy / stateful for batch pipelines | Java server/CLI; no unified JSON/progress/OFD pipeline |
| Best fit | PDF/OFD interchange, rendering, extraction, FO/XSLT-FO typesetting | Simple PDF text/image extraction | Office documents | Mature XSL-FO → PDF rendering in Java stacks |

Use the right tool for the job: Poppler is great for simple PDF text/image extraction, LibreOffice is great for office documents, Apache FOP is a mature standards-focused XSL-FO renderer for Java environments, and x2y is a single static CLI that also handles PDF/OFD interchange, page rendering, structured extraction, and XSL-FO/XSLT-FO output to PDF or OFD.

## What it does

- PDF ↔ OFD conversion
- PDF / OFD → PNG images (single page or all pages)
- PDF / OFD → plain text or structured JSON (pages / spans / bbox / font info)
- XSL-FO (FO) and XSL Template + XML data → PDF or OFD
- Encrypted PDF opening with --password / --password-file
- PDF / OFD merge (same format) and split (`--pages` extraction or one file per page), plus signature / structure verification
- Offline bundled license notice command (x2y licenses)

Input format is detected from file content; output format is inferred from the output extension or --to. Built for scripts and AI agents: non-interactive, stable exit codes, and --json results.

## Performance

Measured end-to-end on Linux x86_64 with the 1.0.0 static release binary (median of 7 runs, including process startup and output writes):

| Operation | Median |
|---|---:|
| PDF to OFD (1 page) | 80 ms |
| OFD to PDF (1 page) | 32 ms |
| PDF to PNG (1 page, 150 dpi) | 168 ms |
| PDF to TXT / JSON (2 pages) | 58 ms |
| XSL + XML to PDF (2 pages) | 274 ms |
| PDF to TXT (12 pages) | 141 ms |
| PDF to PNG x12 (72 dpi) | 145 ms |

See [full benchmark details and methodology](docs/benchmarks.md). Windows and macOS benchmarks are not published yet.

*The 12-page figure uses a simple text-only FO-generated PDF at 72 dpi, while the 1-page PNG figure is a receipt page at 150 dpi with raster/vector content. They are not directly comparable; see the benchmark notes for details.*

## Install

### Linux / macOS

```bash
curl -fsSL https://raw.githubusercontent.com/doc2hub/x2y/main/install.sh | sh
```

Optional environment variables: `X2Y_VERSION`, `X2Y_TAG`, `X2Y_DOWNLOAD_BASE`, `X2Y_INSTALL_DIR` (default `~/.local/bin`).

### Windows (PowerShell)

```powershell
irm https://raw.githubusercontent.com/doc2hub/x2y/main/install.ps1 | iex
```

Optional environment variables: `X2Y_VERSION`, `X2Y_TAG`, `X2Y_DOWNLOAD_BASE`, `X2Y_INSTALL_DIR` (default `%LOCALAPPDATA%\Programs\x2y`).

### Manual download

Grab the archive for your platform from [Releases](https://github.com/doc2hub/x2y/releases), verify it against `SHA256SUMS`, and extract the `x2y` / `x2y.exe` binary:

| Platform | Target |
|---|---|
| Linux x64 | `x86_64-unknown-linux-musl` |
| Linux arm64 | `aarch64-unknown-linux-musl` |
| Windows x64 | `x86_64-pc-windows-gnu` |
| macOS x64 | `x86_64-apple-darwin` |
| macOS arm64 | `aarch64-apple-darwin` |

Every release also publishes `SHA256SUMS` and `latest.json`.

**macOS Gatekeeper note:** macOS binaries are ad-hoc signed but not Developer ID signed or notarized. If macOS blocks a downloaded binary, clear the quarantine flag after installing:

```bash
xattr -d com.apple.quarantine ~/.local/bin/x2y
```

Or allow it in System Settings → Privacy & Security. macOS x86_64 (macOS 12.7.6) has passed real-hardware smoke tests: doctor, system PingFang SC lookup, Chinese FO → PDF → TXT, --font-dir + --strict-fonts, and verify --json errors. macOS arm64 (Apple Silicon, GitHub `macos-15-arm64` runner) has passed smoke tests: archive SHA-256 / `latest.json` verification, `x2y 1.0.1` doctor (`arch=aarch64`), system CJK lookup (`Hiragino Sans GB`), Chinese XSL AVT / `xsl:attribute` FO → PDF → TXT, and OFD `merge --out`. codesign verifies the ad-hoc signature on disk; spctl still rejects until quarantine is cleared.

## Quick start

```bash
x2y report.pdf report.ofd              # PDF -> OFD
x2y report.ofd report.pdf              # OFD -> PDF
x2y report.pdf report.txt              # PDF -> text
x2y report.pdf report.json             # PDF -> structured text JSON
x2y report.pdf page1.png --page 1 --dpi 150
x2y report.pdf pages/ --all-pages --dpi 150
x2y report.pdf --to ofd                # auto-named report.ofd

x2y template.fo out.pdf                # XSL-FO -> PDF / OFD
x2y template.xsl data.xml out.pdf      # XSL template + XML data -> PDF / OFD
x2y data.xml --xsl template.xsl --to pdf

x2y info report.pdf --json             # inspect format, pages, page size, fonts
x2y doctor --json                      # environment self-check
x2y fonts match "Noto Sans CJK SC" --json
x2y licenses
x2y licenses --section third-party
x2y licenses --json

x2y merge a.pdf b.pdf --out merged.pdf   # merge PDFs (or OFDs)
x2y split merged.pdf --pages 1-2,5 --out pages.pdf
x2y split merged.pdf --out pages/        # one file per page
```

## Options

| Option | Meaning |
|---|---|
| `--to <pdf\|ofd\|png\|txt\|json>` | Output format when it cannot be inferred |
| `-o, --out <path>` | Output file or directory (conversions, merge, split) |
| `--page <N>` / `--pages 1-3,5` | Page selection (1-based; also used by `split`) |
| `--all-pages` | Process all pages |
| `--dpi <N>` | Image rendering DPI (default 150) |
| `--data <xml>` | Data XML for an XSL template |
| `--xsl <file>` | XSL template when input is XML data |
| `--password <text>` / `--password-file <file>` | PDF opening password (user or owner); prefer the file form to keep secrets out of shell history |
| `--font-dir <dir>` | Extra font directory (repeatable, highest priority) |
| `--no-system-fonts` | Skip OS font lookup (explicit dirs + bundled OFL only) |
| `--strict-fonts` | Fail when a requested font family is missing |
| `-f, --force` | Overwrite existing output files |
| `--json` | Print structured result JSON to stdout |
| `--quiet` | Suppress human-readable output |
| `--progress` / `--no-progress` | Force or disable page progress bar on stderr |

## Behavior

- **Format detection is content-based**: PDF (`%PDF-`), OFD (ZIP with `OFD.xml`), XML root `fo:root` vs `xsl:stylesheet`. Extension is only a fallback hint.
- **Output naming**: same directory/stem with the target extension; multi-page images use `<stem>.pNNN.png`. Existing files are refused unless `--force`.
- **Exit codes**: `0` success, `1` processing failure, `2` invalid arguments or ambiguous output intent.
- **JSON results**: success returns `{ ok, inputFormat, outputs: [...], summary: { files, pages, bytes }, warnings, elapsedMs }`; failures return `{ ok: false, error: { code, message } }`.
- **merge / split**: support `--json`, `--force`, and `--password`/`--password-file` (PDF). `merge` requires PDF or OFD inputs of one format (mixing formats is a usage error); default output is `<first-stem>.merged.<pdf|ofd>`. `split` with `--pages` extracts selected pages into one document (default `<stem>.split.<pdf|ofd>`); without `--pages` it writes one file per page (`<stem>.pNNN.<pdf|ofd>`, or inside the `--out` directory). Signed PDFs are refused for split and as the first merge input; encrypted PDFs are written decrypted with a warning.
- **verify**: human-readable output only; it does not accept --json (exit code 2 with a clear message). JSON is supported by conversions, merge, split, info, doctor, fonts, and licenses.
- **Timing**: human output appends elapsed to the result line; JSON includes `elapsedMs`.
- **Progress**: multi-page image/text work prints a progress bar on stderr (`rendering [###---] 3/12 (25%)`); auto when stderr is a terminal, force/disable with `--progress` / `--no-progress`.
- **Multi-output summary**: human output prints one summary line (`first-path (+N more): format | total page(s) | total bytes | elapsed: ...`); `--json` lists every output plus `summary`.
- **Bundled licenses**: run `x2y licenses` (or `--section repo|binary|third-party|fonts`, `--json`) to print the bundled repository, binary, third-party and font licenses offline.
- **Fonts are loaded on demand**: no disk font cache, no eager loading. Resolution order: --font-dir → OS family query (fontconfig on Linux; fontconfig if present or macOS font database fallback on macOS; registry on Windows) → bundled OFL fallback. Missing families emit a CRITICAL warning and fall back unless --strict-fonts is set. Recommended for CJK: always pass --font-dir <static-fonts> --strict-fonts. Rendering/extraction exits 1 with text_rendering_incomplete if glyphs/text are skipped. Font directories are indexed once per process using memory-mapped metadata (no disk cache); only the selected face file is loaded. Supported containers: .ttf, .ttc, static .otf (CFF/CFF1); localized family aliases are matched and best weight/style face is selected; variable fonts (fvar) are skipped/rejected and CFF2 subsetting is unsupported (instantiate a static wght=400 instance).
- **Public binaries bundle only OFL fallback fonts**; PDF Standard 14 replacement does not require AGPL core14 assets.

## AI skills

- `skills/x2y/SKILL.md`: installation, commands, options, error handling, font rules and verification workflow for AI agents.
- `skills/x2y-fo/SKILL.md` (+ `references/fo-patterns.md`): how to author XSL-FO and XSLT-FO templates that render cleanly with x2y (page masters, headers/footers, page numbers, tables, data loops, fonts, images/seals).

## Repository scope and license

- This repository hosts release binaries, installers, documentation, and the AI skill. The x2y engine/core source is not included here.
- Scripts and documentation in this repository are licensed under MIT (see `LICENSE`).
- Prebuilt binaries are subject to `BINARY-LICENSE.md`.
- Third-party components and bundled fallback fonts are listed in `THIRD_PARTY_NOTICES.md` and `licenses/`.
