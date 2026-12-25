--- 背包适配器
--- 读取玩家背包里的武器列表（用于菜单里的“指定武器姿势”）。
--- 支持：ox_inventory / qb-inventory / ps-inventory / lj-inventory / qs-inventory / codem-inventory
--- 独立模式：Config.UseInventory = false（不读背包，按 GTA5 原版武器轮盘 / 当前手持武器来识别）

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

--- qb-inventory / ps-inventory / lj-inventory：QBCore PlayerData.items（type = weapon）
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

--- codem-inventory：尝试常见 client export，失败退回 QBCore
local function codemWeapons()
    for _, res in ipairs({ 'codem-inventoryv2', 'codem-inventory' }) do
        if GetResourceState(res) == 'started' then
            for _, fn in ipairs({ 'GetPlayerItems', 'getPlayerItems', 'GetInventory', 'getInventory' }) do
                local ok, items = pcall(function()
                    return exports[res][fn]()
                end)
                if ok and type(items) == 'table' then
                    local out = scanWeapons(items)
                    if #out > 0 then return out end
                end
            end
        end
    end
    return qbWeapons()
end

local function detectProvider()
    local configured = (Config.InventoryProvider or 'auto'):lower()

    if not Config.UseInventory or configured == 'standalone' then
        return 'standalone'
    end
    if configured ~= 'auto' then
        return configured
    end

    if GetResourceState('ox_inventory') == 'started' then return 'ox_inventory' end
    if GetResourceState('qs-inventory') == 'started' then return 'qs-inventory' end
    if GetResourceState('qb-inventory') == 'started'
        or GetResourceState('ps-inventory') == 'started'
        or GetResourceState('lj-inventory') == 'started' then
        return 'qb-inventory'
    end
    if GetResourceState('codem-inventoryv2') == 'started' or GetResourceState('codem-inventory') == 'started' then
        return 'codem-inventory'
    end

    return 'standalone'
end

local provider = detectProvider()

local readers = {
    ['ox_inventory'] = oxWeapons,
    ['qb-inventory'] = qbWeapons,
    ['ps-inventory'] = qbWeapons,
    ['lj-inventory'] = qbWeapons,
    ['qs-inventory'] = qsWeapons,
    ['codem-inventory'] = codemWeapons,
    ['codem-inventoryv2'] = codemWeapons,
}

--- 是否使用背包（false = 独立模式）
function Ktwr.Inventory.isEnabled()
    return provider ~= 'standalone'
end

function Ktwr.Inventory.getProvider()
    return provider
end

---@return { name: string, label: string }[]
function Ktwr.Inventory.getWeapons()
    local reader = readers[provider]
    if not reader then return {} end

    local ok, list = pcall(reader)
    if not ok or type(list) ~= 'table' then
        print(('^1[RONNIE_TD_KtwrStyles] 背包适配器 %s 读取失败'):format(provider))
        return {}
    end

    table.sort(list, function(a, b)
        return (a.label or a.name) < (b.label or b.name)
    end)
    return list
end
