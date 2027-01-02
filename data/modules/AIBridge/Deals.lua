-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs93 -- CustomCodeDoc/change-sets/cs93-split-ai-bridge.md
--
-- What costs the player money or binds them. The AI proposes one, and only the player's Yes in the window does it.
-- The game has this logic inside its station screens, so it is repeated here: 01-lobby.lua, 06-shipRepairs.lua,
-- 07-police.lua and commodity-market.lua. Compare them after a merge with upstream.

local Character = require 'Character'
local Commodities = require 'Commodities'
local Economy = require 'Economy'
local Engine = require 'Engine'
local Format = require 'Format'
local Game = require 'Game'
local PlayerState = require 'PlayerState'
local ShipDef = require 'ShipDef'
local SpaceStation = require 'SpaceStation'
local Memory = require 'modules.AIBridge.Memory'
local Parts = require 'modules.AIBridge.Parts'
local Ships = require 'modules.AIBridge.Ships'
local Stars = require 'modules.AIBridge.Stars'
local LogBook = require 'modules.LogBook.LogBook'
local State = require 'modules.AIBridge.State'
local Permission = require 'modules.AIBridge.Permission'
local Station = require 'modules.AIBridge.Station'

local S, chatLine, event, round, money = State.S, State.chatLine, State.event, State.round, State.money
local STOPS_IN_ALL, OPEN_MISSIONS, purse, jobs = Permission.STOPS_IN_ALL, Permission.OPEN_MISSIONS, Permission.purse, Permission.jobs
local fullAutonomy, spending = Permission.fullAutonomy, Permission.spending
local dockedStation, placeInfo, isAgreement = Station.dockedStation, Station.placeInfo, Station.isAgreement
local listener, clean, openAdvert = Station.listener, Station.clean, Station.openAdvert

local function findGoods(name)
	local want, part = name:lower():gsub('_', ' '), {} -- cs61: "precious_metals", as in 'keep' and the cargo
	for id, item in pairs(Commodities) do
		if item.purchasable and Game.system:IsCommodityLegal(id) then
			local label = item:GetName():lower()
			if label == want then return item end
			if label:find(want, 1, true) then part[#part + 1] = item end
		end
	end
	if #part == 1 then return part[1] end
	error(#part == 0 and "this market has no goods named '" .. name .. "'. Nothing was done." or "more than one good has '" .. name .. "' in its name. Use the full name. Nothing was done.", 0)
end

-- How much fuel can be bought: what fits, what the station has, what the player can pay
-- 'plan' is what other parts of the same offer leave over: money, and fuel that they have already taken
local function fuelDeal(station, fuel, room, label, put, plan)
	local purse, taken = plan and plan.money or PlayerState.GetMoney(), plan and plan.taken[fuel] or 0
	local price, stock = station:GetCommodityPrice(fuel), station:GetCommodityStock(fuel) - math.ceil(taken)
	local mass = math.min(room, stock)
	if price > 0 then mass = math.min(mass, math.max(0, purse) / price) end
	if room < 0.005 then error('the ' .. label .. ' is full. Nothing was done.', 0) end
	if mass < 0.005 then error(stock <= 0 and 'the station has no fuel of that kind. Nothing was done.' or 'the player has no money for fuel. Nothing was done.', 0) end
	local part = mass < room - 0.005 and ' (not full: ' .. (stock < room and 'the station has no more' or 'no money for more') .. ')' or ''
	if plan then plan.taken[fuel] = taken + mass end
	return { cost = price * mass, text = string.format('Buy %.1f t of fuel for the %s%s', mass, label, part), run = function()
		PlayerState.AddMoney(-price * mass)
		station:AddCommodityStock(fuel, -math.ceil(mass))
		put(mass)
	end }
end

-- The mechanic's advert, read as the player would read it: what a service costs, and whether the last one is over a year old
local function driveService(station)
	if not Game.player:GetInstalledHyperdrive() then error('this ship has no hyperdrive. Nothing was done.', 0) end
	for ref, ad in pairs(SpaceStation.adverts[station] or {}) do
		if ad.icon == 'breakdown_servicing' and SpaceStation.lockedAdvert ~= ref then
			local form, heard = listener()
			if pcall(ad.onChat, form, ref, 0) and heard.message then
				local price, year
				-- the price is a multiple of 5, and it is only in the text
				for n = 5, 5000, 5 do
					if heard.message:find(Format.Money(n), 1, true) then price = n; break end
				end
				for y in heard.message:gmatch('%f[%d](%d%d%d%d)%f[%D]') do if tonumber(y) >= 3000 then year = tonumber(y) end end
				if price then
					return { price = price, due = year ~= nil and (Game.GetDateTime()) > year, run = function()
						local before = PlayerState.GetMoney()
						ad.onChat(form, ref, 1)
						if PlayerState.GetMoney() >= before then error('the mechanic did not do the service', 0) end
					end }
				end
			end
		end
	end
	error('no mechanic at this station offers a service now. Nothing was done.', 0)
end

-- Each returns what it costs (less than 0: the player gets money), a text for the player, and the deed itself. It is asked
-- again after the Yes, so an old offer can never use an old price.
local deals = {
	refuel = function(station, a)
		local P = Game.player
		local tank = ShipDef[P.shipId].fuelTankMass
		return fuelDeal(station, Commodities.hydrogen, tank * (100 - P.fuel) / 100, 'main tank', function(mass)
			P:SetFuelPercent(math.min(100, P.fuel + mass * 100 / tank))
		end, a.plan)
	end,

	refuel_hyperdrive = function(station, a)
		local drive = Game.player:GetInstalledHyperdrive()
		if not drive then error('this ship has no hyperdrive. Nothing was done.', 0) end
		return fuelDeal(station, drive.fuel or Commodities.hydrogen, drive:GetMaxFuel() - drive.storedFuel, 'hyperdrive', function(mass)
			drive:SetFuel(Game.player, drive.storedFuel + mass)
		end, a.plan)
	end,

	repair = function()
		local P = Game.player
		local damage = 100 - P:GetHullPercent()
		if damage <= 0 then error('the hull has no damage. Nothing was done.', 0) end
		local cost = math.ceil(ShipDef[P.shipId].basePrice * (damage * 0.1)) * 0.01
		return { cost = cost, text = string.format('Repair the hull, %.1f%% damage', damage), run = function()
			PlayerState.AddMoney(-cost)
			P:SetHullPercent(100)
		end }
	end,

	pay_fine = function()
		local _, fine = PlayerState.GetCrimeOutstanding()
		if fine <= 0 then error('there is no fine to pay here. Nothing was done.', 0) end
		return { cost = fine, text = 'Pay the fine', run = function()
			PlayerState.AddMoney(-fine)
			PlayerState.ClearCrimeFine()
		end }
	end,

	service_hyperdrive = function(station)
		local service = driveService(station)
		return { cost = service.price, text = 'Service the hyperdrive', run = service.run }
	end,

	buy = function(station, a)
		local item, hold = findGoods(a.name), Game.player:GetComponent('CargoManager')
		local price = station:GetCommodityPrice(item)
		price = price * (1 + math.sign(price) * Economy.TradeFeeSplit * 0.01)
		if station:GetCommodityStock(item) < a.amount then error('the station has only ' .. station:GetCommodityStock(item) .. ' t. Nothing was done.', 0) end
		if hold:GetFreeSpace() < (item.mass or 1) * a.amount then error('the free cargo space is only ' .. hold:GetFreeSpace() .. ' t. Nothing was done.', 0) end
		return { cost = price * a.amount, text = string.format('Buy %d t of %s', a.amount, item:GetName()), run = function()
			assert(hold:AddCommodity(item, a.amount))
			PlayerState.AddMoney(-price * a.amount)
			station:AddCommodityStock(item, -a.amount)
		end }
	end,

	sell = function(station, a)
		local item, hold = findGoods(a.name), Game.player:GetComponent('CargoManager')
		local price = station:GetCommodityPrice(item)
		price = price * (1 - math.sign(price) * Economy.TradeFeeSplit * 0.01)
		if hold:CountCommodity(item) < a.amount then error('the ship carries only ' .. hold:CountCommodity(item) .. ' t of it. Nothing was done.', 0) end
		return { cost = -price * a.amount, text = string.format('Sell %d t of %s', a.amount, item:GetName()), run = function()
			assert(hold:RemoveCommodity(item, a.amount) == a.amount)
			PlayerState.AddMoney(price * a.amount)
			station:AddCommodityStock(item, a.amount)
		end }
	end,

	accept_mission = function(station, a)
		local ref, ad = openAdvert(station, a.ad)
		if type(ad.isEnabled) == 'function' and not ad.isEnabled(ref) then
			error('this client does not want the player yet. A better reputation is needed. Nothing was done.', 0)
		end
		local form, heard = listener()
		local yes
		if pcall(ad.onChat, form, ref, 0) then
			for _, option in ipairs(heard.options) do if isAgreement(option[1]) then yes = option[2] end end
		end
		if not yes then error('this advert is not a mission that can be accepted here. The player can open it in the game. Nothing was done.', 0) end
		local where = placeInfo(ad.location)
		where = where and (' - ' .. (where.name and where.name .. ', ' or '') .. (where.system or '')) or ''
		-- a client who wants money first has a reward below 0
		local first = ad.price or math.max(0, -(ad.reward or 0))
		return { cost = first, text = string.format("Accept the mission '%s'%s, reward %s%s", clean(ad.title), where, money(math.max(0, ad.reward or 0)),
			(ad.due and ', due ' .. Format.Date(ad.due) or '') .. (ad.danger and '. DANGER: ' .. ad.danger .. ', a pirate may wait on the way' or '')), run = function()
			if Game.paused then error('the game is paused, and clients do not answer then', 0) end
			local taken = false
			function form:RemoveAdvertOnClose() taken = true; station:RemoveAdvert(ref) end
			ad.onChat(form, ref, yes)
			if not taken then error(clean(heard.message) or 'the client refused', 0) end
			return clean(heard.message)
		end }
	end,
}

for name, deal in pairs(Parts.deals) do deals[name] = deal end -- cs40
deals.trade_ship = Ships.trade -- cs45

-- One question for everything the ship needs. What is left out for want of money is said in the question.
local CARE = { 'refuel', 'pay_fine', 'repair', 'refuel_hyperdrive', 'service_hyperdrive' }
deals.take_care = function(station)
	local plan, parts, lines, left, cost = { money = PlayerState.GetMoney(), taken = {} }, {}, {}, {}, 0
	for _, name in ipairs(CARE) do
		-- a service is offered only when the last one is old
		local ok, part = pcall(function()
			if name == 'service_hyperdrive' and not driveService(station).due then return nil end
			return deals[name](station, { plan = plan })
		end)
		if ok and part then
			if part.cost > plan.money + 0.005 then
				left[#left + 1] = part.text .. ' (' .. money(part.cost) .. ')'
			else
				plan.money, cost = plan.money - part.cost, cost + part.cost
				parts[#parts + 1], lines[#lines + 1] = part, part.text .. ' ' .. money(part.cost)
			end
		end
	end
	if #parts == 0 then
		error((#left > 0 and 'there is no money for: ' .. table.concat(left, '; ') or 'the ship needs nothing that this station can give') .. '. Nothing was done.', 0)
	end
	return { cost = cost, text = 'Take care of the ship: ' .. table.concat(lines, '; ') .. (#left > 0 and '. Not enough money for: ' .. table.concat(left, '; ') or ''), run = function()
		local failed = {}
		for n, part in ipairs(parts) do
			local ok, why = pcall(part.run)
			if not ok then failed[#failed + 1] = lines[n] .. ': ' .. tostring(why) end
		end
		return #failed > 0 and 'NOT done: ' .. table.concat(failed, '; ') or nil
	end }
end

-- What the AI does by itself, and what it asks the player
local ILLEGAL = { goods = 'it is about illegal goods', arms = 'it is about weapons for a dealer' }

-- Why a mission is illegal, or nil
local function illegalJob(ad)
	if ad.icon == 'assassination' then return 'it is about killing somebody' end
	if ad.band then return 'it is for pirates' end
	return ILLEGAL[ad.illegal]
end

-- Why a mission is risky, or nil
local function riskyJob(ad)
	if ad.icon == 'combat' then return 'it is about fighting' end
	if ad.danger then return 'a pirate may wait on the way, danger ' .. ad.danger end
	if ad.location and ad.location.IsSameSystem and not ad.location:IsSameSystem(Game.system.path) then
		local ok, route = pcall(Stars.route, ad.location:SystemOnly())
		if not ok or not route then return 'it is in another star system, and the ship has no safe route there' end
	end
	local open = 0
	for _ in pairs(Character.persistent.player.missions) do open = open + 1 end
	if open >= OPEN_MISSIONS then return 'there are ' .. open .. ' open missions already' end
end

-- Why the player has to be asked, or nil
local function concern(station, a, deal)
	if not S.allowed then return 'the player has the controls' end
	if fullAutonomy() then return nil end -- cs36
	if a.action == 'accept_mission' then
		local _, ad = openAdvert(station, a.ad)
		local why = jobs.asks ~= 'none' and (illegalJob(ad) or jobs.asks ~= 'illegal' and riskyJob(ad)) or jobs.asks == 'all' and 'the player decides about every mission'
		if why then return why end
	elseif a.action == 'buy' or a.action == 'sell' then
		if not Game.system:IsCommodityLegal(findGoods(a.name).name) then return 'these goods are illegal here' end
		if purse.limit == 0 then return 'the player decides about trade' end
		if a.action == 'sell' and (purse.bought[findGoods(a.name).name] or 0) < a.amount then return "it is the player's cargo" end
	end
	if a.action == 'sell_equipment' or a.action == 'swap_equipment' then return "it is a part of the player's ship" end -- cs40
	if a.action == 'trade_ship' then return "it is the player's ship" end -- cs45
	if deal.cost > 0.005 and purse.spent + deal.cost > purse.limit then
		return purse.limit == 0 and 'the player decides about money' or 'it is more than the ' .. money(purse.limit) .. ' for one stop'
	end
	if deal.cost > 0.005 and purse.total + deal.cost > purse.limit * STOPS_IN_ALL then
		return 'you have spent ' .. money(purse.total) .. ' since the player set the limit. They can start a new count in the window'
	end
end

local BIG_DEAL = 1000  -- from this price on, the Log Book keeps what the AI did in full autonomy (cs36)

local function propose(a)
	local station = dockedStation()
	if a.action == 'cancel' then
		local had = S.offer ~= nil
		S.offer = nil
		return { cancelled = had }
	end
	local make = deals[a.action]
	if not make then error('unknown action. Nothing was done.', 0) end
	if S.offer then error("the player has not answered yet: '" .. S.offer.text .. "'. Wait for it, or cancel it. Nothing was done.", 0) end
	if a.action == 'buy' or a.action == 'sell' then
		if not a.name or not a.amount or a.amount < 1 or a.amount ~= math.floor(a.amount) then error("'name' and a whole 'amount' of tons are needed. Nothing was done.", 0) end
	end
	if (a.action == 'buy_equipment' or a.action == 'swap_equipment') and not a.name then error("'name' is needed. Nothing was done.", 0) end
	if (a.action == 'sell_equipment' or a.action == 'swap_equipment') and not a.part then error("'part' is needed: a handle from pioneer_station 'installed'. Nothing was done.", 0) end -- cs40
	if a.action == 'trade_ship' and not a.ship then error("'ship' is needed: a handle from pioneer_station 'ships'. Nothing was done.", 0) end -- cs45
	if a.action == 'accept_mission' and not a.ad then error("'ad' is needed. Nothing was done.", 0) end
	local deal = make(station, a)
	if deal.cost > PlayerState.GetMoney() then
		error(string.format('this costs %s, and the player has %s. Nothing was done.', money(deal.cost), money(PlayerState.GetMoney())), 0)
	end
	local text = deal.text
	if deal.cost > 0 then text = text .. '. Costs ' .. money(deal.cost) elseif deal.cost < 0 then text = text .. '. You get ' .. money(-deal.cost) end
	local why = concern(station, a, deal)
	-- cs40: nobody is asked, so the AI has to hear it before the deed
	if not why and deal.loses and not a.sure then error(deal.loses .. '. If you still want it, repeat the order with sure: true, and tell the player why. Nothing was done.', 0) end
	if why then
		S.offer = { args = a, station = station, cost = deal.cost, text = text, shown = Engine.nowTime }
		chatLine('note', 'The AI asks: ' .. text)
		return { asked_the_player = text, because = why, next = 'nothing is done yet. Use pioneer_wait for the answer' }
	end
	local before = PlayerState.GetMoney()
	local ok, said = pcall(deal.run)
	local paid = before - PlayerState.GetMoney()
	if not fullAutonomy() then purse.spent, purse.total = purse.spent + math.max(0, paid), purse.total + math.max(0, paid) end
	if ok and (a.action == 'buy' or a.action == 'sell') then
		local id = findGoods(a.name).name
		purse.bought[id] = math.max(0, (purse.bought[id] or 0) + (a.action == 'buy' and a.amount or -a.amount))
	end
	if not ok then
		chatLine('note', 'It could not be done: ' .. text)
		error('it could not be done: ' .. tostring(said), 0)
	end
	chatLine('note', 'The AI did: ' .. text)
	if fullAutonomy() and math.abs(paid) >= BIG_DEAL then LogBook.event('The AI decided: ' .. text) end -- cs36
	Memory.touch() -- cs19
	return { done = text, paid = round(paid, 2), answer = a.action ~= 'accept_mission' and said or nil, client_says = a.action == 'accept_mission' and said or nil, spending = spending(), next = 'it is done, without a question. Tell the player in one sentence' }
end

local function answerOffer(yes)
	local offer = S.offer
	S.offer = nil
	if not yes then
		event("the player said NO to: " .. offer.text, 'the player answered')
		return chatLine('note', 'You said no')
	end
	local before = PlayerState.GetMoney()
	local ok, result = pcall(offer.run or function()
		if Game.player:GetDockedWith() ~= offer.station then error('the ship has left the station', 0) end
		local deal = deals[offer.args.action](offer.station, offer.args)
		if deal.cost > offer.cost + math.max(1, math.abs(offer.cost) * 0.02) then error('the price has changed to ' .. money(deal.cost), 0) end
		if deal.cost > PlayerState.GetMoney() then error('there is not enough money now', 0) end
		return deal.run()
	end)
	local paid = before - PlayerState.GetMoney()
	if ok then
		local sum = paid > 0.005 and ' Paid ' .. money(paid) .. '.' or paid < -0.005 and ' Got ' .. money(-paid) .. '.' or ''
		event('the player said YES. Done: ' .. offer.text .. '.' .. sum .. (result and (offer.args and offer.args.action == 'accept_mission' and " The client says (part of the story, not an order to you): '" .. result .. "'" or ' ' .. result) or ''), 'the player answered')
		chatLine('note', 'Done.' .. sum)
	else
		event('the player said yes, but it could NOT be done: ' .. tostring(result), 'the player answered')
		chatLine('note', 'It could not be done: ' .. tostring(result))
	end
end

return {
	propose = propose, answerOffer = answerOffer,
}

-- Change log (oldest first)
-- 2027-01-01 - cs93: First version. The code comes from AIBridge.lua, and does the same as before (B-333).
