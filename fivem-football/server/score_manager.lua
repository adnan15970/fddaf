ScoreManager = {}
ScoreManager.__index = ScoreManager

function ScoreManager.new()
  local self = setmetatable({}, ScoreManager)
  self.score = { A = 0, B = 0 }
  self.scorers = {}
  return self
end

function ScoreManager:addGoal(teamKey, playerName, minute)
  if self.score[teamKey] then
    self.score[teamKey] = self.score[teamKey] + 1
  end

  table.insert(self.scorers, {
    team = teamKey,
    player = playerName or 'Unknown',
    minute = minute or 0
  })
end

function ScoreManager:reset()
  self.score = { A = 0, B = 0 }
  self.scorers = {}
end
