# x2y

**Fast document conversion & XSL-FO typesetting CLI — PDF, OFD, images, text.**

x2y is a single-binary command-line tool for:

- PDF ↔ OFD conversion
- PDF / OFD → PNG images (single page or all pages)
- PDF / OFD → plain text or structured JSON (pages / spans / bbox / font info)
- XSL-FO (FO) and XSL Template + XML data → PDF or OFD
- OFD merge and signature / structure verification

Input format is auto-detected from file content; output format is inferred from the output extension or `--to`. Built for scripts and AI agents: non-interactive, stable exit codes, and `--json` results.

## Install

### Linux / macOS

```bash
curl -fsSL https://raw.githubusercontent.com/flashtype193/x2y/main/install.sh | sh
```

Optional environment variables: `X2Y_VERSION`, `X2Y_TAG`, `X2Y_DOWNLOAD_BASE`, `X2Y_INSTALL_DIR` (default `~/.local/bin`).

### Windows (PowerShell)

```powershell
irm https://raw.githubusercontent.com/flashtype193/x2y/main/install.ps1 | iex
```

Optional environment variables: `X2Y_VERSION`, `X2Y_TAG`, `X2Y_DOWNLOAD_BASE`, `X2Y_INSTALL_DIR` (default `%LOCALAPPDATA%\Programs\x2y`).

### Manual download

Grab the archive for your platform from [Releases](https://github.com/flashtype193/x2y/releases), verify it against `SHA256SUMS`, and extract the `x2y` / `x2y.exe` binary:

| Platform | Target |
|---|---|
| Linux x64 | `x86_64-unknown-linux-musl` |
| Linux arm64 | `aarch64-unknown-linux-musl` |
| Windows x64 | `x86_64-pc-windows-gnu` |
| macOS x64 | `x86_64-apple-darwin` |
| macOS arm64 | `aarch64-apple-darwin` |

Every release also publishes `SHA256SUMS` and `latest.json`.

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
```

## Options

| Option | Meaning |
|---|---|
| `--to <pdf\|ofd\|png\|txt\|json>` | Output format when it cannot be inferred |
| `-o, --out <path>` | Output file or directory |
| `--page <N>` / `--pages 1-3,5` | Page selection (1-based) |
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
- **Timing**: human output appends elapsed to the result line; JSON includes `elapsedMs`.
- **Progress**: multi-page image/text work prints a progress bar on stderr (`rendering [###---] 3/12 (25%)`); auto when stderr is a terminal, force/disable with `--progress` / `--no-progress`.
- **Multi-output summary**: human output prints one summary line (`first-path (+N more): format | total page(s) | total bytes | elapsed: ...`); `--json` lists every output plus `summary`.
- **Bundled licenses**: run `x2y licenses` (or `--section repo|binary|third-party|fonts`, `--json`) to print the bundled repository, binary, third-party and font licenses offline.
- **Fonts are loaded on demand**: no disk font cache, no full system font scan, no eager loading. Resolution order: `--font-dir` → OS family query → bundled OFL fallback. Missing families warn and fall back unless `--strict-fonts` is set.
- **Public binaries bundle only OFL fallback fonts**; PDF Standard 14 replacement does not require AGPL core14 assets.

## AI skills

- `skills/x2y/SKILL.md`: installation, commands, options, error handling, font rules and verification workflow for AI agents.
- `skills/x2y-fo/SKILL.md` (+ `references/fo-patterns.md`): how to author XSL-FO and XSLT-FO templates that render cleanly with x2y (page masters, headers/footers, page numbers, tables, data loops, fonts, images/seals).

## Repository scope and license

- This repository hosts release binaries, installers, documentation, and the AI skill. The x2y engine/core source is not included here.
- Scripts and documentation in this repository are licensed under MIT (see `LICENSE`).
- Prebuilt binaries are subject to `BINARY-LICENSE.md`.
- Third-party components and bundled fallback fonts are listed in `THIRD_PARTY_NOTICES.md` and `licenses/`.
