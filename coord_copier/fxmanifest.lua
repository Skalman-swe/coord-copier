fx_version 'cerulean'




game 'gta5'

author 'Lenn_Arts'
description 'Copy all coords with ease'
version '1.0.2'

lua54 'yes'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js'
}

-- ==============================
-- DEPENDENCIES
-- ==============================
dependencies {
    'ox_lib'
}

-- ==============================
-- CLIENT / SERVER
-- ==============================
client_scripts {
    '@ox_lib/init.lua',
    'client.lua'
}

server_scripts {
    '@ox_lib/init.lua',
    'server.lua',
   
}
