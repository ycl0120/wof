# Warriors of Fate（吞食天地 II 赤壁之戰）— 全關卡 BOSS 控制外掛 (`wof_boss`)

[English](README.md) | **繁體中文** | [简体中文](README.zh-CN.md) | [日本語](README.ja.md) | [한국어](README.ko.md)

![MAME](https://img.shields.io/badge/MAME-0.289%2B-blue)
![Version](https://img.shields.io/badge/Version-0.2.0-brightgreen)
![Language](https://img.shields.io/badge/Lua-MAME%20Plugin-2C2D72)
![Hardware](https://img.shields.io/badge/Arcade-Capcom%20CPS--1-orange)
![License](https://img.shields.io/badge/License-GPL--3.0-green)

> **換你來當三國 BOSS！**
> 一個專為 Capcom 1992 年經典大型電玩 ***Warriors of Fate***（《吞食天地 II 赤壁之戰》，`wof`）製作的實驗性 MAME Lua 外掛。直接沿用 MAME 內建 **Player 1～10** 輸入設定（**完整支援鍵盤、手把與街機搖桿**），讓 2P 即時接管**第 1～9 關全部 11 位正式戰鬥 BOSS**（含夏侯惇、淳于導、徐晃的**步行／騎馬雙形態自動切換**）與 1P 單挑對戰——**完全不修改任何 1 個位元組的 ROM**！

![wof_boss 實機示範](assets/wof_boss_demo.gif)

---

## 專案理念與初衷

靈感源自 [ycl0120/tankfrce](https://github.com/ycl0120/tankfrce)，本專案將「**換你來當敵人**」的玩法帶進 CPS-1 經典橫向清版動作遊戲《吞食天地 II 赤壁之戰》。讓朋友直接操控李典（`GAIDU`）、夏侯惇（`LHAZE`）、許褚（`TARANIS`）、張遼（`KUBLAI-DAKAN`）甚至最強武將呂布（`TEMUJIN-KHAN`）與 1P 真人對決，把熟悉的通關變成充滿變數與歡笑的雙人格鬥大戰！

本專案（`v0.2.0`）透過 **Antigravity CLI** 協助進行 MC68000 逆向分析、實作與全關卡無頭實機回歸測試。所有動作均與原版 CPS-1 引擎協作，完整保留原版攻擊判定、挨打硬直、擊飛、場地邊界碰撞、音效與過關劇情。

---

## 核心特色

- **全遊戲第 1～9 關共 11 位 BOSS 完整支援（14 套形態）**：自動辨識場上任何一位關卡 BOSS（含長坂坡中頭目夏侯恩 `JERREK` 與晏明 `DASADAS`），其中夏侯惇、淳于導、徐晃更會依 `+0x63` 旗標**即時自動切換步行／騎馬兩套專屬招式白名單**。
- **原生支援 MAME P1～P10 鍵盤與搖桿**：預設綁定 **Player 2**（MAME 預設鍵盤 `R/F/D/G` 移動、`A/S/Q` 攻擊與特技；不按 2P Start 就不會叫出 2P 主角），於 MAME `Tab` 選單改鍵後立即生效。
- **原版 8 方向移動與豐富方向派生招式**：呼叫原版 `$2A=0x0C` 自由走位（`$4FE2` / `$50FE`），並將各 BOSS 經實機逐招驗證的合法 `$C0` 必殺技映射至按鈕 1～3 搭配方向鍵，全程零 68000 例外崩潰。
- **手動待機／AI 接手即時切換＆雙頭目切換**：按**按鈕 4** 可隨時切換 `MAN`（放開方向鍵原地待機並抑制 AI）與 `AI`（放開即交回原版 AI）；雙頭目同場時按**按鈕 5** 即可切換控制對象。
- **內建單挑對戰／測試專用輔助參數（`CFG`）**：
  - `FREEZE_TIMER`：凍結關卡倒數計時器（不影響過關時間獎勵結算）。
  - `NO_MINIONS`：抑制 BOSS 戰增援刷怪器，並以原版 Free List（`$14B8`）安全回收一般小兵，零槽位洩漏且絕不影響任何 BOSS。
  - `LOCK_PLAYER_HP`：場上存活玩家（1P～3P）每幀維持滿血（`104`），完整保留受擊硬直與擊飛回饋。
- **零 ROM 修改**：直接透過 `:maincpu` program 記憶體空間運作，支援 `wof` 與相容版本（`^wof`）。

---

## 全關卡支援 BOSS 與獨立出招表

每一位 BOSS 皆附有經 68000 反組譯與 MAME 0.289 無頭實機測試驗證的專屬出招表（詳見 [docs/movesets/README.md](docs/movesets/README.md)）：

| 關卡 | 世界版名稱 | 日版／三國名稱 | `id20` | 形態 | 獨立出招表 |
| :---: | :--- | :--- | :---: | :---: | :--- |
| 第 1 關 | **GAIDU** | 李典 | `0x0006` | 步行 | [01_GAIDU_moveset.md](docs/movesets/01_GAIDU_moveset.md) |
| 第 2 關 | **LHAZE** | 夏侯惇 | `0x000D` | 步行 / 騎馬 | [02_LHAZE_moveset.md](docs/movesets/02_LHAZE_moveset.md) |
| 第 3 關 | **TARANIS** | 許褚 | `0x0008` | 步行 | [03_TARANIS_moveset.md](docs/movesets/03_TARANIS_moveset.md) |
| 第 4 關 | **ATIKA** | 曹仁 | `0x000F` | 步行 | [04_ATIKA_moveset.md](docs/movesets/04_ATIKA_moveset.md) |
| 第 5 關 | **BAIDU** | 淳于導 | `0x001B` | 步行 / 騎馬 | [05_BAIDU_moveset.md](docs/movesets/05_BAIDU_moveset.md) |
| 第 5/6 關 | **JERREK** | 夏侯恩（中頭目） | `0x001C` | 步行 | [05_JERREK_moveset.md](docs/movesets/05_JERREK_moveset.md) |
| 第 5/6 關 | **DASADAS** | 晏明（中頭目） | `0x0016` | 步行 | [05_DASADAS_moveset.md](docs/movesets/05_DASADAS_moveset.md) |
| 第 7 關 | **KUBLAI-DAKAN** | 張遼 | `0x000E` | 步行 | [07_KUBLAI_DAKAN_moveset.md](docs/movesets/07_KUBLAI_DAKAN_moveset.md) |
| 第 8 關 | **KAI'BATAAR** | 徐晃 | `0x0015` | 步行 / 騎馬 | [08_KAI_BATAAR_moveset.md](docs/movesets/08_KAI_BATAAR_moveset.md) |
| 第 9 關 | **TEMUJIN-KHAN** | 呂布 | `0x001D` | 步行 | [09_TEMUJIN_KHAN_moveset.md](docs/movesets/09_TEMUJIN_KHAN_moveset.md) |
| 第 9 關(終) | **AKKILA-ORKHAN** | 曹操 | `0x0011` | 專屬投彈 | [09_AKKILA_ORKHAN_moveset.md](docs/movesets/09_AKKILA_ORKHAN_moveset.md) |

---

## 環境需求與安裝方式

### 環境需求
- **MAME**：`0.289` 或以上版本（已於 Windows 11 實測）
- **遊戲 ROM**：`wof`（Capcom CPS-1 — *Warriors of Fate* 或相容 clone 版本）
- MAME 官方網站：[https://www.mamedev.org/](https://www.mamedev.org/)

### 安裝步驟
1. Clone 或下載本儲存庫。
2. 將 `wof_boss` 資料夾複製到你的 MAME `plugins` 目錄下：
   ```text
   <MAME_DIR>\plugins\wof_boss\
   ├── init.lua
   └── plugin.json
   ```
3. 啟動 MAME 並啟用外掛：
   ```powershell
   mame wof -plugins -plugin wof_boss
   ```
   *(亦可於 MAME 介面 **Plugins** 啟用，或於 `plugin.ini` 加入 `wof_boss 1`。)*

---

## 操作方式與 HUD 說明

### 按鍵與搖桿操作（預設綁定 MAME Player 2）

| MAME 輸入設定（預設 P2） | 功能 |
| :--- | :--- |
| **`P2 Joystick（8 方向）`** | 控制鎖定 BOSS 進行 8 方向自由移動（`MAN` 模式下放開即原地待機） |
| **`P2 Button 1`（平按／左或右／下）** | 主攻擊派生：快攻／強力重擊／多段連招 |
| **`P2 Button 2`（平按／左或右／上／下）** | BOSS 必殺技：高速衝鋒、投彈／遠程、高躍重劈、最強必殺 |
| **`P2 Button 3`** | 原版跳躍（李典）或各 BOSS 招牌飛躍／突進特技 |
| **`P2 Button 4`** | 即時切換「完全手動待機（`MAN`）」↔「放開交回 AI（`AI`）」 |
| **`P2 Button 5`** | 雙頭目同場時循環切換控制目標 |

**改鍵方式**：遊戲中按 **`Tab` → `Input Settings` → `Input Assignments (general)` → `Player 2 Controls`**，設定完立即生效。

### 右下角精簡狀態 HUD
```text
AST[T- M- HP+]
P2:TEMUJIN[MAN] SLASH  HP:624
```
- `AST[T- M- HP+]`（僅於開啟任一輔助參數時顯示）：依序代表停止倒數（`T-`）、不出小兵（`M-`）、玩家滿血（`HP+`）。
- `P2:TEMUJIN*[MAN]`：綁定玩家、當前鎖定 BOSS 名稱（附 `*` 表示騎馬形態）與操作模式。
- `SLASH HP:624`：當前動作名稱與即時血量。

---

## 可調參數（`CFG`）

可直接編輯 [`wof_boss/init.lua`](wof_boss/init.lua) 頂部的 `CFG` 區塊：

| 參數 | 預設值 | 說明 |
| :--- | :---: | :--- |
| `CONTROL_PLAYER` | `2` | 綁定的 MAME 玩家編號（`1..10`） |
| `ATK1_BUTTON` / `ATK2_BUTTON` / `JUMP_BUTTON` | `1` / `2` / `3` | 主攻、必殺、跳躍／特技按鈕編號 |
| `MODE_BUTTON` / `SWITCH_BUTTON` | `4` / `5` | 模式切換與雙頭目切換按鈕編號 |
| `MANUAL_HOLD` | `true` | `true` = 放開方向鍵原地待機並抑制 AI；`false` = 交回原版 AI |
| `AUTO_ATK_SUPPRESS` | `true` | 手動操控期間維持 `+0xA4 = 0x30` 抑制原版 AI 自動出招 |
| `FREEZE_TIMER` | `false` | 設為 `true` 凍結遊戲倒數計時器（不會 Time Over） |
| `NO_MINIONS` | `false` | 設為 `true` 禁止出小兵（抑制刷怪器＋安全回收一般小兵） |
| `LOCK_PLAYER_HP` | `false` | 設為 `true` 場上玩家（1P～3P）每幀維持滿血（`104`） |
| `BOX_HIDE_SECONDS` | `1.5` | 鎖定框顯示秒數（`0` = 永不消失） |
| `HUD_ENABLED` | `true` | 是否於右下角顯示狀態列與輔助標記 |
| `DEBUG` | `false` | 設為 `true` 於終端機輸出除錯訊息 |

---

## 技術架構與記憶體地圖

```mermaid
flowchart LR
    A["on_reset<br/>綁定 :maincpu 記憶體空間<br/>與 MAME P1-P10 輸入"] --> B["on_frame<br/>執行輔助開關<br/>(凍時 / 禁小兵 / 玩家滿血)"]
    B --> C["掃描 20 個敵人槽位<br/>(0xFFC0BC..0xFFD15C)<br/>依 id20 + param_ptr 鎖定 BOSS"]
    C --> D{"正式戰鬥中?<br/>s28==0x02 且 HP>0"}
    D -- 否 --> Z["不介入過場與退場"]
    D -- 是 --> E["偵測 +0x63 形態<br/>自動切換步行／騎馬白名單"]
    E --> F["出招：寫入 $2A=0x06,$2B=0x04,$C0<br/>移動：寫入 $2A=0x0C,$2B=0x04,+0x24"]
    G["on_frame_done"] --> H["同幀補滿玩家血量<br/>繪製鎖定框與右下角 HUD"]
```

完整的 MC68000 共用引擎記憶體地圖、敵人主分派表（`0x021F3A`）、敵人槽位 Free List 回收機制（`$13B4`/`$14B8`）與逆向分析指南，請參閱 [docs/WOF_BOSS_REVERSE_GUIDE.md](docs/WOF_BOSS_REVERSE_GUIDE.md)。

---

## 授權條款與聲明

本專案採用 **GNU General Public License v3.0 (GPL-3.0)** 授權——詳見 [LICENSE](LICENSE) 檔案。

- **參考與靈感**：[ycl0120/tankfrce](https://github.com/ycl0120/tankfrce)
- **聲明**：本專案為非官方、非商業性質之 MAME Lua 外掛，僅供個人娛樂與技術研究交流，**不包含任何遊戲 ROM、執行檔或受版權保護之遊戲素材**。
