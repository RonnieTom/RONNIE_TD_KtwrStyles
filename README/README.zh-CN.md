# RONNIE_TD_KtwrStyles

🌐 **语言 / Language:** [English](README.en.md) | **简体中文** | [한국어](README.ko.md) | [日本語](README.ja.md) | [Español](README.es.md) | [العربية](README.ar.md)

![KTWR · Ko's Tactical Weapon Reanimations](../docs/media/ktwr-banner.png)

> FiveM 武器动作风格插件 —— 基于 **Ko's Tactical Weapon Reanimations（KTWR）** 的 41 套战术持枪动作，
> **每个玩家独立自选**，按手持武器 / 潜行 / 掩体状态自动切换。

**版本** 1.0.1 · **作者** RONNIE TOM (TT) · **许可证** [CC BY-NC-SA 4.0](../LICENSE)

## 目录

- [预览](#预览)
- [安装](#安装)
- [使用](#使用)
- [配置](#配置)
- [适配器](#适配器)
- [事件驱动与同步](#事件驱动与同步)
- [目录结构](#目录结构)
- [排错](#排错)
- [支持](#支持)
- [许可证](#许可证)
- [致谢与声明](#致谢与声明)

---

## 预览

### 动图（LCPDFR 原帖）

| 步枪 · 瞄准 | 步枪 · 持枪 | 持枪跑动 |
| :---: | :---: | :---: |
| ![步枪瞄准预览](../docs/media/ktwr-preview-rifle-aim-1.gif) | ![步枪持枪预览](../docs/media/ktwr-preview-rifle-aim-2.gif) | ![持枪跑动预览](../docs/media/ktwr-preview-run.gif) |

### 游戏截图（LCPDFR 原帖 20 张中节选）

| | | |
| :---: | :---: | :---: |
| ![掩体后步枪瞄准](../docs/media/lcpdfr-01-rifle-cover.jpg) | ![战术步枪](../docs/media/lcpdfr-02-rifle.jpg) | ![手枪持枪](../docs/media/lcpdfr-03-pistol-torso.jpg) |
| ![手枪瞄准](../docs/media/lcpdfr-04-pistol-aim.jpg) | ![步枪站姿](../docs/media/lcpdfr-05-rifle-stand.jpg) | ![步枪行进](../docs/media/lcpdfr-06-rifle-walk.jpg) |
| ![掩体手枪](../docs/media/lcpdfr-07-pistol-cover.jpg) | ![夜战手枪](../docs/media/lcpdfr-08-pistol-night.jpg) | |

<details>
<summary><b>风格预览（11 张，来自原版包 [Preview] 图）</b></summary>

| | | |
| :---: | :---: | :---: |
| ![手枪·移动 Position SUL](../docs/media/styles/pistol-move-sul.jpg) | ![手枪·移动 Low Ready](../docs/media/styles/pistol-move-low-ready.jpg) | ![手枪·移动 Temple Index](../docs/media/styles/pistol-move-temple-index.jpg) |
| 手枪 · 移动 — Position SUL | 手枪 · 移动 — Low Ready | 手枪 · 移动 — Temple Index |
| ![手枪·移动 Chest Ready](../docs/media/styles/pistol-move-chest-ready.jpg) | ![手枪·掩体 Position SUL](../docs/media/styles/pistol-cover-sul.jpg) | ![手枪·潜行 Compressed Ready](../docs/media/styles/pistol-stealth-compressed-ready.jpg) |
| 手枪 · 移动 — Chest Ready | 手枪 · 掩体 — Position SUL | 手枪 · 潜行 — Compressed Ready |
| ![步枪·移动 Position SUL](../docs/media/styles/rifle-move-sul.jpg) | ![步枪·移动 Low Ready](../docs/media/styles/rifle-move-low-ready.jpg) | ![步枪·移动 High Port](../docs/media/styles/rifle-move-high-port.jpg) |
| 步枪 · 移动 — Position SUL | 步枪 · 移动 — Low Ready | 步枪 · 移动 — High Port |
| ![步枪·移动 Relaxed Cradle](../docs/media/styles/rifle-move-relaxed-cradle.jpg) | ![步枪·潜行 High Ready](../docs/media/styles/rifle-stealth-high-ready.jpg) | |
| 步枪 · 移动 — Relaxed Cradle | 步枪 · 潜行 — High Ready | |

</details>

---

## 安装

1. 把整个 `RONNIE_TD_KtwrStyles` 文件夹放进服务器的 `resources/`。
2. 在 `server.cfg` 加入：

```cfg
ensure ox_lib
ensure RONNIE_TD_KtwrStyles
```

**环境要求**

| 项目 | 要求 |
| --- | --- |
| 游戏 | GTA V（FiveM） |
| 服务端 | FXServer，`lua54 'yes'` |
| 必需依赖 | [`ox_lib`](https://github.com/overextended/ox_lib)（`lib.onCache` / `lib.notify`） |
| 可选依赖 | 背包（`ox_inventory` 等）、菜单库、通知库，见[适配器](#适配器) |

- 装了 `ox_inventory`（或其它支持的背包）才能读背包里的武器；不装也能用「独立模式」（GTA 原版武器轮盘）。
- 与其它会修改武器移动 clipset 的资源（其它武器动作插件）会互相覆盖，请只保留一个。

---

## 使用

| 指令 | 说明 |
| --- | --- |
| `/ktwrstyle` | 打开持枪姿势菜单 |
| `/ktwrdebug` | 在 F8 打印当前选择和 clipset 加载状态 |

**导出**（可传父菜单 id，用于返回）：

```lua
exports.RONNIE_TD_KtwrStyles:openStyleMenu('ox_inventory_settings')
```

**菜单**

```
持枪姿势
├─ 默认持枪姿势  →  手枪·移动 / 步枪·移动 / 手枪·潜行 / 步枪·潜行 / 手枪·掩体
├─ 指定武器持枪姿势  →  选武器 → 移动 / 潜行 / 掩体
└─ 全部恢复默认
```

> 游戏内标签默认是英文。如需本地化，改 `config/animations/*.lua` 和 `config/weapons/*.lua` 里的 `label`；菜单标题和通知文字在 `client/main.lua`。

**套用规则**

| 情况 | 使用 |
| --- | --- |
| 手枪组（含电击枪、胡椒喷雾等配置内武器） | 手枪 · 移动 / 潜行 / 掩体 |
| 步枪组（SMG / 步枪 / 霰弹枪 / 狙击枪 / 机枪等） | 步枪 · 移动 / 潜行 |
| 空手潜行 | `ktwr_stealth_unarmed` |
| 未选择任何风格 | 游戏原版 |
| 指定武器姿势 vs 默认分类 | 指定武器优先 |
| 死亡 / 上车 | 自动清除，复活 / 下车后恢复 |

- 选择保存在 KVP：`ktwr_style_v2`（自动兼容读取旧 `ktwr_style_v1`）。
- `config/weapons/` 里没有列出的武器，会按 GTA 武器组自动归类（`GROUP_PISTOL` 等 → 手枪；SMG / RIFLE / SHOTGUN / SNIPER / MG / HEAVY → 步枪）。

---

## 配置

```
config/
├─ init.lua                主开关
├─ weapons/
│  ├─ pistol.lua           手枪类武器
│  └─ rifle.lua            步枪类武器
└─ animations/
   ├─ pistol_move.lua      手枪 · 移动
   ├─ rifle_move.lua       步枪 · 移动
   ├─ pistol_stealth.lua   手枪 · 潜行
   ├─ rifle_stealth.lua    步枪 · 潜行
   └─ cover.lua            手枪 · 掩体
```

### `config/init.lua`

| 配置 | 默认 | 说明 |
| --- | --- | --- |
| `Config.UseCore` | `true` | **核心配置**：启用「默认持枪姿势」（按分类选择）。`false` 时只使用「指定武器姿势」 |
| `Config.UseInventory` | `true` | **背包配置**：`true` 读背包武器；`false` = 独立模式（GTA5 原版武器轮盘） |
| `Config.InventoryProvider` | `'auto'` | 背包适配器，见[背包](#背包) |
| `Config.MenuProvider` | `'auto'` | 菜单适配器，见[菜单](#菜单) |
| `Config.NotifyProvider` | `'auto'` | 通知适配器，见[通知](#通知) |
| `Config.UpdateInterval` | `500` | 潜行检测间隔（ms），**仅在已选风格时才会启动这个监听** |
| `Config.UnarmedStealth` | `'ktwr_stealth_unarmed'` | 空手潜行 clipset |
| `Config.Debug` | `false` | 调试日志（F8） |

### `config/weapons/`

`pistol.lua` / `rifle.lua`，每项 `{ name = 'WEAPON_xxx', label = 'Display name' }`。

- 在哪个文件里 → 就用手枪还是步枪的姿势；
- 不在这两个文件里的武器 → 运行时按 GTA 武器组兜底判断；
- 加新武器、调整归类，直接改这两个文件。

```lua
-- config/weapons/pistol.lua
Config.Weapons['pistol'] = {
    { name = 'WEAPON_PISTOL', label = 'Pistol' },
    { name = 'WEAPON_COMBATPISTOL', label = 'Combat Pistol' },
}
```

### `config/animations/`

每个文件是一个分类（`Config.Categories` 按 fxmanifest 的加载顺序排列）：

```lua
Config.Categories[#Config.Categories + 1] = {
    key = 'pistolMove',           -- 分类 key
    label = 'Pistol · Movement',  -- 菜单显示
    field = 'move',               -- move / stealth / cover（用于“指定武器”）
    styles = {
        { label = 'SUL Stance', clipset = 'ktwr_p_move_positionsul' },
        -- ...
    },
}
```

- 新增分类：新建一个 `config/animations/xxx.lua`，并把它加进 `fxmanifest.lua` 的 `shared_scripts`；
- `clipset` 必须与 `data/clip_sets.xml`、`stream/` 里的名称一致。

---

## 适配器

所有 `Config.*Provider` 都支持 `'auto'`（自动检测已启动的资源）或手动指定。所有适配器调用都包在 `pcall` 里，失败会安全回退，不会崩脚本。

### 背包

`Config.InventoryProvider`：

| Provider | 读取方式 |
| --- | --- |
| `ox_inventory` | `GetPlayerItems()` + `Items()` |
| `qb-inventory` / `ps-inventory` / `lj-inventory` | QBCore `PlayerData.items`（`type == 'weapon'`） |
| `qs-inventory` | 先试 `exports['qs-inventory']:GetPlayerItems()`，再退 QBCore |
| `codem-inventory` | 先试 `codem-inventoryv2` / `codem-inventory` 的常见 export，再退 QBCore |
| `core_inventory` · `mf-inventory` · `origen_inventory` · `tgiann-inventory` · `jaksam_inventory` · `ak47_inventory` · `nd_inventory` · `one_inventory` · `devix-inventory` | 通用 export 探测（`GetPlayerItems` / `GetPlayerInventory` / `GetInventory` / `GetInventoryItems` / `GetItems` 等）→ 失败退 QBCore / ESX |
| `esx` | ESX `PlayerData.inventory` |
| `standalone` | **独立模式**：不读背包，用 GTA5 原版武器轮盘（`HasPedGotWeapon` 枚举玩家持有的武器） |

**自动检测顺序**：`ox_inventory` → `qs-inventory` → `qb-inventory` → `ps-inventory` → `lj-inventory` → `codem-inventory` → `core_inventory` → `mf-inventory` → `origen_inventory` → `tgiann-inventory` → `jaksam_inventory` → `ak47_inventory` → `nd_inventory` → `one_inventory` → `devix-inventory` → `es_extended` → `qb-core` → 独立模式。

**独立模式**（`Config.UseInventory = false`）：菜单里的武器列表来自 `HasPedGotWeapon`（玩家当前持有），
当前手持武器由 `GetSelectedPedWeapon` 识别 —— 完全不依赖背包。

**自定义背包**：在 `client/modules/inventory.lua` 的 `providers` 表里加一项：

```lua
['my_inventory'] = {
    detect = 'my_inventory',           -- 资源名
    read = function()                  -- 返回 { { name = 'WEAPON_XXX', label = '名称' }, ... }
        return myExport()
    end,
},
```

### 菜单

`Config.MenuProvider`：

| Provider | 打开方式 |
| --- | --- |
| `ox_lib`（默认） | `lib.registerContext` / `lib.showContext` |
| `qb-menu` | `exports['qb-menu']:openMenu({ header, txt, action })` |
| `nh-context` | `TriggerEvent('nh-context:sendMenu', items)`（选项用 `params.event` 回调） |
| `esx_context` | `ESX.OpenContext('right', elements, onSelect)` |
| `esx_menu_default` | `ESX.UI.Menu.Open('default', …)` |
| `custom` | 在 `config/init.lua` 里写 `function Config.CustomMenu(def, show)`，自己接菜单库 |

菜单定义统一用 ox_lib context 的数据结构（`id / title / menu / options`），由适配器翻译成对应菜单库的格式。
接入其它菜单库时，在 `config/init.lua` 里实现 `Config.CustomMenu`：

```lua
-- Config.MenuProvider = 'custom'
function Config.CustomMenu(def, show)
    -- def = {
    --     id = 'ktwr_style:main',
    --     title = 'Weapon Stance',
    --     menu = nil,              -- 父菜单 id（返回键用）
    --     options = {
    --         { title = '…', description = '…', icon = '…', arrow = true, onSelect = function() end },
    --     },
    -- }
    MyMenu.open(def, function(id) show(id) end)
end
```

### 通知

`Config.NotifyProvider`：

| Provider | 调用 |
| --- | --- |
| `ox_lib`（默认） | `lib.notify({ title, description, type })` |
| `okokNotify` | `exports['okokNotify']:Alert(title, message, 5000, type)` |
| `vms_notify` | `exports['vms_notify']:Notification(title, message, 5000, color, icon)` |
| `esx_notify` | `exports['esx_notify']:Notify(type, message, 5000)` |
| `mythic_notify` | `exports.mythic_notify:SendAlert(type, message, 5000)` |
| `brutal_notify` | `exports.brutal_notify:SendAlert(title, message, 5000, type, 'default')` |
| `wasabi_notify` | `exports.wasabi_notify:notify(type, title, message, 5000)` |
| `pNotify` | `exports.pNotify:SendNotification({ text, type, timeout })` |
| `t-notify` | `exports['t-notify']:Notify(title, message, type, 5000)` |
| `qb` / `qbcore` | QBCore `Functions.Notify(message, type, 5000)` |
| `esx` | `TriggerEvent('esx:showNotification', message)` |
| `none` | 不提示 |

> 通知调用失败会自动退回 `lib.notify`。
> `'auto'` 会依次检测 `okokNotify` → `vms_notify` → `esx_notify` → `mythic_notify` → `brutal_notify` →
> `wasabi_notify` → `pNotify` → `t-notify`，都没启动时使用 `ox_lib`。

---

## 事件驱动与同步

**没有常驻 `while true` 轮询**。只有事件或状态变化时才会计算与套用：

```
菜单 onSelect
lib.onCache('weapon' | 'ped' | 'vehicle')
潜行监听（仅在已选风格时存在）
        │
        ▼
   pushResolved()  ← 根据 武器组 / 潜行 / 覆盖选择 算出 clipset
        │
        ├─ 本地直接 applyResolved(ped, res)
        └─ TriggerServerEvent('ktwr_style:state', res)
                 │  server/main.lua 白名单校验
                 ▼
        Player(src).state:set('ktwrResolved', clean, true)
                 │  state bag 复制给所有客户端
                 ▼
        AddStateBagChangeHandler('ktwrResolved') → applyResolved(ped, res)
```

| 触发点 | 方式 |
| --- | --- |
| 切换武器 | `lib.onCache('weapon', …)` |
| 换 ped / 死亡复活 | `lib.onCache('ped', …)` |
| 上下车 | `lib.onCache('vehicle', …)` |
| 菜单改选择 | `onSelect` 里 `pushResolved()` |
| 其他玩家 | `AddStateBagChangeHandler('ktwrResolved', …)` |
| 潜行切换 | 已选风格时启动的临时监听线程，取消选择后自动退出 |
| clipset 加载 | `whenLoaded()` 临时线程，加载完成即退出 |
| 启动 | 一次性 `GetActivePlayers()` 扫描 + 初始 `pushResolved()` |

- 未选择任何风格时：不跑检测、不套用；
- 状态同步走 state bag（`ktwrStyle` 保存选择、`ktwrResolved` 保存当前解析结果），不轮询周围玩家；
- 所有对 ped 的修改在 `clearPed` / `onResourceStop` 里会 reset 回原版。

---

## 目录结构

```
RONNIE_TD_KtwrStyles/
├─ fxmanifest.lua
├─ LICENSE                     CC BY-NC-SA 4.0
├─ LICENSE-CUSTOM              作者补充声明
├─ config/
│  ├─ init.lua
│  ├─ weapons/{pistol,rifle}.lua
│  └─ animations/{pistol_move,rifle_move,pistol_stealth,rifle_stealth,cover}.lua
├─ client/
│  ├─ main.lua                 菜单、选择、解析、状态同步
│  └─ modules/
│     ├─ menu.lua              菜单适配器
│     ├─ notify.lua            通知适配器
│     └─ inventory.lua         背包适配器
├─ server/
│  ├─ banner.lua               启动横幅 + 更新检查
│  └─ main.lua                 校验 + state bag
├─ data/clip_sets.xml          41 个 clipset（fwClipSetManager）
├─ stream/                     41 个动画字典（ktwr_*.ycd）
├─ docs/media/                 截图 / GIF 素材（来自 LCPDFR 原帖与 KTWR 原包）
├─ README.md                   英文（GitHub 默认）
└─ README/                     各语言 README
   ├─ README.en.md             英文
   ├─ README.zh-CN.md          简体中文（本文件）
   ├─ README.ko.md             한국어
   ├─ README.ja.md             日本語
   ├─ README.es.md             Español
   └─ README.ar.md             العربية
```

---

## 排错

- **clipset 加载失败**：检查 `stream/` 与 `data/clip_sets.xml` 是否完整；F8 里看 `[RONNIE_TD_KtwrStyles] clipset failed to load: <name>`。
- **`/ktwrdebug`**：打印各分类当前选择、是否 loaded、已设置的武器覆盖。
- **读不到背包武器**：看 `Config.InventoryProvider` 是否指向正确的背包；也可设 `Config.UseInventory = false` 用独立模式。
- **没有菜单/通知**：确认 `Config.MenuProvider` / `Config.NotifyProvider`；`ox_lib` 必须在 `ensure` 列表里。
- **换风格时崩溃**：确认用的是本仓库的 `stream/`（已做动画哈希唯一化），不要混用原版未改哈希的 YCD。
- **修改配置后不生效**：`restart RONNIE_TD_KtwrStyles`。
- **调日志**：`Config.Debug = true` 后 F8 会打印 `clipset loaded` / `switch: A -> B`。

---

## 支持

如果有任何问题，请在 [GitHub](https://github.com/RonnieTom/RONNIE_TD_KtwrStyles/issues) 提交问题，我会尽快回复。

---

## 许可证

本仓库使用公开许可证 **Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International**（**CC BY-NC-SA 4.0**）。

- 可以分享和修改。
- 必须署名 **RONNIE TOM (TT)**。
- 不可以商业使用。
- 如果修改后再发布，必须继续使用同一许可证。
- 修改后的版本必须保留原来的资源名 `RONNIE_TD_KtwrStyles`，不可以改名。

官方条款见 [LICENSE](../LICENSE)。
作者的补充声明见 [LICENSE-CUSTOM](../LICENSE-CUSTOM)。
动画和图片素材归原作者所有，不在本许可覆盖范围内。

---

## 致谢与声明

- **动画**：Ko's Tactical Weapon Reanimations 1.2.0 —— 作者 **Mr.KobraX**（[LCPDFR 原帖](https://www.lcpdfr.com/downloads/gta5mods/character/54273-kos-tactical-weapon-reanimations/)）。
  本资源里的动作由 **RONNIE TOM (TT)** 重新打包并重新分类，和原版 KTWR 并不相同。动画版权归原作者所有，请遵守原资源使用条款。
- **图片素材**：`docs/media/` 下的游戏截图 / GIF 来自 [LCPDFR 原帖](https://www.lcpdfr.com/downloads/gta5mods/character/54273-kos-tactical-weapon-reanimations/) 的截图库；
  风格预览来自原版包内 `[Preview]` 图。图片版权归原作者所有。
- **脚本**：RONNIE TOM (TT)。
- **感谢**：[**Echo911LA - CN**](https://servers.fivem.net/servers/detail/dg3g9a3) 服务器的测试。
- **声明**：本资源免费发布，可自由用于 FiveM 服务器；请遵守许可证条款。修改后的版本必须保留原来的名字 `RONNIE_TD_KtwrStyles`，不可以改名。

**更新日志**：发布说明见 [Releases](https://github.com/RonnieTom/RONNIE_TD_KtwrStyles/releases) 页面。

**其它语言**：[English](README.en.md) · [简体中文](README.zh-CN.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [العربية](README.ar.md)。所有语言版本都在 `README/` 文件夹；新增语言请翻译为 `README.<lang>.md` 放进该文件夹，并在顶部语言栏加上链接。
