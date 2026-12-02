--!strict
-- The same feature done properly: one clear offer, the real price, the server
-- decides, nothing moves without a reason.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UIKit = ReplicatedStorage:WaitForChild("UIKit")
local Button = require(UIKit:WaitForChild("Button"))
local Layers = require(UIKit:WaitForChild("Layers"))
local Theme = require(UIKit:WaitForChild("Theme"))

local BOOST_PRODUCT_ID = 0 -- set your developer product id

local player = Players.LocalPlayer
local theme = Theme.greybox -- replace with your game's theme
local layers = Layers.mount(player:WaitForChild("PlayerGui"))

local offer = Button({
	theme = theme,
	name = "BoostOffer",
	text = "2x Speed",
	variant = "primary",
	size = UDim2.fromOffset(190, theme.size.control),
	position = UDim2.new(0, theme.space.l, 0.5, 0),
	parent = layers.hud,
	onActivated = function()
		-- Opening the prompt grants nothing. ProcessReceipt on the server does.
		MarketplaceService:PromptProductPurchase(player, BOOST_PRODUCT_ID)
	end,
})

local function loadPrice()
	offer.setBusy(true)
	local ok, info = pcall(function()
		return MarketplaceService:GetProductInfoAsync(BOOST_PRODUCT_ID, Enum.InfoType.Product)
	end)

	if ok and info.PriceInRobux then
		-- The real price. U+E002 is the Robux glyph; check it renders in your font.
		offer.setText(`2x Speed  {utf8.char(0xE002)}{info.PriceInRobux}`)
		offer.setBusy(false)
	else
		offer.setText("Offer unavailable")
		offer.setEnabled(false)
		offer.setBusy(false)
	end
end

if BOOST_PRODUCT_ID > 0 then
	task.spawn(loadPrice)
else
	offer.instance.Visible = false -- no product configured: show nothing, not a dead button
end
