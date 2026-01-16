SoccerUtils = {}

function SoccerUtils.clamp(value, minValue, maxValue)
  if value < minValue then
    return minValue
  end
  if value > maxValue then
    return maxValue
  end
  return value
end

function SoccerUtils.copyTable(source)
  local copy = {}
  for key, value in pairs(source) do
    if type(value) == 'table' then
      copy[key] = SoccerUtils.copyTable(value)
    else
      copy[key] = value
    end
  end
  return copy
end

function SoccerUtils.nowSeconds()
  return os.time(os.date('!*t'))
end

function SoccerUtils.debugLog(message)
  if Config and Config.Debug then
    print(('[SoccerEvent] %s'):format(message))
  end
end
