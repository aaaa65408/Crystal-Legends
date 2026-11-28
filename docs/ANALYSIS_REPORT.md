# 彈彈堂 Origin `bomb.zip` 資源分析與 Godot 4 整合建議

## 檢查範圍
本報告根據本次提供的 `bomb.zip` 實際 ZIP 目錄與檔案內容整理。ZIP 可完整測試（CRC 檢查通過），共有 9,822 個 ZIP 項目，其中 8,749 個檔案，解壓後檔案資料約 130.2 MiB。

## 實際檔案統計
- `.skel`: 4,487
- `.png`: 2,140
- `.atlas`: 1,405
- `.bomb`: 466
- `.plist`: 249
- `.json`: 2

依目錄統計：
- `bullet`: 1,178 atlas、1,339 png、4,078 skel
- `blast`: 227 atlas、287 png、409 skel、2 json、4 bomb
- `crater`: 462 bomb、514 png
- `particle`: 249 plist

## 可以借鑑並在 Godot 重做的系統
1. **武器資源分層**：投擲物（bullet）、命中爆炸（blast）、地形彈坑（crater）、粒子（particle）分開管理。
2. **飛行與命中流程**：發射、重力軌跡、碰撞、命中事件、爆炸、傷害、地形變形。
3. **爆炸範圍傷害**：以命中點為中心，按距離做傷害衰減；是否允許自傷由遊戲規則決定。
4. **地形破壞**：爆炸後切除地形遮罩，並同步重建碰撞形狀。此套件提供可調整的 alpha-mask 範例；實際專案仍需接上自己的地形碰撞架構。
5. **粒子配置資料庫**：本次 249 個 plist 已解析成 `data/particle_profiles.json`，保留可讀數值欄位，剔除嵌入式 `textureImageData` 大型圖像資料。這是資料轉換，不代表已將原遊戲特效圖像移植。
6. **Spine 動畫線索**：樣本 `.skel` 內可見版本字串 `3.8.95`，因此資源很可能使用 Spine 3.8.95 格式。Godot 不能直接將它們當成普通圖片播放；需要相容的 Spine runtime / 匯出流程及授權素材。

## 尚未解碼、不可宣稱已還原的內容
- `.png` 與 `.atlas` 樣本檔頭含自訂封裝標記，非標準 PNG/純文字 atlas。
- `.skel` 為二進位動畫資料；目前只確認版本線索，未完整解析骨骼、動畫名稱或時間軸。
- `.bomb` 為二進位資料，格式未確認。
- 因此不能從這個資料包準確推導武器傷害數值、爆炸半徑、武器物理參數或地形演算法。

## 本套件內容
- `addons/ddt_battle_reference/`: Godot 4 可移植的示範腳本。
- `data/resource_inventory.json`: 原始 ZIP 檔案清單與數量。
- `data/particle_profiles.json`: 249 份 plist 數值設定轉成 JSON。
- `docs/`: 分析報告及接入說明。

## 整合方式
將 `addons/` 與 `data/` 複製進現有 Godot 專案根目錄。先把 projectile、damage、trajectory、terrain helper 接到既有 BattleManager / WeaponManager；再以自己的或已獲授權的素材替換 placeholder。啟用插件會註冊 `BattleDamage` autoload；若專案已有同名節點，請避免重複註冊。

## 授權與素材
本套件不重新散布 `bomb.zip` 中的原始圖片、骨骼動畫、貼圖或原生二進位資源。它只包含資源清單、可讀設定數值與重新實作的通用 Godot 範例。請只在具有相應授權的前提下使用原遊戲素材。
