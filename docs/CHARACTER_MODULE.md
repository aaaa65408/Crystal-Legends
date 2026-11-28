# 第三階段：角色系統

## 模組內容
- `CharacterData`：角色靜態資料（ID、名稱、最大生命值、配色、可選貼圖/頭像）。
- `CharacterBase`：角色執行期狀態（陣營、目前生命值、受傷、治療、死亡）。
- `CharacterManager`：角色場景註冊、生成、查詢與清除。
- `Lia.tscn` / `Eve.tscn` / `Mia.tscn`：共用 CharacterBase，只指定各自資料資源。
- `BattleScene`：從 GameSession 讀取雙方角色 ID，在左右生成點各生成一名角色，並把生命值事件轉接至 HUD。

## 角色資料
- 莉亞：120 HP
- 艾芙：110 HP
- 米雅：100 HP

以上生命值目前是開發測試基準，後續可直接在 `resources/characters/*.tres` 調整，不需修改角色程式。

## 對外 API
### CharacterBase
- `take_damage(amount)`：承受傷害。
- `heal(amount)`：治療。
- `restore_full_health()`：恢復滿血。
- `health_changed(character_id, faction_id, current, maximum)`：生命值改變。
- `character_died(character_id, faction_id)`：角色死亡。

### CharacterManager
- `spawn_character(character_id, faction_id, spawn_position, container)`：生成指定角色。
- `get_character(faction_id)`：取得指定陣營角色。
- `get_all_characters()`：取得目前有效角色。
- `clear_characters()`：清除所有角色。

## 依賴規則
- CharacterBase 不知道 BattleManager、TurnManager、WeaponManager 或 HUD 的存在。
- CharacterManager 不決定角色屬性，也不計算傷害。
- BattleScene 只負責組裝模組、讀取 GameSession 設定及接收 Signal。
- UI 只顯示角色狀態，不直接修改角色生命值。

## 美術替換
目前使用清晰的向量佔位角色，確保生成、碰撞、陣營識別與血量流程可先測試。
正式 Q 版角色 PNG 可放入 `assets/characters/{lia,eve,mia}/`，再於各自 `CharacterData.tres` 指定 `sprite_texture`。替換素材不需要修改 CharacterManager 或 BattleScene。
