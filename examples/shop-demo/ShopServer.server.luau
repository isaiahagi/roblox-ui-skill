--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)

local MIN_SECONDS_BETWEEN_CALLS = 0.25

local purchaseRemote = Instance.new("RemoteFunction")
purchaseRemote.Name = "PurchaseItem"
purchaseRemote.Parent = ReplicatedStorage

local owned: { [Player]: { [string]: boolean } } = {}
local lastCall: { [Player]: number } = {}

local function onPlayerAdded(player: Player)
	owned[player] = {}
	player:SetAttribute("Coins", ShopConfig.startingCoins)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end

Players.PlayerRemoving:Connect(function(player)
	owned[player] = nil
	lastCall[player] = nil
end)

purchaseRemote.OnServerInvoke = function(player: Player, itemId: unknown): (boolean, string)
	if type(itemId) ~= "string" then
		return false, "bad_request"
	end

	local inventory = owned[player]
	if not inventory then
		return false, "not_ready"
	end

	local now = os.clock()
	if now - (lastCall[player] or 0) < MIN_SECONDS_BETWEEN_CALLS then
		return false, "slow_down"
	end
	lastCall[player] = now

	local item = ShopConfig.items[itemId]
	if not item then
		return false, "unknown_item"
	end
	if inventory[item.id] then
		return false, "owned"
	end

	-- Nothing may yield between this check and the spend.
	local coins = player:GetAttribute("Coins")
	if type(coins) ~= "number" or coins < item.price then
		return false, "not_enough"
	end

	player:SetAttribute("Coins", coins - item.price)
	inventory[item.id] = true
	player:SetAttribute("Owns_" .. item.id, true)
	return true, "ok"
end
