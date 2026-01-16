MatchManager = {}
MatchManager.__index = MatchManager

MatchManager.states = {
  IDLE = 'IDLE',
  LOBBY = 'LOBBY',
  READY_CHECK = 'READY_CHECK',
  COUNTDOWN = 'COUNTDOWN',
  RUNNING = 'RUNNING',
  PAUSED = 'PAUSED',
  ENDED = 'ENDED',
  CANCELLED = 'CANCELLED'
}

local matches = {}
local nextMatchId = 1

local function buildSettings(payload)
  return {
    durationMinutes = payload.duration > 0 and payload.duration or Config.Defaults.durationMinutes,
    goalLimit = payload.goalLimit > 0 and payload.goalLimit or Config.Defaults.goalLimit,
    goldenGoal = payload.goldenGoal or Config.Defaults.goldenGoal,
    maxPlayers = payload.maxPlayers > 0 and payload.maxPlayers or Config.Defaults.maxPlayers,
    kitLocked = payload.kitLocked ~= nil and payload.kitLocked or Config.Defaults.kitLocked
  }
end

local function getStadiumById(id)
  for _, stadium in ipairs(Config.Stadiums) do
    if stadium.id == id then
      return stadium
    end
  end
  return nil
end

function MatchManager.createMatch(organizerUserId, payload)
  local stadium = getStadiumById(payload.stadiumId)
  if not stadium then
    return nil, 'Invalid stadium'
  end

  local matchId = nextMatchId
  nextMatchId = nextMatchId + 1

  local match = {
    id = matchId,
    organizerUserId = organizerUserId,
    stadiumId = stadium.id,
    stadiumName = stadium.name,
    teams = { A = { players = {}, captain = nil }, B = { players = {}, captain = nil } },
    settings = buildSettings(payload),
    score = ScoreManager.new(),
    state = MatchManager.states.LOBBY,
    ready = {},
    readyExpiresAt = 0,
    routingBucketId = 5000 + matchId,
    entities = { ballNetId = nil },
    selections = {},
    startTime = 0
  }

  matches[matchId] = match
  return match
end

function MatchManager.getMatch(matchId)
  return matches[matchId]
end

function MatchManager.findMatchByPlayer(userId)
  for _, match in pairs(matches) do
    for _, team in pairs(match.teams) do
      for _, id in ipairs(team.players) do
        if id == userId then
          return match
        end
      end
    end
  end
  return nil
end

function MatchManager.addPlayers(match, userIds)
  if not match or not userIds then
    return
  end

  for _, userId in ipairs(userIds) do
    if MatchManager.findMatchByPlayer(userId) == nil then
      local team = #match.teams.A.players <= #match.teams.B.players and 'A' or 'B'
      table.insert(match.teams[team].players, userId)
      match.ready[tostring(userId)] = false
    end
  end
end

function MatchManager.setState(match, state)
  if match then
    match.state = state
  end
end

function MatchManager.setReady(match, userId, value)
  if match and match.ready then
    match.ready[tostring(userId)] = value
  end
end

function MatchManager.allReady(match)
  for _, ready in pairs(match.ready) do
    if not ready then
      return false
    end
  end
  return true
end

function MatchManager.setBall(match, netId)
  if match then
    match.entities.ballNetId = netId
  end
end

function MatchManager.removeMatch(matchId)
  matches[matchId] = nil
end

function MatchManager.toStatePayload(match)
  local screen = 'pre'
  if match.state == MatchManager.states.RUNNING then
    screen = 'hud'
  elseif match.state == MatchManager.states.ENDED then
    screen = 'post'
  end

  local lastEvent = 'No events'
  local lastEntry = match.score.scorers[#match.score.scorers]
  if lastEntry then
    lastEvent = string.format("%s' %s (%s)", lastEntry.minute or 0, lastEntry.player or 'Unknown', lastEntry.team)
  end

  local readyTimer = nil
  if match.state == MatchManager.states.READY_CHECK then
    local remaining = math.max(match.readyExpiresAt - os.time(), 0)
    local minutes = math.floor(remaining / 60)
    local seconds = remaining % 60
    readyTimer = string.format('%02d:%02d', minutes, seconds)
  end

  return {
    id = match.id,
    state = match.state,
    stadiumName = match.stadiumName,
    score = match.score.score,
    timeline = match.score.scorers,
    ready = match.ready,
    durationSeconds = match.settings.durationMinutes * 60,
    startTime = match.startTime,
    screen = screen,
    postScore = ('Final Score: %s - %s'):format(match.score.score.A, match.score.score.B),
    lastEvent = lastEvent,
    summary = ('%s | State: %s'):format(match.stadiumName, match.state),
    readyTimer = readyTimer
  }
end

function MatchManager.getStadium(match)
  return getStadiumById(match.stadiumId)
end
