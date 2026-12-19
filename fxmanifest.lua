fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Nopixel 4.0'
description 'NC Police Grappler (mitme frameworki Bridge)'
version '2.0.0'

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
