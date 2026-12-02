--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UIKit = ReplicatedStorage:WaitForChild("UIKit")
local Button = require(UIKit:WaitForChild("Button"))
local Create = require(UIKit:WaitForChild("Create"))
local Format = require(UIKit:WaitForChild("Format"))
local Layers = require(UIKit:WaitForChild("Layers"))
local Theme = require(UIKit:WaitForChild("Theme"))
local Toast = require(UIKit:WaitForChild("Toast"))
local Window = require(UIKit:WaitForChild("Window"))

local ShopConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ShopConfig"))
local purchaseRemote = ReplicatedStorage:WaitForChild("PurchaseItem") :: RemoteFunction

local player = Players.LocalPlayer
local theme = Theme.greybox -- replace with your game's theme before shipping
local layers = Layers.mount(player:WaitForChild("PlayerGui"))
local toasts = Toast(theme, layers)

local MESSAGES: { [string]: string } = {
	not_enough = "Not enough coins",
	owned = "You already own this",
	slow_down = "One moment, then try again",
}

local function coinCount(): number
	local coins = player:GetAttribute("Coins")
	return if type(coins) == "number" then coins else 0
end

-- HUD: balance and one entry button, left middle, clear of chat and player list.
local coinsLabel: TextLabel = Create("TextLabel", {
	Name = "Coins",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, theme.space.l, 0.5, -theme.space.s),
	Size = UDim2.fromOffset(150, 40),
	BackgroundColor3 = theme.color.surface,
	BorderSizePixel = 0,
	FontFace = theme.font.display,
	TextSize = theme.text.title,
	TextColor3 = theme.color.text,
	Parent = layers.hud,
})
Create("UICorner", { CornerRadius = UDim.new(0, theme.radius.control), Parent = coinsLabel })

local shop = Window({
	theme = theme,
	layers = layers,
	title = "Shop",
	maxSize = Vector2.new(520, 400),
})

Button({
	theme = theme,
	name = "ShopEntry",
	text = "Shop",
	variant = "primary",
	size = UDim2.fromOffset(150, theme.size.control),
	position = UDim2.new(0, theme.space.l, 0.5, 0),
	parent = layers.hud,
	onActivated = shop.open,
})

local list: ScrollingFrame = Create("ScrollingFrame", {
	Name = "Items",
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.new(),
	ScrollBarThickness = 6,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	Size = UDim2.fromScale(1, 1),
	Parent = shop.body,
})
Create("UIListLayout", {
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, theme.space.s),
	Parent = list,
})
-- Room for focus rings and the scroll bar so neither is clipped.
Create("UIPadding", {
	PaddingTop = UDim.new(0, theme.space.xs),
	PaddingBottom = UDim.new(0, theme.space.xs),
	PaddingLeft = UDim.new(0, theme.space.xs),
	PaddingRight = UDim.new(0, theme.space.m),
	Parent = list,
})

local refreshers: { () -> () } = {}

for _, item in ShopConfig.items do
	local row: Frame = Create("Frame", {
		Name = item.id,
		BackgroundColor3 = theme.color.surfaceRaised,
		BorderSizePixel = 0,
		LayoutOrder = item.order,
		Size = UDim2.new(1, 0, 0, 72),
		Parent = list,
	})
	Create("UICorner", { CornerRadius = UDim.new(0, theme.radius.control), Parent = row })

	Create("TextLabel", {
		Name = "ItemName",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(theme.space.m, theme.space.m),
		Size = UDim2.new(1, -180, 0, 24),
		FontFace = theme.font.strong,
		TextSize = theme.text.body,
		TextColor3 = theme.color.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = item.name,
		Parent = row,
	})
	Create("TextLabel", {
		Name = "Description",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(theme.space.m, 40),
		Size = UDim2.new(1, -180, 0, 20),
		FontFace = theme.font.body,
		TextSize = theme.text.caption,
		TextColor3 = theme.color.textMuted,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = item.description,
		Parent = row,
	})

	-- Rows use the secondary style so a list does not show many primaries.
	local buy: Button.Button
	buy = Button({
		theme = theme,
		name = "Buy",
		size = UDim2.fromOffset(140, theme.size.control),
		anchorPoint = Vector2.new(1, 0.5),
		position = UDim2.new(1, -theme.space.m, 0.5, 0),
		parent = row,
		onActivated = function()
			local shortfall = item.price - coinCount()
			if shortfall > 0 then
				toasts.push(`Need {Format.commas(shortfall)} more coins`, "warning")
				return
			end

			local ok, success, reason = pcall(purchaseRemote.InvokeServer, purchaseRemote, item.id)
			if not ok then
				toasts.push("Purchase did not go through. Try again.", "danger")
			elseif success then
				toasts.push(`{item.name} is yours`, "positive")
			else
				toasts.push(MESSAGES[reason :: string] or "Purchase failed", "warning")
			end
		end,
	})

	local function refresh()
		if player:GetAttribute("Owns_" .. item.id) then
			buy.setText("Owned")
			buy.setEnabled(false)
			return
		end
		local shortfall = item.price - coinCount()
		buy.setText(if shortfall > 0 then `Need {Format.abbreviate(shortfall)}` else `Buy {Format.commas(item.price)}`)
		buy.setEnabled(true)
	end

	table.insert(refreshers, refresh)
	player:GetAttributeChangedSignal("Owns_" .. item.id):Connect(refresh)

	if item.order == 1 then
		shop.setDefaultSelection(buy.instance)
	end
end

local function render()
	coinsLabel.Text = `Coins {Format.abbreviate(coinCount())}`
	for _, refresh in refreshers do
		refresh()
	end
end

player:GetAttributeChangedSignal("Coins"):Connect(render)
render() -- the value may have arrived before this script ran
