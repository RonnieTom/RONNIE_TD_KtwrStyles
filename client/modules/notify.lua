--- 通知适配器
--- 支持：ox_lib / okokNotify / vms_notify / qb-core / esx / none
--- 通知小提示：VMS 商店的 vms_notify 和 okok 的 okokNotify 是通知资源（不是菜单库），
--- 这里按它们各自的文档导出/事件来调用。

Ktwr = Ktwr or {}
Ktwr.Notify = {}

local provider = (Config.NotifyProvider or 'auto'):lower()

local function detectProvider()
    if provider ~= 'auto' then
        return provider
    end
    if GetResourceState('okokNotify') == 'started' then
        return 'okoknotify'
    end
    if GetResourceState('vms_notify') == 'started' then
        return 'vms_notify'
    end
    return 'ox_lib'
end

local resolved = detectProvider()

local function okok(data)
    -- okokNotify 文档：exports['okokNotify']:Alert(title, message, time, type)
    local kind = data.type == 'error' and 'error' or (data.type == 'success' and 'success' or 'info')
    return exports['okokNotify']:Alert(data.title or '持枪姿势', data.description or '', 5000, kind)
end

local function vms(data)
    -- vms_notify 文档：exports['vms_notify']:Notification(title, message, time, hex_color, icon)
    local color = data.type == 'error' and '#ff4d4d' or (data.type == 'success' and '#4cff7d' or '#ffffff')
    return exports['vms_notify']:Notification(data.title or '持枪姿势', data.description or '', 5000, color, 'fa-solid fa-gun')
end

local function qb(data)
    local core = exports['qb-core']:GetCoreObject()
    local kind = data.type == 'error' and 'error' or 'success'
    if core and core.Functions and core.Functions.Notify then
        return core.Functions.Notify(data.description or '', kind, 5000)
    end
end

local senders = {
    ['ox_lib'] = function(data)
        lib.notify({ title = data.title, description = data.description, type = data.type or 'inform' })
    end,
    ['okoknotify'] = okok,
    ['vms_notify'] = vms,
    ['qb'] = qb,
    ['esx'] = function(data)
        TriggerEvent('esx:showNotification', data.description or '')
    end,
    ['none'] = function() end,
}

local fallback = senders['ox_lib']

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
