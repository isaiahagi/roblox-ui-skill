-- INTENTIONALLY BAD. This is the slop the skill exists to stop, kept as a
-- teaching example and a target for the linter. Do not copy any of it.

local player = game.Players.LocalPlayer
local remote = game.ReplicatedStorage.BuyBoost

local gui = Instance.new("ScreenGui", player.PlayerGui)

local panel = Instance.new("Frame", gui)
panel.Size = UDim2.fromOffset(900, 600)
panel.BackgroundTransparency = 0.4

local blur = Instance.new("BlurEffect", game.Lighting)

local gradient = Instance.new("UIGradient", panel)
gradient.Color = ColorSequence.new(Color3.fromRGB(139, 92, 246), Color3.fromRGB(59, 130, 246))

local title = Instance.new("TextLabel", panel)
title.Font = Enum.Font.SourceSansBold
title.Text = "✨ Unlock your potential ✨"
title.TextScaled = true

local button = Instance.new("TextButton", panel)
button.Text = "🚀 Buy Boost - R$ 99"
button.TextScaled = true

local corner = Instance.new("UICorner", button)
corner.CornerRadius = UDim.new(1, 0)

button.MouseButton1Click:Connect(function()
	remote:FireServer("boost", boostPrice)
	wait(1)
	button:TweenSize(UDim2.fromOffset(200, 60))
end)

local label = Instance.new("TextLabel", panel)
label.Text = "Label"

while true do
	wait(0.1)
	label.Rotation += 1
end
