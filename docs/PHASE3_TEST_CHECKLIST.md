# 角色與血量 HUD 驗收

1. 匯入 `project.godot`，按 F5 開啟主選單。
2. 左右選擇器各可選莉亞、艾芙、米雅。
3. 進入本機雙人戰鬥，確認名稱框顯示各自選擇的角色名稱。
4. 確認每個角色下方各有獨立血量框，顯示目前 HP / 最大 HP。
5. 在 Remote Scene Tree 選擇左方角色節點，於 Inspector 的 Script Methods/Debugger 或暫時測試呼叫 `take_damage(10)`。
6. 確認左方數字由 120 / 120 變成 110 / 120（以莉亞為例），綠色血條同步縮短；右方不變。
7. 對右方角色測試 `take_damage(20)`，確認只有右方血條下降。
8. 若透過 WeaponManager 生成 ProjectileBase 並命中角色，BattleScene 會將命中訊號交給 DamageSystem，再更新對應 HUD。
9. 角色 HP 歸零時，顯示勝負訊息。

注意：這個階段已接好「投射物命中 → 傷害系統 → 角色血量 → HUD」資料鏈；完整瞄準/投擲操作仍屬後續武器與戰鬥輸入階段。
