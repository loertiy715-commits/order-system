-- TDLobby (ModuleScript)  ServerScriptService
-- 大廳的組隊傳送台：走上去 → 房主選世界 / 關卡 / 難度 → 倒數 → 一起進戰場

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage:WaitForChild("TDConfig"))
local TDData = require(ServerScriptService:WaitForChild("TDData"))
local TDMatch = require(ServerScriptService:WaitForChild("TDMatch"))

local TDLobby = {}
local remotes
local pads = {}
local traveling = {}
local PAD_RADIUS = 5.5

local function dayNumber()
	return math.floor(os.time() / 86400)
end

local function padOf(player)
	for _, pad in ipairs(pads) do
		if table.find(pad.members, player) then return pad end
	end
	return nil
end

local function stateFor(pad, player)
	local names = {}
	for _, p in ipairs(pad.members) do table.insert(names, p.DisplayName) end
	return {
		Pad = pad.index, Mode = pad.mode, Host = pad.members[1] == player, HostName = pad.members[1] and pad.members[1].DisplayName,
		Members = names, Max = Config.MaxPartySize, World = pad.world, Act = pad.act, Difficulty = pad.difficulty,
		Modifier = pad.modifier, Countdown = pad.countdown, Chosen = pad.world ~= nil,
	}
end

local function refresh(pad)
	for _, p in ipairs(pad.members) do
		remotes.PartyState:FireClient(p, stateFor(pad, p))
	end
	if pad.mode == "Challenge" then
		local c = Config.GetDailyChallenge(dayNumber())
		local mod = Config.Modifiers[c.Modifier]
		pad.sign.Text = ("🔥 每日挑戰\n%s Act %d・%s\n%d/%d 人"):format(Config.Worlds[c.World].Name, c.Act, mod.DisplayName, #pad.members, Config.MaxPartySize)
	elseif #pad.members == 0 then
		pad.sign.Text = "空房間\n走進來開始冒險"
	elseif not pad.world then
		pad.sign.Text = pad.members[1].DisplayName .. " 選擇關卡中…"
	else
		pad.sign.Text = ("%s Act %d（%s）\n%d/%d 人・%d 秒"):format(Config.Worlds[pad.world].Name, pad.act,
			Config.Difficulties[pad.difficulty].DisplayName, #pad.members, Config.MaxPartySize, pad.countdown or 0)
	end
end

local function reset(pad)
	pad.members = {}
	pad.world, pad.act, pad.difficulty, pad.countdown = nil, nil, nil, nil
	pad.token += 1
	if pad.mode == "Challenge" then
		local c = Config.GetDailyChallenge(dayNumber())
		pad.world, pad.act, pad.difficulty, pad.modifier = c.World, c.Act, c.Difficulty, c.Modifier
	end
	refresh(pad)
end

local function launch(pad)
	local members = table.clone(pad.members)
	local settings = {
		Players = members, World = pad.world, Act = pad.act, Difficulty = pad.difficulty,
		Modifier = pad.modifier, Challenge = pad.mode == "Challenge",
	}
	for _, p in ipairs(members) do
		traveling[p] = true
		remotes.PartyState:FireClient(p, nil)
		remotes.MatchEvent:FireClient(p, "Travel", { MapName = Config.Worlds[pad.world].Name, Act = pad.act })
	end
	reset(pad)
	task.wait(1.2) -- 讓玩家端播放「前往中…」轉場
	TDMatch.Start(settings)
	for _, p in ipairs(members) do traveling[p] = nil end
end

local function startCountdown(pad)
	pad.token += 1
	local token = pad.token
	pad.countdown = Config.PartyCountdown
	task.spawn(function()
		while pad.token == token and pad.countdown > 0 do
			refresh(pad)
			task.wait(1)
			if pad.token ~= token then return end
			pad.countdown -= 1
		end
		if pad.token == token and #pad.members > 0 then launch(pad) end
	end)
end

local function leave(player, push)
	local pad = padOf(player)
	if not pad then return end
	table.remove(pad.members, table.find(pad.members, player))
	if player.Parent then
		remotes.PartyState:FireClient(player, nil)
		if push and player.Character then
			-- 推離傳送台，避免馬上又被拉進去
			local dir = (pad.part.Position - Vector3.new(0, pad.part.Position.Y, 0)).Unit
			player.Character:PivotTo(CFrame.new(pad.part.Position - dir * 12 + Vector3.new(0, 3, 0)))
		end
	end
	if #pad.members == 0 then
		reset(pad)
	else
		refresh(pad)
	end
end

local function join(player, pad)
	local data = TDData.Get(player)
	if not data or not data.StarterChosen or #data.Equipped == 0 then return end
	if #pad.members >= Config.MaxPartySize then return end
	if pad.mode == "Story" and #pad.members > 0 and not pad.world then return end -- 房主還在選
	table.insert(pad.members, player)
	if pad.mode == "Challenge" and #pad.members == 1 then startCountdown(pad) end
	refresh(pad)
end

local function onAction(player, action, a, b, c)
	local pad = padOf(player)
	if not pad then return end
	local isHost = pad.members[1] == player
	if action == "Leave" then
		leave(player, true)
	elseif action == "Select" and isHost and pad.mode == "Story" then
		local world, act, diff = tonumber(a), tonumber(b), c
		local data = TDData.Get(player)
		if not (world and act and data and TDData.IsUnlocked(data, world, act, diff)) then
			return TDData.Notify(player, "這個關卡還沒解鎖", "Error")
		end
		pad.world, pad.act, pad.difficulty = world, act, diff
		startCountdown(pad)
	elseif action == "Start" and isHost and pad.world then
		pad.token += 1
		launch(pad)
	end
end

function TDLobby.Init(r, lobby)
	remotes = r
	for i, info in ipairs(lobby.StoryPads) do
		table.insert(pads, { index = i, mode = "Story", part = info.Part, sign = info.Sign, members = {}, token = 0 })
	end
	local cp = lobby.ChallengePad
	table.insert(pads, { index = #pads + 1, mode = "Challenge", part = cp.Part, sign = cp.Sign, members = {}, token = 0 })
	for _, pad in ipairs(pads) do reset(pad) end

	remotes.PartyAction.OnServerEvent:Connect(onAction)
	Players.PlayerRemoving:Connect(function(p)
		traveling[p] = nil
		leave(p, false)
	end)

	-- 每 0.25 秒檢查誰站在傳送台上（比 Touched 穩定）
	task.spawn(function()
		local lastDay = dayNumber()
		while true do
			task.wait(0.25)
			if dayNumber() ~= lastDay then
				lastDay = dayNumber()
				for _, pad in ipairs(pads) do
					if pad.mode == "Challenge" and #pad.members == 0 then reset(pad) end
				end
			end
			for _, player in ipairs(Players:GetPlayers()) do
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				local current = padOf(player)
				if traveling[player] then
					-- 傳送中，不處理
				elseif root and not TDMatch.ForPlayer(player) then
					local onPad
					for _, pad in ipairs(pads) do
						local d = Vector3.new(root.Position.X - pad.part.Position.X, 0, root.Position.Z - pad.part.Position.Z).Magnitude
						if d < PAD_RADIUS and math.abs(root.Position.Y - pad.part.Position.Y) < 8 then
							onPad = pad
						end
					end
					if current and current ~= onPad then
						leave(player, false)
					elseif not current and onPad then
						join(player, onPad)
					end
				elseif current then
					leave(player, false)
				end
			end
		end
	end)
end

return TDLobby
