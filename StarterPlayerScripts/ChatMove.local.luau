local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local plr = Players.LocalPlayer
local inLevel = plr:WaitForChild("InLevel")

local STEP = 4
local turnInfo = TweenInfo.new(0.6)

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local controls
task.spawn(function()
	local ps = plr:WaitForChild("PlayerScripts", 5)
	local pm = ps and ps:WaitForChild("PlayerModule", 5)
	if not pm then
		warn("PlayerModule not found")
		return
	end

	local ok, res = pcall(function()
		return require(pm):GetControls()
	end)
	if ok then
		controls = res
		if inLevel.Value then
			controls:Disable()
		end
	else
		warn("PlayerModule error:", res)
	end
end)

local function snap(pos)
	return Vector3.new(
		math.round(pos.X / STEP) * STEP,
		pos.Y,
		math.round(pos.Z / STEP) * STEP
	)
end

local function setLocked(locked)
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")

	if hum then
		hum:Move(Vector3.zero)
		hum.WalkSpeed = locked and 0 or 16
		hum.JumpPower = locked and 0 or 50
		hum.JumpHeight = locked and 0 or 7.2
	end
	if locked and hrp then
		hrp.AssemblyLinearVelocity = Vector3.zero
	end

	if controls then
		if locked then
			controls:Disable()
		else
			controls:Enable()
		end
	end
end

local function turn(hrp, deg)
	local cf = hrp.CFrame * CFrame.Angles(0, math.rad(deg), 0)
	local tw = TweenService:Create(hrp, turnInfo, {CFrame = cf})
	tw:Play()
	tw.Completed:Wait()
end

local function stepTo(hum, pos)
	hum.WalkSpeed = 16
	hum:MoveTo(pos)
	hum.MoveToFinished:Wait()
	if inLevel.Value then
		hum.WalkSpeed = 0
	end
end

inLevel.Changed:Connect(setLocked)
setLocked(inLevel.Value)

plr.Chatted:Connect(function(msg)
	if not inLevel.Value then return end

	local char = plr.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then return end

	rayParams.FilterDescendantsInstances = {char}

	local words = {}
	for w in msg:lower():gmatch("%S+") do
		table.insert(words, w)
	end

	local i = 1
	while i <= #words do
		local cmd = words[i]
		local count = tonumber(words[i + 1])
		if count then
			count = math.floor(count)
			i += 2
		else
			count = 1
			i += 1
		end

		for _ = 1, count do
			if not inLevel.Value then return end

			if cmd == "forward" then
				local dir = hrp.CFrame.LookVector * STEP
				local hit = workspace:Raycast(hrp.Position, dir, rayParams)
				if hit then
					print("blocked by:", hit.Instance:GetFullName(), hit.Instance.Position, hit.Instance.Size)
				else
					stepTo(hum, snap(hrp.Position + dir))
				end
			elseif cmd == "right" then
				turn(hrp, -90)
			elseif cmd == "left" then
				turn(hrp, 90)
			elseif cmd == "jump" then
				local target = snap(hrp.Position + hrp.CFrame.LookVector * (STEP * 2))
				hum.WalkSpeed = 16
				hrp.AssemblyLinearVelocity = Vector3.new(0, 60, 0)
				stepTo(hum, target)
				task.wait(0.4)
			end
		end
	end
end)