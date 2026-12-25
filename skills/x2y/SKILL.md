---
name: x2y
description: Convert and inspect PDF/OFD documents and render XSL-FO / XSL templates with the x2y CLI (PDF<->OFD, PDF/OFD to PNG/TXT/JSON, FO/XML to PDF/OFD). Use when a task involves document format conversion, page rendering, text extraction, or XSL-FO typesetting.
---

# x2y CLI

x2y is a single-binary command-line tool for PDF/OFD conversion, rendering, text extraction, and XSL-FO typesetting. It auto-detects input format from content and infers conversion direction from the output path or --to.

For authoring XSL-FO / XSLT-FO templates that render with x2y, also read the fo-authoring skill: skills/x2y-fo/SKILL.md (and its references/fo-patterns.md).

## Install / locate the binary

Check first:

~~~bash
command -v x2y && x2y --version || true
~~~

If missing, install from GitHub Releases:

Linux / macOS:
~~~bash
curl -fsSL https://raw.githubusercontent.com/doc2hub/x2y/main/install.sh | sh
~~~

Windows PowerShell:
~~~powershell
irm https://raw.githubusercontent.com/doc2hub/x2y/main/install.ps1 | iex
~~~

Package-manager wrappers (npm/Homebrew/Scoop) are not published yet; use the install scripts or download the matching archive from the GitHub Release:
- Linux x64: x2y-<version>-x86_64-unknown-linux-musl.tar.gz
- Linux arm64: x2y-<version>-aarch64-unknown-linux-musl.tar.gz
- Windows x64: x2y-<version>-x86_64-pc-windows-gnu.zip
- macOS x64: x2y-<version>-x86_64-apple-darwin.tar.gz
- macOS arm64: x2y-<version>-aarch64-apple-darwin.tar.gz
Verify with SHA256SUMS from the same release. Mirror override: X2Y_DOWNLOAD_BASE=<asset-dir-url>.

After install:
~~~bash
x2y doctor --json
~~~

## Core usage

One entry, no old subcommand names:

~~~bash
x2y <input...> [output] [options]
~~~

Auto-detected conversions:
- x2y report.pdf report.ofd          # PDF -> OFD
- x2y report.ofd report.pdf          # OFD -> PDF
- x2y report.pdf report.txt          # PDF -> plain text (form-feed between pages)
- x2y report.pdf report.json         # PDF -> structured pages/spans/bbox/font
- x2y report.pdf page1.png --page 1 --dpi 150
- x2y report.pdf pages/ --all-pages --dpi 150   # pages/report.p001.png...
- x2y report.pdf --to ofd            # auto-name report.ofd
- x2y template.fo out.pdf
- x2y template.xsl data.xml out.pdf  # XSL-FO template + XML data
- x2y template.xsl data.xml out.ofd
- x2y data.xml --xsl template.xsl --to pdf

Inspection / environment:
~~~bash
x2y info report.pdf --json
x2y doctor --json
x2y fonts match "Noto Sans CJK SC" --json
x2y verify signed.ofd --trust cert.der
x2y merge a.pdf b.pdf --out merged.pdf
x2y merge a.ofd b.ofd --out merged.ofd
x2y split merged.pdf --pages 1-2,5 --out pages.pdf
x2y split merged.pdf --out pages/
~~~

Options:
- --to <pdf|ofd|png|txt|json>  output format when not inferable from output suffix
- -o, --out <path>             output file or directory (conversions, merge, split)
- --page N | --pages 1-3,5     page selection (1-based)
- --all-pages                  render/extract all pages (images/text)
- --dpi N                      image DPI (default 150)
- --data <xml>                 data XML for an XSL template
- --xsl <file>                 template when input is XML data
- --password <text>             PDF opening password (user or owner)
- --password-file <file>        read PDF password from file (preferred)
- --font-dir <dir>             extra font dir (repeatable; highest priority)
- --no-system-fonts            disable OS font lookup (use explicit dirs + bundled OFL)
- --strict-fonts               fail instead of fallback when a family is missing
- -f, --force                  overwrite existing outputs (default: refuse)
- --json                       structured JSON result on stdout
- --quiet                      suppress human-readable output
- --progress / --no-progress   force or disable page progress on stderr

## Rules and behavior

- Input format is detected by content magic (%PDF-, OFD ZIP with OFD.xml, XML root fo:root vs xsl:stylesheet), not extension.
- Output format comes from output suffix or --to; if ambiguous, x2y fails with exit code 2 instead of guessing.
- Default output path: same directory and stem, new extension. Multi-page images use <stem>.pNNN.png. Existing outputs are not overwritten unless --force.
- Exit codes: 0 success, 1 processing failure (missing/corrupt input, conversion/render/typeset error, output_exists), 2 invalid arguments or ambiguous intent.

- merge and split support --json (same result shape as conversions), --password/--password-file (PDF), and --force; verify is human-readable only and rejects --json with exit code 2.
- merge requires PDF and OFD inputs of one format (mixing formats is a usage error); the default output is <first-stem>.merged.<pdf|ofd>. split with --pages extracts the selected pages (1-based, order preserved) into one document (default <stem>.split.<pdf|ofd>); without --pages it writes one file per page (<stem>.pNNN.<pdf|ofd>, or inside the --out directory). Output format is always the input format. Signed PDFs are refused for split and as the first merge input (rewriting invalidates signatures); encrypted PDFs need --password/--password-file and are written decrypted with a warning.
- Font loss is fatal: PDF/OFD render or extraction exits 1 with text_rendering_incomplete when glyphs/text objects are skipped; FO/XSL missing families emit a CRITICAL warning unless --strict-fonts is used. For CJK use --font-dir <static fonts> --strict-fonts. Variable fonts (fvar) are skipped/rejected; instantiate a static instance.
- With --json, success returns {ok:true,inputFormat,outputs:[{path,format,pages,bytes}],summary:{files,pages,bytes},warnings,elapsedMs}; errors return {ok:false,error:{code,message}} on stdout.
- Multi-page image/text work prints a page progress bar on stderr (rendering [###---] 3/12 (25%)); default auto when stderr is a TTY, force/disable with --progress / --no-progress.
- Human output appends elapsed to a single result line. For multiple outputs (e.g. --all-pages) it prints one summary line instead of one line per file: first-path (+N more): format | total page(s) | total bytes | elapsed.
- x2y licenses prints bundled repo/binary/third-party/font licenses offline.
- Fonts are loaded on demand only: no disk cache, no full system font scan, no loading unused fonts. Resolution order: --font-dir -> OS family query (fontconfig on Linux/macOS, registry on Windows) -> bundled OFL fallback. Missing families produce warnings and fallback; use --strict-fonts to fail.
- Public builds bundle OFL fallback fonts only; PDF Standard 14 replacement does not rely on AGPL core14.

## Typical agent workflow

1. Run x2y doctor --json to confirm the environment (and whether system font query is available).
2. Run x2y info <input> --json to verify inputFormat, page count, and font families.
3. Run the conversion with an explicit output path (and --json). Check exit code and warnings; inspect outputs[].path, pages, bytes.
4. For text extraction, prefer .json when you need page/bbox/font metadata; use .txt for plain text.
5. For CJK or custom fonts, pass --font-dir <dir> containing the needed font files; do not assume CJK fonts exist in minimal containers.
6. For XSL templates, pass data XML as the second input (or --data), and choose output suffix .pdf or .ofd.
7. For encrypted PDFs, pass --password-file <file> (preferred) or --password <text>; supports user or owner passwords.

## Notes for skill packaging

- Public repository: doc2hub/x2y.
- Keep install instructions pinned-version friendly: X2Y_VERSION=<version> or X2Y_TAG=v<version>; checksum verification is built into both install scripts.
- Skill promotion surface: GitHub Release assets (SHA256SUMS + latest.json + install scripts) are the source of truth.
- Keep this skill in sync with README.md when CLI options or release targets change.
