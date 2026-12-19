if not NC_GRAPPLER_ALLOWED then return end
local active = {} -- [policeNet] = { rope, target }

-- Stange kinnitus (kui eksisteerib, teistpidi modeli dimensioonidega)
function bumperPos(veh, side)
    local bone = GetEntityBoneIndexByName(veh, side == 'front' and 'bumper_f' or 'bumper_r')
    if bone ~= -1 then
        return GetWorldPositionOfEntityBone(veh, bone)
    end
    local min, max = GetModelDimensions(GetEntityModel(veh))
    return GetOffsetFromEntityInWorldCoords(veh, 0.0, side == 'front' and max.y or min.y, 0.0)
end

-- Parema sihtkoha leidmine
function findTarget(police, side)
    local origin = bumperPos(police, side)
    local fwd = GetEntityForwardVector(police)
    if side == 'rear' then fwd = -fwd end

    local best, bestDist
    for _, veh in ipairs(GetGamePool('CVehicle')) do
        if veh ~= police and DoesEntityExist(veh) then
            local pos = GetEntityCoords(veh)
            local diff = pos - origin
            local dist = #diff
            if dist < Cfg.MaxDistance and dist > 0.1 then
                local dot = (diff / dist).x * fwd.x + (diff / dist).y * fwd.y
                if dot > Cfg.MinDot and (not bestDist or dist < bestDist) then
                    best, bestDist = veh, dist
                end
            end
        end
    end
    if not best then return end

    -- Parema ja lähema stange valimine
    local f, r = bumperPos(best, 'front'), bumperPos(best, 'rear')
    local targetSide = (#(f - origin) < #(r - origin)) and 'front' or 'rear'
    return best, targetSide
end

function tryFire(side)
    local ped = PlayerPedId()
    local police = GetVehiclePedIsIn(ped, false)
    if police == 0 or GetPedInVehicleSeat(police, -1) ~= ped then return end
    if Cfg.RequireEmergencyClass and GetVehicleClass(police) ~= 18 then return end

    local policeNet = NetworkGetNetworkIdFromEntity(police)
    if active[policeNet] then return end

    local target, targetSide = findTarget(police, side)
    if not target then
        Bridge.Notify('error', 'Sõidukit pole ligidal!')
        return
    end
    NetworkRequestControlOfEntity(target)
    TriggerServerEvent('nc_grappler:attach', policeNet, NetworkGetNetworkIdFromEntity(target), side, targetSide)
end

function release()
    local police = GetVehiclePedIsIn(PlayerPedId(), false)
    if police == 0 then return end
    local net = NetworkGetNetworkIdFromEntity(police)
    if active[net] then TriggerServerEvent('nc_grappler:release', net) end
end

-- KBS
lib.addKeybind({
    name = 'grappler_front',
    description = 'Grappler: lase ees',
    defaultKey = Cfg.Keys.front,
    defaultMapper = Cfg.KeyMapper,
    onPressed = function() tryFire('front') end,
})

lib.addKeybind({
    name = 'grappler_rear',
    description = 'Grappler: lase taga',
    defaultKey = Cfg.Keys.rear,
    defaultMapper = Cfg.KeyMapper,
    onPressed = function() tryFire('rear') end,
})

lib.addKeybind({
    name = 'grappler_release',
    description = 'Grappler: vabasta tross',
    defaultKey = Cfg.Keys.release,
    defaultMapper = Cfg.KeyMapper,
    onPressed = release,
})

RegisterNetEvent('nc_grappler:sync', function(policeNet, targetNet, policeSide, targetSide)
    if not NetworkDoesNetworkIdExist(policeNet) or not NetworkDoesNetworkIdExist(targetNet) then return end
    local police, target = NetToVeh(policeNet), NetToVeh(targetNet)
    if not DoesEntityExist(police) or not DoesEntityExist(target) then return end

    local p1, p2 = bumperPos(police, policeSide), bumperPos(target, targetSide)
    local length = #(p1 - p2) + Cfg.RopeSlack

    RopeLoadTextures()
    while not RopeAreTexturesLoaded() do Wait(0) end

    local rope = AddRope(p1.x, p1.y, p1.z, 0.0, 0.0, 0.0, length, 3, length, 0.5, 0.0, false, false, false, 5.0, false, 0)
    AttachEntitiesToRope(rope, police, target,
        p1.x, p1.y, p1.z, p2.x, p2.y, p2.z, length, false, false, nil, nil)

    active[policeNet] = { rope = rope, target = target }

    CreateThread(function()
        local speed = GetEntitySpeed(target)
        while active[policeNet] do
            if NetworkHasControlOfEntity(target) then
                speed = math.max(Cfg.MinSpeed, math.min(speed, GetEntitySpeed(target)) - Cfg.Decel * 0.1)
                SetVehicleMaxSpeed(target, speed)
            end
            Wait(100)
        end
        if DoesEntityExist(target) and NetworkHasControlOfEntity(target) then
            SetVehicleMaxSpeed(target, 0.0) -- 0.0 = remove limit
        end
    end)

    if GetPedInVehicleSeat(police, -1) == PlayerPedId() then
        CreateThread(function()
            while active[policeNet] do
                if not DoesEntityExist(target)
                    or #(GetEntityCoords(police) - GetEntityCoords(target)) > Cfg.BreakDistance then
                    TriggerServerEvent('nc_grappler:release', policeNet, 'distance')
                    break
                end
                Wait(250)
            end
        end)
    end
end)

RegisterNetEvent('nc_grappler:unsync', function(policeNet)
    local data = active[policeNet]
    if not data then return end
    active[policeNet] = nil
    if DoesRopeExist(data.rope) then
        DetachRopeFromEntity(data.rope, data.target)
        DeleteRope(data.rope)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, d in pairs(active) do
        if DoesRopeExist(d.rope) then DeleteRope(d.rope) end
    end
end)
