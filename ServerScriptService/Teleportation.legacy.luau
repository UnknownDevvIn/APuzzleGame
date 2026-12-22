local Players = game:GetService("Players")

local levels = workspace:WaitForChild("Levels")
local entry = workspace:FindFirstChild("Entry")
local debounce = {}

Players.PlayerAdded:Connect(function(player)
	local unlocked = Instance.new("IntValue")
	unlocked.Name = "Unlocked"
	unlocked.Value = 1
	unlocked.Parent = player

	local inLevel = Instance.new("BoolValue")
	inLevel.Name = "InLevel"
	inLevel.Value = false
	inLevel.Parent = player

	player.CharacterAdded:Connect(function()
		inLevel.Value = false
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	debounce[player] = nil
end)

local function getLevelNum(name)
	return tonumber(name:match("%d+"))
end

local function teleportPlayer(player, levelNum)
	local unlocked = player:FindFirstChild("Unlocked")
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")

	if not unlocked or not root then return end

	if levelNum > unlocked.Value then
		print("Level " .. levelNum .. " is locked")
		return
	end

	local level = levels:FindFirstChild("Level" .. levelNum)
	local spawn = level and level:FindFirstChild("Spawn")

	if not spawn then
		warn("Missing Spawn in Level" .. levelNum)
		return
	end

	root.CFrame = spawn.CFrame + Vector3.new(0, 3, 0)
	root.AssemblyLinearVelocity = Vector3.zero

	local inLevel = player:FindFirstChild("InLevel")
	if inLevel then
		inLevel.Value = true
	end
end

for _, level in ipairs(levels:GetChildren()) do
	local num = getLevelNum(level.Name)
	local goal = level:FindFirstChild("Goal")

	if num and goal then
		goal.Touched:Connect(function(hit)
			local player = Players:GetPlayerFromCharacter(hit.Parent)
			if not player or debounce[player] then return end

			debounce[player] = true

			local unlocked = player:FindFirstChild("Unlocked")
			local nextLevel = num + 1

			if unlocked then
				if levels:FindFirstChild("Level" .. nextLevel) then
					if nextLevel > unlocked.Value then
						unlocked.Value = nextLevel
					end

					teleportPlayer(player, nextLevel)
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

local function setupPad(pad, levelNum)
	pad.Touched:Connect(function(hit)
		local player = Players:GetPlayerFromCharacter(hit.Parent)
		if not player or debounce[player] then return end

		debounce[player] = true
		teleportPlayer(player, levelNum)

		task.wait(1)
		debounce[player] = nil
	end)
end

if entry then
	if entry:IsA("BasePart") then
		setupPad(entry, 1)
	else
		for _, pad in ipairs(entry:GetChildren()) do
			local num = getLevelNum(pad.Name)

			if num and pad:IsA("BasePart") then
				setupPad(pad, num)
			end
		end
	end
end