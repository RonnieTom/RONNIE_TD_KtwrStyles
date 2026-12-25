fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'RONNIE TOM (TT)'
description 'RONNIE_TD_KtwrStyles · KTWR weapon animation styles (player-selectable, ox_lib menu)'
version '1.0.1'

dependencies { 'ox_lib' }

files {
    'data/clip_sets.xml'
}

data_file 'CLIP_SETS_FILE' 'data/clip_sets.xml'

shared_scripts {
    '@ox_lib/init.lua',
    'config/init.lua',
    'config/weapons/pistol.lua',
    'config/weapons/rifle.lua',
    'config/animations/pistol_move.lua',
    'config/animations/rifle_move.lua',
    'config/animations/pistol_stealth.lua',
    'config/animations/rifle_stealth.lua',
    'config/animations/cover.lua',
}

client_scripts {
    'client/modules/notify.lua',
    'client/modules/menu.lua',
    'client/modules/inventory.lua',
    'client/main.lua',
}

server_scripts {
    'server/banner.lua',
    'server/main.lua',
}
