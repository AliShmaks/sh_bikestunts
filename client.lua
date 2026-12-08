local allowedBikes = {}
local allowedAnimations = {}

local animationBusy = {}
local dictionaryUsers = {}

local lastStuntTime = 0

-- Build whitelists immediately
for _, model in ipairs(Config.Bikes) do
    allowedBikes[GetHashKey(model)] = true
end

for _, anim in ipairs(Config.Animations) do
    allowedAnimations[anim] = true
end

local function isAllowedBike(vehicle)
    return vehicle ~= 0
        and DoesEntityExist(vehicle)
        and allowedBikes[GetEntityModel(vehicle)] == true
end

local function hasRequiredSpeed(vehicle)
    local speed = GetEntitySpeed(vehicle)

    if Config.KMH then
        return speed * 3.6 >= Config.KMHspeed
    end

    return speed * 2.236936 >= Config.MPHspeed
end

-- Acquire the animation dictionary
local function acquireAnimDict(dict)
    dictionaryUsers[dict] = (dictionaryUsers[dict] or 0) + 1

    RequestAnimDict(dict)

    local timeout = GetGameTimer() + Config.AnimLoadTimeout

    while not HasAnimDictLoaded(dict) do
        if GetGameTimer() >= timeout then
            dictionaryUsers[dict] = dictionaryUsers[dict] - 1

            if dictionaryUsers[dict] <= 0 then
                dictionaryUsers[dict] = nil
                RemoveAnimDict(dict)
            end

            return false
        end

        Wait(10)
    end

    return true
end

-- Release only when no active animation is using the dictionary
local function releaseAnimDict(dict)
    local users = dictionaryUsers[dict]

    if not users then
        return
    end

    users = users - 1

    if users <= 0 then
        dictionaryUsers[dict] = nil
        RemoveAnimDict(dict)
    else
        dictionaryUsers[dict] = users
    end
end

local function stopStuntOnPlayer(serverId)
    animationBusy[serverId] = nil

    local player = GetPlayerFromServerId(serverId)
    if player == -1 then
        return
    end

    local ped = GetPlayerPed(player)
    if ped == 0 or not DoesEntityExist(ped) then
        return
    end

    local dict = Config.AnimationDictionary

    for _, anim in ipairs(Config.Animations) do
        if IsEntityPlayingAnim(ped, dict, anim, 3) then
            StopAnimTask(ped, dict, anim, 2.0)
        end
    end
end

local function playStuntOnPlayer(serverId, anim)
    if animationBusy[serverId] then
        return
    end

    if not allowedAnimations[anim] then
        return
    end

    -- Don't wait for players outside streaming range
    local player = GetPlayerFromServerId(serverId)

    if player == -1 then
        return
    end

    local ped = GetPlayerPed(player)

    if ped == 0 or not DoesEntityExist(ped) then
        return
    end

    if IsEntityDead(ped) or not IsPedInAnyVehicle(ped, false) then
        return
    end

    local vehicle = GetVehiclePedIsIn(ped, false)

    if GetPedInVehicleSeat(vehicle, -1) ~= ped then
        return
    end

    if not isAllowedBike(vehicle) then
        return
    end

    local dict = Config.AnimationDictionary

    if not acquireAnimDict(dict) then
        return
    end

    -- Recheck after loading the dictionary
    if not DoesEntityExist(ped)
        or IsEntityDead(ped)
        or not IsPedInAnyVehicle(ped, false)
        or GetVehiclePedIsIn(ped, false) ~= vehicle
        or GetPedInVehicleSeat(vehicle, -1) ~= ped
        or not isAllowedBike(vehicle) then

        releaseAnimDict(dict)
        return
    end

    animationBusy[serverId] = true

    TaskPlayAnim(
        ped,
        dict,
        anim,
        8.0,
        -8.0,
        -1,
        0,
        0.0,
        false,
        false,
        false
    )

    CreateThread(function()
        local started = false
        local startTimeout = GetGameTimer() + Config.AnimStartTimeout

        -- Give GTA time to register the animation
        while DoesEntityExist(ped) and animationBusy[serverId] and GetGameTimer() < startTimeout do
            if IsEntityPlayingAnim(ped, dict, anim, 3) then
                started = true
                break
            end

            Wait(25)
        end

        if started then
            while DoesEntityExist(ped)
                and animationBusy[serverId]
                and IsEntityPlayingAnim(ped, dict, anim, 3) do

                Wait(Config.AnimationCheckInterval)
            end
        end

        animationBusy[serverId] = nil
        releaseAnimDict(dict)
    end)
end

RegisterNetEvent('sh_bikestunts:client:playStunt', function(serverId, anim)
    if type(serverId) ~= 'number'
        or type(anim) ~= 'string'
        or not allowedAnimations[anim] then
        return
    end

    playStuntOnPlayer(serverId, anim)
end)

RegisterNetEvent('sh_bikestunts:client:stopStunt', function(serverId)
    if type(serverId) ~= 'number' then
        return
    end

    stopStuntOnPlayer(serverId)
end)

RegisterCommand(Config.Command, function()
    local ped = PlayerPedId()

    if IsEntityDead(ped) then
        return
    end

    if not IsPedInAnyVehicle(ped, false) then
        return
    end

    local vehicle = GetVehiclePedIsIn(ped, false)

    -- Driver only
    if GetPedInVehicleSeat(vehicle, -1) ~= ped then
        return
    end

    if not isAllowedBike(vehicle) then
        return
    end

    if not hasRequiredSpeed(vehicle) then
        return
    end

    local now = GetGameTimer()

    if lastStuntTime ~= 0
        and now - lastStuntTime < Config.Cooldown then
        return
    end

    local animations = Config.Animations

    if not animations or #animations == 0 then
        return
    end

    local serverId = GetPlayerServerId(PlayerId())

    if animationBusy[serverId] then
        return
    end

    local anim = animations[math.random(1, #animations)]

    lastStuntTime = now

    TriggerServerEvent(
        'sh_bikestunts:server:requestStunt',
        anim
    )
end, false)

RegisterCommand(Config.CancelCommand, function()
    local serverId = GetPlayerServerId(PlayerId())

    if not animationBusy[serverId] then
        return
    end

    stopStuntOnPlayer(serverId)
    TriggerServerEvent('sh_bikestunts:server:cancelStunt')
end, false)

RegisterKeyMapping(
    Config.Command,
    'Perform a motorcycle stunt',
    'keyboard',
    Config.DefaultKey
)

RegisterKeyMapping(
    Config.CancelCommand,
    'Cancel motorcycle stunt',
    'keyboard',
    Config.CancelKey
)
