if not NC_GRAPPLER_ALLOWED then return end

Bridge = {}

local fw, core

function detectFramework()
    if Cfg.Framework and Cfg.Framework ~= 'auto' then return Cfg.Framework end

    local order = {
        { 'nc',  'nc-base' },
        { 'qbx', 'qbx_core' },
        { 'qb',  'qb-core' },
        { 'esx', 'es_extended' },
    }
    for _, f in ipairs(order) do
        local state = GetResourceState(f[2])
        if state == 'started' or state == 'starting' then return f[1] end
    end
    return 'standalone'
end

local getters = {
    nc  = function() return exports['nc-base']:getSharedObject() end,
    esx = function() return exports['es_extended']:getSharedObject() end,
    qb  = function() return exports['qb-core']:GetCoreObject() end,
}

function init()
    if fw then return end
    fw = detectFramework()
    local getter = getters[fw]
    if getter then
        local ok, obj = pcall(getter)
        core = ok and obj or nil
        if not core then
            print(('^1[nc_grappler]^7 Frameworki "%s" ei saanud laadida, kasutan standalone režiimi'):format(fw))
            fw = 'standalone'
        end
    end
    print(('^2[nc_grappler]^7 Framework: %s'):format(fw))
end

function Bridge.GetFramework()
    init()
    return fw
end

-- Tagastab mängija töö nime (või nil)
function Bridge.GetJob(src)
    init()
    local player

    if fw == 'nc' or fw == 'esx' then
        player = core.GetPlayerFromId(src)
        return player and player.job and player.job.name
    elseif fw == 'qb' then
        player = core.Functions.GetPlayer(src)
        return player and player.PlayerData and player.PlayerData.job and player.PlayerData.job.name
    elseif fw == 'qbx' then
        player = exports.qbx_core:GetPlayer(src)
        return player and player.PlayerData and player.PlayerData.job and player.PlayerData.job.name
    end
    return nil
end

function Bridge.HasAccess(src)
    local job = Bridge.GetJob(src)
    if job and Cfg.Jobs[job] == true then return true end
    if Cfg.AcePermission and IsPlayerAceAllowed(src, Cfg.AcePermission) then return true end
    return false
end

function Bridge.Notify(src, ntype, text)
    TriggerClientEvent('nc_grappler:notify', src, ntype, text)
end
