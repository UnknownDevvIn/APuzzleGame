local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
camera.CameraType = Enum.CameraType.Scriptable
local  cameraHeight = 25

RunService.RenderStepped:Connect(function()
	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	
	if rootPart then
		local cameraPos =  rootPart.Position + Vector3.new(0, cameraHeight, 0)
		camera.CFrame = CFrame.lookAt(cameraPos, rootPart.Position, rootPart.CFrame.LookVector)
	end
end)