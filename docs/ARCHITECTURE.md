# 架構與模組契約

## 核心原則
1. 單一職責：一個腳本只擁有一種主要變更理由。
2. 低耦合：模組不直接操縱其他模組的內部節點。
3. 單向依賴：流程層可呼叫領域服務；角色與武器不得反向呼叫流程管理器。
4. 訊號只通知已發生的事件；不可用 Signal 隱藏同步命令。
5. Resource 保存設定與平衡資料；執行期狀態留在 Node/RefCounted。
6. 視覺表現不決定遊戲規則；動畫結束需透過明確事件回報。

## 模組責任
- SceneRouter：場景切換。
- GameSession：跨場景對局設定（模式、角色選擇）。
- BattleManager：戰鬥狀態與流程協調，不計算傷害、不播放特效。
- TurnManager：只管理當前玩家與回合切換。
- WeaponManager：建立及回收投射物，不決定回合。
- DamageSystem：計算並套用傷害，不控制動畫。
- EffectManager：建立視覺特效，不改變血量。
- CharacterBase：角色自身生命值與陣營資訊。
- ProjectileBase：投射物移動、碰撞事件與牆面反應。
- BattleHUD：顯示資料並提出玩家操作意圖，不直接修改角色生命值。

## 牆壁規則
中央牆是 BattleScene 中的 StaticBody2D，使用獨立碰撞層與群組 `arena_wall`。牆體沒有生命值、沒有受傷函式，也不接受武器傷害。投射物接觸牆時，依 WeaponData.wall_response 執行反彈或停止。

## 對戰模式演進
- LOCAL：兩位玩家共用一台裝置，先完成。
- AI：AI 只實作 `IPlayerController` 同等控制介面，不直接修改戰鬥狀態。
- ONLINE：網路層負責傳輸輸入命令與同步權威結果；不把 RPC 塞進角色或武器腳本。

## 模組完成定義
- 能單獨載入/測試。
- 對外介面與 Signal 有文件。
- 不依賴 UI 節點路徑。
- 有基本錯誤處理。
- 修改後通過相關單元測試及整合測試。
