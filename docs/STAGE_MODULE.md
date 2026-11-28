# 第二階段：戰鬥場景模組

## 已實作
- `BattleBackground`：只處理背景貼圖載入與等比例 cover 縮放。
- `StageData`：每個場景一份 Resource，背景素材與場景名稱資料化。
- 四個場景：森林瀑布、沙漠遺跡、冰雪王國、熔岩火山。
- `CenterWall.tscn`：獨立 StaticBody2D，位於 `arena_wall` 群組，無 HP/受傷 API。
- `Ground.tscn`：獨立地面 StaticBody2D，位於 `arena_ground` 群組。
- `ArenaBounds.tscn`：左右與頂部邊界獨立碰撞體。
- `SpawnPoints`：左右 Marker2D，提供 `get_spawn_position(faction_id)` 查詢。
- HUD 的場景選單僅呼叫 BattleScene 的 `set_stage`，不直接修改背景節點。

## 碰撞層約定
- Layer 1：世界幾何（地面、中央牆、邊界）。
- Layer 2：角色。
- Layer 3：投射物（Mask 至少包含 Layer 1、2）。

中央牆、地面與邊界皆為 StaticBody2D。牆沒有可破壞狀態；武器接觸後的反彈或停止由 Projectile/WeaponData 決定。

## 重要限制
目前已建立場景結構與碰撞體，但尚未完成角色生成、投擲控制、武器命中流程。場景切換選單是開發測試用途，正式選關 UI 會在後續 UI 階段獨立整理。

## 驗收建議
1. 開啟 `project.godot`，F5 從主選單開始。
2. 點本機雙人對戰進入戰鬥場景。
3. 使用右上選單切換四種背景。
4. 在 Godot 編輯器的 Debug > Visible Collision Shapes 開啟碰撞可視化，檢查地面、中央牆、左右及頂部邊界。
5. 檢查解析度改變時背景仍覆蓋整個 16:9 視窗。
