--- 菜单适配器
--- 支持：ox_lib（默认）/ qb-menu / esx_context / custom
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
                    if opt.onSelect then
                        opt.onSelect()
                    end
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

    for i, opt in ipairs(def.options or {}) do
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
        local index = element and tonumber(element.name and element.name:match('ktwr_%d+') and element.name:match('%d+'))
        if index and callbacks[index] then
            callbacks[index]()
        end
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
    elseif provider == 'esx_context' then
        showEsxContext(def)
    elseif provider == 'custom' and type(Config.CustomMenu) == 'function' then
        Config.CustomMenu(def, Ktwr.Menu.show)
    else
        showOxLib(id)
    end
end

function Ktwr.Menu.provider()
    return provider
end
