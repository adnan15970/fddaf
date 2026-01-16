BallClient = {}

local ballEntity = nil
local ballNetId = nil

local function loadModel(model)
  if not HasModelLoaded(model) then
    RequestModel(model)
    while not HasModelLoaded(model) do
      Wait(0)
    end
  end
end

function BallClient.spawnBall(coords)
  if ballEntity and DoesEntityExist(ballEntity) then
    DeleteEntity(ballEntity)
    ballEntity = nil
    ballNetId = nil
  end

  loadModel(Config.Ball.model)
  ballEntity = CreateObject(Config.Ball.model, coords.x, coords.y, coords.z, true, true, false)
  SetEntityDynamic(ballEntity, true)
  SetEntityHasGravity(ballEntity, true)
  PlaceObjectOnGroundProperly(ballEntity)
  NetworkRegisterEntityAsNetworked(ballEntity)
  ballNetId = NetworkGetNetworkIdFromEntity(ballEntity)
  TriggerServerEvent('soccer:server:ballSpawned', ballNetId)
end

function BallClient.resetBall(coords)
  BallClient.spawnBall(coords)
end

function BallClient.getBallCoords()
  if ballEntity and DoesEntityExist(ballEntity) then
    return GetEntityCoords(ballEntity)
  end
  return nil
end

RegisterNetEvent('soccer:client:spawnBall', function(coords)
  BallClient.spawnBall(coords)
end)

RegisterNetEvent('soccer:client:resetBall', function(coords)
  BallClient.resetBall(coords)
end)
