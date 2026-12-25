--- 通知适配器（多通知库）
--- 支持：ox_lib / okokNotify / vms_notify / esx_notify / mythic_notify / brutal_notify
---       wasabi_notify / pNotify / t-notify / qb-core / esx / none
--- 说明：VMS 商店的 vms_notify 和 okok 的 okokNotify 是通知资源（不是菜单库）。

Ktwr = Ktwr or {}
Ktwr.Notify = {}

local provider = (Config.NotifyProvider or 'auto'):lower()

local function kindOf(data)
    if data.type == 'error' then return 'error' end
    if data.type == 'success' then return 'success' end
    if data.type == 'warning' then return 'warning' end
    return 'info'
end

local senders = {
    ['ox_lib'] = function(data)
        lib.notify({ title = data.title, description = data.description, type = data.type or 'inform' })
    end,

    -- okokNotify 文档：exports['okokNotify']:Alert(title, message, time, type)
    ['okoknotify'] = function(data)
        local kind = data.type == 'error' and 'error' or (data.type == 'success' and 'success' or 'info')
        return exports['okokNotify']:Alert(data.title or '持枪姿势', data.description or '', 5000, kind)
    end,

    -- vms_notify 文档：exports['vms_notify']:Notification(title, message, time, hex_color, icon)
    ['vms_notify'] = function(data)
        local color = data.type == 'error' and '#ff4d4d' or (data.type == 'success' and '#4cff7d' or '#ffffff')
        return exports['vms_notify']:Notification(data.title or '持枪姿势', data.description or '', 5000, color, 'fa-solid fa-gun')
    end,

    ['esx_notify'] = function(data)
        return exports['esx_notify']:Notify(kindOf(data), data.description or '', 5000)
    end,

    ['mythic_notify'] = function(data)
        return exports.mythic_notify:SendAlert(kindOf(data), data.description or '', 5000)
    end,

    ['brutal_notify'] = function(data)
        return exports.brutal_notify:SendAlert(data.title or '持枪姿势', data.description or '', 5000, kindOf(data), 'default')
    end,

    ['wasabi_notify'] = function(data)
        return exports.wasabi_notify:notify(kindOf(data), data.title or '持枪姿势', data.description or '', 5000)
    end,

    ['pnotify'] = function(data)
        return exports.pNotify:SendNotification({
            text = (data.title and (data.title .. '\n') or '') .. (data.description or ''),
            type = kindOf(data),
            timeout = 5000,
        })
    end,

    ['t-notify'] = function(data)
        return exports['t-notify']:Notify(data.title or '持枪姿势', data.description or '', kindOf(data), 5000)
    end,

    ['qb'] = function(data)
        local core = exports['qb-core']:GetCoreObject()
        local kind = data.type == 'error' and 'error' or 'success'
        if core and core.Functions and core.Functions.Notify then
            return core.Functions.Notify(data.description or '', kind, 5000)
        end
    end,

    ['qbcore'] = function(data)
        local core = exports['qb-core']:GetCoreObject()
        local kind = data.type == 'error' and 'error' or 'success'
        if core and core.Functions and core.Functions.Notify then
            return core.Functions.Notify(data.description or '', kind, 5000)
        end
    end,

    ['esx'] = function(data)
        TriggerEvent('esx:showNotification', data.description or '')
    end,

    ['none'] = function() end,
}

local fallback = senders['ox_lib']

-- 'auto' 的检测顺序（都没启动时用 ox_lib）
local AUTO_ORDER = {
    { 'okoknotify', 'okokNotify' },
    { 'vms_notify', 'vms_notify' },
    { 'esx_notify', 'esx_notify' },
    { 'mythic_notify', 'mythic_notify' },
    { 'brutal_notify', 'brutal_notify' },
    { 'wasabi_notify', 'wasabi_notify' },
    { 'pnotify', 'pNotify' },
    { 't-notify', 't-notify' },
}

local function detectProvider()
    if provider ~= 'auto' then return provider end
    for _, item in ipairs(AUTO_ORDER) do
        if GetResourceState(item[2]) == 'started' then
            return item[1]
        end
    end
    return 'ox_lib'
end

local resolved = detectProvider()

---@param data { title?: string, description?: string, type?: string }
function Ktwr.Notify.send(data)
    local fn = senders[resolved]
    if not fn then
        fn = fallback
    end
    local ok = pcall(fn, data)
    if not ok then
        fallback(data)
    end
end

function Ktwr.Notify.getProvider()
    return resolved
end
