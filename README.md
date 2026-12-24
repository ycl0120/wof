# Warriors of Fate — All-Stage Boss Controller (`wof_boss`)

**English** | [繁體中文](README.zh-TW.md) | [简体中文](README.zh-CN.md) | [日本語](README.ja.md) | [한국어](README.ko.md)

![MAME](https://img.shields.io/badge/MAME-0.289%2B-blue)
![Version](https://img.shields.io/badge/Version-0.2.0-brightgreen)
![Language](https://img.shields.io/badge/Lua-MAME%20Plugin-2C2D72)
![Hardware](https://img.shields.io/badge/Arcade-Capcom%20CPS--1-orange)
![License](https://img.shields.io/badge/License-GPL--3.0-green)

> **Now YOU play as the Boss!**
> An experimental MAME Lua plugin for Capcom's classic 1992 arcade beat 'em up ***Warriors of Fate*** (*Tenchi wo Kurau II: Sekiheki no Tatakai*, `wof`). Using MAME's native **Player 1–10** input bindings (**keyboard, gamepads, and arcade sticks**), a second player can directly control **all 11 battle bosses across Stages 1–9** (including automatic foot/mounted form switching!) in real time — **without modifying a single byte of the ROM**.

![wof_boss Live Demo](assets/wof_boss_demo.gif)

---

## Concept & Inspiration

Inspired by [ycl0120/tankfrce](https://github.com/ycl0120/tankfrce), this project brings the *"Play as the Enemy"* idea to CPS-1 beat 'em ups. Letting a friend take over iconic bosses like Li Dian (`GAIDU`), Xiahou Dun (`LHAZE`), Xu Chu (`TARANIS`), Zhang Liao (`KUBLAI-DAKAN`), or Lu Bu (`TEMUJIN-KHAN`) turns a classic arcade clear into an intense local 1v1 versus showdown!

Built as an experimental open-source project (`v0.2.0`) assisted by **Antigravity CLI**, `wof_boss` collaborates directly with the original MC68000 game engine via MAME's Lua memory interface — preserving authentic hitboxes, hitstun, knockdowns, sound effects, arena boundary collision, and boss defeat cutscenes.

---

## Key Features

- **All Stages 1–9 Supported (11 Battle Bosses / 14 Forms)**: Automatically detects and locks onto every stage boss (plus mid-bosses `JERREK` & `DASADAS`). Mounted bosses (`LHAZE`, `BAIDU`, `KAI'BATAAR`) seamlessly switch between their foot and mounted move whitelists based on `+0x63`.
- **Native MAME P1–P10 Keyboard & Joystick Support**: Defaults to **Player 2** inputs (`R/F/D/G` + `A/S/Q` on default MAME keyboard layout; no 2P character joins unless P2 Start is pressed). Remapping via MAME's `Tab` menu takes effect immediately.
- **Full 8-Direction Movement & Directional Specials**: Drive bosses in 8 directions using the native `$2A=0x0C` engine routine (`$4FE2` / `$50FE`) and trigger curated, whitelist-verified `$C0` specials via directional + button combos (zero MC68000 exceptions).
- **Instant Manual / AI Mode Toggle & Dual-Boss Switching**: Press **Button 4** to toggle between `MAN` (stand idle & suppress AI when releasing the stick) and `AI` (hand control back to original AI). Press **Button 5** to switch targets when two bosses appear together.
- **Built-In Versus / Practice Assist Parameters (`CFG`)**:
  - `FREEZE_TIMER`: Freezes the stage countdown clock without breaking stage clear bonuses.
  - `NO_MINIONS`: Suppresses boss-stage spawners and safely recycles minions via the original Free List (`$14B8`) with zero slot leaks and zero interference with any boss.
  - `LOCK_PLAYER_HP`: Keeps active players (1P–3P) at full HP (`104`) every frame while preserving authentic hitstun and knockdown feedback.
- **Zero ROM Modification**: Works via live `:maincpu` program-space read/write on `wof` and compatible clones (`^wof`).

---

## Supported Bosses & Movesets

Every boss has an individual reverse-engineered moveset document with verified `$C0` jump tables, damage values (`+0x7A`), measured frame durations, and speed tables. See [docs/movesets/README.md](docs/movesets/README.md).

| Stage | World Name | Japanese / Historical | `id20` | Forms | Moveset Reference |
| :---: | :--- | :--- | :---: | :---: | :--- |
| Stage 1 | **GAIDU** | Li Dian (李典) | `0x0006` | Foot | [01_GAIDU_moveset.md](docs/movesets/01_GAIDU_moveset.md) |
| Stage 2 | **LHAZE** | Xiahou Dun (夏侯惇) | `0x000D` | Foot / Mounted | [02_LHAZE_moveset.md](docs/movesets/02_LHAZE_moveset.md) |
| Stage 3 | **TARANIS** | Xu Chu (許褚) | `0x0008` | Foot | [03_TARANIS_moveset.md](docs/movesets/03_TARANIS_moveset.md) |
| Stage 4 | **ATIKA** | Cao Ren (曹仁) | `0x000F` | Foot | [04_ATIKA_moveset.md](docs/movesets/04_ATIKA_moveset.md) |
| Stage 5 | **BAIDU** | Chunyu Dao (淳于導) | `0x001B` | Foot / Mounted | [05_BAIDU_moveset.md](docs/movesets/05_BAIDU_moveset.md) |
| Stage 5/6 | **JERREK** | Xiahou En (夏侯恩) | `0x001C` | Foot | [05_JERREK_moveset.md](docs/movesets/05_JERREK_moveset.md) |
| Stage 5/6 | **DASADAS** | Yan Ming (晏明) | `0x0016` | Foot | [05_DASADAS_moveset.md](docs/movesets/05_DASADAS_moveset.md) |
| Stage 7 | **KUBLAI-DAKAN** | Zhang Liao (張遼) | `0x000E` | Foot | [07_KUBLAI_DAKAN_moveset.md](docs/movesets/07_KUBLAI_DAKAN_moveset.md) |
| Stage 8 | **KAI'BATAAR** | Xu Huang (徐晃) | `0x0015` | Foot / Mounted | [08_KAI_BATAAR_moveset.md](docs/movesets/08_KAI_BATAAR_moveset.md) |
| Stage 9 | **TEMUJIN-KHAN** | Lu Bu (呂布) | `0x001D` | Foot | [09_TEMUJIN_KHAN_moveset.md](docs/movesets/09_TEMUJIN_KHAN_moveset.md) |
| Stage 9 (End) | **AKKILA-ORKHAN** | Cao Cao (曹操) | `0x0011` | Bomb Mode | [09_AKKILA_ORKHAN_moveset.md](docs/movesets/09_AKKILA_ORKHAN_moveset.md) |

---

## Requirements & Installation

### Requirements
- **MAME**: `0.289` or newer (tested on Windows 11)
- **Game ROM**: `wof` (Capcom CPS-1 — *Warriors of Fate* or compatible clone)
- MAME Official Site: [https://www.mamedev.org/](https://www.mamedev.org/)

### Installation Steps
1. Clone or download this repository.
2. Copy the `wof_boss` folder into your MAME `plugins` directory:
   ```text
   <MAME_DIR>\plugins\wof_boss\
   ├── init.lua
   └── plugin.json
   ```
3. Launch MAME with the plugin enabled:
   ```powershell
   mame wof -plugins -plugin wof_boss
   ```
   *(Or enable **Warriors of Fate All-Stage Boss Controller** in MAME's Plugins menu / `plugin.ini`.)*

---

## Controls & HUD

### Controls (Default: MAME Player 2)

| MAME Input (Default P2) | Action |
| :--- | :--- |
| **`P2 Joystick (8-Way)`** | Move the locked boss freely in 8 directions (release to idle in `MAN` mode) |
| **`P2 Button 1` (Neutral / Left-Right / Down)** | Primary attacks: Quick Strike / Heavy Strike / Combo |
| **`P2 Button 2` (Neutral / Left-Right / Up / Down)** | Boss specials: Dash, Charge, Bomb/Projectile, Jump Slash, Super Smash |
| **`P2 Button 3`** | Native Jump (`GAIDU`) or Boss Signature Leap / Rush Special |
| **`P2 Button 4`** | Toggle `MAN` (Manual Idle) ↔ `AI` (Release to Original AI) |
| **`P2 Button 5`** | Switch target when multiple bosses are active on screen |

To remap keys or bind a gamepad/arcade stick, press **`Tab` → `Input Settings` → `Input Assignments (general)` → `Player 2 Controls`** inside MAME.

### Bottom-Right HUD
```text
AST[T- M- HP+]
P2:TEMUJIN[MAN] SLASH  HP:624
```
- `AST[T- M- HP+]` *(shown only when assist switches are enabled)*: Active indicators for `FREEZE_TIMER` (`T-`), `NO_MINIONS` (`M-`), and `LOCK_PLAYER_HP` (`HP+`).
- `P2:TEMUJIN*[MAN]`: Bound player, locked boss name (`*` = mounted form), and control mode (`MAN` / `AI`).
- `SLASH HP:624`: Current action label and live HP.

---

## Configurable Parameters (`CFG`)

Edit the `CFG` table at the top of [`wof_boss/init.lua`](wof_boss/init.lua):

| Parameter | Default | Description |
| :--- | :---: | :--- |
| `CONTROL_PLAYER` | `2` | MAME player input slot (`1..10`) |
| `ATK1_BUTTON` / `ATK2_BUTTON` / `JUMP_BUTTON` | `1` / `2` / `3` | Attack, Special, and Jump/Leap button numbers |
| `MODE_BUTTON` / `SWITCH_BUTTON` | `4` / `5` | `MAN`/`AI` mode toggle & multi-boss target switch |
| `MANUAL_HOLD` | `true` | `true` = idle & hold AI when stick released; `false` = hand back to AI |
| `AUTO_ATK_SUPPRESS` | `true` | Suppresses AI auto-attacks (`+0xA4 = 0x30`) during manual control |
| `FREEZE_TIMER` | `false` | `true` = freeze the stage countdown timer (no Time Over) |
| `NO_MINIONS` | `false` | `true` = block boss-stage minion spawners & safely recycle minions |
| `LOCK_PLAYER_HP` | `false` | `true` = keep active players (1P–3P) at full HP (`104`) every frame |
| `BOX_HIDE_SECONDS` | `1.5` | Lock-on box auto-hide duration in seconds (`0` = always visible) |
| `HUD_ENABLED` | `true` | Show compact status HUD in bottom-right corner |
| `DEBUG` | `false` | Print debug logs to MAME console |

---

## Technical Architecture

```mermaid
flowchart LR
    A["on_reset<br/>Bind :maincpu program space<br/>& MAME P1-P10 inputs"] --> B["on_frame<br/>Run Assist Features<br/>(Timer / No-Minions / Player HP)"]
    B --> C["Scan 20 Enemy Slots<br/>(0xFFC0BC..0xFFD15C)<br/>Match id20 + param_ptr"]
    C --> D{"In Active Battle?<br/>s28==0x02 & HP>0"}
    D -- No --> Z["Wait (Intro / Defeat)<br/>Do Not Interfere"]
    D -- Yes --> E["Check +0x63 Form<br/>(Foot vs Mounted Whitelist)"]
    E --> F["Buttons: Write $2A=0x06,$2B=0x04,$C0<br/>Stick: Write $2A=0x0C,$2B=0x04,+0x24"]
    G["on_frame_done"] --> H["Re-sync Player HP (if locked)<br/>Draw Lock Box & HUD"]
```

For the full MC68000 memory map, enemy dispatch table (`0x021F3A`), Free List allocator (`$13B4`/`$14B8`), and reverse-engineering SOP, see [docs/WOF_BOSS_REVERSE_GUIDE.md](docs/WOF_BOSS_REVERSE_GUIDE.md).

---

## License & Disclaimer

Licensed under the **GNU General Public License v3.0 (GPL-3.0)** — see [LICENSE](LICENSE).

- **Inspiration**: [ycl0120/tankfrce](https://github.com/ycl0120/tankfrce)
- **Disclaimer**: This is an unofficial, non-commercial MAME Lua plugin for personal entertainment and technical research. It contains **no game ROMs, binaries, or copyrighted assets**.
