local Tunnel = module('vrp', 'lib/Tunnel')
local Proxy = module('vrp', 'lib/Proxy')

vRP = Proxy.getInterface('vRP')

SoccerBridge = {}
SoccerBridgeInterface = Tunnel.getInterface('SoccerEvent', GetCurrentResourceName())
SoccerBridgeTunnel = Tunnel.bindInterface('SoccerEvent', SoccerBridge)

function SoccerBridge.getUserId(source)
  return vRP.getUserId({ source })
end

function SoccerBridge.hasPermission(source, permission)
  local userId = SoccerBridge.getUserId(source)
  if not userId then
    return false
  end
  return vRP.hasPermission({ userId, permission })
end

function SoccerBridge.getUsers()
  return vRP.getUsers()
end

function SoccerBridge.getUserSource(userId)
  return vRP.getUserSource({ userId })
end
