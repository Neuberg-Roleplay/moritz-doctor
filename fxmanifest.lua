fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'moritz-doctor'
author 'Moritz & Zen'
description 'NPC Arzt wenn keine Medics online sind (ESX + ox_target + ox_inventory)'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
}

client_scripts {
    'client.lua',
}

server_scripts {
    'server.lua',
}

dependencies {
    'ox_lib',
    'ox_target',
    'ox_inventory',
    'es_extended'
}
