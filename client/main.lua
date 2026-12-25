--- RONNIE_TD_KtwrStyles · client/main.lua
--- Event-driven: no persistent while loop.
--- Triggers: menu selection / ox_lib cache (weapon, ped, vehicle) / server state bag (ktwrResolved).
--- The stealth watcher starts only while a style is selected, and does not run otherwise.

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

--- Resolve pistol vs rifle from weapons config; fall back to the GTA weapon group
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
    if not clipset then return 'Default (vanilla)' end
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
        return 'Using default stance'
    end
    local parts = {}
    if ov.move then parts[#parts + 1] = 'Move: ' .. clipsetLabel(ov.move) end
    if ov.stealth then parts[#parts + 1] = 'Stealth: ' .. clipsetLabel(ov.stealth) end
    if group == 'pistol' and ov.cover then
        parts[#parts + 1] = 'Cover: ' .. clipsetLabel(ov.cover)
    end
    if #parts == 0 then return 'Using default stance' end
    return table.concat(parts, ' · ')
end

--- Load a clipset on demand; the load thread exits when finished (not persistent)
local function whenLoaded(name, cb)
    if not name then
        cb()
        return
    end
    if HasClipSetLoaded(name) then
        if Config.Debug and not loadedLogged[name] then
            loadedLogged[name] = true
            print(('^3[RONNIE_TD_KtwrStyles] ^7clipset loaded: %s'):format(name))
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
                if Config.Debug and not loadedLogged[name] then
                    loadedLogged[name] = true
                    print(('^3[RONNIE_TD_KtwrStyles] ^7clipset loaded: %s'):format(name))
                end
                if cbs then
                    for i = 1, #cbs do cbs[i]() end
                end
            else
                print(('^1[RONNIE_TD_KtwrStyles] clipset failed to load: %s'):format(name))
            end
        end)
    end
    list[#list + 1] = cb
end

-- ===== Save selection =====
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

-- ===== Resolve + apply =====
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
            print(('^3[RONNIE_TD_KtwrStyles] ^7switch: %s -> %s'):format(tostring(st.movement or 'default'), tostring(move or 'default')))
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

--- Resolve which clipset this ped should use (nil = clear / vanilla)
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

--- Resolve locally, send to the server (state bag) → all clients (including self) apply from the state bag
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

-- ===== Other players (state bag change → apply; no polling) =====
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

-- ===== Menu =====
local function openCategoryStylePicker(cat, opts)
    opts = opts or {}
    local options = {
        {
            title = 'Default (restore vanilla)',
            description = opts.weaponName and 'Clear this weapon override for this category' or 'Clear the custom animation for this category',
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
                    Ktwr.Notify.send({ title = 'Weapon Stance', description = ('%s · %s: %s'):format(opts.weaponName, cat.label, st.label), type = 'success' })
                    if openWeaponStyleMenu then
                        openWeaponStyleMenu(opts.weaponName, opts.weaponLabel, opts.group)
                    end
                else
                    selection[cat.key] = st.clipset
                    pushSelection()
                    pushResolved()
                    Ktwr.Notify.send({ title = 'Weapon Stance', description = ('%s: %s'):format(cat.label, st.label), type = 'success' })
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
            description = ('Current: %s'):format(clipsetLabel(selection[cat.key])),
            arrow = true,
            onSelect = function()
                openCategoryStylePicker(cat, { backMenu = 'ktwr_style:defaults' })
            end,
        }
    end

    Ktwr.Menu.context({
        id = 'ktwr_style:defaults',
        title = 'Default stances',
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
            title = 'Movement stance',
            description = ('Current: %s'):format(ov.move and clipsetLabel(ov.move) or 'Follow default'),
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
            title = 'Stealth stance',
            description = ('Current: %s'):format(ov.stealth and clipsetLabel(ov.stealth) or 'Follow default'),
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
                title = 'Cover stance',
                description = ('Current: %s'):format(ov.cover and clipsetLabel(ov.cover) or 'Follow default'),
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
        title = 'Clear this weapon override',
        description = 'Follow the default stance again',
        icon = 'rotate-left',
        onSelect = function()
            if selection.weapons then
                selection.weapons[weaponName] = nil
            end
            pushSelection()
            pushResolved()
            Ktwr.Notify.send({ title = 'Weapon Stance', description = ('Cleared the custom stance for %s'):format(weaponLabel), type = 'inform' })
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

    -- Standalone fallback: if no weapon is held yet, list every configured weapon so it can still be set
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
            title = 'No weapons available',
            description = fromInventory and 'Get a pistol or rifle-class weapon before setting a stance'
                or 'Check the weapon list in config/weapons/',
            icon = 'ban',
            disabled = true,
        }
    end

    Ktwr.Menu.context({
        id = 'ktwr_style:weapons',
        title = 'Per-weapon stances',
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
            title = 'Default stances',
            description = #defaultBits > 0
                and ('Customized: %s'):format(table.concat(defaultBits, ' / '))
                or 'Not set · using game default',
            icon = 'sliders',
            arrow = true,
            onSelect = openDefaultsMenu,
        },
        {
            title = 'Per-weapon stances',
            description = weaponCount > 0
                and ('Custom stances set for %s weapon(s)'):format(weaponCount)
                or (Ktwr.Inventory.isEnabled() and 'Set stances from inventory weapons' or 'Standalone: set stances from the weapon list'),
            icon = 'gun',
            arrow = true,
            onSelect = openWeaponListMenu,
        },
        {
            title = 'Reset all to default',
            description = 'Clear default categories and all per-weapon stances',
            icon = 'rotate-left',
            onSelect = function()
                selection = { weapons = {} }
                pushSelection()
                pushResolved()
                if registerMainMenu then registerMainMenu() end
                Ktwr.Notify.send({ title = 'Weapon Stance', description = 'Restored all defaults', type = 'inform' })
            end,
        },
    }

    Ktwr.Menu.context({
        id = 'ktwr_style:main',
        title = 'Weapon Stance',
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

-- ===== Startup =====
CreateThread(function()
    loadSelection()
    registerMainMenu()
    TriggerServerEvent('ktwr_style:set', selection)
    pushResolved()
    applyKnownPlayers()
    if hasSelection(selection) then ensureStealthWatcher() end
end)

-- ox_lib cache: fire on weapon / ped / vehicle change (event-driven, no polling)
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
