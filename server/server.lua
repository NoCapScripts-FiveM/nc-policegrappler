if not NC_GRAPPLER_ALLOWED then return end
local grapples = {} -- [policeNetId] = targetNetId

RegisterNetEvent('nc_grappler:attach', function(policeNet, targetNet, policeSide, targetSide)
    local src = source
    if not Bridge.HasAccess(src) then return end
    if grapples[policeNet] then return end

    local police = NetworkGetEntityFromNetworkId(policeNet)
    local target = NetworkGetEntityFromNetworkId(targetNet)
    if not DoesEntityExist(police) or not DoesEntityExist(target) then return end

    -- kontroll igaksjuhuks: aktiveerija peab olema politsei sõidukis
    if GetVehiclePedIsIn(GetPlayerPed(src), false) ~= police then return end
    if #(GetEntityCoords(police) - GetEntityCoords(target)) > Cfg.MaxDistance + 5.0 then return end

    grapples[policeNet] = targetNet
    TriggerClientEvent('nc_grappler:sync', -1, policeNet, targetNet, policeSide, targetSide)
end)

RegisterNetEvent('nc_grappler:release', function(policeNet, reason)
    local src = source
    if not grapples[policeNet] then return end

    local police = NetworkGetEntityFromNetworkId(policeNet)
    if DoesEntityExist(police)
        and GetVehiclePedIsIn(GetPlayerPed(src), false) ~= police
        and not Bridge.HasAccess(src) then return end

    grapples[policeNet] = nil
    TriggerClientEvent('nc_grappler:unsync', -1, policeNet)

    if reason == 'distance' then
        Bridge.Notify(src, 'error', 'Sõidukit pole ligidal!')
    else
        Bridge.Notify(src, 'inform', 'Tross vabastatud')
    end
end)
