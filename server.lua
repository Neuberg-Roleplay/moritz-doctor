local ESX = exports['es_extended']:getSharedObject()

local function isMedicJob(jobName)
    if not jobName then return false end
    for _, j in ipairs(Config.MedicJobs) do
        if jobName == j then
            return true
        end
    end
    return false
end

local function countOnlineMedics()
    local count = 0

    -- ESX Legacy / Newer variants
    if ESX.GetExtendedPlayers then
        local xPlayers = ESX.GetExtendedPlayers()
        for _, xPlayer in pairs(xPlayers) do
            local job = xPlayer.getJob and xPlayer.getJob()
            if job and isMedicJob(job.name) then
                count += 1
            end
        end
        return count
    end

    -- Fallback
    local players = ESX.GetPlayers()
    for _, src in ipairs(players) do
        local xPlayer = ESX.GetPlayerFromId(src)
        if xPlayer then
            local job = xPlayer.getJob and xPlayer.getJob()
            if job and isMedicJob(job.name) then
                count += 1
            end
        end
    end

    return count
end

local function discordLog(src)
    if not Config.DiscordWebhook or Config.DiscordWebhook == '' then return end

    local name = GetPlayerName(src) or 'unknown'
    local ids = GetPlayerIdentifiers(src)
    local license = 'n/a'
    for _, id in ipairs(ids) do
        if id:find('license:') == 1 then
            license = id
            break
        end
    end

    local timeStr = os.date('%Y-%m-%d %H:%M:%S')

    local embed = {
        {
            title = 'Doctor Behandlung',
            description = ('**Player:** %s\n**ID:** %s\n**License:** %s\n**Preis:** %s %s\n**Zeit:** %s')
                :format(name, tostring(src), license, tostring(Config.Price), Config.MoneyItem, timeStr),
            color = 65280
        }
    }

    local payload = {
        username = Config.DiscordName or 'moritz-doctor',
        avatar_url = Config.DiscordAvatar or nil,
        embeds = embed
    }

    PerformHttpRequest(Config.DiscordWebhook, function() end, 'POST', json.encode(payload), { ['Content-Type'] = 'application/json' })
end

lib.callback.register('moritz-doctor:canUseDoctor', function(source)
    return countOnlineMedics() <= 0
end)

lib.callback.register('moritz-doctor:payAndLog', function(source)
    -- Wenn doch medics online, abbrechen
    if countOnlineMedics() > 0 then
        return 'MEDICS_ONLINE'
    end

    -- Geld check (ox_inventory item)
    local moneyItem = Config.MoneyItem or 'money'
    local price = tonumber(Config.Price) or 2000

    local have = exports.ox_inventory:Search(source, 'count', moneyItem) or 0
    if have < price then
        return 'TOO_POOR'
    end

    local removed = exports.ox_inventory:RemoveItem(source, moneyItem, price)
    if not removed then
        -- falls RemoveItem fehlschlägt: behandeln wir NICHT
        return 'TOO_POOR'
    end

    discordLog(source)
    return 'OK'
end)
