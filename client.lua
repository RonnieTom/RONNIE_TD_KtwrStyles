-- KTWR 武器动作风格：玩家自选（每个玩家独立，附近玩家同步可见）
-- 支持：默认分类姿势 + 指定背包武器姿势
-- 依赖 ox_lib；读取背包武器时可选依赖 ox_inventory

local KVP_KEY = 'ktwr_style_v2'
local KVP_KEY_LEGACY = 'ktwr_style_v1'
local RESOURCE = GetCurrentResourceName()

---@type table
local selection = {}
local applied = {}
local lastLocalPed = 0
local lastLocalState = nil
local loadedLogged = {}
local pending = {}
local lastSelectionChange = 0
---@type string|nil
local parentMenuId = nil

local WEAPON_GROUPS = {
    [GetHashKey('GROUP_PISTOL')] = 'pistol',
    [GetHashKey('GROUP_STUNGUN')] = 'pistol',
    [GetHashKey('GROUP_SMG')] = 'rifle',
    [GetHashKey('GROUP_RIFLE')] = 'rifle',
    [GetHashKey('GROUP_MG')] = 'rifle',
    [GetHashKey('GROUP_SHOTGUN')] = 'rifle',
    [GetHashKey('GROUP_SNIPER')] = 'rifle',
    [GetHashKey('GROUP_HEAVY')] = 'rifle',
}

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

local function weaponGroupFromHash(hash)
    if not hash or hash == 0 or hash == `WEAPON_UNARMED` then return nil end
    local listed = Config.WeaponPoseWhitelist and Config.WeaponPoseWhitelist[hash]
    if listed == 'pistol' or listed == 'rifle' then
        return listed
    end
    return WEAPON_GROUPS[GetWeapontypeGroup(hash)]
end

local function ensureWeaponsTable()
    if type(selection.weapons) ~= 'table' then
        selection.weapons = {}
    end
    return selection.weapons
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

-- 按需加载 clipset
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
                    for i = 1, #cbs do
                        cbs[i]()
                    end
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
                    if next(clean) then
                        selection.weapons[wName] = clean
                    end
                end
            end
        elseif type(k) == 'string' and (v == false or type(v) == 'string') then
            if v then
                selection[k] = v
            end
        end
    end
end

local registerMainMenu
local openDefaultsMenu
local openWeaponListMenu
local openWeaponStyleMenu
local applyPed

--- 菜单改完立刻重套；持枪中也要生效，不必收枪再掏
local function forceApplySelection()
    lastSelectionChange = GetGameTimer()
    lastLocalState = nil
    local ped = PlayerPedId()
    if ped == 0 or not DoesEntityExist(ped) then return end

    -- 清掉本机缓存，强制 Reset+Set，否则 GTA 常继续播旧 clipset
    local st = applied[ped]
    if st then
        if st.movement and DoesEntityExist(ped) then
            ResetPedWeaponMovementClipset(ped)
            st.movement = nil
        end
        if st.cover and DoesEntityExist(ped) then
            ClearPedCoverClipsetOverride(ped)
            st.cover = nil
        end
    end

    applyPed(ped, selection)
    -- clipset 异步加载时再补一次
    SetTimeout(100, function()
        local p = PlayerPedId()
        if p ~= 0 then applyPed(p, selection) end
    end)
end

local function pushSelection()
    saveSelection()
    TriggerServerEvent('ktwr_style:set', selection)
    lastSelectionChange = GetGameTimer()
end

local function setCategorySelection(key, clipset)
    if clipset then
        selection[key] = clipset
    else
        selection[key] = nil
    end
    pushSelection()
    local cat = getCategory(key)
    lib.notify({
        title = '持枪姿势',
        description = ('%s：%s'):format(cat and cat.label or key, clipsetLabel(clipset)),
        type = 'success',
    })
    if registerMainMenu then registerMainMenu() end
    forceApplySelection()
end

local function setWeaponField(weaponName, field, clipset)
    local weapons = ensureWeaponsTable()
    local ov = weapons[weaponName]
    if not ov then
        ov = {}
        weapons[weaponName] = ov
    end
    if clipset then
        ov[field] = clipset
    else
        ov[field] = nil
        if not ov.move and not ov.stealth and not ov.cover then
            weapons[weaponName] = nil
        end
    end
    pushSelection()
    local fieldLabel = field == 'move' and '移动' or (field == 'stealth' and '潜行' or '掩体')
    lib.notify({
        title = '持枪姿势',
        description = ('%s · %s：%s'):format(weaponName, fieldLabel, clipsetLabel(clipset)),
        type = 'success',
    })
    forceApplySelection()
end

-- ===== 背包武器列表 =====
local function listInventoryWeapons()
    local list = {}
    if GetResourceState('ox_inventory') ~= 'started' then
        return list
    end

    local ok, inv = pcall(function()
        return exports.ox_inventory:GetPlayerItems()
    end)
    if not ok or type(inv) ~= 'table' then
        return list
    end

    local Items
    pcall(function()
        Items = exports.ox_inventory:Items()
    end)

    local seen = {}
    for _, slotData in pairs(inv) do
        if slotData and type(slotData.name) == 'string' then
            local name = slotData.name
            local upper = name:upper()
            if upper:sub(1, 7) == 'WEAPON_' and not seen[upper] then
                local def = Items and Items[name] or Items and Items[upper]
                local isWeapon = def and def.weapon
                if isWeapon == nil then
                    isWeapon = true
                end
                if isWeapon then
                    seen[upper] = true
                    local hash = joaat(upper)
                    local group = weaponGroupFromHash(hash)
                    if group then
                        list[#list + 1] = {
                            name = upper,
                            label = (slotData.metadata and slotData.metadata.label)
                                or (def and def.label)
                                or upper,
                            group = group,
                            hash = hash,
                        }
                    end
                end
            end
        end
    end

    table.sort(list, function(a, b)
        return a.label < b.label
    end)
    return list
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
                    setWeaponField(opts.weaponName, opts.field, false)
                    if openWeaponStyleMenu then
                        openWeaponStyleMenu(opts.weaponName, opts.weaponLabel, opts.group)
                    end
                else
                    setCategorySelection(cat.key, false)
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
                    setWeaponField(opts.weaponName, opts.field, st.clipset)
                    if openWeaponStyleMenu then
                        openWeaponStyleMenu(opts.weaponName, opts.weaponLabel, opts.group)
                    end
                else
                    setCategorySelection(cat.key, st.clipset)
                    if openDefaultsMenu then openDefaultsMenu() end
                end
            end,
        }
    end

    local ctxId = opts.weaponName
        and ('ktwr_style:weapon_pick:%s:%s'):format(opts.weaponName, opts.field or cat.key)
        or ('ktwr_style:cat:' .. cat.key)

    lib.registerContext({
        id = ctxId,
        title = opts.weaponLabel and ('%s · %s'):format(opts.weaponLabel, cat.label) or cat.label,
        menu = opts.backMenu or (opts.weaponName and 'ktwr_style:weapon' or 'ktwr_style:defaults'),
        options = options,
    })
    lib.showContext(ctxId)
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

    lib.registerContext({
        id = 'ktwr_style:defaults',
        title = '默认持枪姿势',
        menu = 'ktwr_style:main',
        options = options,
    })
    lib.showContext('ktwr_style:defaults')
end

openWeaponStyleMenu = function(weaponName, weaponLabel, group)
    group = group or weaponGroupFromHash(joaat(weaponName)) or 'rifle'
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
            lib.notify({ title = '持枪姿势', description = ('已清除 %s 的指定姿势'):format(weaponLabel), type = 'inform' })
            forceApplySelection()
            openWeaponListMenu()
        end,
    }

    lib.registerContext({
        id = 'ktwr_style:weapon',
        title = weaponLabel or weaponName,
        menu = 'ktwr_style:weapons',
        options = options,
    })
    lib.showContext('ktwr_style:weapon')
end

openWeaponListMenu = function()
    local weapons = listInventoryWeapons()
    local options = {}

    if #weapons == 0 then
        options[1] = {
            title = '背包内没有可用武器',
            description = GetResourceState('ox_inventory') == 'started'
                and '先获得手枪/步枪类武器后再指定姿势'
                or '需要 ox_inventory 读取背包武器',
            icon = 'ban',
            disabled = true,
        }
    else
        for i = 1, #weapons do
            local w = weapons[i]
            options[#options + 1] = {
                title = w.label,
                description = weaponOverrideSummary(w.name, w.group),
                icon = 'gun',
                arrow = true,
                onSelect = function()
                    openWeaponStyleMenu(w.name, w.label, w.group)
                end,
            }
        end
    end

    lib.registerContext({
        id = 'ktwr_style:weapons',
        title = '指定武器持枪姿势',
        menu = 'ktwr_style:main',
        options = options,
    })
    lib.showContext('ktwr_style:weapons')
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
        for _ in pairs(selection.weapons) do
            weaponCount += 1
        end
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
                or '读取背包内武器单独设置',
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
                if registerMainMenu then registerMainMenu() end
                lib.notify({ title = '持枪姿势', description = '已恢复全部默认', type = 'inform' })
                forceApplySelection()
            end,
        },
    }

    lib.registerContext({
        id = 'ktwr_style:main',
        title = '持枪姿势',
        menu = parentMenuId,
        options = main,
    })
end

local function openStyleMenu(parentId)
    parentMenuId = parentId
    if type(selection.weapons) ~= 'table' then
        selection.weapons = {}
    end
    registerMainMenu()
    lib.showContext('ktwr_style:main')
end

-- ===== 应用 =====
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

applyPed = function(ped, sel)
    if ped == 0 or not DoesEntityExist(ped) or type(sel) ~= 'table' then
        clearPed(ped)
        return
    end
    if IsEntityDead(ped) or IsPedInAnyVehicle(ped, false) then
        clearPed(ped)
        return
    end

    local hasDefaults = false
    for i = 1, #Config.Categories do
        if sel[Config.Categories[i].key] then
            hasDefaults = true
            break
        end
    end
    local hasWeapons = type(sel.weapons) == 'table' and next(sel.weapons) ~= nil
    if not hasDefaults and not hasWeapons then
        clearPed(ped)
        return
    end

    local st = applied[ped]
    if not st then
        st = {}
        applied[ped] = st
    end

    local weaponHash = GetSelectedPedWeapon(ped)
    local group = weaponGroupFromHash(weaponHash)
    local stealth = isPedInStealth(ped)
    local override = getWeaponOverride(sel, weaponHash)

    if not group then
        if stealth then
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
        else
            clearPed(ped)
        end
        return
    end

    if st.stealthMovement then
        ResetPedMovementClipset(ped, 0.25)
        st.stealthMovement = nil
    end

    local wanted
    if group == 'pistol' then
        if stealth then
            wanted = (override and override.stealth) or sel.pistolStealth
        else
            wanted = (override and override.move) or sel.pistolMove
        end
    else
        if stealth then
            wanted = (override and override.stealth) or sel.rifleStealth
        else
            wanted = (override and override.move) or sel.rifleMove
        end
    end

    if wanted and not HasClipSetLoaded(wanted) then
        whenLoaded(wanted, function()
            applyPed(ped, sel)
        end)
        return
    end

    if st.movement ~= wanted then
        -- 持枪中切换必须先 Reset，否则引擎常不刷新
        if st.movement or wanted then
            ResetPedWeaponMovementClipset(ped)
        end
        if wanted then
            SetPedWeaponMovementClipset(ped, wanted)
        end
        if ped == PlayerPedId() then
            print(('^3[RONNIE_TD_KtwrStyles] ^7切换: %s -> %s'):format(tostring(st.movement or 'default'), tostring(wanted or 'default')))
        end
        st.movement = wanted
    end

    local cover = nil
    if group == 'pistol' then
        cover = (override and override.cover) or sel.cover
    end
    if cover and not HasClipSetLoaded(cover) then
        whenLoaded(cover, function()
            applyPed(ped, sel)
        end)
        return
    end
    if st.cover ~= cover then
        if st.cover then
            ClearPedCoverClipsetOverride(ped)
        end
        if cover then
            SetPedCoverClipsetOverride(ped, cover)
        end
        st.cover = cover
    end
end

-- ===== 初始化 =====
CreateThread(function()
    loadSelection()
    if type(selection.weapons) ~= 'table' then
        selection.weapons = {}
    end
    registerMainMenu()
    TriggerServerEvent('ktwr_style:set', selection)
end)

CreateThread(function()
    while true do
        local ped = PlayerPedId()
        if ped ~= 0 and DoesEntityExist(ped) then
            if ped ~= lastLocalPed then
                clearPed(lastLocalPed)
                lastLocalPed = ped
                lastLocalState = nil
            end
            local weaponHash = GetSelectedPedWeapon(ped)
            local group = weaponGroupFromHash(weaponHash) or 'none'
            local stealth = isPedInStealth(ped)
            local busy = IsEntityDead(ped) or IsPedInAnyVehicle(ped, false)
            local key = ('%s|%s|%s|%s'):format(weaponHash, group, tostring(stealth), tostring(busy))
            if key ~= lastLocalState then
                lastLocalState = key
                if GetGameTimer() - lastSelectionChange >= 800 then
                    applyPed(ped, selection)
                end
            end
        end
        Wait(Config.UpdateInterval)
    end
end)

CreateThread(function()
    while true do
        local players = GetActivePlayers()
        if #players > 1 then
            local myPlayer = PlayerId()
            local myPos = GetEntityCoords(PlayerPedId())
            for i = 1, #players do
                local player = players[i]
                if player ~= myPlayer then
                    local ped = GetPlayerPed(player)
                    if ped ~= 0 and DoesEntityExist(ped) and #(GetEntityCoords(ped) - myPos) < 60.0 then
                        local serverId = GetPlayerServerId(player)
                        local sel = nil
                        local ok, state = pcall(function()
                            return Player(serverId).state.ktwrStyle
                        end)
                        if ok and type(state) == 'table' then
                            sel = state
                        end
                        if sel then
                            applyPed(ped, sel)
                        end
                    end
                end
            end
        end
        Wait(Config.OtherInterval)
    end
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
            n += 1
            lines[#lines + 1] = ('weapon:%s'):format(name)
        end
    end
    print(('^3[RONNIE_TD_KtwrStyles]^7 weapons=%s | %s'):format(n, table.concat(lines, ' | ')))
end, false)

exports('openStyleMenu', openStyleMenu)

AddEventHandler('onResourceStop', function(res)
    if res ~= RESOURCE then return end
    for ped in pairs(applied) do
        clearPed(ped)
    end
end)
