--- 菜单适配器（多菜单库）
--- 支持：ox_lib（默认）/ qb-menu / nh-context / esx_context / esx_menu_default / custom
--- 菜单定义统一使用 ox_lib 风格：{ id, title, menu(父级 id), options = { { title, description, icon, arrow, onSelect } } }

Ktwr = Ktwr or {}
Ktwr.Menu = {}

local contexts = {}
local provider = (Config.MenuProvider or 'auto'):lower()

local function detectProvider()
    if provider ~= 'auto' then
        return provider
    end
    if GetResourceState('ox_lib') == 'started' then
        return 'ox_lib'
    end
    if GetResourceState('qb-menu') == 'started' then
        return 'qb-menu'
    end
    if GetResourceState('nh-context') == 'started' then
        return 'nh-context'
    end
    if GetResourceState('es_extended') == 'started' then
        return 'esx_context'
    end
    return 'ox_lib'
end

provider = detectProvider()

local function getESX()
    local ok, esx = pcall(function()
        return exports.es_extended:getSharedObject()
    end)
    if ok and esx then return esx end
    return ESX
end

local function showOxLib(id)
    lib.showContext(id)
end

local function showQbMenu(def)
    local items = {
        { header = def.title or '菜单', txt = '', isMenuHeader = true },
    }

    for _, opt in ipairs(def.options or {}) do
        if not opt.disabled then
            items[#items + 1] = {
                header = opt.title or '?',
                txt = opt.description or '',
                action = function()
                    if opt.onSelect then opt.onSelect() end
                end,
            }
        end
    end

    if def.menu then
        items[#items + 1] = {
            header = '← 返回',
            txt = '',
            action = function()
                Ktwr.Menu.show(def.menu)
            end,
        }
    end

    exports['qb-menu']:openMenu(items)
end

-- nh-context：事件模式（nh-context:sendMenu），选项通过 params.event + args 回调
local nhCallbacks = {}
local nhSeq = 0

RegisterNetEvent('ktwr_style:nh_select', function(id)
    local cb = nhCallbacks[tonumber(id) or 0]
    nhCallbacks[tonumber(id) or 0] = nil
    if cb then cb() end
end)

local function showNhContext(def)
    local items = {}

    for _, opt in ipairs(def.options or {}) do
        if not opt.disabled then
            nhSeq = nhSeq + 1
            local id = nhSeq
            nhCallbacks[id] = opt.onSelect
            items[#items + 1] = {
                id = id,
                header = opt.title or '?',
                txt = opt.description or '',
                params = { event = 'ktwr_style:nh_select', args = { id } },
            }
        end
    end

    if def.menu then
        nhSeq = nhSeq + 1
        local id = nhSeq
        nhCallbacks[id] = function()
            Ktwr.Menu.show(def.menu)
        end
        items[#items + 1] = {
            id = id,
            header = '← 返回',
            txt = '',
            params = { event = 'ktwr_style:nh_select', args = { id } },
        }
    end

    items[#items + 1] = { header = def.title or '菜单', txt = '' }
    TriggerEvent('nh-context:sendMenu', items)
end

local function showEsxContext(def)
    local esx = getESX()
    if not esx or not esx.OpenContext then
        print('^1[RONNIE_TD_KtwrStyles] esx_context 不可用，回退 ox_lib')
        return showOxLib(def.id)
    end

    local callbacks = {}
    local elements = {}

    if def.menu then
        callbacks[1] = function()
            Ktwr.Menu.show(def.menu)
        end
        elements[1] = { title = '← 返回', description = '', icon = 'fas fa-arrow-left', name = 'ktwr_back' }
    end

    for _, opt in ipairs(def.options or {}) do
        if not opt.disabled then
            local index = #elements + 1
            callbacks[index] = opt.onSelect
            elements[#elements + 1] = {
                title = opt.title or '?',
                description = opt.description or '',
                icon = opt.icon or '',
                name = ('ktwr_%s'):format(index),
            }
        end
    end

    esx.OpenContext('right', elements, function(_, element)
        local index = element and element.name and tonumber(element.name:match('ktwr_(%d+)'))
        if index and callbacks[index] then callbacks[index]() end
    end)
end

-- esx_menu_default：ESX.UI.Menu.Open('default', ...)
local function showEsxMenuDefault(def)
    local esx = getESX()
    if not esx or not esx.UI or not esx.UI.Menu then
        print('^1[RONNIE_TD_KtwrStyles] esx_menu_default 不可用，回退 ox_lib')
        return showOxLib(def.id)
    end

    local callbacks = {}
    local elements = {}

    for _, opt in ipairs(def.options or {}) do
        if not opt.disabled then
            local index = #elements + 1
            callbacks[index] = opt.onSelect
            elements[#elements + 1] = {
                label = opt.title or '?',
                value = index,
            }
        end
    end

    if def.menu then
        elements[#elements + 1] = { label = '← 返回', value = 'ktwr_back' }
    end

    esx.UI.Menu.Open('default', GetCurrentResourceName(), 'ktwr_style', {
        title = def.title or '菜单',
        align = 'top-right',
        elements = elements,
    }, function(data, menu)
        local value = data.current and data.current.value
        menu.close()
        if value == 'ktwr_back' then
            Ktwr.Menu.show(def.menu)
            return
        end
        local cb = callbacks[tonumber(value) or 0]
        if cb then cb() end
    end, function(_, menu)
        menu.close()
    end)
end

---@param def table
function Ktwr.Menu.context(def)
    contexts[def.id] = def
    if provider == 'ox_lib' then
        lib.registerContext(def)
    end
end

---@param id string
function Ktwr.Menu.show(id)
    local def = contexts[id]
    if not def then return end

    if provider == 'ox_lib' then
        showOxLib(id)
    elseif provider == 'qb-menu' then
        showQbMenu(def)
    elseif provider == 'nh-context' then
        showNhContext(def)
    elseif provider == 'esx_context' then
        showEsxContext(def)
    elseif provider == 'esx_menu_default' then
        showEsxMenuDefault(def)
    elseif provider == 'custom' and type(Config.CustomMenu) == 'function' then
        Config.CustomMenu(def, Ktwr.Menu.show)
    else
        showOxLib(id)
    end
end

function Ktwr.Menu.provider()
    return provider
end
