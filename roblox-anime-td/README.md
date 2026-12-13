# 動漫風塔防遊戲（Roblox）

原創角色的動漫風塔防遊戲：抽卡召喚 → 組隊 → 放置角色擋怪 → 升級 → 打 BOSS。

## 安裝到 Roblox Studio（複製貼上）

1. 開 Roblox Studio，用 **Baseplate** 範本建立新遊戲（腳本會自動刪掉原本的 Baseplate，生成整座小鎮）。
2. 在 **ReplicatedStorage** 新增兩個 **ModuleScript**：
   - `TDConfig` ← 貼上 `src/ReplicatedStorage/TDConfig.lua`
   - `TDModels` ← 貼上 `src/ReplicatedStorage/TDModels.lua`
3. 在 **ServerScriptService** 新增一個 **Script**，命名 `GameManager`，貼上 `src/ServerScriptService/GameManager.server.lua`。
4. 在 **StarterPlayer > StarterPlayerScripts** 新增三個 **LocalScript**：
   - `TDClient` ← `src/StarterPlayerScripts/TDClient.client.lua`（介面、召喚、隊伍、放置）
   - `TDFx` ← `src/StarterPlayerScripts/TDFx.client.lua`（角色動作、攻擊特效、橫幅）
   - `TDIntro` ← `src/StarterPlayerScripts/TDIntro.client.lua`（開場動畫、初始選角）
5. 按 **Play** 測試。

> 名稱要完全一樣（大小寫也要一樣），腳本之間是用名字互相找的。
>
> 存檔：要先發布遊戲（File > Publish to Roblox），並在 Game Settings > Security 開啟
> **Enable Studio Access to API Services**，Studio 中才能保存。沒開也能玩，只是不會存檔。

用 Rojo 的話：`rojo serve` 即可（已附 `default.project.json`）。

## 開場流程

1. **開場動畫**：鏡頭依序飛過傳送門 → 道路 → 南側街道 → 終點神社，最後俯瞰整座小鎮並出現遊戲標題（可按「跳過」）。
2. **初始角色三選一**（每個帳號只出現一次）：
   - ⚔️ 木刀少年・小翔（近戰劍士）
   - 🏹 弓道少女・小葵（遠程射手）
   - 👊 鐵拳番長・剛（範圍格鬥）
3. 進入遊戲。

遊戲名稱可在 `TDConfig.GameTitle` / `GameSubtitle` 修改；初始角色在 `TDConfig.StarterChoices`。

## 人物模型

- 全部用 Part 拼成的原創 Q 版角色，每個角色有不同的**髮型、配件、眼睛顏色、服裝、武器**。
- 有骨架（Motor6D），會播放**待機呼吸**和**攻擊動作**（劍揮砍、弓拉弓、法杖施法、拳頭連打）。
- 外觀在 `TDConfig.Looks` 修改：
  - `Hair`：Short / Spiky / Long / Twintail / Ponytail / Bun
  - `Accessories`：Headband / WitchHat / Horns / Crown / Halo / Mask / FoxEars / MerchantHat / Cape / Scarf
  - `Bottom`：Pants / Skirt；`Eye`、`Accent`、`Blush`、`Top`

## 城鎮與效能

- 日式動漫小鎮：商店街房屋、櫻花樹（花瓣飄落）、路口石燈籠、紫色傳送門、傍晚暖色光、Bloom 與調色。
- 裝飾位置在 `TDConfig.Decor`，建築物周圍不能放角色。
- 效能優化：
  - 角色動作、攻擊特效、傷害數字都改在**玩家端**播放，伺服器只送一個事件，不再產生大量特效零件。
  - 敵人改用 `BulkMoveTo` 一次移動。
  - 離鏡頭太遠的角色不播動作、不畫特效；小零件關閉陰影與碰撞檢測。

## 操作

| 操作 | 按鍵 |
|---|---|
| 選角色放置 | 點底部格子 或 按 `1`~`4` |
| 放置 | 左鍵點地面（綠色＝可放，紅色＝不行） |
| 連續放置 | 按住 `Shift` 點擊 |
| 取消 | 右鍵 或 `Q` |
| 查看 / 升級 / 賣出 | 點自己的角色，`E` 快速升級 |
| 召喚、編隊 | 左側「🎲 召喚」「🎒 角色 / 隊伍」按鈕 |

## 玩法

- 新玩家有 **500 寶石**，並可從三個初始角色中選一個。
- 召喚 x1 = 50 寶石，x10 = 450 寶石。機率：普通 50% / 稀有 38% / 傳奇 10% / 神話 1.8% / 神秘 0.2%。
- 每清一波 +10 寶石，通關 +150 寶石。
- 共 15 波，第 5、10、15 波有 BOSS。敵人走到基地會扣基地血量，歸零就輸。
- 「招財商人」不會攻擊，但每波結束給你金錢。

## 角色永久等級（經驗值）

- 每個角色有永久等級 **Lv.1 ~ Lv.50**，會存檔。
- 每升 1 級：傷害 / 招財收入 **+2%**（Lv.50 = +98%）。
- 獲得經驗：
  - 每清一波，**場上**的角色各 +20 XP（同一種角色放幾隻都只算一次）
  - 通關時，**隊伍裡**的角色各 +150 XP
- 升級所需 XP：100、140、180…（每級多 40）
- 角色背包會顯示等級與經驗條；場上角色頭上顯示「Lv.永久等級 / 強化 單場升級」。
- 調整數值：`TDConfig.MaxUnitLevel`、`XPPerWave`、`WinXP`、`BonusPerLevel`、`XPToNext`

## 修改數值

全部都在 `TDConfig`：
- `TDConfig.Units`：新增 / 修改角色（傷害、射程、價格、升級費用、外觀顏色、攻擊特效）
- `TDConfig.Enemies`：敵人血量、速度、獎勵
- `TDConfig.GetWave`：每一波出什麼怪
- `TDConfig.Waypoints`：敵人路線
- `TDConfig.Rarities`：抽卡機率

## 星級（重複角色升星）

- 每個角色 **1★ ~ 5★**，會存檔。
- 抽到重複角色後，在「🎒 角色 / 隊伍」按「升星」消耗重複角色：
  2★ 要 1 個、3★ 要 2 個、4★ 要 3 個、5★ 要 4 個。
- 每多 1 星：傷害 / 招財收入 **+15%**、射程 **+3%**；場上已放置的同名角色也會立刻變強。
- 調整數值：`TDConfig.MaxStars`、`StarDamageBonus`、`StarRangeBonus`、`StarCost`

## 稀有度（5 級）

| 稀有度 | 機率 | 角色 |
|---|---|---|
| 普通 | 50% | 竹槍兵・阿竹、符紙學徒・小符 |
| 稀有 | 38% | 木刀少年・小翔、弓道少女・小葵、鐵拳番長・剛、冰結巫女・雪乃、招財商人・金太 |
| 傳奇 | 10% | 炎之術士・焰、雷霆武士・迅、暗影狙擊手・夜 |
| 神話 | 1.8% | 天空龍姬・蒼 |
| 神秘 | 0.2% | 虛空女帝・零 |
