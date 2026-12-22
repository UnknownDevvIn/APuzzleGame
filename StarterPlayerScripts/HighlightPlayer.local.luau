local Player = game.Players.LocalPlayer
 Player.CharacterAdded:Connect(function(Character)
		local highlight = Instance.new("Highlight")
		highlight.Parent = Character
		highlight.FillTransparency = 0.8
		highlight.FillColor = Color3.fromRGB(0, 0, 0)
		highlight.OutlineColor = Color3.fromRGB(0, 0, 0)
		Highlight.DepthMode = Enum.HighlightDepthMode.Occluded
		Highlight.Enabled = true
		Highlight.Adornee = Character
 end)