--- Inventory adapter
--- Reads the player's inventory weapon list (used by the per-weapon stance menu).
--- Supports: ox_inventory / qb-inventory / ps-inventory / lj-inventory / qs-inventory / codem-inventory
---           core_inventory / mf-inventory / origen_inventory / tgiann-inventory / jaksam_inventory
---           ak47_inventory / nd_inventory / one_inventory / devix-inventory / es_extended (esx)
--- Standalone: Config.UseInventory = false (no inventory; GTA V weapon wheel via HasPedGotWeapon)

Ktwr = Ktwr or {}
Ktwr.Inventory = {}

local function pushWeapon(out, seen, name, label)
    if type(name) ~= 'string' then return end
    local upper = name:upper()
    if upper:sub(1, 7) ~= 'WEAPON_' or seen[upper] then return end
    seen[upper] = true
    out[#out + 1] = { name = upper, label = label or upper }
end

--- Recursively scan unknown inventory data for items whose name starts with WEAPON_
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

--- ox_inventory: client export GetPlayerItems() (item defs from Items() for labels)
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

--- QBCore PlayerData.items (qb-inventory / ps-inventory / lj-inventory and other QB inventories)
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

--- ESX: PlayerData.inventory (es_extended)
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

--- qs-inventory: try its own client export first; fall back to QBCore PlayerData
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

--- Generic: try common client export names on an inventory resource, then scan the result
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

-- codem-inventory (v1 name codem-inventory, v2 name codem-inventoryv2): try exports, then QBCore
local function codemWeapons()
    local out = tryResourceExports('codem-inventoryv2')
    if out and #out > 0 then return out end
    out = tryResourceExports('codem-inventory')
    if out and #out > 0 then return out end
    return qbWeapons()
end

-- Other common custom inventories: export probe → QBCore → ESX
local function genericWeapons(resource)
    local out = tryResourceExports(resource)
    if out and #out > 0 then return out end
    out = qbWeapons()
    if out and #out > 0 then return out end
    return esxWeapons()
end

--- Standalone: GTA V weapon wheel / currently held weapons (enumerate config/weapons and check if the ped has them)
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

-- Auto-detection order (common compatibility lists such as rcore / ml-bridge)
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

--- Whether inventory is used (false = standalone / GTA weapon wheel)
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
        print(('^1[RONNIE_TD_KtwrStyles] inventory adapter %s failed to read'):format(provider))
        return {}
    end

    table.sort(list, function(a, b)
        return (a.label or a.name) < (b.label or b.name)
    end)
    return list
end
