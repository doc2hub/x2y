# Changelog

## 1.0.1 (2026-12-23)

- Fix XSLT font resolution when `font-family` is produced by `xsl:variable` / AVT (`{$font}`) or `xsl:attribute`: resolve fonts from the transformed FO instead of the raw stylesheet, so CJK text and symbols are no longer silently dropped.

## 1.0.0 (2026-12-22)

- Initial public release of the unified `x2y` CLI.
- Auto-detected conversions: PDF/OFD ↔ PDF/OFD, PDF/OFD → PNG / TXT / JSON, FO / XSL+XML → PDF/OFD.
- On-demand font resolution with system font query and bundled OFL fallback.
- Structured `--json` output and stable exit codes.
- Windows, Linux, and macOS release targets.
