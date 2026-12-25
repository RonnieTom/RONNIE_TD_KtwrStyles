fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Ronnie TD'
description 'RONNIE_TD_KtwrStyles · KTWR 武器动作风格（玩家自选 · ox_lib 菜单）'
version '1.2.0'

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
    'server/main.lua',
}
