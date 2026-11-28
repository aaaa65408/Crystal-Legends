# 恢復單人冒險主線與可破壞地形

## 修復原因
舊版 `main_menu.gd` 將「開始冒險」錯誤導向 `BattleScene.tscn`，並呼叫雙人對戰設定。該場景仍掛載 `CenterWall.tscn`，造成已決定的單人冒險方向被舊測試架構覆蓋。

## 本次修改
1. `scripts/ui/main_menu.gd`
   - 戰前整備標示改為單人冒險。
   - 開始按鈕改為「開始冒險」。
   - 改用 `GameSession.configure_adventure(character_id, stage_id)`。
   - 正式導向 `scenes/battle/AdventureBattle.tscn`。
2. `scripts/battle/destructible_terrain.gd`
   - 新增 16 px 分段高度場。
   - 每個地形分段同時建立 Polygon2D 視覺與 StaticBody2D／RectangleShape2D 碰撞。
   - `apply_explosion` 依爆炸中心與半徑降低局部地表，形成可累積彈坑。
3. `scripts/battle/adventure_battle.gd`
   - 移除原本固定 ColorRect 地面，改建立可破壞地形。
   - 投射物落地依地形高度判定，不再依固定 y 座標判定。
   - 地面爆炸會挖坑，並依爆炸距離對敵人造成範圍傷害。
   - 此場景不載入中央牆，亦不使用左右雙人角色生成。

## 尚未完成
- 玩家與敵人尚未使用地形碰撞進行動態站立、滑落或被掩埋判定。
- 地形目前為分段高度場，尚未支援完整任意形狀挖洞、地下洞穴、懸空地形或材料差異。
- 風力尚未接入實際彈道。
- 關卡進度、獎勵與存檔仍是後續工作。
- 舊雙人戰鬥場景仍留在專案供測試；它不再是冒險主線入口。

## 驗證狀態
本次已提交 GitHub 分支並檢查修改內容與引用路徑。執行環境沒有 Godot 4.7 執行檔，尚未執行 Godot parser、場景載入、碰撞測試或 Android 實機測試。此修復為程式碼層面的主線恢復與地形原型接入，仍需本機驗收。
