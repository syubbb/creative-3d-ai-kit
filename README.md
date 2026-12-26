# Creative 3D & AI Dev Kit (`creative-3d-ai-kit`)

一鍵安裝 **3D / Three.js / VFX / 動畫 UI / Blender MCP / 人體參數化模型 / AI Agent 開發資源** 的整合安裝包。

> 為了遵守各專案授權條款（例如 `react-bits` 的 Commons Clause 禁止重新打包散布元件原始碼）以及避免把 ~3 GB 的上游倉庫直接塞進單一 GitHub repo，本專案採用 **Manifest + 一鍵安裝腳本** 的方式：你在任何新電腦上執行一行指令，就會自動從官方來源拉齊所有開源專案、安裝統一依賴並檢查環境。

## ⚡ 一鍵安裝（Quick Start）

### macOS / Linux（直接一行執行）

```bash
curl -fsSL https://raw.githubusercontent.com/syubbb/creative-3d-ai-kit/main/install.sh | bash
```

或先 clone 再依需求選擇模式：

```bash
git clone https://github.com/syubbb/creative-3d-ai-kit.git
cd creative-3d-ai-kit

./install.sh                    # 預設模式（推薦）：安裝統一 npm 套件、mcp-for-blender CLI，並 shallow clone 開源倉庫（不含 1.7GB three.js 原始碼）
./install.sh --profile minimal  # 精簡模式：統一 npm 套件 + mcp-for-blender + 輕量倉庫
./install.sh --profile full     # 完整模式：全部 8 個開源倉庫（含 three.js 原始碼）+ 建立 GNM Python venv
./install.sh --with-gnm-all     # 額外安裝 google/GNM 完整 ML 依賴（JAX / PyTorch / TensorFlow / Mitsuba）
./install.sh --update           # 更新已安裝的倉庫與 CLI 工具
./install.sh --dry-run          # 預覽將執行的步驟，不實際下載或安裝
```

### Windows (PowerShell)

```powershell
git clone https://github.com/syubbb/creative-3d-ai-kit.git
cd creative-3d-ai-kit
powershell -ExecutionPolicy Bypass -File .\install.ps1
# 完整模式：
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Profile full
```

### 檢查安裝狀態

```bash
bash scripts/doctor.sh
```

---

## 📦 包含清單（9 項）

| # | 專案 / 來源 | 上游 GitHub 倉庫 | 類型 | 授權 | 預設安裝方式 |
|---|---|---|---|---|---|
| 1 | [MCP for Blender](https://github.com/ahujasid/mcp-for-blender) | `ahujasid/mcp-for-blender` | Python MCP Server + Blender Addon | GPL-3.0 | `uv tool install mcp-for-blender` + clone 到 `vendor/mcp-for-blender` |
| 2 | [Three.js](https://github.com/mrdoob/three.js) | `mrdoob/three.js` | JavaScript 3D 函式庫（`dev` 分支，~1.7 GB） | MIT | `npm install three`（`--profile full` 或 `--with-threejs-source` 才會 clone 完整原始碼） |
| 3 | [God's Eye View](https://github.com/bilawalsidhu/gods-eye-view) | `bilawalsidhu/gods-eye-view` | 3D 衛星地球儀 Web App（需 Node 24） | MIT | clone 到 `vendor/gods-eye-view`（偵測到 Node 24 時自動 `npm install`） |
| 4 | [Awesome Opus 5.6 Videos](https://github.com/BeatAPI/awesome-opus-5-6-videos) | `BeatAPI/awesome-opus-5-6-videos` | 201 個專案與 23 個 Prompt 圖庫 | MIT (tooling) | clone 到 `vendor/awesome-opus-5-6-videos` |
| 5 | [00GameDevs 特效庫](https://00gamedevs.com/zh-TW/) | `00vchannel/00GameDevs-VFX-Library` | 102 個 Three.js 程序化 VFX 模組 | MIT | clone 到 `vendor/00GameDevs-VFX-Library` + npm 本地連結（相容 npm 12） |
| 6 | [React Bits](https://github.com/DavidHDev/react-bits) | `DavidHDev/react-bits` | React 動畫元件庫 + shadcn MCP Registry | MIT + Commons Clause v1.0 | clone 到 `vendor/react-bits` + `components.json` 預先註冊 `@react-bits` |
| 7 | [Motion Primitives](https://github.com/ibelick/motion-primitives) | `ibelick/motion-primitives` | React / Motion 動畫 UI 工具包 | MIT | clone 到 `vendor/motion-primitives` + `motion` npm 依賴 + `npx motion-primitives` |
| 8 | [AI SDK Agents](https://www.aisdkagents.com/?utm_source=cult-ui&utm_medium=landing&utm_content=hero-link) | （無公開單一 GitHub 倉庫） | Vercel AI SDK Blocks / Components / Skills（免費 + 付費） | 商業 / 免費方案 | 參考 [`docs/ai-sdk-agents.md`](docs/ai-sdk-agents.md)（不包含付費私有原始碼） |
| 9 | [Google GNM](https://github.com/google/GNM) | `google/GNM` | 3D 參數化人體模型與推論套件（需 Python >=3.12） | Apache-2.0 | clone 到 `vendor/GNM`（`--profile full` 建立 `.venv/gnm`，`--with-gnm-all` 裝 `.[all]`） |

---

## 🛠 常用後續指令

### Blender MCP
```bash
uvx mcp-for-blender setup       # 安裝 Blender addon 並設定 MCP client（需先安裝 Blender）
```

### React Bits（shadcn MCP / CLI）
本專案的 [`components.json`](components.json) 已預先加入 `@react-bits` registry：
```bash
npx shadcn@latest add @react-bits/SplitText-TS-TW
# 或設定 MCP server（見 mcp.example.json）
npx shadcn@latest mcp init --client claude
```

### Motion Primitives
```bash
npx motion-primitives list
npx motion-primitives add text-morph
```

### 00GameDevs VFX Library
```js
import * as THREE from 'three';
import createBlackHole from '00gamedevs-vfx/effects/black-hole';
```

### God's Eye View
需要 Node `>=24.14.0 <25`：
```bash
cd vendor/gods-eye-view
npm install
npm run dev
```

### Google GNM
```bash
# 基本環境（Python 3.12+）
./install.sh --profile full
# 或含 JAX / PyTorch / TensorFlow / Mitsuba（體積較大）
./install.sh --with-gnm-all
```

---

## 📂 檔案結構

```text
creative-3d-ai-kit/
├── manifest.json         # 所有 9 項工具的結構化清單、來源 URL、授權與安裝模式
├── install.sh            # macOS / Linux 一鍵安裝腳本
├── install.ps1           # Windows PowerShell 一鍵安裝腳本
├── scripts/doctor.sh     # 環境與安裝狀態檢查腳本
├── Makefile              # make install / install-full / update / check / clean
├── package.json          # 統一 JS 依賴（three, 00gamedevs-vfx, motion, lucide-react）
├── components.json       # shadcn/ui 設定（已註冊 @react-bits）
├── mcp.example.json      # MCP client 參考設定（mcp-for-blender + shadcn）
└── docs/ai-sdk-agents.md # AI SDK Agents 免費 / 付費安裝說明
```
