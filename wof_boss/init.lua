-- license:GPL-3.0
-- Warriors of Fate (wof / 吞食天地 II 赤壁之戰) 全關卡 BOSS 控制外掛（適用於 MAME 0.289+）
--
-- 支援全遊戲第 1~9 關共 11 位正式戰鬥 BOSS（含夏侯惇、淳于導、徐晃之步行／騎馬雙形態自動切換）：
--   Stage 1: GAIDU (李典)               | Stage 2: LHAZE (夏侯惇, 步行/騎馬)
--   Stage 3: TARANIS (許褚)             | Stage 4: ATIKA (曹仁)
--   Stage 5: BAIDU (淳于導, 步行/騎馬)  | Stage 5/6: JERREK (夏侯恩), DASADAS (晏明)
--   Stage 7: KUBLAI-DAKAN (張遼)        | Stage 8: KAI'BATAAR (徐晃, 步行/騎馬)
--   Stage 9: TEMUJIN-KHAN (呂布)        | Stage 9(終): AKKILA-ORKHAN (曹操)
--
-- 操作方式（直接沿用 MAME 內建 P1~P10 通用輸入設定，支援鍵盤、手把與街機搖桿）：
--   預設綁定 Player 2（MAME 預設鍵盤：R/F/D/G 移動、A/S/Q 攻擊與特技，不按 2P Start 不會加入 2P 角色）
--   8 方向搖桿 / 方向鍵 (P<n> Joystick) : 8 方向自由移動；放開時預設原地待機（按按鈕 4 切換交回 AI）
--   按鈕 1 (P<n> Button 1, 主攻/連段)   : 平按=快攻 | 左/右+B1=重擊 | 下+B1=連段（各 BOSS 專屬派生）
--   按鈕 2 (P<n> Button 2, 必殺/遠程)   : 平按 / 左/右 / 上 / 下 + B2 觸發各 BOSS 專屬必殺、衝鋒或投彈
--   按鈕 3 (P<n> Button 3, 跳躍/突襲)   : 原版跳躍（李典）或各 BOSS 招牌飛躍／突進特技
--   按鈕 4 (P<n> Button 4, 模式切換)    : 即時切換「完全手動待機 (MAN)」與「放開交回 AI (AI)」模式
--   按鈕 5 (P<n> Button 5, 切換 BOSS)   : 雙頭目同場時（如長坂坡夏侯恩＋晏明）即時切換鎖定目標
--
-- 改鍵方式：
--   於 MAME 內按 Tab -> Input Settings -> Input Assignments (general) -> Player <CONTROL_PLAYER> Controls

local exports = {
	name = "wof_boss",
	version = "0.2.0",
	description = "Warriors of Fate All-Stage Boss Controller (Stage 1-9, 11 Bosses, MAME P1-P10 / Joystick Support)",
	license = "GPL-3.0",
	author = { name = "wof_boss" }
}

local wof_boss = exports

-- ============================================================
-- 可調參數區（使用者可依手感直接調整）
-- ============================================================
local CFG = {
	CONTROL_PLAYER      = 2,          -- 綁定的 MAME 玩家編號 (1..10，預設 2；MAME 預設鍵位 R/F/D/G + A/S/Q)
	ATK1_BUTTON         = 1,          -- 主攻擊按鈕編號 (對應 P<n>_BUTTON1)
	ATK2_BUTTON         = 2,          -- 必殺／投彈／衝鋒按鈕編號 (對應 P<n>_BUTTON2)
	JUMP_BUTTON         = 3,          -- 跳躍／飛躍特技按鈕編號 (對應 P<n>_BUTTON3)
	MODE_BUTTON         = 4,          -- 切換手動待機／AI 接手模式按鈕 (對應 P<n>_BUTTON4)
	SWITCH_BUTTON       = 5,          -- 場上有多位 BOSS 時切換鎖定目標按鈕 (對應 P<n>_BUTTON5)
	MANUAL_HOLD         = true,       -- true = 放開方向鍵時原地待機且抑制 AI；false = 放開即交回原版 AI
	AUTO_ATK_SUPPRESS   = true,       -- true = 手動操控期間抑制原版 AI 自動攻擊與反擊
	FREEZE_TIMER        = false,      -- true = 停止遊戲倒數計時器（不會 Time Over）
	NO_MINIONS          = false,      -- true = 禁止出小兵（抑制 BOSS 戰刷怪並安全清除場上一般小兵，不影響 BOSS）
	LOCK_PLAYER_HP      = false,      -- true = 場上玩家（1P~3P）每幀維持滿血（仍保留受擊硬直與擊飛回饋）
	MOVE_COOLDOWN_FRAMES = 6,         -- 出招鍵防連發冷卻幀數
	BOX_HIDE_SECONDS    = 1.5,        -- 鎖定框顯示秒數 (0 = 永不消失)
	ATK_FLASH_FRAMES    = 10,         -- 出招瞬間鎖定框／HUD 閃黃幀數
	BOX_HALF_W          = 22,         -- 鎖定框半寬 (像素)
	BOX_HEIGHT          = 66,         -- 鎖定框高度 (像素，由腳底往上算)
	BOX_COLOR           = 0xFF00FF66, -- 鎖定框主色 (亮綠 ARGB)
	BOX_OUTLINE_COLOR   = 0xCC000000, -- 鎖定框外描邊 (深黑半透明 ARGB)
	BOX_FLASH_COLOR     = 0xFFFFEE33, -- 出招閃爍色 (亮黃 ARGB)
	HUD_ENABLED         = true,       -- 戰鬥期間是否於右下角顯示精簡狀態列
	HUD_X               = 228,        -- HUD X 座標 (避開左下 BOSS 血條與上方 1P 介面)
	HUD_Y               = 212,        -- HUD Y 座標
	DEBUG               = false       -- 設為 true 於終端機輸出除錯訊息
}

local GAME_FPS = 59.637 -- CPS-1 WOF 原生更新率 (Hz)

-- ============================================================
-- WOF (CPS-1 / MC68000 :maincpu) 記憶體位址與常數定義
-- ============================================================
local RAM = {
	-- 攝影機座標 (A5 = 0xFF8000, -$574 = 0xFF7A8C, -$570 = 0xFF7A90)
	CAMERA_X        = 0xFF7A8C,
	CAMERA_Y        = 0xFF7A90,

	-- 倒數計時器（0x012378..0x0123DE, A5+$1DD..$1DF）
	TIMER_STATE     = 0xFF81DD, -- u8: 0x00=初始化, 0x02=倒數中, 0x04=時間到
	TIMER_SEC       = 0xFF81DE, -- u8: 剩餘秒數 (二進位 0..99, 0x63=99)
	TIMER_SUB       = 0xFF81DF, -- u8: 子幀倒數計數器（借位時才遞減 TIMER_SEC）
	TIMER_SUB_HOLD  = 0x20,     -- 凍結用安全子幀值（小於 $27/$3F/$63 且永不借位）

	-- 玩家物件陣列（0x002112: 1P=0xFFBE1C, 2P=0xFFBEFC, 3P=0xFFBFDC；原版最大血量固定為 0x0068 = 104）
	PLAYER_START       = 0xFFBE1C,
	PLAYER_COUNT       = 3,
	PLAYER_MAX_HP      = 0x0068,   -- 原版玩家滿血常數（0x021410 補血上限 / 0x05ACC4 開局滿血）
	PLAYER_ACTIVE_MASK = 0xFF7FC2, -- u8: (-$3E,A5) bit0=1P, bit1=2P, bit2=3P 參戰遮罩

	-- 敵人物件陣列（共 20 槽：0xFFC0BC..0xFFD15C，步長 0xE0）與 Free List（$13B4/$14B8）
	ENTITY_START         = 0xFFC0BC,
	ENTITY_END           = 0xFFD15C,
	ENTITY_STRIDE        = 0xE0,
	ENTITY_COUNT         = 20,
	BOSS_PTR             = 0xFF81A6, -- u16: ($1A6,A5) 全域主 BOSS 物件低 16 位址
	ENEMY_FREE_PTR       = 0xFF82EA, -- u16: ($2EA,A5) 敵人空槽堆疊指標
	ENEMY_FREE_CNT       = 0xFF82FC, -- u16: ($2FC,A5) 剩餘敵人空槽數 (滿額 20)
	ENEMY_FREE_STACK_MIN = 0x8840,   -- 空槽堆疊合法位址下界（防呆用）
	ENEMY_FREE_STACK_MAX = 0x88C0,   -- 空槽堆疊合法位址上界（防呆用）

	-- Misc / Spawner 物件陣列（18 槽：0xFFF03C..0xFFFCFC，步長 0xC0）
	MISC_START       = 0xFFF03C,
	MISC_END         = 0xFFFCFC,
	MISC_STRIDE      = 0xC0,
	SPAWNER_CLASS    = 0x18,   -- +0x03: 控制器物件分類
	SPAWNER_ID20     = 0x000A, -- +0x20: 波次刷怪器 ID（主程式 0x052D18）
	OFF_SPAWNER_OP   = 0x80,   -- u8: 腳本 opcode (0x04=等待計時器)
	OFF_SPAWNER_SUB  = 0x81,   -- u8: 子階段 (0x02=等待倒數中)
	OFF_SPAWNER_WAIT = 0x84,   -- u16: 等待倒數幀數

	-- 物件結構體內偏移量 (相對於 A0)
	OFF_ACTIVE_0    = 0x00, -- u8: 0x01 = 啟用
	OFF_ACTIVE_1    = 0x01, -- u8: 0x01 = 啟用
	OFF_CLASS       = 0x03, -- u8: 0x00 = 玩家, 0x08 = 敵人／BOSS
	OFF_POS_X       = 0x04, -- u16 (高16位): 世界 X 座標
	OFF_POS_Y       = 0x08, -- u16 (高16位): 縱深 Y 座標 (越大越靠畫面上方)
	OFF_POS_Z       = 0x0C, -- s16 (高16位): 離地高度 Z 座標
	OFF_FACING      = 0x16, -- u8: 0x00 = 面朝右, 0xFF = 面朝左
	OFF_CHAR_ID     = 0x20, -- u16: 角色 ID（查敵人主分派表 0x021F3A + id20*4）
	OFF_MOVE_DIR    = 0x24, -- u16: 32 方向移動索引 (0x00..0x1F)
	OFF_STATE_TOP   = 0x28, -- u8: 0x00=進場過場, 0x02=正式戰鬥, 0x04/0x06=敗北退場
	OFF_STATE_HURT  = 0x29, -- u8: 0x00=正常可行動, 0x02=受創硬直, 0x06=擊飛倒地, 0x08=死亡
	OFF_STATE_MAIN  = 0x2A, -- u8: 戰鬥主狀態 (0x02=AI, 0x04=追蹤, 0x06=攻擊, 0x08=待機, 0x0A=反擊, 0x0C=走路, 0x0E=跳躍)
	OFF_STATE_SUB   = 0x2B, -- u8: 戰鬥子階段
	OFF_ANIM_PTR    = 0x2C, -- u32: 當前動畫腳本指標
	OFF_ANIM_EVT    = 0x32, -- u8: 動畫事件／結束旗標
	OFF_ANIM_EVT2   = 0x33, -- u8: 動畫次事件旗標
	OFF_ANIM_TIMER  = 0x34, -- u16: 動畫幀倒數計時器
	OFF_VX          = 0x40, -- s16: 跳躍／衝刺水平速度
	OFF_MOUNTED     = 0x63, -- u8: 非 0 = 騎馬形態（夏侯惇、淳于導、徐晃切換騎馬招式表）
	OFF_HP          = 0x82, -- u16: 當前血量
	OFF_MAX_HP      = 0x84, -- u16: 紅血殘影值 / 敵人最大血量
	OFF_AI_CD       = 0xA4, -- u8: AI 攻擊冷卻計時器 (非 0 時 $403E 跳過 AI 自動進攻)
	OFF_ATK_DELAY   = 0xA7, -- u8: 招式前搖延遲計時器
	OFF_BOSS_BAR    = 0xAE, -- u8: >= 0x80 為 BOSS（含主／副 BOSS），< 0x80 為一般小兵
	OFF_PARAM_PTR   = 0xBC, -- u32: 角色參數表指標（與 +0x20 組成雙重唯一指紋）
	OFF_MOVE_ID     = 0xC0, -- u8: 攻擊招式編號（各 BOSS 嚴格查白名單）
	OFF_MOVE_PHASE  = 0xC2, -- u8: 攻擊招式內部階段
	OFF_COMBO_FLAG  = 0xC6, -- u8: 連段判定旗標
	OFF_MINION_FLAG = 0xC7, -- u8: 0xFF = 一般小兵（$3CEE 設定），0x00 = BOSS（$3BF6）
	OFF_WALK_TIMER  = 0xD0, -- u16 ($2A=0x0C 步數) / u8 ($2A=0x08 待機倒數；張遼為 +0xD1)

	-- AI 抑制數值
	SUPPRESS_AI_CD  = 0x30,
	WALK_HOLD_TIMER = 0x4000,
	IDLE_HOLD_TIMER = 0x20
}

-- 輔助建立合法白名單集合
local function make_set(list)
	local s = {}
	for _, v in ipairs(list) do s[v] = true end
	return s
end

-- ============================================================
-- 全關卡 11 位 BOSS 設定表（依 +0x20 索引，附 +0xBC 雙重指紋驗證）
-- 所有招式 ID 與動畫指標皆經 MC68000 反組譯與無頭實機零例外實測確認
-- ============================================================
local BOSS_PROFILES = {
	-- 第 1 關：李典（GAIDU）
	[0x0006] = {
		id20           = 0x0006,
		param_ptr      = 0x000237E0,
		name           = "GAIDU",
		walk_fwd       = 0x00093AC8,
		walk_back      = 0x00093AF4,
		idle_anim      = 0x00093ABE,
		idle_timer_off = 0xD0,
		has_jump       = true,
		box_half_w     = 22,
		box_height     = 66,
		foot = {
			valid = make_set({ 0x00, 0x02, 0x04, 0x06, 0x08, 0x0A, 0x0C, 0x0E, 0x10, 0x12 }),
			atk1  = {
				neutral = { id = 0x06, label = "THRUST" },
				lr      = { id = 0x08, label = "HEAVY"  },
				down    = { id = 0x00, label = "COMBO"  }
			},
			atk2  = {
				neutral = { id = 0x12, label = "DASH"   },
				lr      = { id = 0x0C, label = "FKICK"  },
				up      = { id = 0x10, label = "DIVE"   },
				down    = { id = 0x0E, label = "VAULT"  }
			}
		}
	},

	-- 第 2 關：夏侯惇（LHAZE）— 支援步行／騎馬雙形態
	[0x000D] = {
		id20           = 0x000D,
		param_ptr      = 0x0002B1BC,
		name           = "LHAZE",
		walk_fwd       = 0x0009CFFC,
		walk_back      = 0x0009D028,
		idle_anim      = 0x0009CFF2,
		idle_timer_off = 0xD0,
		has_jump       = false,
		box_half_w     = 26,
		box_height     = 72,
		foot = {
			valid = make_set({ 0x00, 0x02, 0x04, 0x06, 0x08, 0x0A, 0x0C, 0x0E, 0x10, 0x12, 0x18 }),
			atk1  = {
				neutral = { id = 0x06, label = "SLASH"  },
				lr      = { id = 0x02, label = "LUNGE"  },
				down    = { id = 0x00, label = "COMBO"  }
			},
			atk2  = {
				neutral = { id = 0x0C, label = "BOMB"   },
				lr      = { id = 0x0A, label = "CHARGE" },
				up      = { id = 0x10, label = "JSLASH" },
				down    = { id = 0x18, label = "SUPER"  }
			},
			b3 = { id = 0x0E, label = "LEAP" }
		},
		mounted = {
			valid = make_set({ 0x00, 0x02, 0x04, 0x06, 0x08 }),
			atk1  = {
				neutral = { id = 0x00, label = "MSLASH" },
				lr      = { id = 0x06, label = "MCHRG"  },
				down    = { id = 0x02, label = "MCOMBO" }
			},
			atk2  = {
				neutral = { id = 0x04, label = "MBOMB"  },
				lr      = { id = 0x08, label = "MDASH"  },
				up      = { id = 0x06, label = "MCHRG"  },
				down    = { id = 0x04, label = "MBOMB"  }
			},
			b3 = { id = 0x08, label = "MDASH" }
		}
	},

	-- 第 3 關：許褚（TARANIS）
	[0x0008] = {
		id20           = 0x0008,
		param_ptr      = 0x00025EEC,
		name           = "TARANIS",
		walk_fwd       = 0x00095920,
		walk_back      = 0x00095960,
		idle_anim      = 0x00095916,
		idle_timer_off = 0xD0,
		has_jump       = false,
		box_half_w     = 28,
		box_height     = 76,
		foot = {
			valid = make_set({ 0x00, 0x04, 0x06, 0x08, 0x0A, 0x0C, 0x10 }),
			atk1  = {
				neutral = { id = 0x08, label = "SMASH"  },
				lr      = { id = 0x06, label = "SWING"  },
				down    = { id = 0x00, label = "COMBO"  }
			},
			atk2  = {
				neutral = { id = 0x0A, label = "CHARGE" },
				lr      = { id = 0x0A, label = "CHARGE" },
				up      = { id = 0x10, label = "PRESS"  },
				down    = { id = 0x0C, label = "QUAKE"  }
			},
			b3 = { id = 0x10, label = "PRESS" }
		}
	},

	-- 第 4 關：曹仁（ATIKA）
	[0x000F] = {
		id20           = 0x000F,
		param_ptr      = 0x0002F31A,
		name           = "ATIKA",
		walk_fwd       = 0x0009B850,
		walk_back      = 0x0009B87C,
		idle_anim      = 0x0009B846,
		idle_timer_off = 0xD0,
		has_jump       = false,
		box_half_w     = 24,
		box_height     = 70,
		foot = {
			valid = make_set({ 0x00, 0x02, 0x04, 0x06, 0x08, 0x0A, 0x0C, 0x0E, 0x10, 0x12, 0x14, 0x16, 0x18 }),
			atk1  = {
				neutral = { id = 0x0A, label = "SLASH"  },
				lr      = { id = 0x02, label = "MACE"   },
				down    = { id = 0x00, label = "COMBO"  }
			},
			atk2  = {
				neutral = { id = 0x18, label = "THROW"  },
				lr      = { id = 0x04, label = "DASH"   },
				up      = { id = 0x10, label = "JSLASH" },
				down    = { id = 0x14, label = "SMASH"  }
			},
			b3 = { id = 0x16, label = "LEAP" }
		}
	},

	-- 第 5 關：淳于導（BAIDU）— 支援步行／騎馬雙形態
	[0x001B] = {
		id20           = 0x001B,
		param_ptr      = 0x0003FAA0,
		name           = "BAIDU",
		walk_fwd       = 0x00099CB0,
		walk_back      = 0x00099CF0,
		idle_anim      = 0x00099CA6,
		idle_timer_off = 0xD0,
		has_jump       = false,
		box_half_w     = 26,
		box_height     = 72,
		foot = {
			valid = make_set({ 0x00, 0x02, 0x04, 0x06, 0x08, 0x0A, 0x0C, 0x0E, 0x10, 0x12, 0x14 }),
			atk1  = {
				neutral = { id = 0x0E, label = "THRUST" },
				lr      = { id = 0x10, label = "HEAVY"  },
				down    = { id = 0x00, label = "COMBO"  }
			},
			atk2  = {
				neutral = { id = 0x12, label = "CHARGE" },
				lr      = { id = 0x08, label = "RUSH"   },
				up      = { id = 0x0A, label = "JSLASH" },
				down    = { id = 0x0C, label = "DROP"   }
			},
			b3 = { id = 0x0A, label = "JSLASH" }
		},
		mounted = {
			valid = make_set({ 0x00, 0x02, 0x04, 0x06, 0x08, 0x0A, 0x0C, 0x0E, 0x10 }),
			atk1  = {
				neutral = { id = 0x0A, label = "MPOKE"  },
				lr      = { id = 0x0C, label = "MHEAVY" },
				down    = { id = 0x00, label = "MCOMBO" }
			},
			atk2  = {
				neutral = { id = 0x0E, label = "MCHRG"  },
				lr      = { id = 0x10, label = "MDASH"  },
				up      = { id = 0x04, label = "MSWEEP" },
				down    = { id = 0x02, label = "MSLAM"  }
			},
			b3 = { id = 0x10, label = "MDASH" }
		}
	},

	-- 第 5/6 關中頭目：夏侯恩（JERREK）
	[0x001C] = {
		id20           = 0x001C,
		param_ptr      = 0x00041D56,
		name           = "JERREK",
		walk_fwd       = 0x00094EC6,
		walk_back      = 0x00094EF2,
		idle_anim      = 0x00094EBC,
		idle_timer_off = 0xD0,
		has_jump       = false,
		box_half_w     = 22,
		box_height     = 66,
		foot = {
			valid = make_set({ 0x00, 0x02, 0x04, 0x06, 0x08, 0x0A, 0x0C, 0x0E }),
			atk1  = {
				neutral = { id = 0x0A, label = "THRUST" },
				lr      = { id = 0x0C, label = "SWEEP"  },
				down    = { id = 0x00, label = "COMBO"  }
			},
			atk2  = {
				neutral = { id = 0x0E, label = "DASH"   },
				lr      = { id = 0x08, label = "RUSH"   },
				up      = { id = 0x06, label = "UPSTAB" },
				down    = { id = 0x04, label = "HEAVY"  }
			},
			b3 = { id = 0x0E, label = "DASH" }
		}
	},

	-- 第 5/6 關中頭目：晏明（DASADAS）
	[0x0016] = {
		id20           = 0x0016,
		param_ptr      = 0x00038B26,
		name           = "DASADAS",
		walk_fwd       = 0x00096FB4,
		walk_back      = 0x00096FF4,
		idle_anim      = 0x00096FAA,
		idle_timer_off = 0xD0,
		has_jump       = false,
		box_half_w     = 26,
		box_height     = 72,
		foot = {
			valid = make_set({ 0x00, 0x02, 0x04, 0x06, 0x08, 0x0A, 0x0C, 0x0E, 0x10 }),
			atk1  = {
				neutral = { id = 0x06, label = "CHOP"   },
				lr      = { id = 0x04, label = "SLASH"  },
				down    = { id = 0x00, label = "COMBO"  }
			},
			atk2  = {
				neutral = { id = 0x08, label = "THROW"  },
				lr      = { id = 0x0C, label = "THROW2" },
				up      = { id = 0x0A, label = "JSLASH" },
				down    = { id = 0x10, label = "SUPER"  }
			},
			b3 = { id = 0x0A, label = "JSLASH" }
		}
	},

	-- 第 7 關：張遼（KUBLAI-DAKAN）— 待機倒數位於 +0xD1
	[0x000E] = {
		id20           = 0x000E,
		param_ptr      = 0x0002D6BE,
		name           = "KUBLAI",
		walk_fwd       = 0x00091C24,
		walk_back      = 0x00091C64,
		idle_anim      = 0x00091C1A,
		idle_timer_off = 0xD1,
		has_jump       = false,
		box_half_w     = 26,
		box_height     = 74,
		foot = {
			valid = make_set({ 0x00, 0x02, 0x04, 0x06, 0x08, 0x0A, 0x0E, 0x10, 0x12, 0x14 }),
			atk1  = {
				neutral = { id = 0x08, label = "MACE"   },
				lr      = { id = 0x0A, label = "SHIELD" },
				down    = { id = 0x12, label = "BLAST"  }
			},
			atk2  = {
				neutral = { id = 0x00, label = "BOMB"   },
				lr      = { id = 0x10, label = "CHARGE" },
				up      = { id = 0x04, label = "JSMASH" },
				down    = { id = 0x0E, label = "DIVE"   }
			},
			b3 = { id = 0x06, label = "LEAP" }
		}
	},

	-- 第 8 關：徐晃（KAI'BATAAR）— 支援步行／騎馬雙形態
	[0x0015] = {
		id20           = 0x0015,
		param_ptr      = 0x000362CE,
		name           = "KAIBAT",
		walk_fwd       = 0x00097DA4,
		walk_back      = 0x00097E24,
		idle_anim      = 0x00097D9A,
		idle_timer_off = 0xD0,
		has_jump       = false,
		box_half_w     = 28,
		box_height     = 76,
		foot = {
			valid = make_set({ 0x00, 0x02, 0x04, 0x06, 0x08, 0x0A, 0x0C, 0x0E, 0x10, 0x12, 0x14, 0x16, 0x18 }),
			atk1  = {
				neutral = { id = 0x02, label = "AXE"    },
				lr      = { id = 0x04, label = "HEAVY"  },
				down    = { id = 0x08, label = "COMBO"  }
			},
			atk2  = {
				neutral = { id = 0x18, label = "CHARGE" },
				lr      = { id = 0x16, label = "RUSH"   },
				up      = { id = 0x12, label = "JSLASH" },
				down    = { id = 0x14, label = "SMASH"  }
			},
			b3 = { id = 0x0E, label = "LEAP" }
		},
		mounted = {
			valid = make_set({ 0x00, 0x02, 0x04, 0x06, 0x08, 0x0A, 0x0C }),
			atk1  = {
				neutral = { id = 0x00, label = "MAXE"   },
				lr      = { id = 0x04, label = "MHEAVY" },
				down    = { id = 0x08, label = "MCOMBO" }
			},
			atk2  = {
				neutral = { id = 0x0A, label = "MCHRG"  },
				lr      = { id = 0x0C, label = "MDASH"  },
				up      = { id = 0x06, label = "MSWING" },
				down    = { id = 0x0A, label = "MCHRG"  }
			},
			b3 = { id = 0x0C, label = "MDASH" }
		}
	},

	-- 第 9 關：呂布（TEMUJIN-KHAN）
	[0x001D] = {
		id20           = 0x001D,
		param_ptr      = 0x000430CA,
		name           = "TEMUJIN",
		walk_fwd       = 0x0009F94A,
		walk_back      = 0x0009F98A,
		idle_anim      = 0x0009F940,
		idle_timer_off = 0xD0,
		has_jump       = false,
		box_half_w     = 28,
		box_height     = 78,
		foot = {
			valid = make_set({ 0x00, 0x02, 0x04, 0x06, 0x0A, 0x0C, 0x0E, 0x10, 0x12, 0x14, 0x16, 0x18, 0x1A }),
			atk1  = {
				neutral = { id = 0x00, label = "SLASH"  },
				lr      = { id = 0x02, label = "HEAVY"  },
				down    = { id = 0x0E, label = "COMBO"  }
			},
			atk2  = {
				neutral = { id = 0x16, label = "DASH"   },
				lr      = { id = 0x18, label = "RUSH"   },
				up      = { id = 0x0A, label = "JSLASH" },
				down    = { id = 0x1A, label = "FINAL"  }
			},
			b3 = { id = 0x06, label = "LEAP" }
		}
	},

	-- 第 9 關終局：曹操（AKKILA-ORKHAN）— 專屬投彈控制（封鎖 $2A=0x0E 劇情逃跑）
	[0x0011] = {
		id20           = 0x0011,
		param_ptr      = 0x0003236A,
		name           = "AKKILA",
		walk_fwd       = 0x0009EBC2,
		walk_back      = 0x0009EC1A,
		idle_anim      = 0x0009EBB8,
		idle_timer_off = 0xD0,
		has_jump       = false,
		special_mode   = "CAOCAO",
		box_half_w     = 20,
		box_height     = 60
	}
}

-- 8 方向索引對應（32 方向速度表通用規則，Y 軸向上為正）
local DIR_TABLE = {
	-- key = dy * 3 + dx (dy: -1下, 0中, +1上; dx: -1左, 0中, +1右)
	[ 3] = 0x00, -- UP
	[ 4] = 0x04, -- UP + RIGHT
	[ 1] = 0x08, -- RIGHT
	[-2] = 0x0C, -- DOWN + RIGHT
	[-3] = 0x10, -- DOWN
	[-4] = 0x14, -- DOWN + LEFT
	[-1] = 0x18, -- LEFT
	[ 2] = 0x1C  -- UP + LEFT
}

-- ============================================================
-- 執行期狀態
-- ============================================================
local state = {
	enabled            = false,
	mem                = nil,
	screen             = nil,
	player_num         = 2,
	manual_hold        = true,
	input_defs         = {},
	prev_pressed       = {},
	boss_addr          = nil,   -- 目前鎖定的 BOSS 記憶體位址
	boss_profile       = nil,   -- 目前鎖定的 BOSS Profile
	boss_mounted       = false, -- 目前鎖定的 BOSS 是否處於騎馬形態 (+0x63 ~= 0)
	active             = false, -- 是否處於正式戰鬥可控階段
	box_timer          = 0,     -- 鎖定框剩餘顯示幀數
	atk_flash          = 0,     -- 出招閃黃剩餘幀數
	move_cd            = 0,     -- 出招防連發冷卻
	player_move_active = false, -- 玩家主動觸發的攻擊／跳躍是否仍在進行中
	player_move_kind   = nil,   -- "ATK" / "CAOCAO_BOMB" / "JUMP"
	player_move_id     = nil,   -- 玩家主動觸發的 $C0 招式 ID
	player_move_label  = "",    -- HUD 顯示用動作名稱
	jump_want_vx       = 0,     -- 玩家起跳時希望的水平速度 (-3 / 0 / +3)
	jump_vx_applied    = false, -- 本次跳躍是否已套用水平速度
	was_walking        = false, -- 上一幀是否處於手動走路狀態
	walk_anim_kind     = nil,   -- "FWD" / "BACK" / "MOUNT"
	was_idling         = false, -- 上一幀是否處於手動待機狀態
	move_count         = 0,     -- 累計觸發招式次數（測試／除錯用）
	minions_cleared    = 0,     -- 累計安全回收之小兵數（測試／除錯用）
	hp_restores        = 0,     -- 累計恢復玩家滿血次數（測試／除錯用）
	forced_inputs      = nil    -- 供自動化測試腳本注入模擬按鍵用
}

-- ============================================================
-- 工具函式
-- ============================================================
local function clamp(val, lo, hi)
	if val < lo then return lo end
	if val > hi then return hi end
	return val
end

local function is_supported_game()
	local rom = emu.romname()
	if not rom then return false end
	return rom:match("^wof") ~= nil
end

local function reset_box_timer()
	if CFG.BOX_HIDE_SECONDS and CFG.BOX_HIDE_SECONDS > 0 then
		state.box_timer = math.max(1, math.floor(CFG.BOX_HIDE_SECONDS * GAME_FPS + 0.5))
	else
		state.box_timer = 0
	end
end

local function bind_mame_inputs()
	local ioport = manager.machine.ioport
	local p  = clamp(math.floor(tonumber(CFG.CONTROL_PLAYER) or 2), 1, 10)
	local b1 = clamp(math.floor(tonumber(CFG.ATK1_BUTTON)    or 1), 1, 16)
	local b2 = clamp(math.floor(tonumber(CFG.ATK2_BUTTON)    or 2), 1, 16)
	local b3 = clamp(math.floor(tonumber(CFG.JUMP_BUTTON)    or 3), 1, 16)
	local b4 = clamp(math.floor(tonumber(CFG.MODE_BUTTON)    or 4), 1, 16)
	local b5 = clamp(math.floor(tonumber(CFG.SWITCH_BUTTON)  or 5), 1, 16)

	state.player_num = p
	state.input_defs = {}
	state.prev_pressed = {}

	local tokens = {
		UP     = string.format("P%d_JOYSTICK_UP", p),
		DOWN   = string.format("P%d_JOYSTICK_DOWN", p),
		LEFT   = string.format("P%d_JOYSTICK_LEFT", p),
		RIGHT  = string.format("P%d_JOYSTICK_RIGHT", p),
		ATK1   = string.format("P%d_BUTTON%d", p, b1),
		ATK2   = string.format("P%d_BUTTON%d", p, b2),
		JUMP   = string.format("P%d_BUTTON%d", p, b3),
		MODE   = string.format("P%d_BUTTON%d", p, b4),
		SWITCH = string.format("P%d_BUTTON%d", p, b5)
	}

	for action, token in pairs(tokens) do
		local itype, iplayer = ioport:token_to_input_type(token)
		if itype then
			state.input_defs[action] = { type = itype, player = iplayer }
		elseif CFG.DEBUG then
			emu.print_warning(string.format("[wof_boss] 無法解析輸入代碼: %s", token))
		end
		state.prev_pressed[action] = false
	end
end

local function is_action_pressed(ioport, inp, action)
	if state.forced_inputs and state.forced_inputs[action] ~= nil then
		return state.forced_inputs[action] and true or false
	end
	local def = state.input_defs[action]
	if not def then return false end
	local seq = ioport:type_seq(def.type, def.player, "standard")
	if not seq then return false end
	return inp:seq_pressed(seq)
end

-- 檢查某敵人槽位是否為已知可控 BOSS（四重指紋：+0x00 bit0、+0x03=0x08、+0x20、+0xBC；
-- 注意 +0x00 bit7=霸體無敵，且 +0x01 在高跳/貼邊時可能暫時歸 0，原版 $21E98 僅以 +0x00 判存活）
local function match_boss_slot(m, addr)
	if not addr then return nil end
	if (m:read_u8(addr + RAM.OFF_ACTIVE_0) & 0x01) ~= 0x01 then return nil end
	if m:read_u8(addr + RAM.OFF_CLASS) ~= 0x08 then return nil end
	local id20 = m:read_u16(addr + RAM.OFF_CHAR_ID)
	local prof = BOSS_PROFILES[id20]
	if not prof then return nil end
	if m:read_u32(addr + RAM.OFF_PARAM_PTR) ~= prof.param_ptr then return nil end
	return prof
end

-- 列出場上所有存活且已初始化的可控 BOSS
local function list_boss_slots(m)
	local list = {}
	for addr = RAM.ENTITY_START, RAM.ENTITY_END, RAM.ENTITY_STRIDE do
		local prof = match_boss_slot(m, addr)
		if prof then
			list[#list + 1] = { addr = addr, profile = prof }
		end
	end
	return list
end

-- 動態鎖定 BOSS（優先保留既有鎖定，否則優先選全域主 BOSS 0xFF81A6）
local function find_boss(m, want_switch)
	local list = list_boss_slots(m)
	if #list == 0 then return nil, nil end

	-- 場上有多位 BOSS 且玩家按下切換鍵時，循環切換至下一位
	if want_switch and #list > 1 and state.boss_addr then
		for i, entry in ipairs(list) do
			if entry.addr == state.boss_addr then
				local nxt = list[(i % #list) + 1]
				return nxt.addr, nxt.profile
			end
		end
	end

	-- 保留目前仍有效的鎖定目標
	if state.boss_addr then
		for _, entry in ipairs(list) do
			if entry.addr == state.boss_addr then
				return entry.addr, entry.profile
			end
		end
	end

	-- 優先鎖定遊戲全域主 BOSS 指標 (0xFF81A6)
	local g_word = m:read_u16(RAM.BOSS_PTR)
	if g_word ~= 0 then
		local g_addr = 0xFF0000 + g_word
		for _, entry in ipairs(list) do
			if entry.addr == g_addr then
				return entry.addr, entry.profile
			end
		end
	end

	return list[1].addr, list[1].profile
end

-- 取得該 BOSS 當前形態（步行 / 騎馬）對應的招式表
local function get_active_moveset(profile, mounted)
	if mounted and profile.mounted then
		return profile.mounted
	end
	return profile.foot
end

local function clear_control_flags()
	state.player_move_active = false
	state.player_move_kind   = nil
	state.player_move_id     = nil
	state.player_move_label  = ""
	state.jump_vx_applied    = false
	state.was_walking        = false
	state.walk_anim_kind     = nil
	state.was_idling         = false
end

-- 觸發白名單內的原版攻擊招式（嚴格驗證該 BOSS 當前形態之白名單，杜絕越界當機）
local function trigger_attack(m, boss, moveset, move_entry, dx)
	if not moveset or not move_entry or not moveset.valid or not moveset.valid[move_entry.id] then
		return false
	end
	if dx < 0 then
		m:write_u8(boss + RAM.OFF_FACING, 0xFF)
	elseif dx > 0 then
		m:write_u8(boss + RAM.OFF_FACING, 0x00)
	end

	m:write_u8(boss + RAM.OFF_STATE_MAIN, 0x06)
	m:write_u8(boss + RAM.OFF_STATE_SUB,  0x04)
	m:write_u8(boss + RAM.OFF_MOVE_ID,    move_entry.id)
	m:write_u8(boss + RAM.OFF_MOVE_PHASE, 0x00)
	m:write_u8(boss + RAM.OFF_ATK_DELAY,  0x00)
	m:write_u8(boss + RAM.OFF_ANIM_EVT,   0x00)
	m:write_u8(boss + RAM.OFF_ANIM_EVT2,  0x00)
	m:write_u8(boss + RAM.OFF_COMBO_FLAG, 0x00)
	m:write_u8(boss + RAM.OFF_AI_CD,      RAM.SUPPRESS_AI_CD)

	state.player_move_active = true
	state.player_move_kind   = "ATK"
	state.player_move_id     = move_entry.id
	state.player_move_label  = move_entry.label
	state.was_walking        = false
	state.walk_anim_kind     = nil
	state.was_idling         = false
	state.move_cd            = CFG.MOVE_COOLDOWN_FRAMES
	state.atk_flash          = CFG.ATK_FLASH_FRAMES
	state.move_count         = state.move_count + 1

	if CFG.DEBUG then
		emu.print_info(string.format("[wof_boss] %s 出招: %s ($C0=0x%02X, mnt=%s, total=%d)",
			state.boss_profile and state.boss_profile.name or "?",
			move_entry.label, move_entry.id, tostring(state.boss_mounted), state.move_count))
	end
	return true
end

-- 觸發曹操（AKKILA-ORKHAN, id20=0x11）專屬投擲炸彈（$2A=0x06, $2B=0x04）
local function trigger_caocao_bomb(m, boss, dx)
	if dx < 0 then
		m:write_u8(boss + RAM.OFF_FACING, 0xFF)
	elseif dx > 0 then
		m:write_u8(boss + RAM.OFF_FACING, 0x00)
	end

	m:write_u8(boss + RAM.OFF_STATE_MAIN, 0x06)
	m:write_u8(boss + RAM.OFF_STATE_SUB,  0x04)
	m:write_u8(boss + RAM.OFF_MOVE_PHASE, 0x00)
	m:write_u8(boss + RAM.OFF_ATK_DELAY,  0x00)
	m:write_u8(boss + RAM.OFF_ANIM_EVT,   0x00)
	m:write_u8(boss + RAM.OFF_AI_CD,      RAM.SUPPRESS_AI_CD)

	state.player_move_active = true
	state.player_move_kind   = "CAOCAO_BOMB"
	state.player_move_id     = nil
	state.player_move_label  = "BOMB"
	state.was_walking        = false
	state.walk_anim_kind     = nil
	state.was_idling         = false
	state.move_cd            = CFG.MOVE_COOLDOWN_FRAMES
	state.atk_flash          = CFG.ATK_FLASH_FRAMES
	state.move_count         = state.move_count + 1
	return true
end

-- 觸發原版跳躍移動 ($2A = 0x0E，適用於具原生獨立跳躍之 BOSS 如李典)
local function trigger_jump(m, boss, dx)
	if dx < 0 then
		m:write_u8(boss + RAM.OFF_FACING, 0xFF)
		state.jump_want_vx = -3
	elseif dx > 0 then
		m:write_u8(boss + RAM.OFF_FACING, 0x00)
		state.jump_want_vx = 3
	else
		state.jump_want_vx = 0
	end

	m:write_u8(boss + RAM.OFF_STATE_MAIN, 0x0E)
	m:write_u8(boss + RAM.OFF_STATE_SUB,  0x00)
	m:write_u8(boss + RAM.OFF_ATK_DELAY,  0x00)
	m:write_u8(boss + RAM.OFF_ANIM_EVT,   0x00)
	m:write_u8(boss + RAM.OFF_AI_CD,      RAM.SUPPRESS_AI_CD)

	state.player_move_active = true
	state.player_move_kind   = "JUMP"
	state.player_move_label  = "JUMP"
	state.jump_vx_applied    = false
	state.was_walking        = false
	state.walk_anim_kind     = nil
	state.was_idling         = false
	state.move_cd            = CFG.MOVE_COOLDOWN_FRAMES
	state.atk_flash          = CFG.ATK_FLASH_FRAMES
	state.move_count         = state.move_count + 1
	return true
end

-- 供自動化測試腳本查詢與驗證的介面
wof_boss._state    = state
wof_boss._cfg      = CFG
wof_boss._profiles = BOSS_PROFILES
wof_boss._set_forced_inputs = function(tbl)
	state.forced_inputs = tbl
end

-- ============================================================
-- 對戰與測試輔助功能（停止倒數／不出小兵／場上玩家滿血）
-- ============================================================

-- 1. 凍結遊戲倒數計時（維持子幀不借位，避免干擾開關卡重置、警告音效與過關結算）
local function apply_freeze_timer(m)
	local t_state = m:read_u8(RAM.TIMER_STATE)
	local t_sec   = m:read_u8(RAM.TIMER_SEC)
	if t_state == 0x02 and t_sec > 0 then
		m:write_u8(RAM.TIMER_SUB, RAM.TIMER_SUB_HOLD)
	end
end

-- 與原版 MC68000 0x0014B8 ($14B8) 完全等價的安全敵人槽位回收（零記憶體洩漏）
local function free_enemy_slot(m, addr)
	if addr < RAM.ENTITY_START or addr > RAM.ENTITY_END then return false end
	if ((addr - RAM.ENTITY_START) % RAM.ENTITY_STRIDE) ~= 0 then return false end

	local free_cnt = m:read_u16(RAM.ENEMY_FREE_CNT)
	local free_ptr = m:read_u16(RAM.ENEMY_FREE_PTR)
	if free_cnt >= RAM.ENTITY_COUNT then return false end
	if free_ptr < (RAM.ENEMY_FREE_STACK_MIN + 2) or free_ptr > RAM.ENEMY_FREE_STACK_MAX then
		return false
	end
	if (free_ptr & 1) ~= 0 then return false end

	for off = 0, RAM.ENTITY_STRIDE - 4, 4 do
		m:write_u32(addr + off, 0)
	end

	local new_ptr = free_ptr - 2
	m:write_u16(0xFF0000 + new_ptr, addr & 0xFFFF)
	m:write_u16(RAM.ENEMY_FREE_PTR, new_ptr)
	m:write_u16(RAM.ENEMY_FREE_CNT, free_cnt + 1)
	return true
end

-- 2. 禁止出小兵：BOSS 戰抑制 Spawner 避免閃爍 + 全敵人陣列安全回收一般小兵（絕不碰任何 BOSS）
local function apply_no_minions(m)
	local boss_word = m:read_u16(RAM.BOSS_PTR)
	local boss_global = (boss_word ~= 0) and (0xFF0000 + boss_word) or nil

	if boss_global then
		for sp = RAM.MISC_START, RAM.MISC_END, RAM.MISC_STRIDE do
			if m:read_u8(sp + RAM.OFF_ACTIVE_0) == 0x01
				and m:read_u8(sp + RAM.OFF_ACTIVE_1) == 0x01
				and m:read_u8(sp + RAM.OFF_CLASS) == RAM.SPAWNER_CLASS
				and m:read_u16(sp + RAM.OFF_CHAR_ID) == RAM.SPAWNER_ID20
			then
				local op = m:read_u8(sp + RAM.OFF_SPAWNER_OP)
				if op == 0x00 or op == 0x02 or op == 0x04 or op == 0x06 or op == 0x0A then
					m:write_u8(sp + RAM.OFF_SPAWNER_OP,   0x04)
					m:write_u8(sp + RAM.OFF_SPAWNER_SUB,  0x02)
					m:write_u16(sp + RAM.OFF_SPAWNER_WAIT, 0x0100)
				end
			end
		end
	end

	for addr = RAM.ENTITY_START, RAM.ENTITY_END, RAM.ENTITY_STRIDE do
		if addr ~= boss_global then
			if (m:read_u8(addr + RAM.OFF_ACTIVE_0) & 0x01) == 0x01
				and m:read_u8(addr + RAM.OFF_ACTIVE_1) == 0x01
				and m:read_u8(addr + RAM.OFF_CLASS) == 0x08
				and m:read_u8(addr + RAM.OFF_MINION_FLAG) == 0xFF
				and m:read_u8(addr + RAM.OFF_BOSS_BAR) < 0x80
			then
				if free_enemy_slot(m, addr) then
					state.minions_cleared = state.minions_cleared + 1
				end
			end
		end
	end
end

-- 3. 場上玩家（1P~3P）每幀維持滿血 0x0068 (104)，並同步補滿紅血殘影（+0x84），保留受擊動作與擊飛回饋
local function apply_lock_player_hp(m)
	local p_mask = m:read_u8(RAM.PLAYER_ACTIVE_MASK)
	for i = 0, RAM.PLAYER_COUNT - 1 do
		if ((p_mask >> i) & 1) == 1 then
			local p_addr = RAM.PLAYER_START + i * RAM.ENTITY_STRIDE
			if (m:read_u8(p_addr + RAM.OFF_ACTIVE_0) & 0x01) == 0x01
				and m:read_u8(p_addr + RAM.OFF_ACTIVE_1) == 0x01
				and m:read_u8(p_addr + RAM.OFF_CLASS) == 0x00
				and m:read_u8(p_addr + RAM.OFF_STATE_TOP) == 0x02
			then
				local cur_hp = m:read_u16(p_addr + RAM.OFF_HP)
				local bar_hp = m:read_u16(p_addr + RAM.OFF_MAX_HP)
				if cur_hp < RAM.PLAYER_MAX_HP then
					m:write_u16(p_addr + RAM.OFF_HP, RAM.PLAYER_MAX_HP)
					state.hp_restores = state.hp_restores + 1
				end
				if bar_hp < RAM.PLAYER_MAX_HP then
					m:write_u16(p_addr + RAM.OFF_MAX_HP, RAM.PLAYER_MAX_HP)
				end
			end
		end
	end
end

-- ============================================================
-- MAME 生命週期回呼
-- ============================================================
local function init_machine()
	state.enabled         = false
	state.mem             = nil
	state.screen          = nil
	state.boss_addr       = nil
	state.boss_profile    = nil
	state.boss_mounted    = false
	state.active          = false
	state.manual_hold     = CFG.MANUAL_HOLD and true or false
	state.box_timer       = 0
	state.atk_flash       = 0
	state.move_cd         = 0
	state.move_count      = 0
	state.minions_cleared = 0
	state.hp_restores     = 0
	clear_control_flags()

	if not is_supported_game() then
		return
	end

	local cpu = manager.machine.devices[":maincpu"]
	if not cpu or not cpu.spaces["program"] then
		emu.print_error("[wof_boss] 無法取得 :maincpu program 記憶體空間")
		return
	end

	state.mem    = cpu.spaces["program"]
	state.screen = manager.machine.screens[":screen"]
	bind_mame_inputs()
	state.enabled = true

	if CFG.DEBUG then
		emu.print_info(string.format("[wof_boss] v0.2.0 已啟用 (%s) | P%d | MANUAL_HOLD=%s",
			tostring(emu.romname()), state.player_num, tostring(state.manual_hold)))
	end
end

local function on_reset()
	init_machine()
end

local function on_frame()
	if not state.enabled then
		if is_supported_game() and manager.machine.devices[":maincpu"] then
			init_machine()
		end
		if not state.enabled then return end
	end

	local m = state.mem
	if not m then return end

	-- 0. 對戰與測試輔助功能（過場、道中與 BOSS 戰全程依 CFG 開關獨立運作）
	if CFG.FREEZE_TIMER then
		apply_freeze_timer(m)
	end
	if CFG.NO_MINIONS then
		apply_no_minions(m)
	end
	if CFG.LOCK_PLAYER_HP then
		apply_lock_player_hp(m)
	end

	-- 遞減冷卻、閃爍與鎖定框計時器
	if state.move_cd > 0 then state.move_cd = state.move_cd - 1 end
	if state.atk_flash > 0 then state.atk_flash = state.atk_flash - 1 end
	if state.box_timer > 0 then state.box_timer = state.box_timer - 1 end

	-- 讀取所有綁定動作的當前狀態與上升沿
	local ioport = manager.machine.ioport
	local inp = manager.machine.input
	local pressed = {}
	local just_pressed = {}
	for _, action in ipairs({ "UP", "DOWN", "LEFT", "RIGHT", "ATK1", "ATK2", "JUMP", "MODE", "SWITCH" }) do
		local cur = is_action_pressed(ioport, inp, action)
		pressed[action] = cur
		just_pressed[action] = cur and (not state.prev_pressed[action])
		state.prev_pressed[action] = cur
	end

	-- 1. 動態尋找場上可控 BOSS（涵蓋第 1~9 關全部 11 位 BOSS）
	local boss, prof = find_boss(m, just_pressed.SWITCH)
	if not boss or not prof then
		state.boss_addr    = nil
		state.boss_profile = nil
		state.boss_mounted = false
		state.active       = false
		clear_control_flags()
		return
	end

	local s28 = m:read_u8(boss + RAM.OFF_STATE_TOP)
	local s29 = m:read_u8(boss + RAM.OFF_STATE_HURT)
	local s2a = m:read_u8(boss + RAM.OFF_STATE_MAIN)
	local s2b = m:read_u8(boss + RAM.OFF_STATE_SUB)
	local hp  = m:read_u16(boss + RAM.OFF_HP)
	local mnt = (m:read_u8(boss + RAM.OFF_MOUNTED) ~= 0)

	-- 2. 過場（$28==0x00）、敗北退場（$28>=0x04）或 HP==0 時不介入
	if s28 ~= 0x02 or hp == 0 then
		state.boss_addr    = boss
		state.boss_profile = prof
		state.boss_mounted = mnt
		state.active       = false
		clear_control_flags()
		return
	end

	-- 初次進入正式戰鬥、切換 BOSS 或切換步行／騎馬形態時重設狀態與顯示鎖定框
	if (not state.active) or (state.boss_addr ~= boss) or (state.boss_profile ~= prof) or (state.boss_mounted ~= mnt) then
		state.boss_addr    = boss
		state.boss_profile = prof
		state.boss_mounted = mnt
		state.active       = true
		reset_box_timer()
		clear_control_flags()
	end

	-- 模式切換鍵（Button 4）：即時切換手動待機 / AI 接手
	if just_pressed.MODE then
		state.manual_hold = not state.manual_hold
		reset_box_timer()
		clear_control_flags()
		if CFG.DEBUG then
			emu.print_info(string.format("[wof_boss] 切換模式: %s", state.manual_hold and "MANUAL" or "AI_HANDOFF"))
		end
	end

	-- 3. 受創硬直／被擊飛倒地（$29 ~= 0）：完全交由原版引擎處理
	if s29 ~= 0x00 then
		clear_control_flags()
		return
	end

	-- 4. 若玩家主動觸發的招式或跳躍仍在執行中，完全交給原版引擎跑完
	if state.player_move_active then
		if state.player_move_kind == "ATK" then
			local cur_c0 = m:read_u8(boss + RAM.OFF_MOVE_ID)
			-- 只要離開 $2A=06、$2B 回到 00、或 $C0 被原版收招 AI 偷切，即立即收回控制權
			if s2a == 0x06 and s2b ~= 0x00 and cur_c0 == state.player_move_id then
				if CFG.AUTO_ATK_SUPPRESS then
					m:write_u8(boss + RAM.OFF_AI_CD, RAM.SUPPRESS_AI_CD)
				end
				return
			else
				clear_control_flags()
			end
		elseif state.player_move_kind == "CAOCAO_BOMB" then
			if s2a == 0x06 and s2b ~= 0x00 then
				if CFG.AUTO_ATK_SUPPRESS then
					m:write_u8(boss + RAM.OFF_AI_CD, RAM.SUPPRESS_AI_CD)
				end
				return
			else
				clear_control_flags()
			end
		elseif state.player_move_kind == "JUMP" then
			if s2a == 0x0E then
				if not state.jump_vx_applied and (s2b == 0x04 or s2b == 0x06) then
					m:write_i16(boss + RAM.OFF_VX, state.jump_want_vx)
					state.jump_vx_applied = true
				end
				if CFG.AUTO_ATK_SUPPRESS then
					m:write_u8(boss + RAM.OFF_AI_CD, RAM.SUPPRESS_AI_CD)
				end
				return
			else
				clear_control_flags()
			end
		end
	end

	-- 計算 8 方向向量
	local dx = 0
	if pressed.LEFT and not pressed.RIGHT then dx = -1
	elseif pressed.RIGHT and not pressed.LEFT then dx = 1 end

	local dy = 0
	if pressed.UP and not pressed.DOWN then dy = 1
	elseif pressed.DOWN and not pressed.UP then dy = -1 end

	local dir_idx = DIR_TABLE[dy * 3 + dx]

	-- 5. 檢查玩家是否按下攻擊／必殺／跳躍鍵
	if state.move_cd == 0 then
		if prof.special_mode == "CAOCAO" then
			if just_pressed.ATK1 or just_pressed.ATK2 or just_pressed.JUMP then
				trigger_caocao_bomb(m, boss, dx)
				return
			end
		else
			local mset = get_active_moveset(prof, mnt)
			if just_pressed.ATK1 and mset and mset.atk1 then
				local mv = (dy < 0 and mset.atk1.down)
					or (dx ~= 0 and mset.atk1.lr)
					or mset.atk1.neutral
				if trigger_attack(m, boss, mset, mv, dx) then return end
			elseif just_pressed.ATK2 and mset and mset.atk2 then
				local mv = (dy > 0 and mset.atk2.up)
					or (dy < 0 and mset.atk2.down)
					or (dx ~= 0 and mset.atk2.lr)
					or mset.atk2.neutral
				if trigger_attack(m, boss, mset, mv, dx) then return end
			elseif just_pressed.JUMP then
				if (not mnt) and prof.has_jump then
					trigger_jump(m, boss, dx)
					return
				elseif mset and mset.b3 then
					if trigger_attack(m, boss, mset, mset.b3, dx) then return end
				end
			end
		end
	end

	-- 6. 方向鍵按住：進入／維持原版自由走路狀態 ($2A = 0x0C, $2B = 0x04)
	if dir_idx ~= nil then
		if CFG.AUTO_ATK_SUPPRESS then
			m:write_u8(boss + RAM.OFF_AI_CD, RAM.SUPPRESS_AI_CD)
		end

		if mnt then
			-- 騎馬移動由原版 $50FE 自行處理馬匹動畫，不覆寫步行動畫指標
			if dx < 0 then m:write_u8(boss + RAM.OFF_FACING, 0xFF)
			elseif dx > 0 then m:write_u8(boss + RAM.OFF_FACING, 0x00) end
			if (not state.was_walking) or (s2a ~= 0x0C) or (s2b ~= 0x04) or (state.walk_anim_kind ~= "MOUNT") then
				m:write_u8(boss + RAM.OFF_STATE_MAIN, 0x0C)
				m:write_u8(boss + RAM.OFF_STATE_SUB,  0x04)
				state.walk_anim_kind = "MOUNT"
			end
		else
			local facing = m:read_u8(boss + RAM.OFF_FACING) -- 0x00=右, 0xFF=左
			local anim_kind = "FWD"
			if (dx > 0 and facing ~= 0x00) or (dx < 0 and facing == 0x00) then
				anim_kind = "BACK"
			end

			if (not state.was_walking) or (s2a ~= 0x0C) or (s2b ~= 0x04) or (state.walk_anim_kind ~= anim_kind) then
				local anim_ptr = (anim_kind == "BACK") and prof.walk_back or prof.walk_fwd
				m:write_u8(boss + RAM.OFF_STATE_MAIN, 0x0C)
				m:write_u8(boss + RAM.OFF_STATE_SUB,  0x04)
				m:write_u32(boss + RAM.OFF_ANIM_PTR,  anim_ptr)
				m:write_u16(boss + RAM.OFF_ANIM_TIMER, 1)
				state.walk_anim_kind = anim_kind
			end
		end

		m:write_u16(boss + RAM.OFF_MOVE_DIR,   dir_idx)
		m:write_u16(boss + RAM.OFF_WALK_TIMER, RAM.WALK_HOLD_TIMER)
		state.was_walking = true
		state.was_idling  = false
		return
	end

	-- 7. 放開所有方向鍵：依模式決定原地待機或交回原版 AI
	state.was_walking    = false
	state.walk_anim_kind = nil

	if state.manual_hold then
		if CFG.AUTO_ATK_SUPPRESS then
			m:write_u8(boss + RAM.OFF_AI_CD, RAM.SUPPRESS_AI_CD)
		end

		if prof.special_mode == "CAOCAO" then
			-- 曹操 $2A=0x08 會直接跳回 AI 逃跑，改以靜止動畫停在 $2A=0x0C ($2B=0x00 以外的待機) 防止劇情逃脫
			if (not state.was_idling) or (s2a ~= 0x0C) or (s2b ~= 0x00) then
				m:write_u8(boss + RAM.OFF_STATE_MAIN, 0x0C)
				m:write_u8(boss + RAM.OFF_STATE_SUB,  0x00)
				m:write_u32(boss + RAM.OFF_ANIM_PTR,  prof.idle_anim)
				m:write_u16(boss + RAM.OFF_ANIM_TIMER, 1)
				state.was_idling = true
			end
			m:write_u16(boss + RAM.OFF_WALK_TIMER, RAM.WALK_HOLD_TIMER)
		else
			-- 標準 BOSS 原地待機 ($2A=0x08)，注意張遼使用 +0xD1 倒數，其餘使用 +0xD0
			if (not state.was_idling) or (s2a ~= 0x08) then
				m:write_u8(boss + RAM.OFF_STATE_MAIN, 0x08)
				m:write_u8(boss + RAM.OFF_STATE_SUB,  0x00)
				state.was_idling = true
			elseif s2b == 0x02 then
				m:write_u8(boss + (prof.idle_timer_off or RAM.OFF_WALK_TIMER), RAM.IDLE_HOLD_TIMER)
			end
		end
	else
		if state.was_idling then
			state.was_idling = false
		end
		if CFG.AUTO_ATK_SUPPRESS then
			m:write_u8(boss + RAM.OFF_AI_CD, RAM.SUPPRESS_AI_CD)
		end
	end
end

local function draw_assist_hud(scr, y)
	if not CFG.HUD_ENABLED then return end
	local tags = {}
	if CFG.FREEZE_TIMER then tags[#tags + 1] = "T-" end
	if CFG.NO_MINIONS then tags[#tags + 1] = "M-" end
	if CFG.LOCK_PLAYER_HP then tags[#tags + 1] = "HP+" end
	if #tags == 0 then return end

	local assist_text = "AST[" .. table.concat(tags, " ") .. "]"
	scr:draw_text(CFG.HUD_X, y, assist_text, 0xFF66EEFF, 0xCC000000)
end

local function on_frame_done()
	if not state.enabled or not state.screen or not state.mem then
		return
	end

	local m = state.mem
	if CFG.LOCK_PLAYER_HP then
		apply_lock_player_hp(m)
	end

	local scr = state.screen
	local boss = state.boss_addr
	local prof = state.boss_profile
	local boss_hud_active = false

	if state.active and boss and prof and match_boss_slot(m, boss) == prof then
		local s28 = m:read_u8(boss + RAM.OFF_STATE_TOP)
		local hp  = m:read_u16(boss + RAM.OFF_HP)
		if s28 == 0x02 and hp > 0 then
			boss_hud_active = true
			local box_visible = (CFG.BOX_HIDE_SECONDS == 0) or (state.box_timer > 0)
			local color = (state.atk_flash > 0) and CFG.BOX_FLASH_COLOR or CFG.BOX_COLOR

			-- 繪製 BOSS 鎖定框
			if box_visible then
				local cam_x = m:read_u16(RAM.CAMERA_X)
				local cam_y = m:read_u16(RAM.CAMERA_Y)
				local bx = m:read_u16(boss + RAM.OFF_POS_X)
				local by = m:read_u16(boss + RAM.OFF_POS_Y)
				local bz = m:read_i16(boss + RAM.OFF_POS_Z)

				local half_w = prof.box_half_w or CFG.BOX_HALF_W
				local height = prof.box_height or CFG.BOX_HEIGHT
				local sx = bx - cam_x
				local sy = 224 - (by - cam_y) - bz
				local x0 = clamp(sx - half_w, 1, 382)
				local x1 = clamp(sx + half_w, 1, 382)
				local y0 = clamp(sy - height + 6, 1, 222)
				local y1 = clamp(sy + 6,          1, 222)

				scr:draw_box(x0 - 1, y0 - 1, x1 + 1, y1 + 1, CFG.BOX_OUTLINE_COLOR, 0x00000000)
				scr:draw_box(x0,     y0,     x1,     y1,     color,                 0x00000000)
			end

			-- 繪製右下角精簡狀態 HUD
			if CFG.HUD_ENABLED then
				local s29 = m:read_u8(boss + RAM.OFF_STATE_HURT)
				local mode_str = state.manual_hold and "MAN" or "AI"
				local mnt_tag  = state.boss_mounted and "*" or ""
				local act_str
				if s29 ~= 0 then
					act_str = "HURT"
				elseif state.player_move_active then
					act_str = state.player_move_label
				elseif state.was_walking then
					act_str = "WALK"
				else
					act_str = "IDLE"
				end
				local hud_text = string.format("P%d:%s%s[%s] %-6s HP:%d",
					state.player_num, prof.name, mnt_tag, mode_str, act_str, hp)
				scr:draw_text(CFG.HUD_X, CFG.HUD_Y, hud_text, color, 0xCC000000)
			end
		end
	end

	-- 若任一輔助參數為 true，於右下角顯示簡短標記（不影響既有 HUD 排版）
	draw_assist_hud(scr, boss_hud_active and (CFG.HUD_Y - 10) or CFG.HUD_Y)
end

-- ============================================================
-- 外掛入口（以模組層級變數保存訂閱，避免被 Lua GC 回收）
-- ============================================================
local reset_sub, frame_sub

function wof_boss.startplugin()
	reset_sub = emu.add_machine_reset_notifier(on_reset)
	frame_sub = emu.add_machine_frame_notifier(on_frame)
	emu.register_frame_done(on_frame_done, "wof_boss_hud")
end

return exports
