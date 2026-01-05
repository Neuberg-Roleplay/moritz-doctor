local ESX = exports['es_extended']:getSharedObject()

local doctorPeds = {}

local function loadModel(model)
    local hash = joaat(model)
    if not HasModelLoaded(hash) then
        RequestModel(hash)
        while not HasModelLoaded(hash) do
            Wait(10)
        end
    end
    return hash
end

local function tryHealVisnAre()
    -- visn_are läuft? dann resetten wir deren HealthBuffer/State
    if GetResourceState('visn_are') ~= 'started' then
        return false
    end

    -- 1) offizielles Event aus der API
    pcall(function()
        TriggerEvent('visn_are:resetHealthBuffer')
    end)

    -- 2) zusätzlich: über SharedFunctions (falls bei dir verfügbar)
    local ok = false
    pcall(function()
        local shared = exports['visn_are']:GetSharedFunctions()
        if shared then
            if type(shared.SetUnconsciousState) == 'function' then
                shared.SetUnconsciousState(false)
                ok = true
            end
            if type(shared.ResetHealthBuffer) == 'function' then
                shared.ResetHealthBuffer()
                ok = true
            end
        end
    end)

    return ok
end

local function fullHealPlayer()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)

    -- Wenn tot: sauber resurrecten
    if IsEntityDead(ped) or GetEntityHealth(ped) <= 0 then
        NetworkResurrectLocalPlayer(coords.x, coords.y, coords.z, heading, true, false)
        Wait(150)
        ped = PlayerPedId()
    end

    -- Voll heilen (GTA-Health)
    local maxHealth = GetEntityMaxHealth(ped)
    SetEntityHealth(ped, maxHealth)

    -- “Wunden” visuell weg
    ClearPedBloodDamage(ped)
    ResetPedVisibleDamage(ped)
    ClearPedLastWeaponDamage(ped)

    -- visn_are Injury/HealthBuffer reset
    tryHealVisnAre()

    -- kleine Safety-Wartezeit
    Wait(100)

    -- nochmal HP setzen (manche Systeme überschreiben kurz danach)
    ped = PlayerPedId()
    SetEntityHealth(ped, GetEntityMaxHealth(ped))
end

local function spawnDoctorAt(pos)
    local modelHash = loadModel(Config.PedModel)

    local x, y, z, h = pos.x, pos.y, pos.z, pos.w
    local ped = CreatePed(4, modelHash, x, y, z - 1.0, h, false, true)

    SetEntityAsMissionEntity(ped, true, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetEntityInvincible(ped, true)
    FreezeEntityPosition(ped, true)

    if Config.PedScenario and Config.PedScenario ~= '' then
        TaskStartScenarioInPlace(ped, Config.PedScenario, 0, true)
    end

    doctorPeds[#doctorPeds + 1] = ped

    exports.ox_target:addLocalEntity(ped, {
        {
            name = 'moritz_doctor_treat',
            label = Config.Text.targetLabel,
            icon = 'fa-solid fa-user-doctor',
            distance = 2.0,
            canInteract = function()
                -- nur wenn keine medics online sind
                local ok = lib.callback.await('moritz-doctor:canUseDoctor', false)
                return ok
            end,
            onSelect = function()
                local result = lib.callback.await('moritz-doctor:payAndLog', false)

                if result == 'MEDICS_ONLINE' then
                    TriggerEvent('esx:showNotification', Config.Text.medicsOnline)
                    return
                elseif result == 'TOO_POOR' then
                    TriggerEvent('esx:showNotification', Config.Text.tooPoor)
                    return
                elseif result == 'OK' then
                    TriggerEvent('esx:showNotification', Config.Text.okay)
                    Wait(600)
                    fullHealPlayer()
                    return
                else
                    TriggerEvent('esx:showNotification', 'Irgendwas ging schief.')
                end
            end
        }
    })
end

CreateThread(function()
    Wait(1000)
    for _, pos in ipairs(Config.Doctors) do
        spawnDoctorAt(pos)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end

    for _, ped in ipairs(doctorPeds) do
        if DoesEntityExist(ped) then
            DeleteEntity(ped)
        end
    end
end)
