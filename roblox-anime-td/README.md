# 動漫風塔防遊戲（Roblox）

原創角色的動漫風塔防遊戲：抽卡召喚 → 組隊 → 放置角色擋怪 → 升級 → 打 BOSS。

## 安裝到 Roblox Studio（複製貼上）

1. 開 Roblox Studio，用 **Baseplate** 範本建立新遊戲（腳本會自動刪掉原本的 Baseplate 並生成地圖）。
2. 在 **ReplicatedStorage** 新增一個 **ModuleScript**，命名為 `TDConfig`，貼上 `src/ReplicatedStorage/TDConfig.lua`。
3. 在 **ServerScriptService** 新增一個 **Script**，命名為 `GameManager`，貼上 `src/ServerScriptService/GameManager.server.lua`。
4. 在 **StarterPlayer > StarterPlayerScripts** 新增一個 **LocalScript**，命名為 `TDClient`，貼上 `src/StarterPlayerScripts/TDClient.client.lua`。
5. 按 **Play** 測試。

> 存檔：要先發布遊戲（File > Publish to Roblox），並在 Game Settings > Security 開啟
> **Enable Studio Access to API Services**，Studio 中才能保存寶石和角色。沒開也能玩，只是不會存檔。

用 Rojo 的話：`rojo serve` 即可（已附 `default.project.json`）。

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

- 新玩家有 **500 寶石** 和一個「木刀少年・小翔」。
- 召喚 x1 = 50 寶石，x10 = 450 寶石。機率：普通 45% / 稀有 35% / 史詩 15% / 傳說 4.4% / 神話 0.5% / 秘密 0.1%。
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

## 稀有度（6 級）

| 稀有度 | 機率 | 角色 |
|---|---|---|
| 普通 | 45% | 竹槍兵・阿竹、符紙學徒・小符 |
| 稀有 | 35% | 木刀少年・小翔、弓道少女・小葵、鐵拳番長・剛 |
| 史詩 | 15% | 炎之術士・焰、冰結巫女・雪乃、招財商人・金太 |
| 傳說 | 4.4% | 雷霆武士・迅、暗影狙擊手・夜 |
| 神話 | 0.5% | 天空龍姬・蒼 |
| 秘密 | 0.1% | 虛空女帝・零 |
