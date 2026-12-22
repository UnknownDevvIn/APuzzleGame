local Players = game:GetService("Players")
local player = Players.LocalPlayer
local inLevel = player:WaitForChild("InLevel")

local gui = Instance.new("ScreenGui")
gui.Name = "CommandGuide"
gui.ResetOnSpawn = false
gui.Enabled = inLevel.Value
gui.Parent = player:WaitForChild("PlayerGui")

local box = Instance.new("Frame")
box.Size = UDim2.new(0, 250, 0, 135)
box.Position = UDim2.new(0, 16, 1, -151)
box.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
box.BackgroundTransparency = 0.2
box.BorderSizePixel = 0
box.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = box

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 10)
padding.PaddingLeft = UDim.new(0, 12)
padding.PaddingRight = UDim.new(0, 12)
padding.Parent = box

local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, 0, 1, 0)
label.BackgroundTransparency = 1
label.Font = Enum.Font.GothamMedium
label.TextSize = 14
label.TextColor3 = Color3.fromRGB(255, 255, 255)
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextYAlignment = Enum.TextYAlignment.Top
label.TextWrapped = true
label.RichText = true
label.Text = "<b>CHAT COMMANDS (press /)</b>\n"
	.. "• <b>forward</b> — step 1 tile\n"
	.. "• <b>left</b> / <b>right</b> — turn 90°\n"
	.. "• <b>jump</b> — hop 1 gap\n"
	.. "• <b>forward 2</b> — repeat steps\n"
	.. "• Space to combine: <b>right jump</b>"
label.Parent = box

inLevel.Changed:Connect(function(active)
	gui.Enabled = active
end)