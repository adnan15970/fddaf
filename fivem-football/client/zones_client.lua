ZoneClient = {}

local zones = nil
local running = false

local function isInsideBox(point, box)
  if not box then
    return false
  end
  local minX = box.center.x - box.size.x / 2
  local maxX = box.center.x + box.size.x / 2
  local minY = box.center.y - box.size.y / 2
  local maxY = box.center.y + box.size.y / 2
  local minZ = box.center.z - box.size.z / 2
  local maxZ = box.center.z + box.size.z / 2

  return point.x >= minX and point.x <= maxX
    and point.y >= minY and point.y <= maxY
    and point.z >= minZ and point.z <= maxZ
end

RegisterNetEvent('soccer:client:setZones', function(payload)
  zones = payload
end)

RegisterNetEvent('soccer:client:setRunning', function(state)
  running = state
end)

CreateThread(function()
  while true do
    Wait(500)

    if running and zones then
      local coords = BallClient.getBallCoords()
      if coords then
        if isInsideBox(coords, zones.goalA) then
          TriggerServerEvent('soccer:server:goalScored', 'A')
          Wait(2000)
        elseif isInsideBox(coords, zones.goalB) then
          TriggerServerEvent('soccer:server:goalScored', 'B')
          Wait(2000)
        elseif not isInsideBox(coords, zones.fieldBoundary) then
          TriggerServerEvent('soccer:server:ballOut')
          Wait(1500)
        end
      end
    end
  end
end)
