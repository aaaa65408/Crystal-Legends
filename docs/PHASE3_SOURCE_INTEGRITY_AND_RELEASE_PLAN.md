# 第三階段：來源完整性、效能與發布準備

## 1. 專案來源與完整性（最高優先）

### Bounce 參考儲存庫
- aaaa65408/Bounce 的根目錄可見 AndroidManifest.xml、META-INF/、assets/，資源說明文件位於 assets/res/Readme.md。
- 遞迴 Git tree 回報 68,852 個項目且被 GitHub 標記為 truncated；已保存的資源盤點記錄為 61,957 個檔案。
- 主要內容是遊戲資源：PNG、Spine 類 .skel、.atlas、音效、地圖、UI、粒子與 .bomb 地形遮罩。
- 可見 34 個 Lua 檔案，主要位於 assets/res/scene/，另有裝備資源 Lua；另有一個 Python 圖像讀取工具。
- 未發現 Godot 專案檔（project.godot、.tscn、.gd），也未發現 Android Studio/Gradle 專案結構。AndroidManifest.xml 是二進位資料，並非可直接當文字原始碼閱讀的檔案。
- 判斷：這個儲存庫主要是 Android 遊戲拆包／資源與部分 Lua 配置，不是完整可直接重建的遊戲引擎原始碼。可以研究資源組織、動畫、地圖、特效與部分配置，不應把它當成可直接移植的 Godot 程式庫。

### Crystal-Legends 專案
- 已確認根目錄有 project.godot、scenes/、scripts/、resources/、assets/、addons/，屬於完整 Godot 專案原始碼結構。
- project.godot 設定 Godot 4.7、1280×720、GL Compatibility，主場景為登入介面。
- 本分支由第二階段分支建立，保留先前碰撞與雙人戰鬥改動；不直接覆蓋 main。

## 2. 第三階段已做的安全改良（09）

- 新增可選效能監控面板：桌面按 F3 顯示／隱藏，預設關閉，不介入遊戲流程。
- 面板每 0.5 秒更新 FPS、物件數、節點數、Draw Calls 與靜態記憶體使用量，方便在 Godot 實機比較場景負載。
- 修正投射物掃掠查詢：查詢 Transform 現在會包含 CollisionShape2D 的本地 Transform，避免碰撞形狀有位移／旋轉時查詢位置與實際形狀不一致。
- 特效管理器新增同時存在數量上限（預設 24），超量時先回收最舊特效，避免大量連續命中時節點無限制累積。
- 投射物與命中特效原本已有 queue_free() 生命周期回收；目前沒有證據顯示每回合高頻生成足以證明物件池有收益，因此先不引入池化複雜度。

## 3. 09–12 後續工作順序

| 項目 | 狀態／下一步 |
|---|---|
| 09 效能穩定性 | 已加監控與特效上限；需在低階 Android 實測 FPS、記憶體與發熱 |
| 10 玩法擴充 | 先把武器屬性與傷害規則集中到 Resource；再做技能與 AI，不先大量加內容 |
| 11 架構重構 | 保留 SceneRouter/GameSession 作為少量 Autoload；繼續讓角色、武器、回合、傷害、特效各自負責單一職能 |
| 12 Android 發布 | 目前未確認 Android export preset、簽章、SDK/JDK 與 AAB；先建立可重現匯出設定，再做裝置矩陣測試 |

## 4. 驗證限制

- 本次只做靜態儲存庫檢查與程式修改，未在 Godot 4.7 執行編譯／遊戲測試。
- 效能面板顯示的是執行時監測值；尚無實機數據，不能宣稱 FPS、記憶體或啟動速度已改善。
- Bounce 的二進位 .skel、.atlas、部分 PNG 與 .bomb 仍須各自確認格式與授權；不直接複製到 Crystal-Legends。