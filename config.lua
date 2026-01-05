Config = {}

-- Welche Jobs zählen als "Krankenhaus/Medic online"
Config.MedicJobs = {
    'ambulance',
    'krankenhaus',
}

-- Preis + welches Item aus ox_inventory abgezogen wird
Config.Price = 2000
Config.MoneyItem = 'money'

-- Ärzte (du kannst mehrere setzen)
-- vec4(x, y, z, heading)
Config.Doctors = {
    vec4(-719.0593, 314.2878, 84.3478, 222.8253), --eclipse medical v2
    vec4(-677.5126, 327.3496, 83.0832, 191.9815), --eclipse medical v2

}

-- Ped Settings
Config.PedModel = 's_m_m_doctor_01'
Config.PedScenario = 'WORLD_HUMAN_CLIPBOARD'

-- Texte
Config.Text = {
    targetLabel = 'Behandeln lassen',
    tooPoor = 'Du bist leider zu arm, ich kann dich nicht behandeln.',
    okay = 'Jagut, ich denke da kann ich etwas machen..',
    medicsOnline = 'Es sind Sanitäter im Dienst, ich bin gerade nicht nötig.',
}

-- Discord Logging
Config.DiscordWebhook = 'https://discord.com/api/webhooks/1457474551108862025/SYZDHleiRcAodrrPZztSdW_CHbU2oacPdTz-j6K07yV68SUzcdllCTm9BU1b17KWueQN' -- hier deinen webhook rein
Config.DiscordName = 'moritz-doctor'
Config.DiscordAvatar = '' -- optional
