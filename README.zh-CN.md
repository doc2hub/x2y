# x2y

[English](README.md) | **简体中文**

**一个静态二进制，完成 PDF ↔ OFD、PNG / TXT / JSON 提取，以及 XSL-FO → 可直接打印的 PDF / OFD。**

无需 JVM、浏览器运行时或 LibreOffice：按内容检测输入格式、自动推导输出命名、结构化 JSON 结果带耗时、分页进度、按需字体解析并内置 OFL 兜底字体。面向脚本、CI 流水线和 AI Agent（skills/ 下附带 AI 技能）。

![x2y 演示](docs/demo.gif)

一行安装：

~~~bash
curl -fsSL https://raw.githubusercontent.com/doc2hub/x2y/main/install.sh | sh
~~~

Windows PowerShell：

~~~powershell
irm https://raw.githubusercontent.com/doc2hub/x2y/main/install.ps1 | iex
~~~

## 为什么选 x2y（对比 pdftotext / LibreOffice / Apache FOP）

| 任务 / 约束 | x2y | pdftotext / Poppler | LibreOffice headless | Apache FOP |
|---|---|---|---|---|
| PDF ↔ OFD | 支持——内容自动检测，一条命令 | 不支持 | 不支持 | 不支持 |
| PDF / OFD → PNG、TXT、结构化 JSON | 支持——页/文本片段/bbox/字体 JSON、进度、耗时 | 通过多个工具分别做 PDF 文本/图片，无富 JSON | 非主要工作流 | 不支持（PNG 是 FO 渲染输出，不处理 PDF/OFD 输入） |
| XSL-FO（FO）或 XSLT + XML → PDF / OFD | 支持——可输出 PDF 和 OFD | 不支持 | 无原生 XSL-FO 管线 | XSL-FO → PDF/PS/PNG/RTF 等；不支持 OFD；XSLT 通常需外部处理 |
| 部署 | 单个静态二进制；无需 JVM/浏览器/Office 运行时 | 多个原生 CLI 工具 | 较大的 Office 套件运行时 | JVM + FOP 发行包 + 字体/配置 |
| 脚本 / CI / AI Agent 友好度 | 稳定退出码、--json、确定性命名、进度、耗时、离线许可输出 | 各工具口径不一 | 批量管线偏重/有状态 | Java 服务/CLI；无统一 JSON/进度/OFD 管线 |
| 最适合 | PDF/OFD 互转、渲染、提取、FO/XSLT-FO 排版 | 简单 PDF 文本/图片提取 | 办公文档处理 | Java 栈中成熟的 XSL-FO → PDF 渲染 |

按需选工具：Poppler 适合简单 PDF 文本/图片提取，LibreOffice 适合办公文档，Apache FOP 是 Java 环境中成熟、标准导向的 XSL-FO 渲染器，而 x2y 是单个静态 CLI，同时覆盖 PDF/OFD 互转、页面渲染、结构化提取，以及 XSL-FO/XSLT-FO → PDF/OFD。

## 功能

- PDF ↔ OFD 互转
- PDF / OFD → PNG 图片（单页或全部页）
- PDF / OFD → 纯文本或结构化 JSON（页 / 文本片段 / bbox / 字体信息）
- XSL-FO（FO）以及 XSL 模板 + XML 数据 → PDF 或 OFD
- 加密 PDF：使用 --password / --password-file 打开
- PDF / OFD 合并（同格式）与拆分（`--pages` 选页提取或逐页拆分）、签名与结构校验
- 离线读取内置许可声明（x2y licenses）

输入格式按文件内容检测；输出格式由输出后缀或 --to 推导。面向脚本和 AI Agent：非交互、退出码稳定、支持 --json。

## 性能

Linux x86_64 上使用 1.0.0 静态发布二进制端到端实测（7 次中位数，包含进程启动和输出写入）：

| 操作 | 中位数 |
|---|---:|
| PDF → OFD（1 页） | 80 ms |
| OFD → PDF（1 页） | 32 ms |
| PDF → PNG（1 页，150 dpi） | 168 ms |
| PDF → TXT / JSON（2 页） | 58 ms |
| XSL + XML → PDF（2 页） | 274 ms |
| PDF → TXT（12 页） | 141 ms |
| PDF → PNG ×12（72 dpi） | 145 ms |

完整基准方法与环境见 [docs/benchmarks.zh-CN.md](docs/benchmarks.zh-CN.md)（[English](docs/benchmarks.md)）。Windows 与 macOS 基准数据暂未发布。

*说明：12 页数据来自简单纯文本 FO 生成的 PDF（72 dpi）；1 页 PNG 数据是带栅格/矢量内容的回单（150 dpi），两者不可直接比较，详见基准说明。*

## 安装

### Linux / macOS

~~~bash
curl -fsSL https://raw.githubusercontent.com/doc2hub/x2y/main/install.sh | sh
~~~

可选环境变量：X2Y_VERSION、X2Y_TAG、X2Y_DOWNLOAD_BASE、X2Y_INSTALL_DIR（默认 ~/.local/bin）。

### Windows（PowerShell）

~~~powershell
irm https://raw.githubusercontent.com/doc2hub/x2y/main/install.ps1 | iex
~~~

可选环境变量：X2Y_VERSION、X2Y_TAG、X2Y_DOWNLOAD_BASE、X2Y_INSTALL_DIR（默认 %LOCALAPPDATA%\Programs\x2y）。

### 手动下载

从 [Releases](https://github.com/doc2hub/x2y/releases) 下载对应平台归档，用 SHA256SUMS 校验后解压出 x2y / x2y.exe：

| 平台 | Target |
|---|---|
| Linux x64 | x86_64-unknown-linux-musl |
| Linux arm64 | aarch64-unknown-linux-musl |
| Windows x64 | x86_64-pc-windows-gnu |
| macOS x64 | x86_64-apple-darwin |
| macOS arm64 | aarch64-apple-darwin |

每次发布同时提供 SHA256SUMS 和 latest.json。

**macOS Gatekeeper 说明：** macOS 二进制仅做了 ad-hoc 签名，未做 Apple Developer ID 签名和公证。如 macOS 拦截下载的二进制，安装后清除隔离属性：

~~~bash
xattr -d com.apple.quarantine ~/.local/bin/x2y
~~~

或在 系统设置 → 隐私与安全性 中放行。macOS x86_64（macOS 12.7.6）已通过真机 smoke：doctor、系统 PingFang SC 查找、中文 FO → PDF → TXT、--font-dir + --strict-fonts、verify --json 错误。macOS arm64（Apple Silicon，GitHub `macos-15-arm64` runner）已通过 smoke：归档 SHA-256 / `latest.json` 校验、`x2y 1.0.1` doctor（`arch=aarch64`）、系统 CJK 字体查找（`Hiragino Sans GB`）、中文 XSL AVT / `xsl:attribute` FO → PDF → TXT、OFD `merge --out`。codesign 验证磁盘上的 ad-hoc 签名有效；清除隔离前 spctl 仍拒绝。

## 快速开始

~~~bash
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

x2y info report.pdf --json             # 查看格式、页数、纸张、字体
x2y doctor --json                      # 环境自检
x2y fonts match "Noto Sans CJK SC" --json
x2y licenses
x2y licenses --section third-party
x2y licenses --json

x2y merge a.pdf b.pdf --out merged.pdf   # 合并 PDF（也可合并 OFD）
x2y split merged.pdf --pages 1-2,5 --out pages.pdf
x2y split merged.pdf --out pages/        # 每页拆成一个文件
~~~

## 选项

| 选项 | 含义 |
|---|---|
| --to <pdf\|ofd\|png\|txt\|json> | 无法从输出后缀推导时的输出格式 |
| -o, --out <path> | 输出文件或目录（转换、合并、拆分） |
| --page <N> / --pages 1-3,5 | 页选择（从 1 开始；`split` 同样使用） |
| --all-pages | 处理全部页 |
| --dpi <N> | 图片渲染 DPI（默认 150） |
| --data <xml> | XSL 模板的数据 XML |
| --xsl <file> | 输入为数据 XML 时指定 XSL 模板 |
| --password <text> / --password-file <file> | 加密 PDF 打开口令（用户或属主）；建议用文件形式避免密钥进入 shell 历史 |
| --font-dir <dir> | 额外字体目录（可重复，最高优先级） |
| --no-system-fonts | 不查询系统字体（只用显式目录 + 内置 OFL） |
| --strict-fonts | 请求字体族缺失时直接失败 |
| -f, --force | 覆盖已有输出文件 |
| --json | 向 stdout 输出结构化结果 JSON |
| --quiet | 关闭人类可读输出 |
| --progress / --no-progress | 强制开启/关闭 stderr 页进度条 |

## 行为约定

- **格式检测基于内容**：PDF（%PDF-）、带 OFD.xml 的 ZIP、XML 根为 fo:root 或 xsl:stylesheet；扩展名只作兜底提示。
- **输出命名**：默认同目录同文件名主体换目标后缀；多页图片为 <stem>.pNNN.png。已有文件默认拒绝覆盖，除非 --force。
- **退出码**：0 成功、1 处理失败、2 参数无效或输出意图不明确。
- **JSON 结果**：成功返回 { ok, inputFormat, outputs: [...], summary: { files, pages, bytes }, warnings, elapsedMs }；失败返回 { ok: false, error: { code, message } }。
- **merge / split**：支持 `--json`、`--force`、`--password` / `--password-file`（PDF）。`merge` 要求输入为同一种格式（PDF 合 PDF、OFD 合 OFD；混并报用法错），默认输出 `<first-stem>.merged.<pdf|ofd>`；`split` 带 `--pages` 时按页序提取成一份文档（默认 `<stem>.split.<pdf|ofd>`），不带时逐页拆成 `<stem>.pNNN.<pdf|ofd>`（可放 `--out` 目录）。拆页和合并首个输入带签名会被拒绝；加密 PDF 给口令后输出解密文件并告警。
- **verify**：只提供人类可读输出，不支持 --json（传入返回退出码 2 并给出明确提示）。--json 适用于转换、merge、split、info、doctor、fonts、licenses。
- **耗时**：人类可读输出把耗时并入结果行；JSON 提供 elapsedMs。
- **进度**：多页图片/文本输出在 stderr 显示页进度条（rendering [###---] 3/12 (25%)）；stderr 为终端时自动开启，可用 --progress / --no-progress 强制/关闭。
- **多输出汇总**：人类可读输出只打印一行汇总（first-path (+N more): format | total page(s) | total bytes | elapsed: ...）；--json 保留每个输出明细并附加 summary。
- **内置许可**：运行 x2y licenses（支持 --section repo|binary|third-party|fonts、--json）可离线输出仓库、二进制、第三方和字体许可。
- **字体按需加载**：无磁盘缓存、不提前加载。顺序：--font-dir → 系统字体查询（Linux 用 fontconfig；macOS 有 fontconfig 时优先，否则用 macOS 字体库回退；Windows 查字体注册表）→ 内置 OFL 兜底。缺失字体打印 CRITICAL 警告并回退（加 --strict-fonts 直接失败）；中文场景建议固定使用 --font-dir <静态字体目录> --strict-fonts。渲染/提取若发生字形或文本跳过，返回 text_rendering_incomplete 且退出码 1。字体目录每个进程只建一次索引（mmap 元数据，不落盘缓存），只加载最终选中的 face 文件。支持容器：.ttf、.ttc、静态 .otf（CFF/CFF1）；支持本地化 family 别名并择优字重/样式；可变字体（fvar）会被跳过/拒绝，CFF2 子集化不支持（请先实例化静态 wght=400 实例）。
- **公开二进制只带 OFL 兜底字体**；PDF Standard 14 替换不依赖 AGPL core14 资源。

## AI 技能

- skills/x2y/SKILL.md：面向 AI Agent 的安装、命令、选项、错误处理、字体规则与验证流程。
- skills/x2y-fo/SKILL.md（+ references/fo-patterns.md）：如何编写可用 x2y 正常渲染的 XSL-FO / XSLT-FO 模板（页面母版、页眉页脚、页码、表格、数据循环、字体、图片/印章）。

## 仓库范围与许可

- 本仓库托管发布二进制、安装脚本、文档与 AI 技能；x2y 引擎/核心源码不在本仓库。
- 本仓库脚本与文档采用 MIT 许可（见 LICENSE）。
- 预编译二进制遵循 BINARY-LICENSE.md。
- 第三方组件与内置兜底字体见 THIRD_PARTY_NOTICES.md 与 licenses/。
