--- RONNIE_TD_KtwrStyles 主配置
--- 其它配置文件在 config/weapons/ 与 config/animations/ 目录中，按 fxmanifest 的顺序加载

Config = Config or {}

--- 核心配置：true = 启用“默认持枪姿势”（按分类选择）
---           false = 默认分类不生效，只使用“指定武器姿势”
Config.UseCore = true

--- 背包配置：true = 读取玩家背包（用于“指定武器姿势”的武器列表）
---           false = 独立模式：不读背包，使用 GTA5 原版武器轮盘（当前手持武器来识别）
Config.UseInventory = true

--- 背包适配器：
--- 'auto' | 'ox_inventory' | 'qb-inventory' | 'ps-inventory' | 'lj-inventory' | 'qs-inventory'
---        | 'codem-inventory' | 'core_inventory' | 'mf-inventory' | 'origen_inventory'
---        | 'tgiann-inventory' | 'jaksam_inventory' | 'ak47_inventory' | 'nd_inventory'
---        | 'one_inventory' | 'devix-inventory' | 'esx' | 'standalone'
Config.InventoryProvider = 'auto'

--- 菜单适配器：
--- 'auto' | 'ox_lib' | 'qb-menu' | 'nh-context' | 'esx_context' | 'esx_menu_default' | 'custom'
Config.MenuProvider = 'auto'

--- 通知适配器：
--- 'auto' | 'ox_lib' | 'okokNotify' | 'vms_notify' | 'esx_notify' | 'mythic_notify'
---        | 'brutal_notify' | 'wasabi_notify' | 'pNotify' | 't-notify' | 'qb' | 'esx' | 'none'
Config.NotifyProvider = 'auto'

--- 本地状态检测间隔（毫秒）。只在玩家已选择风格时才会检测潜行状态
Config.UpdateInterval = 500

--- 空手潜行时使用的 clipset
Config.UnarmedStealth = 'ktwr_stealth_unarmed'

--- 调试日志（F8 控制台）
Config.Debug = false

--- 以下由 config/weapons/*.lua 与 config/animations/*.lua 填充，不要改
---@type table<string, table>
Config.Weapons = Config.Weapons or {}

---@type KtwrCategory[]
Config.Categories = Config.Categories or {}
