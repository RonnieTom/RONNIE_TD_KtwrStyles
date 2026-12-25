# RONNIE_TD_KtwrStyles

FiveM 武器动作风格插件：基于 **Ko's Tactical Weapon Reanimations（KTWR）** 的 41 套持枪风格，
**每个玩家独立自选**、按玩家状态自动切换。依赖 [ox_lib](https://github.com/overextended/ox_lib)。

> 作者：Ronnie TD　·　版本：1.3.0　·　语言：Lua (CfxLua)

---

## 功能

- **41 个 KTWR 风格**：手枪·移动 12、步枪·移动 18、手枪·潜行 6、步枪·潜行 2、手枪·掩体 2，另有空手潜行 1。
- **默认持枪姿势**（核心配置）：按分类选择姿势；可整体关闭（`Config.UseCore = false`）。
- **指定武器姿势**：给某一把武器单独指定移动 / 潜行 / 掩体姿势（优先级高于默认分类）。
- **背包 / 独立模式**：
  - `Config.UseInventory = true` → 读取玩家背包里的武器列表（多种常见背包自动识别）；
  - `Config.UseInventory = false` → 独立模式：不读背包，按 GTA5 原版武器轮盘识别（`HasPedGotWeapon` 枚举玩家持有的武器，`GetSelectedPedWeapon` 识别当前武器）。
- **多菜单 / 多通知适配**：见下文。
- **每个玩家独立同步**：选择与当前解析出的 clipset 写入 player state bag，其他客户端按 change handler 套用。
- **无轮询**：默认不跑任何 `while true` 循环（见「性能」）。
- 中文菜单、KVP 本地保存、`/ktwrstyle` 命令、`openStyleMenu(parentId)` 导出。

---

## 目录结构

```
RONNIE_TD_KtwrStyles/
├─ fxmanifest.lua
├─ config/
│  ├─ init.lua                 主开关：核心配置 / 背包配置 / 适配器选择 / 检测间隔
│  ├─ weapons/
│  │  ├─ pistol.lua            手枪类武器（使用手枪姿势）
│  │  └─ rifle.lua             步枪类武器（使用步枪姿势）
│  └─ animations/
│     ├─ pistol_move.lua       手枪 · 移动
│     ├─ rifle_move.lua        步枪 · 移动
│     ├─ pistol_stealth.lua    手枪 · 潜行
│     ├─ rifle_stealth.lua     步枪 · 潜行
│     └─ cover.lua             手枪 · 掩体
├─ client/
│  ├─ main.lua                 菜单、选择保存、解析与套用、状态同步
│  └─ modules/
│     ├─ menu.lua              菜单适配器（ox_lib / qb-menu / esx_context / custom）
│     ├─ notify.lua            通知适配器
│     └─ inventory.lua         背包适配器
├─ server/
│  └─ main.lua                 校验 + state bag（ktwrStyle / ktwrResolved）
├─ data/clip_sets.xml          41 个自定义 clipset
├─ stream/                     41 个 YCD（动画字典）
└─ README.md
```

---

## 安装

1. 把 `RONNIE_TD_KtwrStyles` 放进 `resources/`；
2. `server.cfg`：

```cfg
ensure ox_lib
ensure RONNIE_TD_KtwrStyles
```

（ox_inventory 是可选依赖，装了才能用背包读武器；不装也能用独立模式。）

---

## 配置说明

### `config/init.lua` — 主开关

| 配置 | 默认 | 说明 |
| --- | --- | --- |
| `Config.UseCore` | `true` | **核心配置**：启用默认持枪姿势（按分类选择）。`false` 时只使用「指定武器姿势」 |
| `Config.UseInventory` | `true` | **背包配置**：`true` 读背包武器列表；`false` = 独立模式（GTA 原版武器轮盘 / 当前手持武器） |
| `Config.InventoryProvider` | `'auto'` | 背包适配器，见下文 |
| `Config.MenuProvider` | `'auto'` | 菜单适配器，见下文 |
| `Config.NotifyProvider` | `'auto'` | 通知适配器，见下文 |
| `Config.UpdateInterval` | `500` | 潜行状态检测间隔（ms），**仅在已选风格时才会启动这个监听** |
| `Config.UnarmedStealth` | `'ktwr_stealth_unarmed'` | 空手潜行 clipset |
| `Config.Debug` | `false` | 调试日志 |

### `config/weapons/` — 武器分类

`pistol.lua` / `rifle.lua` 里每项 `{ name = 'WEAPON_xxx', label = '中文名' }`：

- 在这两个文件里的武器 → 直接归为 `pistol` / `rifle`，使用对应类别的姿势；
- 不在这两个文件里的武器 → 运行时退回 GTA 武器组判断（GROUP_PISTOL / GROUP_STUNGUN → 手枪；SMG/RIFLE/MG/SHOTGUN/SNIPER/HEAVY → 步枪）。
- 要加新武器或自定义归类，直接改这两个文件即可。

### `config/animations/` — 动作配置

每个文件是一个分类（`Config.Categories[#Config.Categories+1] = {...}`）：
`key`、`label`（菜单显示）、`field`（move / stealth / cover，用于“指定武器”）、`styles = { { label, clipset } }`。
新增分类就加一个文件并在 `fxmanifest.lua` 的 `shared_scripts` 里列出来。

---

## 适配器

### 背包（`client/modules/inventory.lua`）

按 `Config.InventoryProvider` 选择；`'auto'` 自动检测已启动的资源：

| Provider | 读取方式（按其文档 / 公开源码） |
| --- | --- |
| `ox_inventory` | client export `GetPlayerItems()` + `Items()` 取名称（`name` 以 `WEAPON_` 开头） |
| `qb-inventory` / `ps-inventory` / `lj-inventory` | QBCore `PlayerData.items`（`type == 'weapon'`） |
| `qs-inventory` | 先尝试 `exports['qs-inventory']:GetPlayerItems()`，失败退回 QBCore `PlayerData.items` |
| `codem-inventory` | 尝试 `codem-inventoryv2` / `codem-inventory` 的常见 client export，失败退回 QBCore |
| `core_inventory` / `mf-inventory` / `origen_inventory` / `tgiann-inventory` / `jaksam_inventory` / `ak47_inventory` / `nd_inventory` / `one_inventory` / `devix-inventory` | 通用 export 探测（`GetPlayerItems` / `GetPlayerInventory` / `GetInventory` / `GetInventoryItems` / `GetItems` 等常见名称，扫描结果里的 `WEAPON_*`），失败退回 QBCore / ESX |
| `esx` | ESX `PlayerData.inventory`（`es_extended`） |
| `standalone` | **独立模式**：不读背包，用 GTA5 原版武器轮盘 —— `HasPedGotWeapon(ped, hash)` 枚举 `config/weapons/` 里玩家持有的武器，`GetSelectedPedWeapon` 识别当前武器 |

- 自动检测顺序（`'auto'`）：`ox_inventory` → `qs-inventory` → `qb-inventory` → `ps-inventory` →
  `lj-inventory` → `codem-inventory` → `core_inventory` → `mf-inventory` → `origen_inventory` →
  `tgiann-inventory` → `jaksam_inventory` → `ak47_inventory` → `nd_inventory` → `one_inventory` →
  `devix-inventory` → `es_extended` → `qb-core` → 独立模式。
- 所有 adapter 都用 `pcall` 包住，读不到时显示「没有可用武器」，不会报错崩脚本。
- 自定义背包：在 `inventory.lua` 的 `providers` 表里加一项 `{ detect = '资源名', read = 函数 }`（返回 `{ { name, label } }`）即可。

### 菜单（`client/modules/menu.lua`）

`Config.MenuProvider`：`'ox_lib'`（默认）/ `'qb-menu'` / `'nh-context'` / `'esx_context'` / `'esx_menu_default'` / `'custom'` / `'auto'`。
菜单定义统一用 ox_lib context 的数据结构，由适配器负责翻译：

- `ox_lib`：`lib.registerContext` / `lib.showContext`；
- `qb-menu`：转成 `header / txt / action` 列表后 `exports['qb-menu']:openMenu`；
- `nh-context`：`TriggerEvent('nh-context:sendMenu', items)`，选项通过 `params.event` + `args` 回调；
- `esx_context`：`ESX.OpenContext('right', elements, onSelect)`；
- `esx_menu_default`：`ESX.UI.Menu.Open('default', …)`；
- `custom`：在 `config/init.lua` 里定义 `function Config.CustomMenu(def, show)` 即可接入其他菜单库（def 里有 id/title/menu/options）。

### 通知（`client/modules/notify.lua`）

`Config.NotifyProvider`：`'ox_lib'`（默认）/ `'okokNotify'` / `'vms_notify'` / `'esx_notify'` /
`'mythic_notify'` / `'brutal_notify'` / `'wasabi_notify'` / `'pNotify'` / `'t-notify'` / `'qb'` / `'esx'` / `'none'`。

| Provider | 调用方式 |
| --- | --- |
| `ox_lib` | `lib.notify({ title, description, type })` |
| `okokNotify` | `exports['okokNotify']:Alert(title, message, 5000, type)` |
| `vms_notify` | `exports['vms_notify']:Notification(title, message, 5000, color, icon)` |
| `esx_notify` | `exports['esx_notify']:Notify(type, message, 5000)` |
| `mythic_notify` | `exports.mythic_notify:SendAlert(type, message, 5000)` |
| `brutal_notify` | `exports.brutal_notify:SendAlert(title, message, 5000, type, 'default')` |
| `wasabi_notify` | `exports.wasabi_notify:notify(type, title, message, 5000)` |
| `pNotify` | `exports.pNotify:SendNotification({ text, type, timeout })` |
| `t-notify` | `exports['t-notify']:Notify(title, message, type, 5000)` |
| `qb` | QBCore `Functions.Notify(message, type, 5000)` |
| `esx` | `TriggerEvent('esx:showNotification', message)` |

- 所有通知调用都 `pcall`，失败自动退回 ox_lib 的 `lib.notify`；
- 说明：**vms_notify（VMS）和 okokNotify（OKOK）是通知库**，不是菜单库；它们通过「通知适配器」接入。
  菜单由 ox_lib 提供（默认），或 qb-menu / nh-context / esx_context / esx_menu_default / 自定义 `Config.CustomMenu`。

---

## 使用

| 指令 | 说明 |
| --- | --- |
| `/ktwrstyle` | 打开持枪姿势菜单 |
| `/ktwrdebug` | 打印当前选择、clipset 是否加载 |

导出：

```lua
exports.RONNIE_TD_KtwrStyles:openStyleMenu('ox_inventory_settings') -- 可传父菜单 id
```

菜单：

```
持枪姿势
├─ 默认持枪姿势  →  手枪·移动 / 步枪·移动 / 手枪·潜行 / 步枪·潜行 / 手枪·掩体
├─ 指定武器持枪姿势  →  选武器 → 移动 / 潜行 / 掩体
└─ 全部恢复默认
```

- `Config.UseCore = false` 时「默认持枪姿势」不生效（但菜单还在，可留作参考）；
- 选择写 KVP（`ktwr_style_v2`，兼容旧的 `ktwr_style_v1`）；
- 死亡、上车自动清除；下车/复活后自动重新套用。

---

## 性能（无轮询设计）

旧版有 2 个常驻 `while` 轮询线程。1.2.0 全部改成事件驱动：

| 触发点 | 方式 |
| --- | --- |
| 切换武器 | `lib.onCache('weapon', …)`（ox_lib 自带的 cache 事件） |
| 换 ped / 死亡复活 | `lib.onCache('ped', …)` |
| 上下车 | `lib.onCache('vehicle', …)` |
| 菜单改选择 | 菜单 `onSelect` 里直接 `pushResolved()` |
| 其他玩家 | `AddStateBagChangeHandler('ktwrResolved', …)` |
| 潜行切换 | 仅当已选风格时启动一个临时监听线程；取消选择后自动结束 |

- **没有任何常驻 `while true` 轮询**；未选择风格时不做任何检测；
- `whenLoaded` 的加载线程在 clipset 加载完成后自行退出；
- 所有客户端通过 state bag 同步（`ktwrStyle` 选择、`ktwrResolved` 解析结果），不是每 2 秒轮询；
- 启动时只做一次 `GetActivePlayers()` 扫描以套用已有玩家。
- 同步流程：客户端 `pushResolved()` → 服务器校验 → `Player(src).state:set('ktwrResolved', …, true)` → 所有客户端 handler 套用。

---

## 排错

- F8 里 `[RONNIE_TD_KtwrStyles]` 日志：`clipset 已加载` / `clipset 加载失败` / `切换: A -> B`（`Config.Debug = true` 时）。
- `/ktwrdebug` 打印当前选择与 clipset 是否 loaded。
- `clipset 加载失败` → 检查 `stream/` 与 `data/clip_sets.xml` 是否完整。
- 读取不到背包武器 → 检查 `Config.InventoryProvider` 与对应背包资源是否 started；或临时 `Config.UseInventory = false` 用独立模式。

---

## 致谢

- 动画素材：**Ko's Tactical Weapon Reanimations 1.2.0**（Mr.KobraX）——本项目对动画数据做了哈希唯一化与 clipset 重打包；
  动画版权归原作者所有，请遵守原资源的使用条款。
- 脚本：Ronnie TD。
