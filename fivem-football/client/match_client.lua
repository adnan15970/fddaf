MatchClient = {}

local matchState = {
  state = 'IDLE',
  startTime = 0,
  duration = 0,
  stadiumName = 'Stadium'
}

local function formatTime(seconds)
  local clamped = math.max(seconds, 0)
  local minutes = math.floor(clamped / 60)
  local secs = math.floor(clamped % 60)
  return string.format('%02d:%02d', minutes, secs)
end

function MatchClient.applyState(state)
  matchState.state = state.state or matchState.state
  matchState.duration = state.durationSeconds or matchState.duration
  matchState.startTime = state.startTime or matchState.startTime
  matchState.stadiumName = state.stadiumName or matchState.stadiumName
end

function MatchClient.enterMatch(spawn)
  local ped = PlayerPedId()
  FreezeEntityPosition(ped, true)
  SetEntityCoords(ped, spawn.x, spawn.y, spawn.z)
  SetEntityHeading(ped, spawn.w)
  Wait(500)
  FreezeEntityPosition(ped, false)
end

function MatchClient.freezePlayer(state)
  FreezeEntityPosition(PlayerPedId(), state)
end

RegisterNetEvent('soccer:client:enterMatch', function(spawn)
  MatchClient.enterMatch(spawn)
end)

RegisterNetEvent('soccer:client:applyState', function(state)
  MatchClient.applyState(state)
end)

CreateThread(function()
  while true do
    Wait(500)

    if matchState.state == 'RUNNING' then
      local elapsed = (GetGameTimer() - matchState.startTime) / 1000
      local remaining = math.max(matchState.duration - elapsed, 0)
      SendNUIMessage({
        type = 'player:state',
        payload = {
          remaining = formatTime(remaining),
          stadiumName = matchState.stadiumName
        }
      })
    end
  end
end)
