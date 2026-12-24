# Warriors of Fate（吞食天地 II 赤壁之战）— 全关卡 BOSS 控制插件 (`wof_boss`)

[English](README.md) | [繁體中文](README.zh-TW.md) | **简体中文** | [日本語](README.ja.md) | [한국어](README.ko.md)

![MAME](https://img.shields.io/badge/MAME-0.289%2B-blue)
![Version](https://img.shields.io/badge/Version-0.2.0-brightgreen)
![Language](https://img.shields.io/badge/Lua-MAME%20Plugin-2C2D72)
![Hardware](https://img.shields.io/badge/Arcade-Capcom%20CPS--1-orange)
![License](https://img.shields.io/badge/License-GPL--3.0-green)

> **换你来当三国 BOSS！**
> 专为 Capcom 1992 年经典街机 ***Warriors of Fate***（《吞食天地 II 赤壁之战》，`wof`）开发的实验性 MAME Lua 插件。直接复用 MAME 原生 **Player 1～10** 输入配置（**全面支持键盘、手柄与街机摇杆**），让 2P 实时操控**第 1～9 关全部 11 位正式战斗 BOSS**（支持夏侯惇、淳于导、徐晃**步行／骑马双形态自动切换**），与 1P 进行单挑对战——**无需修改任何 1 字节 ROM**！

![wof_boss 实机演示](assets/wof_boss_demo.gif)

---

## 核心特色

- **全关卡 11 位 BOSS 完整支持（14 套形态）**：自动识别并锁定第 1～9 关全部关底 BOSS 及中头目（夏侯恩 `JERREK`、晏明 `DASADAS`）；骑马 BOSS 根据 `+0x63` 自动切换步行／骑马招式白名单。
- **原生 MAME P1～P10 键鼠与摇杆支持**：默认绑定 **Player 2**（不按 2P Start 不会加入 2P 主角），在 MAME `Tab` 菜单中改键立即生效。
- **8 方向自由走位与丰富方向派生必杀**：调用原版 `$2A=0x0C` 移动逻辑与严格白名单校验的 `$C0` 招式表，全程零 MC68000 异常。
- **手动待机／AI 接管切换 & 双头目切换**：按 **按键 4** 切换 `MAN` / `AI` 模式，双头目同场时按 **按键 5** 切换锁定目标。
- **内置单挑对战／测试辅助开关（`CFG`）**：
  - `FREEZE_TIMER`：冻结关卡倒计时。
  - `NO_MINIONS`：禁止刷小兵（抑制刷怪器并用原版 Free List `$14B8` 安全回收，零槽位泄漏、不影响 BOSS）。
  - `LOCK_PLAYER_HP`：场上玩家（1P～3P）每帧保持满血（`104`），完整保留受击硬直与击飞反馈。

---

## 全关卡 BOSS 出招表

所有 BOSS 均配有独立出招表与内存参考，详见 [docs/movesets/README.md](docs/movesets/README.md)：

| 关卡 | 世界版名称 | 三国武将名 | `id20` | 形态 | 出招表 |
| :---: | :--- | :--- | :---: | :---: | :--- |
| 第 1 关 | **GAIDU** | 李典 | `0x0006` | 步行 | [01_GAIDU_moveset.md](docs/movesets/01_GAIDU_moveset.md) |
| 第 2 关 | **LHAZE** | 夏侯惇 | `0x000D` | 步行 / 骑马 | [02_LHAZE_moveset.md](docs/movesets/02_LHAZE_moveset.md) |
| 第 3 关 | **TARANIS** | 许褚 | `0x0008` | 步行 | [03_TARANIS_moveset.md](docs/movesets/03_TARANIS_moveset.md) |
| 第 4 关 | **ATIKA** | 曹仁 | `0x000F` | 步行 | [04_ATIKA_moveset.md](docs/movesets/04_ATIKA_moveset.md) |
| 第 5 关 | **BAIDU** | 淳于导 | `0x001B` | 步行 / 骑马 | [05_BAIDU_moveset.md](docs/movesets/05_BAIDU_moveset.md) |
| 第 5/6 关 | **JERREK** | 夏侯恩 | `0x001C` | 步行 | [05_JERREK_moveset.md](docs/movesets/05_JERREK_moveset.md) |
| 第 5/6 关 | **DASADAS** | 晏明 | `0x0016` | 步行 | [05_DASADAS_moveset.md](docs/movesets/05_DASADAS_moveset.md) |
| 第 7 关 | **KUBLAI-DAKAN** | 张辽 | `0x000E` | 步行 | [07_KUBLAI_DAKAN_moveset.md](docs/movesets/07_KUBLAI_DAKAN_moveset.md) |
| 第 8 关 | **KAI'BATAAR** | 徐晃 | `0x0015` | 步行 / 骑马 | [08_KAI_BATAAR_moveset.md](docs/movesets/08_KAI_BATAAR_moveset.md) |
| 第 9 关 | **TEMUJIN-KHAN** | 吕布 | `0x001D` | 步行 | [09_TEMUJIN_KHAN_moveset.md](docs/movesets/09_TEMUJIN_KHAN_moveset.md) |
| 第 9 关(终) | **AKKILA-ORKHAN** | 曹操 | `0x0011` | 专属投弹 | [09_AKKILA_ORKHAN_moveset.md](docs/movesets/09_AKKILA_ORKHAN_moveset.md) |

---

## 安装与启动

1. 将 `wof_boss` 目录复制到 `<MAME_DIR>\plugins\wof_boss\`（包含 `init.lua` 与 `plugin.json`）。
2. 使用 MAME 0.289+ 启动：
   ```powershell
   mame wof -plugins -plugin wof_boss
   ```
3. 默认使用 **Player 2** 操作（可在 [`wof_boss/init.lua`](wof_boss/init.lua) 顶部 `CFG` 调整按键绑定与 `FREEZE_TIMER` / `NO_MINIONS` / `LOCK_PLAYER_HP` 开关）。

---

## 授权与声明

本项目采用 **GNU General Public License v3.0 (GPL-3.0)** 协议授权（详见 [LICENSE](LICENSE)）。灵感参考 [ycl0120/tankfrce](https://github.com/ycl0120/tankfrce)。本项目仅用于个人娱乐与技术研究，**不包含任何游戏 ROM 或受版权保护的素材**。
