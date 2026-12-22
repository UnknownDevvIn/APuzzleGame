local Players = game:GetService("Players")

local levels = workspace:WaitForChild("Levels")
local entry = workspace:FindFirstChild("Entry")

local debounce = {} -- stops pads from firing twice at once

Players.PlayerAdded:Connect(function(player)
	local unlocked = Instance.new("IntValue")
	unlocked.Name = "Unlocked"
	unlocked.Value = 1
	unlocked.Parent = player
end)

Players.PlayerRemoving:Connect(function(player)
	debounce[player] = nil
end)

local function getLevelNum(name)
	return tonumber(string.match(name, "%d+"))
end

local function teleportPlayer(player, levelNum)
	local unlocked = player:FindFirstChild("Unlocked")
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")

	if not unlocked or not hrp then return end

	if levelNum > unlocked.Value then
		print("locked lvl " .. levelNum)
		return
	end

	local folder = levels:FindFirstChild("Level" .. levelNum)
	local spawnPart = folder and folder:FindFirstChild("Spawn")
	if not spawnPart then
		warn("missing Spawn in Level" .. levelNum)
		return
	end

	hrp.CFrame = spawnPart.CFrame + Vector3.new(0, 3, 0)
	hrp.AssemblyLinearVelocity = Vector3.zero
end

-- goal pads
for _, folder in ipairs(levels:GetChildren()) do
	local lvlNum = getLevelNum(folder.Name)
	local goal = folder:FindFirstChild("Goal")

	if lvlNum and goal then
		goal.Touched:Connect(function(hit)
			local player = Players:GetPlayerFromCharacter(hit.Parent)
			if not player or debounce[player] then return end

			debounce[player] = true

			local unlocked = player:FindFirstChild("Unlocked")
			local nextNum = lvlNum + 1

			if unlocked then
				if levels:FindFirstChild("Level" .. nextNum) then
					if nextNum > unlocked.Value then
						unlocked.Value = nextNum
					end
					teleportPlayer(player, nextNum)
				else
					print("Complete")
					player:LoadCharacter()
				end
			end

			task.wait(1)
			debounce[player] = nil
		end)
	end
end

-- entry pad(s)
local function setupPad(pad, targetLvl)
	pad.Touched:Connect(function(hit)
		local player = Players:GetPlayerFromCharacter(hit.Parent)
		if not player or debounce[player] then return end

		debounce[player] = true
		teleportPlayer(player, targetLvl)
		task.wait(1)
		debounce[player] = nil
	end)
end

if entry then
	if entry:IsA("BasePart") then
		setupPad(entry, 1)
	else
		for _, pad in ipairs(entry:GetChildren()) do
			local targetLvl = getLevelNum(pad.Name)
			if targetLvl and pad:IsA("BasePart") then
				setupPad(pad, targetLvl)
			end
		end
	end
end