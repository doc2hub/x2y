# x2y 1.0.0 Benchmarks

English | [简体中文](benchmarks.zh-CN.md)

End-to-end CLI measurements for the x2y 1.0.0 Linux x86_64 static release binary.
Each sample includes process startup, input reading, conversion/rendering, and file output.

## Environment and method

- CPU: Intel Core Ultra 9 185H (16 vCPU)
- OS: Debian Linux, kernel 6.12.57 x86_64
- Binary: x2y 1.0.0, x86_64-unknown-linux-musl, release LTO + strip, panic=abort
- Process benchmark: 2 warm-up runs + 7 measured runs per operation; quiet output, output files persisted to a temp directory and overwritten with --force
- Fixtures: repository receipt PDF (1 page), freetext PDF (2 pages), medical-invoice XSL + XML (2 pages), and a generated 12-page FO/PDF
- Values are wall-clock milliseconds; single-machine results are indicative, not a cross-hardware guarantee

## Results

| Operation | Median (ms) | Mean (ms) | p95 (ms) | Min (ms) |
|---|---:|---:|---:|---:|
| PDF to OFD (1 page) | 80.35 | 81.25 | 86.65 | 77.45 |
| OFD to PDF (1 page) | 31.60 | 31.92 | 33.38 | 31.30 |
| PDF to PNG (1 page, 150 dpi) | 167.94 | 169.05 | 177.28 | 165.26 |
| PDF to TXT (2 pages) | 58.99 | 59.50 | 63.68 | 55.76 |
| PDF to JSON (2 pages) | 57.83 | 58.29 | 60.62 | 56.22 |
| XSL + XML to PDF (invoice, 2 pages) | 274.28 | 275.94 | 290.30 | 268.78 |
| info --json (1 page) | 43.05 | 43.09 | 45.06 | 41.05 |
| PDF to TXT (12 pages) | 141.21 | 141.92 | 148.88 | 139.07 |
| PDF to PNG x12 (72 dpi) | 144.82 | 144.82 | 149.15 | 140.38 |

## Notes

- The 12-page PDF was generated from a simple FO fixture; it measures throughput scaling rather than complex page rendering.
- Windows binaries and macOS benchmarks are not published yet. macOS x86_64 passed real-hardware smoke on macOS 12.7.6 (PingFang system font + Chinese FO/PDF roundtrip); macOS arm64 still awaits Apple Silicon validation. macOS binaries are ad-hoc signed (codesign verifies on disk), not Developer ID signed/notarized, and Gatekeeper spctl rejects until quarantine is cleared (see README).
- Apache FOP has not been benchmarked in this report; no comparative timing claims are made against FOP, Poppler, or LibreOffice.
- Performance numbers should be compared on the same machine, binary, and iteration parameters. The source benchmark harness also supports Criterion regression benchmarks and a baseline-regression script.
- The benchmark suite is part of the x2y CLI source build; 12-page FO to PDF / PDF to TXT / PDF to PNG smoke tests run in the regular CLI test suite.
