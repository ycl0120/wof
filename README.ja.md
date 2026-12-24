# Warriors of Fate（天地を喰らうII 赤壁の戦い）— 全ステージ BOSS 操作プラグイン (`wof_boss`)

[English](README.md) | [繁體中文](README.zh-TW.md) | [简体中文](README.zh-CN.md) | **日本語** | [한국어](README.ko.md)

![MAME](https://img.shields.io/badge/MAME-0.289%2B-blue)
![Version](https://img.shields.io/badge/Version-0.2.0-brightgreen)
![Language](https://img.shields.io/badge/Lua-MAME%20Plugin-2C2D72)
![Hardware](https://img.shields.io/badge/Arcade-Capcom%20CPS--1-orange)
![License](https://img.shields.io/badge/License-GPL--3.0-green)

> **今度はあなたがボスを操作する番！**
> カプコンの1992年名作アーケードゲーム ***Warriors of Fate***（『天地を喰らうII 赤壁の戦い』、`wof`）向けの実験的 MAME Lua プラグインです。MAME 標準の **Player 1～10** 入力設定（**キーボード・ゲームパッド・アケコン対応**）を使い、**ROM を1バイトも改変せずに**、ステージ1～9の**全11体の戦闘ボス**（夏侯惇・淳于導・徐晃の**徒歩／騎乗フォーム自動切替**対応）をリアルタイムで操作できます！

![wof_boss 実機デモ](assets/wof_boss_demo.gif)

---

## 主な特徴

- **全ステージ（1～9面）11体のボスに完全対応（全14形態）**：李典から呂布・曹操、さらに中ボスの夏侯恩・晏明まで全自動認識。騎乗ボスは `+0x63` フラグに応じて徒歩／騎乗専用ワザ表へ自動切替。
- **MAME 標準 P1～P10 入力＆ジョイスティック対応**：デフォルトは **Player 2**（2P Start を押さない限り2Pプレイヤーは乱入しません）。MAME の `Tab` メニューからいつでもキー変更可能。
- **純正エンジン協調動作（8方向移動＋必殺技派生）**：純正の移動・攻撃判定・ヒットストップ・吹き飛び・SE を完全に維持し、全ボスのホワイトリスト制御で 68000 例外ゼロを実証済み。
- **手動待機 (`MAN`) / AI 切替 ＆ 複数ボス切替**：**ボタン4** で手動待機と AI 移譲を即座に切替。同時出現ボス戦では **ボタン5** で操作対象を切替可能。
- **対戦・テスト向けアシスト設定 (`CFG`)**：
  - `FREEZE_TIMER`：ステージ制限時間カウントダウン停止。
  - `NO_MINIONS`：雑魚敵の湧き停止＆純正 Free List (`$14B8`) による安全な雑魚クリア（ボス戦進行に影響なし）。
  - `LOCK_PLAYER_HP`：参戦プレイヤー（1P～3P）の体力を毎フレーム最大値 (`104`) に維持（被弾リアクションはそのまま維持）。

---

## 対応ボス一覧と技表

各ボスの詳細な技表とメモリ解析情報は [docs/movesets/README.md](docs/movesets/README.md) をご覧ください。

| ステージ | 海外版名称 | 日本版名称 | `id20` | 形態 | 個別技表 |
| :---: | :--- | :--- | :---: | :---: | :--- |
| Stage 1 | **GAIDU** | 李典 | `0x0006` | 徒歩 | [01_GAIDU_moveset.md](docs/movesets/01_GAIDU_moveset.md) |
| Stage 2 | **LHAZE** | 夏侯惇 | `0x000D` | 徒歩 / 騎乗 | [02_LHAZE_moveset.md](docs/movesets/02_LHAZE_moveset.md) |
| Stage 3 | **TARANIS** | 許褚 | `0x0008` | 徒歩 | [03_TARANIS_moveset.md](docs/movesets/03_TARANIS_moveset.md) |
| Stage 4 | **ATIKA** | 曹仁 | `0x000F` | 徒歩 | [04_ATIKA_moveset.md](docs/movesets/04_ATIKA_moveset.md) |
| Stage 5 | **BAIDU** | 淳于導 | `0x001B` | 徒歩 / 騎乗 | [05_BAIDU_moveset.md](docs/movesets/05_BAIDU_moveset.md) |
| Stage 5/6 | **JERREK** | 夏侯恩 | `0x001C` | 徒歩 | [05_JERREK_moveset.md](docs/movesets/05_JERREK_moveset.md) |
| Stage 5/6 | **DASADAS** | 晏明 | `0x0016` | 徒歩 | [05_DASADAS_moveset.md](docs/movesets/05_DASADAS_moveset.md) |
| Stage 7 | **KUBLAI-DAKAN** | 張遼 | `0x000E` | 徒歩 | [07_KUBLAI_DAKAN_moveset.md](docs/movesets/07_KUBLAI_DAKAN_moveset.md) |
| Stage 8 | **KAI'BATAAR** | 徐晃 | `0x0015` | 徒歩 / 騎乗 | [08_KAI_BATAAR_moveset.md](docs/movesets/08_KAI_BATAAR_moveset.md) |
| Stage 9 | **TEMUJIN-KHAN** | 呂布 | `0x001D` | 徒歩 | [09_TEMUJIN_KHAN_moveset.md](docs/movesets/09_TEMUJIN_KHAN_moveset.md) |
| Stage 9 (終) | **AKKILA-ORKHAN** | 曹操 | `0x0011` | 爆弾専用 | [09_AKKILA_ORKHAN_moveset.md](docs/movesets/09_AKKILA_ORKHAN_moveset.md) |

---

## インストールと起動方法

1. `wof_boss` フォルダを `<MAME_DIR>\plugins\wof_boss\` にコピーします（`init.lua` と `plugin.json` を含む）。
2. MAME 0.289+ で起動します：
   ```powershell
   mame wof -plugins -plugin wof_boss
   ```
3. キー割り当てやアシスト設定（`FREEZE_TIMER`, `NO_MINIONS`, `LOCK_PLAYER_HP`）は [`wof_boss/init.lua`](wof_boss/init.lua) 上部の `CFG` で変更できます。

---

## ライセンスと免責事項

本プロジェクトは **GNU General Public License v3.0 (GPL-3.0)** で公開されています（[LICENSE](LICENSE) 参照）。着想元：[ycl0120/tankfrce](https://github.com/ycl0120/tankfrce)。非公式・非商用の技術研究プラグインであり、**ゲーム ROM や著作物アセットは一切含まれていません**。
