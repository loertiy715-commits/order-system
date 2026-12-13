-- GameServer (Script)  ServerScriptService
-- 伺服器入口：建立 Remote、蓋大廳、啟動存檔 / 大廳 / 戰鬥系統

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")

local TDBuilder = require(ServerScriptService:WaitForChild("TDBuilder"))
local TDData = require(ServerScriptService:WaitForChild("TDData"))
local TDMatch = require(ServerScriptService:WaitForChild("TDMatch"))
local TDLobby = require(ServerScriptService:WaitForChild("TDLobby"))

-- Remote
local remotesFolder = Instance.new("Folder")
remotesFolder.Name = "TDRemotes"
local remotes = {}
for _, name in ipairs({ "GetProfile", "Summon", "Equip", "StarUp", "ChooseStarter", "RerollPotential" }) do
	local f = Instance.new("RemoteFunction")
	f.Name = name
	f.Parent = remotesFolder
	remotes[name] = f
end
for _, name in ipairs({ "ProfileUpdated", "Notify", "Fx", "PartyAction", "PartyState", "UnitAction", "MatchEvent" }) do
	local e = Instance.new("RemoteEvent")
	e.Name = name
	e.Parent = remotesFolder
	remotes[name] = e
end
remotesFolder.Parent = ReplicatedStorage

-- 場景
local baseplate = workspace:FindFirstChild("Baseplate")
if baseplate then baseplate:Destroy() end
TDBuilder.SetupLighting()
local lobby = TDBuilder.BuildLobby(workspace)

-- 召喚神殿 / 潛能工坊的互動提示（玩家端收到後開介面）
local function prompt(part, action, object, tag)
	local pp = Instance.new("ProximityPrompt")
	pp.ActionText = action
	pp.ObjectText = object
	pp.HoldDuration = 0
	pp.MaxActivationDistance = 16
	pp.RequiresLineOfSight = false
	pp:SetAttribute("TDOpen", tag)
	pp.Parent = part
end
prompt(lobby.SummonPart, "召喚", "召喚神殿", "Summon")
prompt(lobby.WorkshopPart, "重骰潛能", "潛能工坊", "Potential")

TDData.Init(remotes)
TDMatch.Init(remotes, lobby.Spawn)
TDLobby.Init(remotes, lobby)

Players.RespawnTime = 2
ReplicatedStorage:SetAttribute("ServerReady", true)
