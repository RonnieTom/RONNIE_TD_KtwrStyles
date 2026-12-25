-- 保存每个玩家的 KTWR 风格选择（player state bag，自动同步给所有客户端）
local allowedClipsets = {}
local allowedCategories = {}

allowedClipsets[Config.UnarmedStealth] = true
for i = 1, #Config.Categories do
    local cat = Config.Categories[i]
    allowedCategories[cat.key] = true
    for j = 1, #cat.styles do
        allowedClipsets[cat.styles[j].clipset] = true
    end
end

local function cleanWeaponOverrides(weapons)
    if type(weapons) ~= 'table' then return {} end
    local out = {}
    for name, ov in pairs(weapons) do
        if type(name) == 'string' and type(ov) == 'table' and name:upper():sub(1, 7) == 'WEAPON_' then
            local clean = {}
            if type(ov.move) == 'string' and allowedClipsets[ov.move] then
                clean.move = ov.move
            end
            if type(ov.stealth) == 'string' and allowedClipsets[ov.stealth] then
                clean.stealth = ov.stealth
            end
            if type(ov.cover) == 'string' and allowedClipsets[ov.cover] then
                clean.cover = ov.cover
            end
            if next(clean) then
                out[name:upper()] = clean
            end
        end
    end
    return out
end

RegisterNetEvent('ktwr_style:set', function(sel)
    local src = source
    if type(sel) ~= 'table' then return end

    local clean = {}
    for k, v in pairs(sel) do
        if k ~= 'weapons' and allowedCategories[k] and type(v) == 'string' and allowedClipsets[v] then
            clean[k] = v
        end
    end
    clean.weapons = cleanWeaponOverrides(sel.weapons)

    local player = Player(src)
    if player then
        player.state:set('ktwrStyle', clean, true)
    end
end)
