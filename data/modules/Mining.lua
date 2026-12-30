-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

local Player = package.core["Player"]
local Engine = require 'Engine'
local Commodities = require 'Commodities'

-- FORK: cs52 -- CustomCodeDoc/change-sets/cs52-real-rocks.md. What a body with this metallicity gives. r: from 0 to 1
local function goodsFor(r, m)
	if (r*20 < m) then
		return Commodities.precious_metals
	elseif (r*8 < m) then
		return Commodities.metal_alloys
	elseif r < m then
		return Commodities.metal_ore
	elseif r < 0.5 then
		return Commodities.carbon_ore
	end
	return Commodities.rubbish
end

-- What rubbish can hold inside (Chris). It shows when somebody shoots the rock. These numbers are easy to change
local BIG_T = 5            -- rubbish of so many tons or more is big
local BIG_CHANCE = 0.1     -- of a big one to hold 1 t to BIG_MOST_T of the goods of this ground
local BIG_MOST_T = 2       -- precious metals always have 1 t there
local SMALL_CHANCE = 0.01  -- of a smaller one to be precious metals inside, all of it, in any ground

-- Returns the goods inside and their tons, or nil
local function inside(tons, m)
	if tons < BIG_T then
		if Engine.rand:Number() < SMALL_CHANCE then return Commodities.precious_metals, tons end
	elseif Engine.rand:Number() < BIG_CHANCE then
		local goods = goodsFor(Engine.rand:Number() * math.max(m, 0.5), m) -- the chances of this ground, without the rubbish
		return goods, goods == Commodities.precious_metals and 1 or Engine.rand:Integer(1, BIG_MOST_T)
	end
end

function Player:SpawnMiningContainer(body, tons)
	-- this function is called from C++ when a mining laser shot hits the surface of an asteroid body and chips off a peice
	-- body is a valid SystemBody object
	-- return value needs to be a valid CommodityType object
	-- FORK: cs52. tons: of the rock that breaks off. Two more values for rubbish: what is inside, and its tons, or nil. They are chosen
	-- once, here, and kept in the rock

	local r = Engine.rand:Number()
	local m = body.metallicity

	local goods = goodsFor(r, m)
	if goods == Commodities.rubbish then return goods, inside(tons, m) end
	return goods
end

--====================================================================================\
-- Change Log (oldest first; add new entries at the end)
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
-- 2026-12-30 - cs52: Rubbish can hold something of value.
--------------------------------------------------------------------------------------/
