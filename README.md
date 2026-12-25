# RONNIE_TD_KtwrStyles

五M（FiveM）武器动作风格插件：基于 **Ko's Tactical Weapon Reanimations（KTWR）** 的 41 套持枪风格，
做成**每个玩家可以独立选择**的持枪姿势系统。依赖 [ox_lib](https://github.com/overextended/ox_lib)；
读取背包武器时可选依赖 [ox_inventory](https://github.com/overextended/ox_inventory)。

> 作者：Ronnie TD　·　脚本语言：Lua（CfxLua）　·　版本：1.1.0

---

## 功能

- **41 个 KTWR 风格**：手枪 · 移动 12 套、步枪 · 移动 18 套、手枪 · 潜行 6 套、步枪 · 潜行 2 套、手枪 · 掩体 2 套，另有 1 套空手潜行。
- **默认持枪姿势**：按“手枪·移动 / 步枪·移动 / 手枪·潜行 / 步枪·潜行 / 手枪·掩体”分类分别选择。
- **指定背包武器姿势**：可以为背包里的某一把枪单独指定移动 / 潜行 / 掩体姿势（读取 ox_inventory）。
- **每个玩家独立**：选择存在 player state bag（`ktwrStyle`），其他客户端会按各自的选择套用到对应玩家身上（60m 内）。
- **ox_lib 菜单**：`/ktwrstyle` 打开；也有 `openStyleMenu(parentId)` 导出，可以嵌到别的 ox_lib 菜单里（如 ox_inventory 设置）。
- **本地保存**：选择写入 KVP（`ktwr_style_v2`，兼容读取旧 `ktwr_style_v1`），下次进服自动恢复。
- **按需加载**：只请求用到的 clipset；加载线程完成后自动结束，空闲时没有额外的 keepalive 线程。
- **中文菜单**：所有分类、风格名都是中文。

### 菜单结构

```
持枪姿势
├─ 默认持枪姿势
│   ├─ 手枪 · 移动      （12）
│   ├─ 步枪 · 移动      （18）
│   ├─ 手枪 · 潜行      （6）
│   ├─ 步枪 · 潜行      （2）
│   └─ 手枪 · 掩体      （2）
├─ 指定武器持枪姿势  →  选背包武器 → 移动 / 潜行 / 掩体
└─ 全部恢复默认
```

每个分类里都有「默认（恢复原版）」。

---

## 安装

1. 把整个 `RONNIE_TD_KtwrStyles` 文件夹放进服务器的 `resources/`。
2. 在 `server.cfg` 加：

```cfg
ensure ox_lib
ensure RONNIE_TD_KtwrStyles
```

（如果启用了 ox_inventory，它是可选依赖，不装也能用默认分类姿势。）

### 从旧名字迁移

以前叫 `ktwr_styles`。改名后：

- `server.cfg` / 其他脚本里 `ensure ktwr_styles`、`GetResourceState('ktwr_styles')`、`exports.ktwr_styles:...` 都要改成 `RONNIE_TD_KtwrStyles`；
- 本仓库里已经带上了 ox_inventory 设置菜单的调用示例（`exports.RONNIE_TD_KtwrStyles:openStyleMenu('ox_inventory_settings')`）。

---

## 使用

| 指令 | 说明 |
| --- | --- |
| `/ktwrstyle` | 打开持枪姿势菜单 |
| `/ktwrdebug` | 在 F8 控制台打印当前选择、clipset 是否已加载 |

### 导出（供其他资源调用）

```lua
-- 打开菜单；parentId 可传上一个 ox_lib context 的 id，用于返回
exports.RONNIE_TD_KtwrStyles:openStyleMenu('ox_inventory_settings')
```

### 游戏内规则

| 手持武器组 | 移动 / 瞄准 | 潜行 | 掩体 |
| --- | --- | --- | --- |
| PISTOL、STUNGUN（含白名单：胡椒喷雾、解毒剂） | 手枪 · 移动 选择 | 手枪 · 潜行 选择 | 手枪 · 掩体 选择 |
| SMG、RIFLE、MG、SHOTGUN、SNIPER、HEAVY | 步枪 · 移动 选择 | 步枪 · 潜行 选择 | — |
| 空手潜行 | — | 固定 KTWR 空手潜行 | — |

- 死亡、上车时自动清除；下车 / 复活后重新套用；
- 没选的分类保持游戏原版（`ResetPedWeaponMovementClipset` 等）；
- 指定武器姿势的优先级高于分类默认姿势。

---

## 文件结构

```
RONNIE_TD_KtwrStyles/
├─ fxmanifest.lua       资源清单（ox_lib 依赖、CLIP_SETS_FILE 数据文件、脚本）
├─ config.lua           菜单数据：41 个风格（中文名 → clipset）、白名单、轮询间隔
├─ client.lua           菜单 + 选择保存 + 按玩家套用 clipset
├─ server.lua           校验选择并写入 player state bag（ktwrStyle）
├─ data/
│  └─ clip_sets.xml     41 个自定义 clipset 注册（fwClipSetManager）
├─ stream/              41 个 YCD（ktwr_*.ycd）
└─ README.md
```

### `data/clip_sets.xml`

为每个风格字典注册一个同名 clipset（`CLIP_SETS_FILE` 数据文件，`fwClipSetManager`）。
每个 clipset 里有 `fallbackId`（原版对应 clipset，比如 `weapons@pistol@`、`weapons@rifle@lo@carbine`、
`cover@move@ai@base@1h`）和 `moveNetworkFlags`（如 `UseAdditives`、`HasFireAnim`、`HasIdleAnim`、`HasWeaponSprint`）。

### `stream/*.ycd`

- 41 个字典 = 40 个风格 + 1 个空手潜行 `ktwr_stealth_unarmed`；
- 字典名 = clipset 名 = 文件名（`ktwr_p_move_lowready` 等）；
- **动画哈希唯一化**：每个风格包原本共用同一套动画 `Hash` / `Unknown1C`（动画名哈希）/ 序列 `Hash`，
  多个风格同时加载会冲突（手臂乱飞 / 崩溃）。这里已给每个风格重新生成唯一哈希，并同步更新 clip 引用；
  clip 名（idle / walk / ...）保持不变，因为游戏的动作网络按 clip 名查找。

### `client.lua`（主要逻辑）

1. **选择**：`selection` 表保存分类选择 + `weapons`（指定武器覆盖）；
   `saveSelection()` 写 KVP，`TriggerServerEvent('ktwr_style:set', selection)` 同步到服务器。
2. **加载**：`whenLoaded(name, cb)` 按需 `RequestClipSet`，加载线程结束后自动退出；
   成功后执行回调再应用。
3. **应用**：`applyPed(ped, sel)` 根据手持武器组、是否潜行、该武器的覆盖选择决定 clipset：
   - `SetPedWeaponMovementClipset(ped, clipset)`（移动 / 瞄准）
   - `SetPedCoverClipsetOverride(ped, clipset)`（掩体，手枪）
   - `SetPedMovementClipset(ped, 'ktwr_stealth_unarmed', 0.25)`（空手潜行）
   - 清除 / 恢复原版用 `ResetPedWeaponMovementClipset`、`ClearPedCoverClipsetOverride`、`ResetPedMovementClipset`。
4. **状态检测**：本地每 `Config.UpdateInterval`（500ms）比较武器哈希 / 组 / 潜行 / 死亡上车等状态，
   变化时才调用 `applyPed`；周围玩家每 `Config.OtherInterval`（2000ms）按他们的 `ktwrStyle` state bag 套用（60m 内，仅当服务器多人时）。
5. **防抖**：菜单切换后 800ms 内再切换会重新计时，用一次性 `SetTimeout` 应用，不常驻线程。
6. **命令 / 导出**：`/ktwrstyle`、`/ktwrdebug`，`exports('openStyleMenu', openStyleMenu)`。
7. **清理**：`onResourceStop` 时对已应用的 ped 做 reset。

### `server.lua`

收到 `ktwr_style:set` 后校验：分类 key、clipset 名必须在白名单里；`weapons` 里的
`WEAPON_*` 名称和 move / stealth / cover 字段也会过滤，然后写入
`Player(src).state:set('ktwrStyle', clean, true)`（自动同步给各客户端）。

### `config.lua`

| 配置 | 默认 | 说明 |
| --- | --- | --- |
| `UpdateInterval` | 500 | 本地状态检测间隔（ms） |
| `OtherInterval` | 2000 | 周围玩家套用间隔（ms） |
| `WeaponPoseWhitelist` | 胡椒喷雾、解毒剂 | 额外按手枪/步枪姿势处理的武器 |
| `UnarmedStealth` | `ktwr_stealth_unarmed` | 空手潜行 clipset |
| `Categories` | 41 个风格 | 分类 → 风格（中文名 + clipset） |

---

## 性能

- 已去掉常驻 keepalive 线程；clipset 按需加载，加载完线程自动结束；
- 常驻的只有：本地状态检测（500ms）和周围玩家检测（2000ms），状态不变时只做几次轻量判断；
- 其他都是事件 / 一次性 `SetTimeout` 驱动；
- resmon 中空闲时应接近 0.00ms。

---

## 排错

- 按 `F8` 看 `[RONNIE_TD_KtwrStyles]` 开头的日志：
  - `clipset 已加载: <name>` → 正常；
  - `clipset 加载失败: <name>` → 检查 `stream/` 与 `data/clip_sets.xml` 是否完整、名是否一致；
  - `切换: A -> B` → 记录菜单切换。
- `/ktwrdebug` 打印当前选择以及 clipset 是否 loaded。
- 若换风格时崩溃：请确认 `stream/` 是「哈希唯一化」后的版本（本仓库已包含）。
- 需要 ox_lib；用「指定武器姿势」功能需要 ox_inventory 已启动。

---

## 致谢与声明

- 动画素材来自 **Ko's Tactical Weapon Reanimations 1.2.0**（作者 **Mr.KobraX** / Ko），
  本项目对动画数据做了哈希唯一化与 clipset 重打包，仅作整合脚本与格式转换；
  动画版权归原作者所有，请遵守原资源的许可与使用条款。
- 脚本：Ronnie TD。
