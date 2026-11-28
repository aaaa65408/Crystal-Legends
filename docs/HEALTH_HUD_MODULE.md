# 角色名稱與血量 HUD

## 美術來源
- `assets/ui/character_health_panel_source.png`：使用者提供的原始血量框。
- `assets/ui/character_health_panel_base.png`：清除原圖內固定角色名稱與固定數字後的動態底框。
- `assets/ui/character_health_fill.png`：從原圖綠色血條內部裁切的填充材質。

## 動態行為
- `CharacterHealthPanel` 分別綁定一名 `CharacterBase`。
- 名稱由該角色的 `CharacterData.display_name` 取得。
- 數字顯示目前 HP / 最大 HP。
- 綠色血條由 `TextureProgressBar` 顯示，隨 `health_changed` 訊號更新。
- 左右面板各自綁定不同角色，不共用血量狀態。

## 傷害流程
`ProjectileBase.target_hit` → `BattleScene` → `DamageSystem.apply_damage()` → `CharacterBase.take_damage()` → `health_changed` → 對應 `CharacterHealthPanel` 更新。

## 角色選擇
主選單既有的左右角色選擇器將角色 ID 寫入 `GameSession`。進入戰鬥時 `CharacterManager` 依 ID 生成角色；HUD 綁定生成後的角色，因此名稱自動跟隨選角。

## 版面
血量框使用 0.78 倍縮放，放在角色生成點下方。畫面基準解析度為 1280×720。
