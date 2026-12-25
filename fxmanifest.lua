fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Ronnie TD'
description 'RONNIE_TD_KtwrStyles · KTWR 武器动作风格（玩家自选 · ox_lib 菜单）'
version '1.1.0'

dependencies { 'ox_lib' }
-- soft: ox_inventory（设置菜单读背包武器；无则仍可用默认姿势）

files {
    'data/clip_sets.xml'
}

data_file 'CLIP_SETS_FILE' 'data/clip_sets.xml'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

client_scripts {
    'client.lua'
}

server_scripts {
    'server.lua'
}
