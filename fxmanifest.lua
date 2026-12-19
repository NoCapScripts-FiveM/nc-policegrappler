fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'NoCapScripts'
description 'NC Police Grappler for vehicles.'
version '0.1.0'

dependency 'ox_lib'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

client_scripts {
    'bridge/client.lua',
    'client/client.lua'
}

server_scripts {
    'bridge/server.lua',
    'server/server.lua'
}
