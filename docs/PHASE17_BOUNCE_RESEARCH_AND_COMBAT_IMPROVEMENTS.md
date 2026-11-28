# Phase 17 — Bounce 原始資源研究與冒險戰鬥改良

## 研究來源

- 原始資源倉庫：`aaaa65408/Bounce`
- 分支：`main`
- 以 GitHub recursive Git tree 盤點整個倉庫，並抽查戰鬥資源子目錄、粒子 plist、個別彈坑遮罩及本專案 Godot 腳本。
- 完整盤點摘要：`data/bounce_source_inventory.json`

## 可直接證實的資源結構

整個 Git tree 共 68,852 個項目，其中 61,957 個檔案。主要副檔名數量包含：

| 類型 | 檔案數 |
|---|---:|
| png | 29,074 |
| skel | 18,499 |
| atlas | 11,076 |
| bomb | 932 |
| ogg | 751 |
| plist | 509 |
| zip | 313 |
| fui | 232 |
| json | 171 |
| map | 163 |

戰鬥資源除了 projectile / blast / crater / particle，還有獨立的 skill、buff、livings、animation 資料夾。可確認的目錄數量與容量記錄在 inventory JSON。

## 粒子設定來源與限制

`assets/res/fight/bomb/particle` 有 249 個 plist。已直接讀取並和本專案的 `data/particle_profiles.json` 對照，確認其中包含 angle、angleVariance、duration、start/finish size、gravity、maxParticles、lifespan、rotation、source position、speed、顏色、blend function、textureFileName 等設定。

已核對的 profile 例子：

- `500231`：maxParticles=10、particleLifespan=0.15、startParticleSize=55、finishParticleSize=55、speed=0、startColorAlpha=0.541176、finishColorAlpha=0、textureFileName=500231.png。
- `51036`：maxParticles=50、particleLifespan=0.4、particleLifespanVariance=0.2、startParticleSize=10、finishParticleSize=0、speed=37、speedVariance=95、angleVariance=360、textureFileName=lizi.png。
- `51037`：maxParticles=30、particleLifespan=0.4、startParticleSize=3、finishParticleSize=24、speed=37、speedVariance=95，顏色資料呈紅／藍分量設定。

這些是來源 plist 的參數，不代表已經還原原作粒子貼圖或完全相同的渲染。抽查的部分 fight PNG 具有非標準 PNG 檔頭；本階段新加的 Godot 粒子效果採用程序化圓點作為暫代貼圖，參數則讀取來源 profile。原作 textureFileName、blendFunc 及引擎座標轉換仍未完整還原。

## 彈坑遮罩研究狀態

抽查 462 個 `.bomb` 檔案，其中 396 個符合：
- 前 4 bytes：little-endian uint32 width
- 接著 4 bytes：little-endian uint32 height
- 後續資料：每列 ceil(width/8) bytes 的 bit-packed mask

另有 66 個檔案不符合這個簡單長度規則，可能屬於延伸或不同版型。MSB-first 仍是工作假設，尚未能和解碼後的原作 crater image 做視覺比對。因此這個 mask decoder 仍是研究輔助程式，本階段沒有把它接到即時地形破壞，避免錯誤解碼破壞戰場。

## 本階段已改良的 Arcane Arena

### 1. 來源粒子 profile 接入戰鬥

新增 `scripts/effects/source_particle_burst.gd`：
- 讀取既有 249 組 `data/particle_profiles.json` 參數。
- 將 maxParticles、lifespan、size、angle、speed、gravity、start/finish RGBA 轉成一次性粒子點。
- 對單次效果限制最多 80 顆，避免來源 profile 的大量粒子拖慢行動裝置。
- 目前使用程序化圓點，不使用尚未解碼的原作貼圖。

戰鬥流程目前使用：
- 發射時：profile 51036。
- 命中時：profile 500231 閃光與 51036 粒子。
- 未命中／落地：profile 51036。

### 2. 投射物命中判定改良

原本採「投射物 X 超過敵人 X 且 Y 差距在固定範圍內」的判斷。現改為計算每一物理幀中投射物移動線段到敵人中心的最近點，避免高速投射物跨過敵人而漏判；命中半徑暫定 46 Godot units，屬於本專案玩法值，不是原作數值。

### 3. 預測軌跡和實際發射共用速度計算

建立共用發射速度函式與槍口偏移常數，預測線和實際投射物使用相同蓄力倍率、角度與發射點，減少兩者視覺不一致。初始角度標籤也修正為和滑桿初始值一致的 32°。

### 4. 回合鎖定

敵人反擊等待期間鎖住移動、蓄力及再次發射，避免玩家在敵人回合重複開火。

### 5. 修正威力道具效果

威力道具原先提示下一發傷害 +25%，實際卻把發射速度乘 1.25。現在改為將傷害乘數套用於下一發命中傷害，提示和程式效果一致。+25% 是本專案目前的暫定玩法設定，非從原作資料取得。

## 尚未完成／不能宣稱的部分

- 尚未解碼原作非標準 PNG、SKEL、ATLAS 的完整格式。
- 尚未把原作完整傷害曲線、風力、技能、Buff、寵物、角色 AI、關卡掉落等資料還原。
- 地形遮罩的 bit order 未視覺驗證，所以沒有接入即時地形破壞。
- 目前粒子僅使用來源 plist 參數與程序化圓點，不是原作粒子貼圖的完整復刻。

## 驗證方式

- GitHub 檔案讀取與更新成功。
- 以 repository tree 和明確檔案路徑核對資源存在及大小。
- 未在本環境執行 Godot 4 runtime/parser，因此仍需在使用者電腦開啟專案驗收。
