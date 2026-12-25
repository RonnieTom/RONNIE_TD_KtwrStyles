--- RONNIE_TD_KtwrStyles main config
--- Other config files live in config/weapons/ and config/animations/, loaded in fxmanifest order

Config = Config or {}

--- Core config: true = enable default stances (chosen per category)
---              false = default categories are ignored; only per-weapon stances apply
Config.UseCore = true

--- Inventory config: true = read the player's inventory (used for the per-weapon stance list)
---                   false = standalone mode: do not read inventory; use the GTA V weapon wheel
Config.UseInventory = true

--- Inventory adapter:
--- 'auto' | 'ox_inventory' | 'qb-inventory' | 'ps-inventory' | 'lj-inventory' | 'qs-inventory'
---        | 'codem-inventory' | 'core_inventory' | 'mf-inventory' | 'origen_inventory'
---        | 'tgiann-inventory' | 'jaksam_inventory' | 'ak47_inventory' | 'nd_inventory'
---        | 'one_inventory' | 'devix-inventory' | 'esx' | 'standalone'
Config.InventoryProvider = 'auto'

--- Menu adapter:
--- 'auto' | 'ox_lib' | 'qb-menu' | 'nh-context' | 'esx_context' | 'esx_menu_default' | 'custom'
Config.MenuProvider = 'auto'

--- Notification adapter:
--- 'auto' | 'ox_lib' | 'okokNotify' | 'vms_notify' | 'esx_notify' | 'mythic_notify'
---        | 'brutal_notify' | 'wasabi_notify' | 'pNotify' | 't-notify' | 'qb' | 'esx' | 'none'
Config.NotifyProvider = 'auto'

--- Local state check interval (ms). Stealth is only checked while a style is selected
Config.UpdateInterval = 500

--- clipset used for unarmed stealth
Config.UnarmedStealth = 'ktwr_stealth_unarmed'

--- Debug logs (F8 console)
Config.Debug = false

--- Filled by config/weapons/*.lua and config/animations/*.lua. Do not edit.
---@type table<string, table>
Config.Weapons = Config.Weapons or {}

---@type KtwrCategory[]
Config.Categories = Config.Categories or {}
