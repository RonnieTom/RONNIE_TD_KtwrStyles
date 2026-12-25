--- RONNIE_TD_KtwrStyles · client/main.lua
--- 事件驱动：没有常驻 while 循环。
--- 触发点：菜单选择 / ox_lib cache（weapon、ped、vehicle）/ 服务器 state bag（ktwrResolved）。
--- 只有“已选风格”时才启动潜行状态监听，没选时完全不跑。

local KVP_KEY = 'ktwr_style_v2'
local KVP_KEY_LEGACY = 'ktwr_style_v1'

---@type { weapons: table<string, table> }
local selection = { weapons = {} }
local applied = {}
local loadedLogged = {}
local pending = {}
local parentMenuId = nil
local stealthWatcherRunning = false

local weaponClassByHash = {}

local function hasSelection(sel)
    for i = 1, #Config.Categories do
        if sel[Config.Categories[i].key] then return true end
    end
    if type(sel.weapons) == 'table' then
        for _ in pairs(sel.weapons) do return true end
    end
    return false
end

local function buildWeaponIndex()
    for class, list in pairs(Config.Weapons) do
        for i = 1, #list do
            local w = list[i]
            local name = type(w) == 'table' and w.name or w
            if name then
                weaponClassByHash[joaat(name)] = class
            end
        end
    end
end
buildWeaponIndex()

--- 按 weapons 配置找武器属于手枪还是步枪；没配置时退回 GTA 武器组
---@param hash number
---@return string|nil 'pistol' | 'rifle' | nil
local function getWeaponClass(hash)
    if not hash or hash == 0 or hash == GetHashKey('WEAPON_UNARMED') then return nil end
    local direct = weaponClassByHash[hash]
    if direct then return direct end

    local group = GetWeapontypeGroup(hash)
    if group == GetHashKey('GROUP_PISTOL') or group == GetHashKey('GROUP_STUNGUN') then return 'pistol' end
    if group == GetHashKey('GROUP_SMG') or group == GetHashKey('GROUP_RIFLE') or group == GetHashKey('GROUP_MG')
        or group == GetHashKey('GROUP_SHOTGUN') or group == GetHashKey('GROUP_SNIPER') or group == GetHashKey('GROUP_HEAVY') then
        return 'rifle'
    end
    return nil
end

local function getCategory(key)
    for i = 1, #Config.Categories do
        if Config.Categories[i].key == key then
            return Config.Categories[i]
        end
    end
    return nil
end

local function clipsetLabel(clipset)
    if not clipset then return '默认（原版）' end
    for i = 1, #Config.Categories do
        local cat = Config.Categories[i]
        for j = 1, #cat.styles do
            if cat.styles[j].clipset == clipset then
                return cat.styles[j].label
            end
        end
    end
    return clipset
end

local function isPedInStealth(ped)
    local state = GetPedStealthMovement(ped)
    return state == true or state == 1
end

local function getWeaponOverride(sel, weaponHash)
    local weapons = sel and sel.weapons
    if type(weapons) ~= 'table' or not weaponHash or weaponHash == 0 then return nil end
    for name, ov in pairs(weapons) do
        if type(name) == 'string' and type(ov) == 'table' and joaat(name) == weaponHash then
            return ov, name
        end
    end
    return nil
end

local function weaponOverrideSummary(weaponName, group)
    local ov = selection.weapons and selection.weapons[weaponName]
    if type(ov) ~= 'table' or not next(ov) then
        return '使用默认姿势'
    end
    local parts = {}
    if ov.move then parts[#parts + 1] = '移动:' .. clipsetLabel(ov.move) end
    if ov.stealth then parts[#parts + 1] = '潜行:' .. clipsetLabel(ov.stealth) end
    if group == 'pistol' and ov.cover then
        parts[#parts + 1] = '掩体:' .. clipsetLabel(ov.cover)
    end
    if #parts == 0 then return '使用默认姿势' end
    return table.concat(parts, ' · ')
end

--- 按需加载 clipset；加载线程完成后自行结束（不会常驻）
local function whenLoaded(name, cb)
    if not name then
        cb()
        return
    end
    if HasClipSetLoaded(name) then
        if not loadedLogged[name] then
            loadedLogged[name] = true
            print(('^3[RONNIE_TD_KtwrStyles] ^7clipset 已加载: %s'):format(name))
        end
        cb()
        return
    end

    RequestClipSet(name)
    local list = pending[name]
    if not list then
        list = {}
        pending[name] = list
        CreateThread(function()
            local deadline = GetGameTimer() + 5000
            while not HasClipSetLoaded(name) and GetGameTimer() < deadline do
                RequestClipSet(name)
                Wait(100)
            end
            local cbs = pending[name]
            pending[name] = nil
            if HasClipSetLoaded(name) then
                if not loadedLogged[name] then
                    loadedLogged[name] = true
                    print(('^3[RONNIE_TD_KtwrStyles] ^7clipset 已加载: %s'):format(name))
                end
                if cbs then
                    for i = 1, #cbs do cbs[i]() end
                end
            else
                print(('^1[RONNIE_TD_KtwrStyles] clipset 加载失败: %s'):format(name))
            end
        end)
    end
    list[#list + 1] = cb
end

-- ===== 选择保存 =====
local function saveSelection()
    SetResourceKvp(KVP_KEY, json.encode(selection))
end

local function loadSelection()
    local raw = GetResourceKvpString(KVP_KEY)
    if not raw or raw == '' then
        raw = GetResourceKvpString(KVP_KEY_LEGACY)
    end
    if not raw then return end

    local ok, data = pcall(json.decode, raw)
    if not ok or type(data) ~= 'table' then return end

    selection = { weapons = {} }
    for k, v in pairs(data) do
        if k == 'weapons' and type(v) == 'table' then
            for wName, ov in pairs(v) do
                if type(wName) == 'string' and type(ov) == 'table' then
                    local clean = {}
                    if type(ov.move) == 'string' then clean.move = ov.move end
                    if type(ov.stealth) == 'string' then clean.stealth = ov.stealth end
                    if type(ov.cover) == 'string' then clean.cover = ov.cover end
                    if next(clean) then selection.weapons[wName] = clean end
                end
            end
        elseif type(k) == 'string' and (v == false or type(v) == 'string') then
            if v then selection[k] = v end
        end
    end
end

local registerMainMenu
local openDefaultsMenu
local openWeaponListMenu
local openWeaponStyleMenu
local ensureStealthWatcher

local function pushSelection()
    saveSelection()
    TriggerServerEvent('ktwr_style:set', selection)
end

-- ===== 解析 + 套用 =====
local applyResolved

local function clearPed(ped)
    local st = applied[ped]
    if not st then return end
    if DoesEntityExist(ped) then
        if st.movement then ResetPedWeaponMovementClipset(ped) end
        if st.stealthMovement then ResetPedMovementClipset(ped, 0.25) end
        if st.cover then ClearPedCoverClipsetOverride(ped) end
    end
    applied[ped] = nil
end

applyResolved = function(ped, res)
    if ped == 0 or not DoesEntityExist(ped) then return end
    if type(res) ~= 'table' or not next(res) or IsEntityDead(ped) or IsPedInAnyVehicle(ped, false) then
        clearPed(ped)
        return
    end

    local st = applied[ped]
    if not st then
        st = {}
        applied[ped] = st
    end

    if res.stealthUnarmed then
        if st.movement then
            ResetPedWeaponMovementClipset(ped)
            st.movement = nil
        end
        if st.cover then
            ClearPedCoverClipsetOverride(ped)
            st.cover = nil
        end
        if not st.stealthMovement then
            whenLoaded(Config.UnarmedStealth, function()
                if DoesEntityExist(ped) and IsPedOnFoot(ped) then
                    SetPedMovementClipset(ped, Config.UnarmedStealth, 0.25)
                    local s = applied[ped]
                    if s then s.stealthMovement = true end
                end
            end)
        end
        return
    end

    if st.stealthMovement then
        ResetPedMovementClipset(ped, 0.25)
        st.stealthMovement = nil
    end

    local move = res.move
    if move and not HasClipSetLoaded(move) then
        whenLoaded(move, function() applyResolved(ped, res) end)
        return
    end

    if st.movement ~= move then
        if st.movement and not move then
            ResetPedWeaponMovementClipset(ped)
        end
        if move then
            SetPedWeaponMovementClipset(ped, move)
        end
        if Config.Debug and ped == PlayerPedId() then
            print(('^3[RONNIE_TD_KtwrStyles] ^7切换: %s -> %s'):format(tostring(st.movement or 'default'), tostring(move or 'default')))
        end
        st.movement = move
    end

    local cover = res.cover
    if cover and not HasClipSetLoaded(cover) then
        whenLoaded(cover, function() applyResolved(ped, res) end)
        return
    end

    if st.cover ~= cover then
        if st.cover and not cover then
            ClearPedCoverClipsetOverride(ped)
        end
        if cover then
            SetPedCoverClipsetOverride(ped, cover)
        end
        st.cover = cover
    end
end

--- 根据当前状态与选择算出“该给这个 ped 用什么”（返回 nil = 清空/原版）
local function resolveSelection(sel, weaponHash, stealth)
    if type(sel) ~= 'table' then return nil end
    if not hasSelection(sel) then return nil end

    local class = getWeaponClass(weaponHash)
    if not class then
        if stealth then return { stealthUnarmed = true } end
        return nil
    end

    local override = getWeaponOverride(sel, weaponHash)
    local move, cover

    if class == 'pistol' then
        if stealth then
            move = (override and override.stealth) or (Config.UseCore and sel.pistolStealth) or nil
        else
            move = (override and override.move) or (Config.UseCore and sel.pistolMove) or nil
        end
        cover = (override and override.cover) or (Config.UseCore and sel.cover) or nil
    else
        if stealth then
            move = (override and override.stealth) or (Config.UseCore and sel.rifleStealth) or nil
        else
            move = (override and override.move) or (Config.UseCore and sel.rifleMove) or nil
        end
    end

    if not move and not cover then return nil end
    return { move = move, cover = cover }
end

--- 本地算一遍，发给服务器(state bag) → 所有客户端（含自己）按 state bag 套用
local function pushResolved()
    local ped = PlayerPedId()
    local resolved = nil
    if ped ~= 0 and DoesEntityExist(ped) and not IsEntityDead(ped) and not IsPedInAnyVehicle(ped, false) then
        resolved = resolveSelection(selection, GetSelectedPedWeapon(ped), isPedInStealth(ped))
    end

    TriggerServerEvent('ktwr_style:state', resolved or {})
    if resolved then
        applyResolved(ped, resolved)
    else
        clearPed(ped)
    end
    if hasSelection(selection) then ensureStealthWatcher() end
end

ensureStealthWatcher = function()
    if stealthWatcherRunning then return end
    if not hasSelection(selection) then return end

    stealthWatcherRunning = true
    CreateThread(function()
        local lastStealth = isPedInStealth(PlayerPedId())
        while hasSelection(selection) do
            Wait(Config.UpdateInterval or 500)
            local ped = PlayerPedId()
            if ped ~= 0 and DoesEntityExist(ped) then
                local stealth = isPedInStealth(ped)
                if stealth ~= lastStealth then
                    lastStealth = stealth
                    pushResolved()
                end
            end
        end
        stealthWatcherRunning = false
    end)
end

-- ===== 其它玩家（state bag 变更 → 套用；不轮询）=====
AddStateBagChangeHandler('ktwrResolved', nil, function(bagName, _, value)
    local serverId = tonumber(bagName:match('player:(%d+)'))
    if not serverId then return end

    if serverId == GetPlayerServerId(PlayerId()) then
        applyResolved(PlayerPedId(), value)
        return
    end

    local player = GetPlayerFromServerId(serverId)
    if player == -1 then return end
    local ped = GetPlayerPed(player)
    if ped ~= 0 and DoesEntityExist(ped) then
        applyResolved(ped, value)
    end
end)

local function applyKnownPlayers()
    for _, player in ipairs(GetActivePlayers()) do
        local serverId = GetPlayerServerId(player)
        local state = Player(serverId).state.ktwrResolved
        if type(state) == 'table' and next(state) then
            local ped = GetPlayerPed(player)
            if ped ~= 0 then applyResolved(ped, state) end
        end
    end
end

-- ===== 菜单 =====
local function openCategoryStylePicker(cat, opts)
    opts = opts or {}
    local options = {
        {
            title = '默认（恢复原版）',
            description = opts.weaponName and '清除该武器在此分类的自定义' or '清除这个分类的自定义动画',
            onSelect = function()
                if opts.weaponName and opts.field then
                    local weapons = selection.weapons
                    local ov = weapons and weapons[opts.weaponName]
                    if ov then
                        ov[opts.field] = nil
                        if not ov.move and not ov.stealth and not ov.cover then
                            weapons[opts.weaponName] = nil
                        end
                    end
                    pushSelection()
                    pushResolved()
                    if openWeaponStyleMenu then
                        openWeaponStyleMenu(opts.weaponName, opts.weaponLabel, opts.group)
                    end
                else
                    selection[cat.key] = nil
                    pushSelection()
                    pushResolved()
                    if registerMainMenu then registerMainMenu() end
                    if openDefaultsMenu then openDefaultsMenu() end
                end
            end,
        },
    }

    for i = 1, #cat.styles do
        local st = cat.styles[i]
        options[#options + 1] = {
            title = st.label,
            description = st.clipset,
            onSelect = function()
                if opts.weaponName and opts.field then
                    local weapons = selection.weapons
                    local ov = weapons[opts.weaponName]
                    if not ov then
                        ov = {}
                        weapons[opts.weaponName] = ov
                    end
                    ov[opts.field] = st.clipset
                    pushSelection()
                    pushResolved()
                    Ktwr.Notify.send({ title = '持枪姿势', description = ('%s · %s：%s'):format(opts.weaponName, cat.label, st.label), type = 'success' })
                    if openWeaponStyleMenu then
                        openWeaponStyleMenu(opts.weaponName, opts.weaponLabel, opts.group)
                    end
                else
                    selection[cat.key] = st.clipset
                    pushSelection()
                    pushResolved()
                    Ktwr.Notify.send({ title = '持枪姿势', description = ('%s：%s'):format(cat.label, st.label), type = 'success' })
                    if registerMainMenu then registerMainMenu() end
                    if openDefaultsMenu then openDefaultsMenu() end
                end
            end,
        }
    end

    local ctxId = opts.weaponName
        and ('ktwr_style:weapon_pick:%s:%s'):format(opts.weaponName, opts.field or cat.key)
        or ('ktwr_style:cat:' .. cat.key)

    Ktwr.Menu.context({
        id = ctxId,
        title = opts.weaponLabel and ('%s · %s'):format(opts.weaponLabel, cat.label) or cat.label,
        menu = opts.backMenu or (opts.weaponName and 'ktwr_style:weapon' or 'ktwr_style:defaults'),
        options = options,
    })
    Ktwr.Menu.show(ctxId)
end

openDefaultsMenu = function()
    local options = {}
    for i = 1, #Config.Categories do
        local cat = Config.Categories[i]
        options[#options + 1] = {
            title = cat.label,
            description = ('当前：%s'):format(clipsetLabel(selection[cat.key])),
            arrow = true,
            onSelect = function()
                openCategoryStylePicker(cat, { backMenu = 'ktwr_style:defaults' })
            end,
        }
    end

    Ktwr.Menu.context({
        id = 'ktwr_style:defaults',
        title = '默认持枪姿势',
        menu = 'ktwr_style:main',
        options = options,
    })
    Ktwr.Menu.show('ktwr_style:defaults')
end

openWeaponStyleMenu = function(weaponName, weaponLabel, group)
    group = group or getWeaponClass(joaat(weaponName)) or 'rifle'
    local ov = selection.weapons and selection.weapons[weaponName] or {}
    local options = {}

    local moveCatKey = group == 'pistol' and 'pistolMove' or 'rifleMove'
    local stealthCatKey = group == 'pistol' and 'pistolStealth' or 'rifleStealth'
    local moveCat = getCategory(moveCatKey)
    local stealthCat = getCategory(stealthCatKey)

    if moveCat then
        options[#options + 1] = {
            title = '移动姿势',
            description = ('当前：%s'):format(ov.move and clipsetLabel(ov.move) or '跟随默认'),
            arrow = true,
            onSelect = function()
                openCategoryStylePicker(moveCat, {
                    weaponName = weaponName,
                    weaponLabel = weaponLabel,
                    group = group,
                    field = 'move',
                    backMenu = 'ktwr_style:weapon',
                })
            end,
        }
    end

    if stealthCat then
        options[#options + 1] = {
            title = '潜行姿势',
            description = ('当前：%s'):format(ov.stealth and clipsetLabel(ov.stealth) or '跟随默认'),
            arrow = true,
            onSelect = function()
                openCategoryStylePicker(stealthCat, {
                    weaponName = weaponName,
                    weaponLabel = weaponLabel,
                    group = group,
                    field = 'stealth',
                    backMenu = 'ktwr_style:weapon',
                })
            end,
        }
    end

    if group == 'pistol' then
        local coverCat = getCategory('cover')
        if coverCat then
            options[#options + 1] = {
                title = '掩体姿势',
                description = ('当前：%s'):format(ov.cover and clipsetLabel(ov.cover) or '跟随默认'),
                arrow = true,
                onSelect = function()
                    openCategoryStylePicker(coverCat, {
                        weaponName = weaponName,
                        weaponLabel = weaponLabel,
                        group = group,
                        field = 'cover',
                        backMenu = 'ktwr_style:weapon',
                    })
                end,
            }
        end
    end

    options[#options + 1] = {
        title = '清除此武器自定义',
        description = '改回跟随默认持枪姿势',
        icon = 'rotate-left',
        onSelect = function()
            if selection.weapons then
                selection.weapons[weaponName] = nil
            end
            pushSelection()
            pushResolved()
            Ktwr.Notify.send({ title = '持枪姿势', description = ('已清除 %s 的指定姿势'):format(weaponLabel), type = 'inform' })
            openWeaponListMenu()
        end,
    }

    Ktwr.Menu.context({
        id = 'ktwr_style:weapon',
        title = weaponLabel or weaponName,
        menu = 'ktwr_style:weapons',
        options = options,
    })
    Ktwr.Menu.show('ktwr_style:weapon')
end

openWeaponListMenu = function()
    local fromInventory = Ktwr.Inventory.isEnabled()
    local weapons = Ktwr.Inventory.getWeapons()

    -- 独立模式读不到（例如尚未持有武器）时退回列出配置里的全部武器，至少可以设置
    if not fromInventory and #weapons == 0 then
        for class, list in pairs(Config.Weapons) do
            for i = 1, #list do
                local w = list[i]
                if type(w) == 'table' then
                    weapons[#weapons + 1] = { name = w.name, label = w.label, group = class, hash = joaat(w.name) }
                else
                    weapons[#weapons + 1] = { name = w, label = w, group = class, hash = joaat(w) }
                end
            end
        end
    end

    local options = {}
    for i = 1, #weapons do
        local w = weapons[i]
        local group = w.group or getWeaponClass(w.hash or joaat(w.name))
        if group then
            local hash = w.hash or joaat(w.name)
            local name = w.name
            local label = w.label or name
            options[#options + 1] = {
                title = label,
                description = weaponOverrideSummary(name, group),
                icon = 'gun',
                arrow = true,
                onSelect = function()
                    openWeaponStyleMenu(name, label, group)
                end,
            }
        end
    end

    if #options == 0 then
        options[1] = {
            title = '没有可用武器',
            description = fromInventory and '先获得手枪/步枪类武器后再指定姿势'
                or '请检查 config/weapons/ 里的武器列表',
            icon = 'ban',
            disabled = true,
        }
    end

    Ktwr.Menu.context({
        id = 'ktwr_style:weapons',
        title = '指定武器持枪姿势',
        menu = 'ktwr_style:main',
        options = options,
    })
    Ktwr.Menu.show('ktwr_style:weapons')
end

registerMainMenu = function()
    local defaultBits = {}
    for i = 1, #Config.Categories do
        local cat = Config.Categories[i]
        if selection[cat.key] then
            defaultBits[#defaultBits + 1] = cat.label
        end
    end

    local weaponCount = 0
    if type(selection.weapons) == 'table' then
        for _ in pairs(selection.weapons) do weaponCount = weaponCount + 1 end
    end

    local main = {
        {
            title = '默认持枪姿势',
            description = #defaultBits > 0
                and ('已自定义：%s'):format(table.concat(defaultBits, ' / '))
                or '未设置 · 使用游戏原版',
            icon = 'sliders',
            arrow = true,
            onSelect = openDefaultsMenu,
        },
        {
            title = '指定武器持枪姿势',
            description = weaponCount > 0
                and ('已为 %s 把武器单独指定'):format(weaponCount)
                or (Ktwr.Inventory.isEnabled() and '读取背包内武器单独设置' or '独立模式：从武器列表单独设置'),
            icon = 'gun',
            arrow = true,
            onSelect = openWeaponListMenu,
        },
        {
            title = '全部恢复默认',
            description = '清除默认分类与全部指定武器姿势',
            icon = 'rotate-left',
            onSelect = function()
                selection = { weapons = {} }
                pushSelection()
                pushResolved()
                if registerMainMenu then registerMainMenu() end
                Ktwr.Notify.send({ title = '持枪姿势', description = '已恢复全部默认', type = 'inform' })
            end,
        },
    }

    Ktwr.Menu.context({
        id = 'ktwr_style:main',
        title = '持枪姿势',
        menu = parentMenuId,
        options = main,
    })
end

local function openStyleMenu(parentId)
    parentMenuId = parentId
    if type(selection.weapons) ~= 'table' then selection.weapons = {} end
    registerMainMenu()
    Ktwr.Menu.show('ktwr_style:main')
end

-- ===== 启动 =====
CreateThread(function()
    loadSelection()
    registerMainMenu()
    TriggerServerEvent('ktwr_style:set', selection)
    pushResolved()
    applyKnownPlayers()
    if hasSelection(selection) then ensureStealthWatcher() end
end)

-- ox_lib cache：武器 / ped / 车辆 变化时（事件驱动，不是我们的循环）
lib.onCache('weapon', function()
    pushResolved()
end)
lib.onCache('ped', function()
    pushResolved()
    if hasSelection(selection) then ensureStealthWatcher() end
end)
lib.onCache('vehicle', function()
    pushResolved()
end)

RegisterCommand('ktwrstyle', function()
    openStyleMenu(nil)
end, false)

RegisterCommand('ktwrdebug', function()
    local lines = {}
    for i = 1, #Config.Categories do
        local cat = Config.Categories[i]
        local v = selection[cat.key]
        lines[#lines + 1] = ('%s = %s%s'):format(cat.key, v or 'default', v and (HasClipSetLoaded(v) and ' (loaded)' or ' (NOT loaded)') or '')
    end
    local n = 0
    if selection.weapons then
        for name in pairs(selection.weapons) do
            n = n + 1
            lines[#lines + 1] = ('weapon:%s'):format(name)
        end
    end
    print(('^3[RONNIE_TD_KtwrStyles]^7 weapons=%s | %s'):format(n, table.concat(lines, ' | ')))
end, false)

exports('openStyleMenu', openStyleMenu)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for ped in pairs(applied) do
        clearPed(ped)
    end
end)
