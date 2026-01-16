local organizerVisible = false
local playerVisible = false

local function sendUIMessage(typeName, payload)
  SendNUIMessage({ type = typeName, payload = payload })
end

local function toggleOrganizer(show)
  organizerVisible = show
  SetNuiFocus(show, show)
  SendNUIMessage({ type = 'organizer:visible', visible = show })
end

local function togglePlayer(show)
  playerVisible = show
  SendNUIMessage({ type = 'player:visible', visible = show })
end

RegisterNUICallback('organizer/close', function(_, cb)
  toggleOrganizer(false)
  cb('ok')
end)

RegisterNUICallback('organizer/createMatch', function(data, cb)
  TriggerServerEvent('soccer:server:createMatch', data)
  cb('ok')
end)

RegisterNUICallback('organizer/startReady', function(_, cb)
  TriggerServerEvent('soccer:server:startReadyCheck')
  cb('ok')
end)

RegisterNUICallback('organizer/startMatch', function(_, cb)
  TriggerServerEvent('soccer:server:startMatch')
  cb('ok')
end)

RegisterNUICallback('organizer/pauseMatch', function(_, cb)
  TriggerServerEvent('soccer:server:pauseMatch')
  cb('ok')
end)

RegisterNUICallback('organizer/resumeMatch', function(_, cb)
  TriggerServerEvent('soccer:server:resumeMatch')
  cb('ok')
end)

RegisterNUICallback('organizer/resetBall', function(_, cb)
  TriggerServerEvent('soccer:server:resetBall')
  cb('ok')
end)

RegisterNUICallback('organizer/endMatch', function(_, cb)
  TriggerServerEvent('soccer:server:endMatch')
  cb('ok')
end)

RegisterNUICallback('organizer/shuffleTeams', function(_, cb)
  TriggerServerEvent('soccer:server:shuffleTeams')
  cb('ok')
end)

RegisterNUICallback('organizer/swapTeams', function(_, cb)
  TriggerServerEvent('soccer:server:swapTeams')
  cb('ok')
end)

RegisterNUICallback('player/ready', function(_, cb)
  TriggerServerEvent('soccer:server:playerReady')
  cb('ok')
end)

RegisterNUICallback('player/updateSelection', function(data, cb)
  TriggerServerEvent('soccer:server:updateSelection', data)
  cb('ok')
end)

RegisterNUICallback('player/leave', function(_, cb)
  TriggerServerEvent('soccer:server:leaveMatch')
  cb('ok')
end)

RegisterNUICallback('player/requestSub', function(_, cb)
  TriggerServerEvent('soccer:server:requestSub')
  cb('ok')
end)

RegisterNUICallback('player/close', function(_, cb)
  togglePlayer(false)
  cb('ok')
end)

RegisterCommand(Config.UI.organizerCommand, function()
  TriggerServerEvent('soccer:server:openOrganizer')
end, false)

RegisterCommand(Config.UI.playerJoinCommand, function(_, args)
  local matchId = tonumber(args[1])
  TriggerServerEvent('soccer:server:joinMatch', matchId)
end, false)

RegisterCommand(Config.UI.playerLeaveCommand, function()
  TriggerServerEvent('soccer:server:leaveMatch')
end, false)

RegisterCommand('soccer_toggle_hud', function()
  togglePlayer(not playerVisible)
end, false)

RegisterKeyMapping('soccer_toggle_hud', 'Toggle Soccer HUD', 'keyboard', Config.UI.playerHudKey)

RegisterNetEvent('soccer:client:openOrganizer', function(data)
  toggleOrganizer(true)
  SendNUIMessage({ type = 'organizer:players', players = data.players, stadiums = data.stadiums })
  SendNUIMessage({ type = 'organizer:state', payload = data.state })
end)

RegisterNetEvent('soccer:client:matchState', function(state)
  SendNUIMessage({ type = 'organizer:state', payload = state })
  SendNUIMessage({ type = 'player:state', payload = state })
end)

RegisterNetEvent('soccer:client:playerState', function(state)
  SendNUIMessage({ type = 'player:state', payload = state })
end)

RegisterNetEvent('soccer:client:openPlayer', function(state)
  togglePlayer(true)
  SendNUIMessage({ type = 'player:state', payload = state })
end)

RegisterNetEvent('soccer:client:closeOrganizer', function()
  toggleOrganizer(false)
end)

RegisterNetEvent('soccer:client:closePlayer', function()
  togglePlayer(false)
end)

RegisterNetEvent('soccer:client:toast', function(message, tone)
  SendNUIMessage({ type = 'toast', message = message, tone = tone })
end)
