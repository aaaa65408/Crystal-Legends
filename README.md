# ThrowBattle — Godot 4 專案骨架

這是可在 Godot 4.x 開啟的模組化專案骨架。第一階段重點是資料夾、場景邊界、Autoload 範圍與模組通訊規範，尚未宣稱完成可玩的戰鬥。

## 已確定規格
- 橫向 16:9，基準解析度 1280×720
- Android 為主要目標平台
- 回合制，雙方各一名角色
- 對戰模式分階段：本機雙人 → AI → 線上
- 中央牆永久存在、不可破壞
- 武器碰牆時由武器資料決定反彈或停止

## 開啟方式
1. 解壓縮 ZIP。
2. 使用 Godot 4.x 的 Project Manager 選擇 `project.godot`。
3. 開啟後按 F6 可執行目前場景，按 F5 執行主選單。
4. 目前主選單可切入戰鬥場景；戰鬥系統是骨架，尚未完成投擲玩法。

## 架構規則
- `scenes/`：場景組裝；不放遊戲規則。
- `scripts/`：每個腳本只負責一個明確職責。
- `resources/`：可調整的資料，不把平衡數值硬寫在流程控制器。
- `assets/`：原始美術、音效。
- `ui/`：介面場景。
- `tests/`：單元與整合測試位置。
- `docs/`：架構與模組契約。

Autoload 僅保留 `SceneRouter` 與 `GameSession`。角色、武器、回合、傷害、特效等都不是全域單例。

## 依賴方向
`UI / Input → Battle Flow → Domain Managers → Character / Projectile`
視覺動畫與音效訂閱事件，不反向控制戰鬥規則。
跨模組優先使用 Signal；資料透過 Resource 傳遞；禁止到處使用 `get_node("/root/...")`。

## 下一階段
1. 補齊 BattleScene 的背景、牆壁、左右生成點與 HUD。
2. 建立角色基底與三名角色資料。
3. 完成回合狀態機。
4. 完成投擲輸入、拋物線預覽與投射物碰撞。
5. 先讓本機雙人完整打一場，再加入武器種類。


## 第三階段：角色系統
- 角色資料：`resources/characters/*.tres`
- 角色場景：`scenes/characters/{Lia,Eve,Mia}.tscn`
- 共用角色能力：`scripts/characters/character_base.gd`
- 生成管理：`scripts/managers/character_manager.gd`
- 目前使用向量佔位角色；正式 PNG 美術可透過 CharacterData 的 `sprite_texture` 替換。
- 進入戰鬥場景時依 GameSession 的角色 ID 在左右生成點各生成一名角色，HUD 顯示雙方生命值。


## 角色血量 HUD 更新
- 使用 `assets/ui/character_health_panel_source.png` 作為使用者原圖存檔。
- `CharacterHealthPanel.tscn` 顯示動態名稱、HP 數字與綠色血條。
- 左右 HUD 分別綁定各自角色；傷害經 DamageSystem 更新角色血量後自動刷新。
- 詳細說明見 `docs/HEALTH_HUD_MODULE.md`。


## 美術更新：中央石牆與血量框
詳見 `docs/WALL_AND_HEALTH_ART.md`。四張地圖石牆已依檔名加入並隨地圖切換；血量框換成最新無字金屬愛心 PNG。


## 第四階段：武器投擲與回合戰鬥核心
- Android 觸控與桌面滑鼠拖曳瞄準。
- 按住蓄力、放開投擲，顯示拋物線預覽。
- 六種武器資料與向量佔位造型。
- 投射物重力、旋轉、牆面反彈/停止、地面與邊界結束。
- 命中由 DamageSystem 套用，回合於投射物結束後切換。
- 詳細操作與驗收見 `docs/PHASE4_COMBAT_CORE.md`。


## 修正版：跨牆拋物線與鏡頭追蹤
- 開場鏡頭放大並聚焦當前玩家領地。
- 投擲後鏡頭平滑追蹤飛行中的武器，進入對方領地。
- 投擲物結束後，鏡頭切換到下一位玩家。
- 發射點提高至角色頭部附近；預設高拋弧線調整為可越過中央高牆並落向對方角色。
- 蓄力倍率與重力平方同步，確保預覽軌跡與實際飛行保持一致。
- 測試步驟見 `docs/PHASE4_CAMERA_TEST.md`。


## 自由角度與自我傷害更新
- 取消仰角 clamp，玩家可自由選擇朝上、水平、朝下的投擲角度。
- 投射物離開出生保護距離後可命中自己，命中同樣會扣除 HP。


## 最新版本：Phase 13 登入與主城介面

啟動專案後會先進入原創登入介面，選擇「立即體驗」可進入遊戲主城。主城「進入冒險」會連接既有角色選擇與戰鬥流程。詳細功能狀態與尚未串接的服務請見 `docs/PHASE13_LOGIN_AND_HUB_UI.md`。


## Phase 14：模式與關卡介面改造

主城的「進入冒險」已改為進入模式／關卡選擇地圖；選定關卡後進入全新戰前整備頁，可選雙方角色與戰場，再進入原有戰鬥。詳細內容與功能限制見 `docs/PHASE14_MODE_AND_STAGE_UI.md`。


## Phase 15：角色素材與單人冒險

新增莉亞、米雅、艾芙角色動畫影格，戰前整備改為單人選角與關卡選擇，並新增方向移動、角度、蓄力強度、拋射預覽、道具快捷欄與單人敵人戰鬥原型。詳見 `docs/PHASE15_ADVENTURE_CHARACTERS_HUD.md`。


本版本的啟動流程仍從登入與主城開始；「進入冒險」會進入單人關卡地圖，接著選擇莉亞／米雅／艾芙及戰場，最後進入新的 `AdventureBattle.tscn` 單人戰鬥原型。舊有雙人測試戰鬥場景保留作為開發測試，不再是主要入口。


## Phase 16：米雅待機序列

已整合使用者另行提供的 5 張 180×180 RGBA PNG，覆蓋米雅待機動畫並以 5 FPS 循環播放。詳細來源與檔案位置見 `docs/PHASE16_MIA_IDLE_SEQUENCE.md`。


## Phase 17：Bounce 原始資源研究與戰鬥回饋改良

- 已盤點 `Bounce` main 分支完整 Git tree：68,852 個項目、61,957 個檔案；副檔名與主要資源群組數量見 `data/bounce_source_inventory.json`。
- 來源戰鬥資源群組擴充至 bullet、blast、crater、particle、skill、buff、livings、animation、emotion。
- 已將來源 plist 粒子參數（目前已整理 249 組 profile）接入單人冒險戰鬥，使用程序化圓點作為尚未解碼原始貼圖時的替代渲染。
- 投射物命中改為線段到敵人的最近距離測試，降低高速飛行時穿過目標的漏判。
- 預覽軌跡與實際發射共用速度與槍口偏移；敵方回合期間鎖定玩家發射。
- 威力道具現在會正確加成下一次命中傷害，而不是只加發射速度。
- `.bomb` 地形遮罩仍未視覺驗證 bit order，尚未接入即時地形破壞。
- 詳細研究證據與限制見 `docs/PHASE17_BOUNCE_RESEARCH_AND_COMBAT_IMPROVEMENTS.md`。

本階段未在 Godot runtime 執行測試；需要在本機 Godot 4 開啟專案進行 parser 與遊戲驗收。


## 第三階段：效能與發布準備
- Bounce 來源完整性與限制、Crystal-Legends Godot 專案結構、第三階段改良與 Android 發布待辦見 `docs/PHASE3_SOURCE_INTEGRITY_AND_RELEASE_PLAN.md`。
- 戰鬥場景可按 F3 開啟效能監控（FPS、物件／節點數、Draw Calls、靜態記憶體）；預設關閉。
- 命中特效同時存在數量預設上限 24，投射物掃掠碰撞已納入碰撞形狀本地 Transform。
- 尚未在 Godot 4.7 或 Android 實機執行驗收；效能指標需以實測為準。
