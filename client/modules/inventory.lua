--- 背包适配器
--- 读取玩家背包里的武器列表（用于菜单里的“指定武器姿势”）。
--- 支持：ox_inventory / qb-inventory / ps-inventory / lj-inventory / qs-inventory / codem-inventory
---       core_inventory / mf-inventory / origen_inventory / tgiann-inventory / jaksam_inventory
---       ak47_inventory / nd_inventory / one_inventory / devix-inventory / es_extended(esx)
--- 独立模式：Config.UseInventory = false（不读背包，按 GTA5 原版武器轮盘 = HasPedGotWeapon 枚举）

Ktwr = Ktwr or {}
Ktwr.Inventory = {}

local function pushWeapon(out, seen, name, label)
    if type(name) ~= 'string' then return end
    local upper = name:upper()
    if upper:sub(1, 7) ~= 'WEAPON_' or seen[upper] then return end
    seen[upper] = true
    out[#out + 1] = { name = upper, label = label or upper }
end

--- 递归扫描未知结构的背包数据，找 name 以 WEAPON_ 开头的物品
local function scan(tbl, out, seen, depth)
    if type(tbl) ~= 'table' or depth > 4 then return end
    if type(tbl.name) == 'string' and tbl.name:upper():sub(1, 7) == 'WEAPON_' then
        local label = tbl.label
        if type(tbl.metadata) == 'table' and type(tbl.metadata.label) == 'string' then
            label = tbl.metadata.label
        end
        pushWeapon(out, seen, tbl.name, label)
        return
    end

    for _, value in pairs(tbl) do
        if type(value) == 'table' then
            scan(value, out, seen, depth + 1)
        end
    end
end

local function scanWeapons(tbl)
    local out, seen = {}, {}
    scan(tbl, out, seen, 0)
    return out
end

--- ox_inventory：client export GetPlayerItems()（items 定义用 Items() 取名称）
local function oxWeapons()
    local ok, items = pcall(function()
        return exports.ox_inventory:GetPlayerItems()
    end)
    if not ok or type(items) ~= 'table' then return nil end

    local defs
    pcall(function()
        defs = exports.ox_inventory:Items()
    end)

    local out, seen = {}, {}
    for _, slot in pairs(items) do
        if type(slot) == 'table' and type(slot.name) == 'string' then
            local upper = slot.name:upper()
            if upper:sub(1, 7) == 'WEAPON_' and (slot.count or 1) > 0 and not seen[upper] then
                seen[upper] = true
                local def = defs and (defs[slot.name] or defs[upper])
                local label = (slot.metadata and slot.metadata.label) or (def and def.label) or upper
                out[#out + 1] = { name = upper, label = label }
            end
        end
    end
    return out
end

--- QBCore PlayerData.items（qb-inventory / ps-inventory / lj-inventory 等 QB 系背包）
local function qbWeapons()
    if GetResourceState('qb-core') ~= 'started' then return nil end

    local ok, core = pcall(function()
        return exports['qb-core']:GetCoreObject()
    end)
    if not ok or not core or not core.Functions then return nil end

    local data = core.Functions.GetPlayerData()
    local items = data and data.items
    if type(items) ~= 'table' then return nil end

    local out, seen = {}, {}
    for _, item in pairs(items) do
        if type(item) == 'table' and type(item.name) == 'string' then
            local upper = item.name:upper()
            if item.type == 'weapon' or upper:sub(1, 7) == 'WEAPON_' then
                pushWeapon(out, seen, upper, item.label)
            end
        end
    end
    return out
end

--- ESX：PlayerData.inventory（es_extended）
local function esxWeapons()
    if GetResourceState('es_extended') ~= 'started' then return nil end

    local ok, esx = pcall(function()
        return exports.es_extended:getSharedObject()
    end)
    if not ok or not esx then return nil end

    local data = esx.GetPlayerData()
    local inv = data and data.inventory
    if type(inv) ~= 'table' then return nil end

    local out, seen = {}, {}
    for _, item in pairs(inv) do
        if type(item) == 'table' then
            local name = item.name
            if type(name) == 'string' and name:upper():sub(1, 7) == 'WEAPON_' then
                pushWeapon(out, seen, name, item.label)
            end
        end
    end
    return out
end

--- qs-inventory：先尝试它自己的 client export；没有就退回 QBCore PlayerData
local function qsWeapons()
    local ok, items = pcall(function()
        return exports['qs-inventory']:GetPlayerItems()
    end)
    if ok and type(items) == 'table' then
        local out = scanWeapons(items)
        if #out > 0 then return out end
    end
    return qbWeapons()
end

--- 通用：对某个背包资源尝试常见 client export 名称，成功就扫描结果
local EXPORT_CANDIDATES = {
    'GetPlayerItems', 'getPlayerItems', 'GetPlayerInventory', 'getPlayerInventory',
    'GetInventory', 'getInventory', 'GetInventoryItems', 'getInventoryItems',
    'GetItems', 'getItems',
}

local function tryResourceExports(resource)
    if GetResourceState(resource) ~= 'started' then return nil end

    for _, fn in ipairs(EXPORT_CANDIDATES) do
        local ok, items = pcall(function()
            return exports[resource][fn]()
        end)
        if ok and type(items) == 'table' then
            local out = scanWeapons(items)
            if #out > 0 then return out end
        end
    end
    return nil
end

-- codem-inventory（v1 名 codem-inventory，v2 名 codem-inventoryv2）：export 尝试后退回 QBCore
local function codemWeapons()
    local out = tryResourceExports('codem-inventoryv2')
    if out and #out > 0 then return out end
    out = tryResourceExports('codem-inventory')
    if out and #out > 0 then return out end
    return qbWeapons()
end

-- 其它常见 custom 背包：export 尝试 → QBCore → ESX
local function genericWeapons(resource)
    local out = tryResourceExports(resource)
    if out and #out > 0 then return out end
    out = qbWeapons()
    if out and #out > 0 then return out end
    return esxWeapons()
end

--- 独立模式：GTA5 原版武器轮盘 / 当前手持武器（枚举 config/weapons 里的武器，看 ped 是否持有）
local function standaloneWeapons()
    local out = {}
    local ped = PlayerPedId()
    if ped == 0 or not DoesEntityExist(ped) then return out end

    for class, list in pairs(Config.Weapons) do
        for i = 1, #list do
            local w = list[i]
            local name = type(w) == 'table' and w.name or w
            local label = type(w) == 'table' and w.label or name
            if name and HasPedGotWeapon(ped, joaat(name), false) then
                out[#out + 1] = { name = name:upper(), label = label, group = class }
            end
        end
    end
    return out
end

local providers = {
    ['ox_inventory'] = { detect = 'ox_inventory', read = oxWeapons },
    ['qb-inventory'] = { detect = 'qb-inventory', read = qbWeapons },
    ['ps-inventory'] = { detect = 'ps-inventory', read = qbWeapons },
    ['lj-inventory'] = { detect = 'lj-inventory', read = qbWeapons },
    ['qs-inventory'] = { detect = 'qs-inventory', read = qsWeapons },
    ['codem-inventory'] = { detect = 'codem-inventory', read = codemWeapons },
    ['core_inventory'] = { detect = 'core_inventory', read = function() return genericWeapons('core_inventory') end },
    ['mf-inventory'] = { detect = 'mf-inventory', read = function() return genericWeapons('mf-inventory') end },
    ['origen_inventory'] = { detect = 'origen_inventory', read = function() return genericWeapons('origen_inventory') end },
    ['tgiann-inventory'] = { detect = 'tgiann-inventory', read = function() return genericWeapons('tgiann-inventory') end },
    ['jaksam_inventory'] = { detect = 'jaksam_inventory', read = function() return genericWeapons('jaksam_inventory') end },
    ['ak47_inventory'] = { detect = 'ak47_inventory', read = function() return genericWeapons('ak47_inventory') end },
    ['nd_inventory'] = { detect = 'nd_inventory', read = function() return genericWeapons('nd_inventory') end },
    ['one_inventory'] = { detect = 'one_inventory', read = function() return genericWeapons('one_inventory') end },
    ['devix-inventory'] = { detect = 'devix-inventory', read = function() return genericWeapons('devix-inventory') end },
    ['esx'] = { detect = 'es_extended', read = esxWeapons },
    ['standalone'] = { detect = nil, read = standaloneWeapons },
}

-- 自动检测顺序（参考 rcore / ml-bridge 等常见兼容清单）
local AUTO_ORDER = {
    'ox_inventory', 'qs-inventory', 'qb-inventory', 'ps-inventory', 'lj-inventory',
    'codem-inventory', 'core_inventory', 'mf-inventory', 'origen_inventory', 'tgiann-inventory',
    'jaksam_inventory', 'ak47_inventory', 'nd_inventory', 'one_inventory', 'devix-inventory',
}

local function detectProvider()
    local configured = (Config.InventoryProvider or 'auto'):lower()

    if not Config.UseInventory or configured == 'standalone' then
        return 'standalone'
    end
    if configured ~= 'auto' then
        return configured
    end

    for _, name in ipairs(AUTO_ORDER) do
        local info = providers[name]
        if info and info.detect and GetResourceState(info.detect) == 'started' then
            return name
        end
    end
    if GetResourceState('es_extended') == 'started' then return 'esx' end
    if GetResourceState('qb-core') == 'started' then return 'qb-inventory' end

    return 'standalone'
end

local provider = detectProvider()

--- 是否使用背包（false = 独立模式 / GTA 原版武器轮盘）
function Ktwr.Inventory.isEnabled()
    return provider ~= 'standalone'
end

function Ktwr.Inventory.getProvider()
    return provider
end

---@return { name: string, label: string, group?: string }[]
function Ktwr.Inventory.getWeapons()
    local info = providers[provider]
    if not info then return {} end

    local ok, list = pcall(info.read)
    if not ok or type(list) ~= 'table' then
        print(('^1[RONNIE_TD_KtwrStyles] 背包适配器 %s 读取失败'):format(provider))
        return {}
    end

    table.sort(list, function(a, b)
        return (a.label or a.name) < (b.label or b.name)
    end)
    return list
end
