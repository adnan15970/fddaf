fx_version 'cerulean'

game 'gta5'

name 'fivem-soccer-event'
author 'OpenAI ChatGPT'
description 'vRP Soccer Event with organizer + player NUI'
version '2.0.0'

ui_page 'html/index.html'

files {
  'html/index.html',
  'html/organizer/index.html',
  'html/organizer/style.css',
  'html/organizer/app.js',
  'html/player/index.html',
  'html/player/style.css',
  'html/player/app.js',
  'html/shared/store.js',
  'html/shared/toast.js'
}

shared_scripts {
  'config.lua',
  'shared/utils.lua'
}

server_scripts {
  '@vrp/lib/utils.lua',
  'server/vrp_bridge.lua',
  'server/score_manager.lua',
  'server/match_manager.lua',
  'server/main.lua'
}

client_scripts {
  '@vrp/lib/utils.lua',
  'client/ball_client.lua',
  'client/zones_client.lua',
  'client/match_client.lua',
  'client/main.lua'
}
