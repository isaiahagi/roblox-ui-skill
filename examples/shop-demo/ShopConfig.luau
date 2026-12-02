--!strict
-- Read by both sides for display. The server's copy is the one that decides.

export type Item = {
	id: string,
	name: string,
	description: string,
	price: number, -- in-game coins, not Robux
	order: number,
}

local items: { [string]: Item } = {
	torch = { id = "torch", name = "Torch", description = "Lights dark areas", price = 50, order = 1 },
	boots = { id = "boots", name = "Spring Boots", description = "Jump higher", price = 250, order = 2 },
	glider = { id = "glider", name = "Glider", description = "Fall slowly", price = 900, order = 3 },
}

return {
	items = items,
	startingCoins = 500,
}
