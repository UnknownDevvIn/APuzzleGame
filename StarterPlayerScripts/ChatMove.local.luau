local Players = game:GetService("Players")
local ContextActionService = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local stepSize = 4

local function snapToGrid(pos)
	local x = math.round(pos.X / stepSize) * stepSize
	local z = math.round(pos.Z / stepSize) * stepSize
	return Vector3.new(x, pos.Y, z)
end

print("1")

local function blockMovement()
	return Enum.ContextActionResult.Sink
end

ContextActionService:BindActionAtPriority(
	"BlockMovement",
	blockMovement,
	false,
	Enum.ContextActionPriority.High.Value,
	Enum.PlayerActions.CharacterForward,
	Enum.PlayerActions.CharacterBackward,
	Enum.PlayerActions.CharacterLeft,
	Enum.PlayerActions.CharacterRight,
	Enum.PlayerActions.CharacterJump
)

player.Chatted:Connect(function(message)
	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChild("Humanoid")

	if rootPart and humanoid then
		local words = {}
		for word in string.gmatch(string.lower(message), "%S+") do
			table.insert(words, word)
		end

		local i = 1
		while i <= #words do
			local action = words[i]
			local count = 1

			local nextNum = tonumber(words[i + 1])
			if nextNum then
				count = math.floor(nextNum)
				i += 2
			else 
				i += 1
			end

			for _ = 1, count do
				if action == "forward" then
						local rayParams = RaycastParams.new()
						rayParams.FilterDescendantsInstances = {character}
						rayParams.FilterType = Enum.RaycastFilterType.Exclude

						local direction = rootPart.CFrame.LookVector * stepSize
						local hit = workspace:Raycast(rootPart.Position, direction, rayParams)

						if not hit then
							local targetPos = snapToGrid(rootPart.Position + direction)
							humanoid:MoveTo(targetPos)
							humanoid.MoveToFinished:Wait()
						else
							print("Blocked by obstacle!")
						end
				elseif action == "right" then
					local targetCFrame = rootPart.CFrame * CFrame.Angles(0, math.rad(-90), 0)
					local tween = TweenService:Create(rootPart, TweenInfo.new(0.6), {CFrame = targetCFrame})
					tween:Play()
					tween.Completed:Wait()
				elseif action == "left" then
					local targetCFrame = rootPart.CFrame * CFrame.Angles(0, math.rad(90), 0)
					local tween = TweenService:Create(rootPart, TweenInfo.new(0.6), {CFrame = targetCFrame})
					tween:Play()
					tween.Completed:Wait()
				elseif action == "jump" then
					local targetPos = snapToGrid(rootPart.Position + (rootPart.CFrame.LookVector * (stepSize * 2)))
					rootPart.AssemblyLinearVelocity = Vector3.new(0, 60, 0)
					humanoid:MoveTo(targetPos)
					humanoid.MoveToFinished:Wait()
					task.wait(0.4)
				end
			end
		end
	end
end)