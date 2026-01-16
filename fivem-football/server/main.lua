local actionCooldown = {}

local function rateLimit(source, key, cooldownMs)
  local now = GetGameTimer()
  actionCooldown[source] = actionCooldown[source] or {}
  if actionCooldown[source][key] and now - actionCooldown[source][key] < cooldownMs then
    return false
  end
  actionCooldown[source][key] = now
  return true
end

local function isOrganizer(source)
  return SoccerBridge.hasPermission(source, Config.Permissions.organizer)
    or SoccerBridge.hasPermission(source, Config.Permissions.admin)
end

local function getPlayersPayload()
  local players = {}
  for userId, _ in pairs(SoccerBridge.getUsers() or {}) do
    local src = SoccerBridge.getUserSource(userId)
    if src then
      table.insert(players, {
        userId = userId,
        name = GetPlayerName(src)
      })
    end
  end
  return players
end

local function getMatchPlayers(match)
  local sources = {}
  for _, team in pairs(match.teams) do
    for _, userId in ipairs(team.players) do
      local src = SoccerBridge.getUserSource(userId)
      if src then
        table.insert(sources, src)
      end
    end
  end
  return sources
end

local function broadcastMatch(match)
  local state = MatchManager.toStatePayload(match)
  for _, src in ipairs(getMatchPlayers(match)) do
    TriggerClientEvent('soccer:client:matchState', src, state)
  end
end

RegisterServerEvent('soccer:server:openOrganizer', function()
  local source = source
  if not isOrganizer(source) then
    TriggerClientEvent('soccer:client:toast', source, 'No permission', 'danger')
    return
  end

  TriggerClientEvent('soccer:client:openOrganizer', source, {
    players = getPlayersPayload(),
    stadiums = Config.Stadiums,
    state = {
      state = MatchManager.states.IDLE,
      stadiumName = '—',
      score = { A = 0, B = 0 },
      timeline = {},
      ready = {}
    }
  })
end)

RegisterServerEvent('soccer:server:createMatch', function(payload)
  local source = source
  if not isOrganizer(source) then
    TriggerClientEvent('soccer:client:toast', source, 'No permission', 'danger')
    return
  end

  if not rateLimit(source, 'create', 1500) then
    return
  end

  local organizerId = SoccerBridge.getUserId(source)
  if not organizerId then
    return
  end

  local match, err = MatchManager.createMatch(organizerId, payload)
  if not match then
    TriggerClientEvent('soccer:client:toast', source, err or 'Failed to create match', 'danger')
    return
  end

  MatchManager.addPlayers(match, payload.selectedPlayers or {})
  broadcastMatch(match)
  TriggerClientEvent('soccer:client:toast', source, 'Match created', 'success')

  local stadium = MatchManager.getStadium(match)
  for _, src in ipairs(getMatchPlayers(match)) do
    TriggerClientEvent('soccer:client:openPlayer', src, {
      state = match.state,
      stadiumName = match.stadiumName,
      score = match.score.score,
      screen = 'pre',
      summary = ('%s - Ready check pending'):format(match.stadiumName)
    })
    TriggerClientEvent('soccer:client:setZones', src, {
      goalA = stadium.goalA,
      goalB = stadium.goalB,
      fieldBoundary = stadium.fieldBoundary
    })
  end
end)

RegisterServerEvent('soccer:server:joinMatch', function(matchId)
  local source = source
  local userId = SoccerBridge.getUserId(source)
  if not userId then
    return
  end

  local match = MatchManager.getMatch(matchId)
  if not match then
    TriggerClientEvent('soccer:client:toast', source, 'Match not found', 'danger')
    return
  end

  if MatchManager.findMatchByPlayer(userId) then
    TriggerClientEvent('soccer:client:toast', source, 'Already in a match', 'danger')
    return
  end

  MatchManager.addPlayers(match, { userId })
  SetPlayerRoutingBucket(source, match.routingBucketId)
  broadcastMatch(match)

  TriggerClientEvent('soccer:client:openPlayer', source, {
    state = match.state,
    stadiumName = match.stadiumName,
    score = match.score.score,
    screen = 'pre',
    summary = ('%s - Joined match'):format(match.stadiumName)
  })
end)

RegisterServerEvent('soccer:server:startReadyCheck', function()
  local source = source
  if not isOrganizer(source) then
    return
  end

  local userId = SoccerBridge.getUserId(source)
  local match = MatchManager.findMatchByPlayer(userId)
  if not match then
    return
  end

  MatchManager.setState(match, MatchManager.states.READY_CHECK)
  match.readyExpiresAt = os.time() + Config.Defaults.readyTimeoutSeconds
  broadcastMatch(match)
end)

RegisterServerEvent('soccer:server:playerReady', function()
  local source = source
  local userId = SoccerBridge.getUserId(source)
  if not userId then
    return
  end

  local match = MatchManager.findMatchByPlayer(userId)
  if not match then
    return
  end

  MatchManager.setReady(match, userId, true)
  broadcastMatch(match)
end)

RegisterServerEvent('soccer:server:updateSelection', function(payload)
  local source = source
  local userId = SoccerBridge.getUserId(source)
  if not userId then
    return
  end

  local match = MatchManager.findMatchByPlayer(userId)
  if not match then
    return
  end

  match.selections[userId] = match.selections[userId] or {}
  for key, value in pairs(payload or {}) do
    match.selections[userId][key] = value
  end
end)

RegisterServerEvent('soccer:server:startMatch', function()
  local source = source
  if not isOrganizer(source) then
    return
  end

  local organizerId = SoccerBridge.getUserId(source)
  local match = MatchManager.findMatchByPlayer(organizerId)
  if not match then
    return
  end

  MatchManager.setState(match, MatchManager.states.RUNNING)
  match.startTime = GetGameTimer()

  local stadium = MatchManager.getStadium(match)
  local teamSpawns = {
    A = stadium.teamA.spawns,
    B = stadium.teamB.spawns
  }

  for teamKey, team in pairs(match.teams) do
    for index, userId in ipairs(team.players) do
      local src = SoccerBridge.getUserSource(userId)
      if src then
        local spawn = teamSpawns[teamKey][((index - 1) % #teamSpawns[teamKey]) + 1]
        TriggerClientEvent('soccer:client:enterMatch', src, spawn)
      end
    end
  end

  for _, src in ipairs(getMatchPlayers(match)) do
    SetPlayerRoutingBucket(src, match.routingBucketId)
    TriggerClientEvent('soccer:client:setRunning', src, true)
    TriggerClientEvent('soccer:client:spawnBall', src, stadium.ballSpawn)
    TriggerClientEvent('soccer:client:applyState', src, {
      state = match.state,
      durationSeconds = match.settings.durationMinutes * 60,
      startTime = match.startTime,
      stadiumName = match.stadiumName
    })
  end

  broadcastMatch(match)
end)

RegisterServerEvent('soccer:server:pauseMatch', function()
  local source = source
  if not isOrganizer(source) then
    return
  end
  local organizerId = SoccerBridge.getUserId(source)
  local match = MatchManager.findMatchByPlayer(organizerId)
  if not match then
    return
  end

  MatchManager.setState(match, MatchManager.states.PAUSED)
  for _, src in ipairs(getMatchPlayers(match)) do
    TriggerClientEvent('soccer:client:setRunning', src, false)
  end
  broadcastMatch(match)
end)

RegisterServerEvent('soccer:server:resumeMatch', function()
  local source = source
  if not isOrganizer(source) then
    return
  end
  local organizerId = SoccerBridge.getUserId(source)
  local match = MatchManager.findMatchByPlayer(organizerId)
  if not match then
    return
  end

  MatchManager.setState(match, MatchManager.states.RUNNING)
  for _, src in ipairs(getMatchPlayers(match)) do
    TriggerClientEvent('soccer:client:setRunning', src, true)
  end
  broadcastMatch(match)
end)

RegisterServerEvent('soccer:server:goalScored', function(team)
  local source = source
  local userId = SoccerBridge.getUserId(source)
  if not userId then
    return
  end

  local match = MatchManager.findMatchByPlayer(userId)
  if not match or match.state ~= MatchManager.states.RUNNING then
    return
  end

  if not rateLimit(source, 'goal', 1500) then
    return
  end

  local playerName = GetPlayerName(source)
  local minute = math.floor((GetGameTimer() - match.startTime) / 60000)
  match.score:addGoal(team, playerName, minute)
  broadcastMatch(match)

  if match.score.score[team] >= match.settings.goalLimit then
    MatchManager.setState(match, MatchManager.states.ENDED)
    broadcastMatch(match)
  end
end)

RegisterServerEvent('soccer:server:ballOut', function()
  local source = source
  local userId = SoccerBridge.getUserId(source)
  if not userId then
    return
  end

  local match = MatchManager.findMatchByPlayer(userId)
  if not match or match.state ~= MatchManager.states.RUNNING then
    return
  end

  local stadium = MatchManager.getStadium(match)
  for _, src in ipairs(getMatchPlayers(match)) do
    TriggerClientEvent('soccer:client:resetBall', src, stadium.ballSpawn)
  end
end)

RegisterServerEvent('soccer:server:resetBall', function()
  local source = source
  if not isOrganizer(source) then
    return
  end

  local organizerId = SoccerBridge.getUserId(source)
  local match = MatchManager.findMatchByPlayer(organizerId)
  if not match then
    return
  end

  local stadium = MatchManager.getStadium(match)
  for _, src in ipairs(getMatchPlayers(match)) do
    TriggerClientEvent('soccer:client:resetBall', src, stadium.ballSpawn)
  end
end)

RegisterServerEvent('soccer:server:shuffleTeams', function()
  local source = source
  if not isOrganizer(source) then
    return
  end

  local organizerId = SoccerBridge.getUserId(source)
  local match = MatchManager.findMatchByPlayer(organizerId)
  if not match then
    return
  end

  local allPlayers = {}
  for _, team in pairs(match.teams) do
    for _, userId in ipairs(team.players) do
      table.insert(allPlayers, userId)
    end
  end

  match.teams.A.players = {}
  match.teams.B.players = {}

  for _, userId in ipairs(allPlayers) do
    local team = #match.teams.A.players <= #match.teams.B.players and 'A' or 'B'
    table.insert(match.teams[team].players, userId)
  end

  broadcastMatch(match)
end)

RegisterServerEvent('soccer:server:swapTeams', function()
  local source = source
  if not isOrganizer(source) then
    return
  end

  local organizerId = SoccerBridge.getUserId(source)
  local match = MatchManager.findMatchByPlayer(organizerId)
  if not match then
    return
  end

  match.teams.A.players, match.teams.B.players = match.teams.B.players, match.teams.A.players
  broadcastMatch(match)
end)

RegisterServerEvent('soccer:server:leaveMatch', function()
  local source = source
  local userId = SoccerBridge.getUserId(source)
  if not userId then
    return
  end

  local match = MatchManager.findMatchByPlayer(userId)
  if not match then
    TriggerClientEvent('soccer:client:closePlayer', source)
    return
  end

  for _, team in pairs(match.teams) do
    for index, id in ipairs(team.players) do
      if id == userId then
        table.remove(team.players, index)
        break
      end
    end
  end

  SetPlayerRoutingBucket(source, 0)
  TriggerClientEvent('soccer:client:closePlayer', source)
  broadcastMatch(match)
end)

RegisterServerEvent('soccer:server:endMatch', function()
  local source = source
  if not isOrganizer(source) then
    return
  end

  local organizerId = SoccerBridge.getUserId(source)
  local match = MatchManager.findMatchByPlayer(organizerId)
  if not match then
    return
  end

  MatchManager.setState(match, MatchManager.states.ENDED)
  broadcastMatch(match)

  for _, src in ipairs(getMatchPlayers(match)) do
    SetPlayerRoutingBucket(src, 0)
    TriggerClientEvent('soccer:client:setRunning', src, false)
    TriggerClientEvent('soccer:client:closePlayer', src)
  end

  MatchManager.removeMatch(match.id)
end)

RegisterServerEvent('soccer:server:requestSub', function()
  local source = source
  local userId = SoccerBridge.getUserId(source)
  if not userId then
    return
  end

  local match = MatchManager.findMatchByPlayer(userId)
  if not match then
    return
  end

  local playerName = GetPlayerName(source)
  for _, src in ipairs(getMatchPlayers(match)) do
    TriggerClientEvent('soccer:client:toast', src, ('Sub requested by %s'):format(playerName), 'info')
  end
end)

RegisterServerEvent('soccer:server:ballSpawned', function(netId)
  local source = source
  local userId = SoccerBridge.getUserId(source)
  if not userId then
    return
  end

  local match = MatchManager.findMatchByPlayer(userId)
  if not match then
    return
  end

  MatchManager.setBall(match, netId)
end)
