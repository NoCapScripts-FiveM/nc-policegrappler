if not NC_GRAPPLER_ALLOWED then return end

Bridge = {}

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

function Bridge.Notify(ntype, text)
    local fw = detectFramework()

    if Cfg.Notify == 'ox' or fw == 'qbx' or fw == 'standalone' then
        lib.notify({ type = ntype, description = text })
    elseif fw == 'nc' then
        TriggerEvent('NC.UI.ShowNotification', ntype, text)
    elseif fw == 'esx' then
        TriggerEvent('esx:showNotification', text, ntype == 'inform' and 'info' or ntype)
    elseif fw == 'qb' then
        TriggerEvent('QBCore:Notify', text, ntype == 'inform' and 'primary' or ntype)
    end
end

RegisterNetEvent('nc_grappler:notify', function(ntype, text)
    Bridge.Notify(ntype, text)
end)
