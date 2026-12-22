# x2y 1.0.0 基准测试

[English](benchmarks.md) | **简体中文**

Linux x86_64 上 x2y 1.0.0 静态发布二进制端到端 CLI 测量。每次采样包含进程启动、读取输入、转换/渲染和写输出文件。

## 环境与方法

- CPU：Intel Core Ultra 9 185H（16 vCPU）
- 系统：Debian Linux，内核 6.12.57 x86_64
- 二进制：x2y 1.0.0，x86_64-unknown-linux-musl，release LTO + strip，panic=abort
- 进程基准：每个操作 2 次预热 + 7 次测量；quiet 输出，输出写到临时目录并用 --force 覆盖
- 夹具：仓库回单 PDF（1 页）、freetext PDF（2 页）、医疗发票 XSL + XML（2 页）、以及生成的 12 页 FO/PDF
- 数值为墙钟毫秒；单机数据仅供参考，不是跨硬件保证

## 结果

| 操作 | 中位数 (ms) | 均值 (ms) | p95 (ms) | 最小 (ms) |
|---|---:|---:|---:|---:|
| PDF → OFD（1 页） | 80.35 | 81.25 | 86.65 | 77.45 |
| OFD → PDF（1 页） | 31.60 | 31.92 | 33.38 | 31.30 |
| PDF → PNG（1 页，150 dpi） | 167.94 | 169.05 | 177.28 | 165.26 |
| PDF → TXT（2 页） | 58.99 | 59.50 | 63.68 | 55.76 |
| PDF → JSON（2 页） | 57.83 | 58.29 | 60.62 | 56.22 |
| XSL + XML → PDF（发票，2 页） | 274.28 | 275.94 | 290.30 | 268.78 |
| info --json（1 页） | 43.05 | 43.09 | 45.06 | 41.05 |
| PDF → TXT（12 页） | 141.21 | 141.92 | 148.88 | 139.07 |
| PDF → PNG ×12（72 dpi） | 144.82 | 144.82 | 149.15 | 140.38 |

## 说明

- 12 页 PDF 由简单 FO 夹具生成，测的是批量吞吐扩展性，不是复杂页面渲染。
- Windows 与 macOS 基准数据尚未发布。macOS x86_64 已在 macOS 12.7.6 通过真机 smoke（系统 PingFang 字体 + 中文 FO/PDF 往返）；macOS arm64 仍待 Apple Silicon 验证。macOS 二进制仅 ad-hoc 签名（codesign 验证有效）、未 Developer ID 签名/公证，清除隔离前 Gatekeeper spctl 仍拒绝（见 README）。
- 本报告未对 Apache FOP、Poppler、LibreOffice 做对比基准，不做跨工具耗时宣称。
- 性能数据应在同一机器、同一二进制、同一迭代参数下比较；源码基准套件支持 Criterion 回归基准与保存 baseline 的回归脚本。
- 12 页 FO→PDF、PDF→TXT、PDF→PNG smoke 已纳入常规 CLI 测试套件。
