local allowedBikes = {}
local allowedAnimations = {}

local lastRequest = {}
local lastAttempt = {}

-- Build whitelists immediately
for _, model in ipairs(Config.Bikes) do
    allowedBikes[GetHashKey(model)] = true
end

for _, anim in ipairs(Config.Animations) do
    allowedAnimations[anim] = true
end

local function hasRequiredSpeed(vehicle)
    local speed = GetEntitySpeed(vehicle)

    if Config.KMH then
        return speed * 3.6 >= Config.KMHspeed
    end

    return speed * 2.236936 >= Config.MPHspeed
end

local function isValidStuntRequest(src, anim)
    if type(anim) ~= 'string' or not allowedAnimations[anim] then
        return false
    end

    local ped = GetPlayerPed(src)

    if ped == 0 or not DoesEntityExist(ped) then
        return false
    end

    if GetEntityHealth(ped) <= 0 then
        return false
    end

    local vehicle = GetVehiclePedIsIn(ped, false)

    if vehicle == 0 or not DoesEntityExist(vehicle) then
        return false
    end

    if GetPedInVehicleSeat(vehicle, -1) ~= ped then
        return false
    end

    if not allowedBikes[GetEntityModel(vehicle)] then
        return false
    end

    if not hasRequiredSpeed(vehicle) then
        return false
    end

    return true, ped
end

local function broadcastToNearbyPlayers(src, ped, eventName, ...)
    local sourceCoords = GetEntityCoords(ped)
    local sourceBucket = GetPlayerRoutingBucket(src)

    for _, playerId in ipairs(GetPlayers()) do
        local target = tonumber(playerId)

        if target and GetPlayerRoutingBucket(target) == sourceBucket then
            local targetPed = GetPlayerPed(target)

            if targetPed ~= 0 and DoesEntityExist(targetPed) then
                local targetCoords = GetEntityCoords(targetPed)

                if #(sourceCoords - targetCoords) <= Config.SyncDistance then
                    TriggerClientEvent(eventName, target, ...)
                end
            end
        end
    end
end

RegisterNetEvent('sh_bikestunts:server:requestStunt', function(anim)
    local src = source
    local now = GetGameTimer()

    -- Basic request spam protection
    if lastAttempt[src] and now - lastAttempt[src] < 250 then
        return
    end

    lastAttempt[src] = now

    -- Server-side cooldown
    if lastRequest[src] and now - lastRequest[src] < Config.Cooldown then
        return
    end

    local valid, ped = isValidStuntRequest(src, anim)

    if not valid then
        return
    end

    lastRequest[src] = now

    broadcastToNearbyPlayers(
        src,
        ped,
        'sh_bikestunts:client:playStunt',
        src,
        anim
    )
end)

RegisterNetEvent('sh_bikestunts:server:cancelStunt', function()
    local src = source
    local ped = GetPlayerPed(src)

    if ped == 0 or not DoesEntityExist(ped) then
        return
    end

    broadcastToNearbyPlayers(
        src,
        ped,
        'sh_bikestunts:client:stopStunt',
        src
    )
end)

AddEventHandler('playerDropped', function()
    lastRequest[source] = nil
    lastAttempt[source] = nil
end)
