local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local plr = Players.LocalPlayer
local inLevel = plr:WaitForChild("InLevel")
local CAM_HEIGHT = 30

local function setCam()
	local cam = workspace.CurrentCamera
	if not cam then return end

	if inLevel.Value then
		cam.CameraType = Enum.CameraType.Scriptable
	else
		cam.CameraType = Enum.CameraType.Custom
		local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			cam.CameraSubject = hum
		end
	end
end

RunService:BindToRenderStep("TopDownCam", Enum.RenderPriority.Camera.Value + 1, function()
	if not inLevel.Value then return end

	local cam = workspace.CurrentCamera
	local char = plr.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not cam or not hrp then return end

	cam.CameraType = Enum.CameraType.Scriptable
	local top = hrp.Position + Vector3.new(0, CAM_HEIGHT, 0)
	cam.CFrame = CFrame.new(top) * CFrame.Angles(math.rad(-90), 0, 0)
end)

inLevel.Changed:Connect(setCam)
plr.CharacterAdded:Connect(function(char)
	char:WaitForChild("Humanoid")
	setCam()
end)

setCam()