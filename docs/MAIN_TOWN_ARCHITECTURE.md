# 主城介面與分層架構

## 本次主城入口調整

登入成功／訪客體驗後進入 `scenes/menu/GameHub.tscn`，由 `scripts/ui/game_hub.gd` 作為主城控制器。主城視覺由 TownView 負責，模組內容由 ModulePanel 呈現，模組定義集中於 TownModuleCatalog。

## 分層

- **Presentation**：`scripts/main/town_view.gd`，負責主城背景、HUD、建築入口、活動入口、底部功能列及聊天入口。
- **Application / Controller**：`scripts/ui/game_hub.gd`，負責接收事件、開啟或關閉模組、呼叫 SceneRouter。
- **Module UI**：`scripts/main/module_panel.gd`，負責模組面板生命週期、功能項目與入口狀態。
- **Feature Catalog**：`scripts/main/town_module_catalog.gd`，集中管理每個模組的標題、描述、功能清單及快速入口。
- **Core / Scene routing**：沿用既有 `SceneRouter`，不在各模組自行切換場景。

## 已接通的主城入口

鐵匠鋪、公會、商城、研究所、任務大廳、冒險出征、訓練場、時裝屋、背包、競技場、玩家資料、七日登入、精彩活動、活動中心、福利、儲值、設定、聊天，以及底部的對戰、副本、背包、時裝、強化、技能、圖鑑、成就、排行、其他。

## 重要規則

- 英雄招募、英雄殿堂與獨立英雄角色不建立；角色外觀由時裝屋管理。
- 不新增資源採集建築。
- 冒險、訓練場及競技場後續共用 BattleSystem / ProjectileSystem / TerrainSystem。
- 公會、線上競技、世界聊天、好友及排行榜需要後端服務；本機版只提供清楚的入口與功能規格，不偽裝成已連線。
- 儲值入口目前僅預留，不執行真實付款。
- 本次先完成主城進入流程、所有入口可點擊及模組介面骨架；武器強化、存檔、商城交易、任務獎勵等資料操作仍需後續接上各自的系統與持久化資料。

## 尚待 Godot 驗證

目前執行環境沒有 Godot 4.7，尚未執行場景載入、GDScript parser 或 Android 實機測試。合併前需在 Godot 4.7 開啟專案，確認控制項佈局與各入口互動。
