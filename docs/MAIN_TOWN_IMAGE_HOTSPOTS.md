# 主城原圖、動態通知與設定介面

## 主城美術與入口

主城以使用者提供的完整 1536x864 原圖作為底圖：
`res://assets/ui/遊戲主畫面.webp`

不重新繪製建築或 HUD。TownView 只在原圖上放置透明點擊熱區，並疊加需要動態變化的玩家資料。

## 動態通知規則

- 紅色通知圓點使用 `紅色閃亮通知圓點徽章.png`。
- 每個模組的通知狀態由 `TownState.mark_new_content(module_id)` 設定。
- 開啟該模組時呼叫 `acknowledge_module(module_id)`，該模組所有紅點一起消失。
- 新內容再次產生時再次呼叫 `mark_new_content`，紅點重新顯示。
- 初始所有新內容旗標皆為 false，不會無故顯示紅點。

## 任務驚嘆號規則

- 任務提示使用 `金色邊框紅色驚嘆號通知徽章.png`。
- 顯示條件為 `TownState.pending_task_count > 0`。
- 任務數量歸零時隱藏；新增可處理任務時重新顯示。
- 點開任務大廳不會直接清除驚嘆號，必須完成／領取任務並更新任務數量。

## 初始貨幣

TownState 初始值：
- 金幣：0
- 鑽石：0
- 彩鑽：0

主城原圖內的示意貨幣數字會由動態顯示遮罩覆蓋；體力 200/200 不屬於上述貨幣，暫時保留原圖顯示。

## 設定介面

設定介面使用兩張上傳圖片：
- 基礎頁：`卡通風格中文遊戲設置介面.png`
- 功能頁：`卡通風格遊戲設定介面.png`

並使用 `金色勾選方框圖示.png` 作為開關狀態。設定包含：
- 音樂、音效、語音開關及音量
- 跑動速度
- 語言、FPS 上限
- 畫面震動、受擊傷害數字、震動回饋

設定值存於 `user://town_settings.cfg`。音量會嘗試套用至 AudioServer 的 Music、SFX、Voice bus；若專案尚未建立對應 bus，設定值仍會保存，但實際音訊效果需補齊 bus 後才會生效。

## 分層

- `scripts/core/town_state.gd`：玩家貨幣、任務數量、通知旗標、設定值及設定保存。
- `scripts/main/town_view.gd`：原圖、透明熱區、貨幣數值、通知顯示。
- `scripts/main/settings_panel.gd`：設定美術與互動控制。
- `scripts/main/module_panel.gd`：設定入口路由至設定專屬介面。
- `scripts/main/town_module_catalog.gd`：各功能模組資料。
- `scripts/main/town_controller.gd`：主城與模組流程控制。

## 驗證限制

尚未在 Godot 4.7 執行場景載入、GDScript parser 或 Android 實機測試。需在本機確認設定圖控制項座標、圖片縮放與音訊 bus 名稱。任務與新內容事件目前提供狀態 API，待任務／活動系統產生事件時呼叫。
