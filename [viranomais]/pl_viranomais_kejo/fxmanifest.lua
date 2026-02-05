fx_version 'cerulean'
game 'gta5'

description 'PL Viranomais KEJO (core)'
author 'Roger'

ui_page 'html/index.html'

shared_scripts {
    'shared/*.lua'
}

server_scripts {
    'server/utils.lua',
    'server/*.lua'
}

client_scripts {
    'client/*.lua'
}

files {
    'html/index.html',
    'html/styles.css',
    'html/app.js'
}
