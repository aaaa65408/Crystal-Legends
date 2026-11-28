# 主城原圖與透明點擊熱區

## 畫面原則

主城背景必須使用使用者提供的完整 1536x864 原圖。圖片已經包含城堡、建築、資源 HUD、活動圖示、聊天區及底部功能圖示；程式不再繪製替代建築、色塊或文字按鈕。

## 圖片資產位置

將原始圖片放在：

`res://assets/ui/遊戲主介面.webp`

原圖已成功提交至 GitHub 分支 `fix/main-town-reference-image`，路徑為 `assets/ui/遊戲主畫面.webp`。檔案大小約 380 KB。

## 互動實作

`scripts/main/town_view.gd` 只載入原圖，並根據原圖 1536x864 座標建立透明 Button 熱區。熱區使用 1280x720 專案視窗比例縮放，不繪製按鈕外觀。建築、右側活動、左上玩家資訊、左下聊天及底部功能列皆有對應入口。

## 登入流程

`project.godot` 啟動場景維持 `res://scenes/menu/Login.tscn`。登入腳本 `scripts/ui/login_screen.gd` 不修改；訪客登入成功後仍進入 `GameHub.tscn`，再顯示主城圖片。

## 驗證限制

尚未在 Godot 4.7 執行場景載入或 Android 實機測試。圖片已存在於分支。開啟 Godot 4.7 後，請驗證圖片載入與點擊熱區位置；如有偏差，依實機截圖微調座標。
