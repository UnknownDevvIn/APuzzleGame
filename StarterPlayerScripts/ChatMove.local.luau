local Players = game:GetService("Players")
local ContextActionService = game:GetService("ContextActionService")
local player = Players.LocalPlayer
local stepSize = 4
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
			local cmd = string.lower(message)
			
			if cmd == "forward" then
				local targetPos = rootPart.Position + (rootPart.CFrame.LookVector * stepSize)
				humanoid:MoveTo(targetPos)
			elseif cmd == "right" then
				rootPart.CFrame = rootPart.CFrame * CFrame.Angles(0, math.rad(-90), 0)
				print("works")
			elseif cmd == "left" then
				rootPart.CFrame = rootPart.CFrame * CFrame.Angles(0, math.rad(90), 0)
				print("works")
		end
	 end
end)