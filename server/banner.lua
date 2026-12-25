--[[
  RONNIE_TD_KtwrStyles
  Startup banner and update check.
  The console must not print the GitHub username or repository link.
]]

local RES = GetCurrentResourceName()
local VERSION = GetResourceMetadata(RES, 'version', 0) or '1.0.1'
--- Used only for the update request. Do not print this URL.
local UPDATE_API = 'https://api.github.com/repos/RonnieTom/RONNIE_TD_KtwrStyles'

local function line(s)
    print(s)
end

local function verTuple(v)
    local a, b, c = tostring(v or '0'):match('(%d+)%.(%d+)%.(%d+)')
    if not a then
        a, b = tostring(v or '0'):match('(%d+)%.(%d+)')
        c = 0
    end
    return tonumber(a) or 0, tonumber(b) or 0, tonumber(c) or 0
end

local function isNewer(remote, localV)
    local r1, r2, r3 = verTuple(remote)
    local l1, l2, l3 = verTuple(localV)
    if r1 ~= l1 then
        return r1 > l1
    end
    if r2 ~= l2 then
        return r2 > l2
    end
    return r3 > l3
end

local function noteLines(notes)
    local text = tostring(notes or '')
        :gsub('\r\n', '\n')
        :gsub('\r', '\n')
        :gsub('%^', '')
    local rows = {}
    for row in (text .. '\n'):gmatch('(.-)\n') do
        row = row:match('^%s*(.-)%s*$') or row
        if row ~= '' then
            rows[#rows + 1] = row
        end
    end
    return rows
end

local function unescapeJsonString(s)
    if type(s) ~= 'string' then
        return s
    end
    return (
        s
            :gsub('\\n', '\n')
            :gsub('\\r', '\r')
            :gsub('\\t', '\t')
            :gsub('\\"', '"')
            :gsub('\\\\', '\\')
    )
end

local function parseReleaseJson(raw)
    if type(json) == 'table' and type(json.decode) == 'function' then
        local ok, data = pcall(json.decode, raw)
        if ok and type(data) == 'table' then
            return data
        end
    end
    return {
        tag_name = raw:match('"tag_name"%s*:%s*"(v?[%d%.]+)"'),
        body = raw:match('"body"%s*:%s*"(.-[^\\])"') or raw:match('"body"%s*:%s*"(.-)"'),
    }
end

local function versionLine(outdated)
    if outdated then
        return ('^2        Author : RONNIE TOM (TT)      |  Version : ^1%s (outdated - please update)^7'):format(VERSION)
    end
    return ('^2        Author : RONNIE TOM (TT)      |  Version : %s^7'):format(VERSION)
end

local function printBanner(outdated)
    line('^5--------------------------------------------------------------------^7')
    line('^5--------------------------------------------------------------------^7')
    line([[^3$$$$$$$\   $$$$$$\  $$\   $$\ $$\   $$\ $$$$$$\ $$$$$$$$\     $$$$$$$$\ ^7]])
    line([[^3$$  __$$\ $$  __$$\ $$$\  $$ |$$$\  $$ |\_$$  _|$$  _____|    \__$$  __|^7]])
    line([[^3$$ |  $$ |$$ /  $$ |$$$$\ $$ |$$$$\ $$ |  $$ |  $$ |             $$ |   ^7]])
    line([[^3$$$$$$$  |$$ |  $$ |$$ $$\$$ |$$ $$\$$ |  $$ |  $$$$$\           $$ |   ^7]])
    line([[^3$$  __$$< $$ |  $$ |$$ \$$$$ |$$ \$$$$ |  $$ |  $$  __|          $$ |   ^7]])
    line([[^3$$ |  $$ |$$ |  $$ |$$ |\$$$ |$$ |\$$$ |  $$ |  $$ |             $$ |   ^7]])
    line([[^3$$ |  $$ | $$$$$$  |$$ | \$$ |$$ | \$$ |$$$$$$\ $$$$$$$$\        $$ |   ^7]])
    line([[^3\__|  \__| \______/ \__|  \__|\__|  \__|\______|\________|$$$$$$\\__|   ^7]])
    line([[^3                                                          \______|      ^7]])
    line('')
    line('^2        QQ : 3547376520              |  Copyright : RONNIE TOM (TT)^7')
    line('^2        Script : RONNIE_TD_KtwrStyles |  Animations : 41 KTWR styles^7')
    line(versionLine(outdated))
    line('^2        License : CC BY-NC-SA 4.0 - see LICENSE^7')
    line('^5--------------------------------------------------------------------^7')
    line('^5--------------------------------------------------------------------^7')
end

local function printUpdateBlock(lines)
    local out = {}
    for i = 1, #lines do
        if lines[i] and lines[i] ~= '' then
            out[#out + 1] = lines[i]
        end
    end
    if #out == 0 then
        return
    end
    line('^5--------------------------------------------------------------------^7')
    line('^5--------------------------------------------------------------------^7')
    for i = 1, #out do
        line(('^3%s^7'):format(out[i]))
    end
    line('^5--------------------------------------------------------------------^7')
    line('^5--------------------------------------------------------------------^7')
end

local function printUpdateDetails(remote, notes)
    local lines = {
        ('New version found : %s -> %s'):format(VERSION, remote),
        'Update notes :',
    }
    local bodyRows = noteLines(notes)
    if #bodyRows == 0 then
        lines[#lines + 1] = '(No detailed notes)'
    else
        for i = 1, #bodyRows do
            lines[#lines + 1] = ('  %s'):format(bodyRows[i])
        end
    end
    lines[#lines + 1] = 'Please contact the author or get the update from your download channel.'
    printUpdateBlock(lines)
end

local function finish(remote, notes)
    remote = tostring(remote or ''):gsub('^v', '')
    local outdated = remote ~= '' and isNewer(remote, VERSION)
    printBanner(outdated)
    if outdated then
        printUpdateDetails(remote, notes)
    end
end

local function httpGet(url, cb)
    PerformHttpRequest(url, function(status, body)
        cb(status, body)
    end, 'GET', '', { ['User-Agent'] = 'FiveM' })
end

local function checkTags()
    httpGet(UPDATE_API .. '/tags', function(status, body)
        if status ~= 200 or type(body) ~= 'string' then
            finish(nil, nil)
            return
        end
        local tag = body:match('"name"%s*:%s*"(v?[%d%.]+)"')
        finish(tag, nil)
    end)
end

local function checkUpdate()
    httpGet(UPDATE_API .. '/releases/latest', function(status, body)
        if status ~= 200 or type(body) ~= 'string' or body == '' then
            checkTags()
            return
        end
        local data = parseReleaseJson(body)
        local remote = data and data.tag_name
        local notes = data and data.body
        if type(notes) == 'string' then
            notes = unescapeJsonString(notes)
        end
        finish(remote, notes)
    end)
end

CreateThread(function()
    Wait(500)
    checkUpdate()
end)
