# Warriors of Fate（吞食天地 II 赤壁之戰）全關卡 BOSS 出招表總覽

本目錄收錄 `wof_boss` 外掛所支援之 **全遊戲第 1～9 關共 11 位正式戰鬥 BOSS（14 套步行／騎馬形態）** 的獨立出招表與 MC68000 記憶體參考文件。所有招式 ID、傷害值（`+0x7A`）、速度表與耗時幀數均經 ROM 反組譯與 MAME 0.289 無頭實機零例外驗證。

| 關卡 | 世界版名稱 | 日版／三國名稱 | `id20` | `+0xBC` 參數表 | 1P 血量 | 形態 | 專屬出招表 |
| :---: | :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| 第 1 關 | **GAIDU** | 李典 | `0x0006` | `0x000237E0` | `208` | 步行 | [01_GAIDU_moveset.md](01_GAIDU_moveset.md) |
| 第 2 關 | **LHAZE** | 夏侯惇 | `0x000D` | `0x0002B1BC` | `416` | 步行 / 騎馬 | [02_LHAZE_moveset.md](02_LHAZE_moveset.md) |
| 第 3 關 | **TARANIS** | 許褚 | `0x0008` | `0x00025EEC` | `572` | 步行 | [03_TARANIS_moveset.md](03_TARANIS_moveset.md) |
| 第 4 關 | **ATIKA** | 曹仁 | `0x000F` | `0x0002F31A` | `468` | 步行 | [04_ATIKA_moveset.md](04_ATIKA_moveset.md) |
| 第 5 關 | **BAIDU** | 淳于導 | `0x001B` | `0x0003FAA0` | `520` | 步行 / 騎馬 | [05_BAIDU_moveset.md](05_BAIDU_moveset.md) |
| 第 5/6 關 | **JERREK** | 夏侯恩（中頭目） | `0x001C` | `0x00041D56` | `208` | 步行 | [05_JERREK_moveset.md](05_JERREK_moveset.md) |
| 第 5/6 關 | **DASADAS** | 晏明（中頭目） | `0x0016` | `0x00038B26` | `416` | 步行 | [05_DASADAS_moveset.md](05_DASADAS_moveset.md) |
| 第 7 關 | **KUBLAI-DAKAN** | 張遼 | `0x000E` | `0x0002D6BE` | `468` | 步行 | [07_KUBLAI_DAKAN_moveset.md](07_KUBLAI_DAKAN_moveset.md) |
| 第 8 關 | **KAI'BATAAR** | 徐晃 | `0x0015` | `0x000362CE` | `520` | 步行 / 騎馬 | [08_KAI_BATAAR_moveset.md](08_KAI_BATAAR_moveset.md) |
| 第 9 關 | **TEMUJIN-KHAN** | 呂布 | `0x001D` | `0x000430CA` | `624` | 步行 | [09_TEMUJIN_KHAN_moveset.md](09_TEMUJIN_KHAN_moveset.md) |
| 第 9 關(終) | **AKKILA-ORKHAN** | 曹操 | `0x0011` | `0x0003236A` | `104` | 專屬投彈 | [09_AKKILA_ORKHAN_moveset.md](09_AKKILA_ORKHAN_moveset.md) |

- 完整 CPS-1 / MC68000 共用記憶體地圖與逆向 SOP 請參閱：[WOF_BOSS_REVERSE_GUIDE.md](../WOF_BOSS_REVERSE_GUIDE.md)
