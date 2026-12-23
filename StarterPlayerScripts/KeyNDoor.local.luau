local Players = game:GetService("Players")
local plr = Players.LocalPlayer
local lvls = workspace:WaitForChild("Levels")

local hooked = {}

local function setup(folder)
	if hooked[folder] then return end

	local key = folder:FindFirstChild("Key")
	local door = folder:FindFirstChild("Door")
	if not key or not door then return end

	hooked[folder] = true
	local gotKey = false

	key.CanCollide = false
	key.CanQuery = false
	key.CanTouch = true

	local function setOpen(open)
		key.CanTouch = not open
		door.CanCollide = not open
		door.CanQuery = not open

		local keyGui = key:FindFirstChildWhichIsA("BillboardGui", true)
		local doorGui = door:FindFirstChildWhichIsA("BillboardGui", true)
		if keyGui then keyGui.Enabled = not open end
		if doorGui then doorGui.Enabled = not open end
	end

	key.Touched:Connect(function(hit)
		if gotKey then return end
		local char = plr.Character
		if not char or not hit:IsDescendantOf(char) then return end

		gotKey = true
		setOpen(true)
	end)

	plr.CharacterAdded:Connect(function()
		gotKey = false
		setOpen(false)
	end)
end

local function watch(folder)
	setup(folder)
	folder.ChildAdded:Connect(function()
		setup(folder)
	end)
end

for _, folder in lvls:GetChildren() do
	watch(folder)
end
lvls.ChildAdded:Connect(watch)