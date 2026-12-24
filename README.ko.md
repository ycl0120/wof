# Warriors of Fate (천지를 먹다 II: 적벽대전) — 전 스테이지 보스 조종 플러그인 (`wof_boss`)

[English](README.md) | [繁體中文](README.zh-TW.md) | [简体中文](README.zh-CN.md) | [日本語](README.ja.md) | **한국어**

![MAME](https://img.shields.io/badge/MAME-0.289%2B-blue)
![Version](https://img.shields.io/badge/Version-0.2.0-brightgreen)
![Language](https://img.shields.io/badge/Lua-MAME%20Plugin-2C2D72)
![Hardware](https://img.shields.io/badge/Arcade-Capcom%20CPS--1-orange)
![License](https://img.shields.io/badge/License-GPL--3.0-green)

> **이제 당신이 직접 보스가 되어 싸워보세요!**
> 캡콤의 1992년 명작 아케이드 액션 게임 ***Warriors of Fate***(《천지를 먹다 II: 적벽대전》, `wof`)용 실험적 MAME Lua 플러그인입니다. MAME 기본 **Player 1~10** 입력 설정(**키보드, 게임패드, 아케이드 스틱 지원**)을 통해 **ROM을 단 1바이트도 수정하지 않고** 스테이지 1~9의 **모든 11명 전투 보스**(하후돈·순우도·서황의 **보행/기마 폼 자동 전환** 포함)를 실시간으로 조종할 수 있습니다!

![wof_boss 실기 데모](assets/wof_boss_demo.gif)

---

## 주요 기능

- **전 스테이지(1~9) 11명 보스 완벽 지원(총 14개 폼)**: 이전(`GAIDU`)부터 여포(`TEMUJIN-KHAN`), 조조(`AKKILA-ORKHAN`), 중간 보스 하후은·안명까지 자동 인식. 기마 보스는 `+0x63` 플래그에 따라 보행/기마 전용 기술표를 자동 전환합니다.
- **MAME 기본 P1~P10 키보드/조이스틱 지원**: 기본값은 **Player 2**이며(2P Start를 누르지 않으면 2P 캐릭터는 난입하지 않음), MAME `Tab` 메뉴에서 즉시 키 변경이 가능합니다.
- **8방향 자유 이동 및 방향별 필살기 파생**: 원본 CPS-1 엔진과 협업하여 피격 경직, 넉백, 사운드 및 판정을 그대로 유지하며 모든 보스에서 MC68000 예외 0건을 검증했습니다.
- **수동 대기(`MAN`)/AI 전환 및 다중 보스 타겟 전환**: **버튼 4**로 수동 대기/AI 전환, 2인 보스 동시 등장 시 **버튼 5**로 조종 대상 전환이 가능합니다.
- **대전 및 테스트 보조 파라미터(`CFG`)**:
  - `FREEZE_TIMER`: 스테이지 카운트다운 정지.
  - `NO_MINIONS`: 졸병 스폰 차단 및 원본 Free List(`$14B8`) 기반 안전 회수(슬롯 누수 없음, 보스 무영향).
  - `LOCK_PLAYER_HP`: 활성 플레이어(1P~3P) 체력을 매 프레임 최대치(`104`)로 유지(피격 모션 유지).

---

## 지원 보스 목록 및 기술표

전체 보스 기술표와 메모리 참고 문서는 [docs/movesets/README.md](docs/movesets/README.md)를 참고하세요.

| 스테이지 | 영문 명칭 | 삼국지 무장명 | `id20` | 폼 | 개별 기술표 |
| :---: | :--- | :--- | :---: | :---: | :--- |
| Stage 1 | **GAIDU** | 이전 (李典) | `0x0006` | 보행 | [01_GAIDU_moveset.md](docs/movesets/01_GAIDU_moveset.md) |
| Stage 2 | **LHAZE** | 하후돈 (夏侯惇) | `0x000D` | 보행 / 기마 | [02_LHAZE_moveset.md](docs/movesets/02_LHAZE_moveset.md) |
| Stage 3 | **TARANIS** | 허저 (許褚) | `0x0008` | 보행 | [03_TARANIS_moveset.md](docs/movesets/03_TARANIS_moveset.md) |
| Stage 4 | **ATIKA** | 조인 (曹仁) | `0x000F` | 보행 | [04_ATIKA_moveset.md](docs/movesets/04_ATIKA_moveset.md) |
| Stage 5 | **BAIDU** | 순우도 (淳于導) | `0x001B` | 보행 / 기마 | [05_BAIDU_moveset.md](docs/movesets/05_BAIDU_moveset.md) |
| Stage 5/6 | **JERREK** | 하후은 (夏侯恩) | `0x001C` | 보행 | [05_JERREK_moveset.md](docs/movesets/05_JERREK_moveset.md) |
| Stage 5/6 | **DASADAS** | 안명 (晏明) | `0x0016` | 보행 | [05_DASADAS_moveset.md](docs/movesets/05_DASADAS_moveset.md) |
| Stage 7 | **KUBLAI-DAKAN** | 장료 (張遼) | `0x000E` | 보행 | [07_KUBLAI_DAKAN_moveset.md](docs/movesets/07_KUBLAI_DAKAN_moveset.md) |
| Stage 8 | **KAI'BATAAR** | 서황 (徐晃) | `0x0015` | 보행 / 기마 | [08_KAI_BATAAR_moveset.md](docs/movesets/08_KAI_BATAAR_moveset.md) |
| Stage 9 | **TEMUJIN-KHAN** | 여포 (呂布) | `0x001D` | 보행 | [09_TEMUJIN_KHAN_moveset.md](docs/movesets/09_TEMUJIN_KHAN_moveset.md) |
| Stage 9 (종) | **AKKILA-ORKHAN** | 조조 (曹操) | `0x0011` | 폭탄 전용 | [09_AKKILA_ORKHAN_moveset.md](docs/movesets/09_AKKILA_ORKHAN_moveset.md) |

---

## 설치 및 실행 방법

1. `wof_boss` 폴더를 `<MAME_DIR>\plugins\wof_boss\` 경로에 복사합니다(`init.lua`, `plugin.json` 포함).
2. MAME 0.289+에서 아래 명령으로 실행합니다:
   ```powershell
   mame wof -plugins -plugin wof_boss
   ```
3. 키 설정 및 보조 옵션(`FREEZE_TIMER`, `NO_MINIONS`, `LOCK_PLAYER_HP`)은 [`wof_boss/init.lua`](wof_boss/init.lua) 상단 `CFG`에서 조정할 수 있습니다.

---

## 라이선스 및 면책 조항

본 프로젝트는 **GNU General Public License v3.0 (GPL-3.0)** 라이선스를 따릅니다([LICENSE](LICENSE) 참조). 영감 출처: [ycl0120/tankfrce](https://github.com/ycl0120/tankfrce). 비공식·비상업적 기술 연구 플러그인이며 **어떠한 게임 ROM이나 저작권 에셋도 포함하지 않습니다**.
