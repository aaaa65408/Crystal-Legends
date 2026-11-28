# 地圖石牆與名稱／血量框美術整合

## 中央石牆
依照上傳檔名對應：
- 森林瀑布地圖 → `assets/walls/森林瀑布石牆.png`
- 冰雪王國地圖 → `assets/walls/冰雪王國石牆.png`
- 熔岩火山地圖 → `assets/walls/熔岩火山石牆.png`
- 沙漠遺跡地圖 → `assets/walls/沙漠遺跡石牆.png`

四張石牆保留透明背景，依 1280×720 畫面高度的 45% 等比例縮放，底部貼齊地面碰撞上緣。中央石牆使用獨立 StaticBody2D，碰撞寬度 42 px，不可破壞；美術 Sprite2D 獨立顯示。

切換地圖時，StageData 對應的背景與石牆識別碼一致，CenterWall 自動切換紋理。

## 名稱與血量框
使用使用者最新上傳的無字金屬愛心生命值介面 PNG 作為底圖；動態文字覆蓋在名稱區與 HP 區。綠色血條獨立縮放，隨 CharacterBase.health_changed 訊號更新。
