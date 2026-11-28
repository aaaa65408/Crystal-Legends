# 第二階段：技術與畫面品質整合紀錄

本階段以 `phase-2-physics-visual-quality` 分支進行，避免直接改動 main。本文記錄目前程式證據、已實作項目與尚待 Godot 執行驗收的項目。

## 05｜物理與碰撞系統

### 已整合
- `scripts/weapons/projectile_base.gd` 改為每個物理影格沿移動路徑做形狀掃掠查詢，取樣間距 6 Godot units，避免高速投射物只在終點檢查而穿過窄碰撞體。
- 掃掠查詢同時檢查 Physics Body 與 Area，碰撞遮罩沿用投射物場景的 layer/mask 設定。
- 碰撞事件統一由 `_resolve_collider` 處理，避免 Area 訊號和掃掠檢查重複結算。
- 中央牆反彈沿牆面法線反射速度，套用既有 `bounce_damping`（預設 0.72），最多反彈 3 次；反彈後將投射物推出牆面，避免下一影格重複卡在牆內。
- 地面反彈沿用 `terrain_bounces_remaining` 與阻尼，並把投射物推出地面，避免連續重複觸發。
- 保留出生區自傷保護：離開 80 units 後，回頭命中自己仍會正常造成傷害。
- 保留引信、最大飛行時間、風力與重力計算。

### 尚待驗收
- 在 Godot 4.7 實際測試牆面正撞、斜撞、擦邊、連續反彈、地面反彈、角色命中及自傷。
- 確認所有武器的 `wall_response`、`terrain_bounces`、碰撞遮罩與碰撞形狀設定符合預期。
- 目前掃掠以固定 6 units 取樣；若有極薄或高速特殊碰撞體，仍需壓力測試與必要時改用更精確的 shape cast/運動測試。
- `scenes/battle/BattleScene.tscn` 現已實例化 `ArenaBounds.tscn`，左右與天花板邊界正式接入雙人戰鬥場景。

## 06｜鏡頭與戰鬥場景

### 已有程式
- 專案視窗基準為 1280×720，16:9；stretch mode 為 `canvas_items`。
- `scripts/battle/battle_scene.gd` 已設置 Camera2D zoom=2，起始位置在左方區域。
- 玩家回合開始時，依陣營將鏡頭聚焦到己方角色。
- 投射物發射後，鏡頭改為追蹤投射物，速度設定高於角色鏡頭跟隨。
- 回合狀態切換時，鏡頭重新聚焦下一位玩家。
- `CenterWall.tscn` 與 `center_wall.gd` 已有獨立石牆碰撞體，石牆美術依場景切換，碰撞形狀不依賴貼圖透明區。

### 已完成的場景接線修正
- `scenes/battle/BattleScene.tscn` 已直接改掛 `scripts/battle/battle_scene.gd`，不再掛載舊的 `artillery_battle.gd`。
- 新場景已實例化 `CenterWall`、`Ground`、`ArenaBounds`、左右出生點、`CharacterManager`、`ProjectileBase`、`DamageSystem`、`EffectManager` 與雙方血量面板。
- `BattleManager`、`TurnManager`、`WeaponManager`、`DamageSystem`、`EffectManager` 均已接上各自專責腳本，節點路徑對應戰鬥控制器的 onready 引用。
- `scripts/ui/main_menu.gd` 的開始按鈕已改為設定本機雙人對戰資料，並直接切換至 `BattleScene.tscn`；左方角色使用玩家選擇，右方角色自動選擇不同角色。
- `ArenaBounds.tscn` 已正式接入；HUD 血量面板移至畫面上方固定位置，瞄準輸入排除 HUD 區域。
- `StageSelector` 現在會先建立四個場景選項，再同步目前選取的場景。

### 尚待驗收
- 在 16:9、不同視窗尺寸及手機橫向解析度測試鏡頭裁切。
- 驗證開局己方區域可見、投擲物穿越中央牆附近時持續跟隨、進入敵方區域、落地後回合切換與鏡頭復位。
- 確認 HUD 固定在螢幕座標，不隨 Camera2D 移動。

## 07｜角色動畫與素材

### 已有素材結構
- 三名角色 `lia`、`eve`、`mia` 均有獨立素材目錄與 portrait。
- 目前可見的動作目錄包含 `idle`、`aim`、`throw`、`hit`、`down`、`win`。
- `scripts/battle/adventure_battle.gd` 以 SpriteFrames 從 PNG 序列載入角色動作，使用兩位數影格檔名（例如 `00.png`）。
- 雙人角色場景則透過 `CharacterData.sprite_texture` 載入角色貼圖，和冒險模式的 SpriteFrames 動畫路徑不同。

### 尚待驗收／改良
- 需盤點每個動作實際 PNG 數量、尺寸、透明通道、畫布中心與角色基準線；目前僅確認目錄存在，未對每張二進位圖片做像素檢查。
- 需製作影格對齊檢查表，確認 idle/aim/throw/hit/down/win 不跳動、不縮放、不漂移。
- 遊戲內優先使用 PNG 序列 + SpriteFrames，因為可逐格檢查、可設定 FPS、循環及事件節點。APNG 若匯入器未明確支援，不應直接假設可作為 SpriteFrames 動畫；可先轉成 PNG 序列。
- 武器目前主要由 `ProjectileBase._build_visual()` 程序化繪製，並非完整獨立飛行動畫素材；後續再替換為對齊的 SpriteFrames/AnimatedTexture 資源。
- 需檢查大型 PNG 的 VRAM、匯入壓縮、Filter、Mipmaps 與重複載入情況。

## 08｜遊戲 UI 與操作體驗

### 已有程式
- `CharacterHealthPanel.tscn` 與 `character_health_panel.gd` 顯示角色名稱、目前/最大 HP 及血條，透過角色 `health_changed` 訊號更新。
- `battle_scene.gd` 已有武器選擇器、拖曳瞄準、蓄力條、回合狀態與操作提示。
- HUD 位於獨立 CanvasLayer/場景 HUD 節點，不應隨戰場鏡頭縮放。
- 冒險戰鬥模式有移動、角度、力度、補血、強化、護盾及長按發射控制。

### 尚待驗收／改良
- 需實機確認手機觸控的按鈕熱區、手指拖曳與放開行為、HUD 遮擋及安全邊界。
- 需測試武器選單在瞄準時不會誤觸發射。
- 雙人戰鬥需補齊勝利／失敗結算畫面、重新開始與返回選單流程；目前已看到死亡後更新狀態文字及 BattleManager.finish_battle，但不能據此判定結算 UI 已完成。
- 統一雙人戰鬥與冒險模式的按鈕尺寸、字級、血條及狀態提示規範，但保留各模式不同操作。

## 本分支修改範圍

- 已修改：`scripts/weapons/projectile_base.gd`、`scenes/battle/BattleScene.tscn`、`scripts/battle/battle_scene.gd`、`scripts/ui/main_menu.gd`。
- 已替換：舊砲戰場景接線與單人冒險開始流程，改由新版本機雙人戰鬥架構接管主戰鬥入口。
- 尚未修改：角色圖檔與動畫素材；勝利／失敗結算畫面及重新開始流程仍待實作。
- 未執行 Godot Editor/Runtime；本分支目前不能標記為「已通過遊戲測試」。
