-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

local ShipDef = require 'ShipDef'
local Serializer = require 'Serializer'

local utils = require 'utils'

--
-- Class: CargoManager
--
-- CargoManager represents and manages all ship-based cargo data storage, in
-- contrast to EquipSet which manages active ship equipment.
--

---@class CargoManager
local CargoManager = utils.class('CargoManager')

-- Constructor
--
-- Creates and initializes a CargoManager object for the given ship
function CargoManager:Constructor(ship)
	self.ship = ship

	-- Cargo space and cargo mass are the same thing right now
	self.usedCargoSpace = 0
	self.usedCargoMass = 0

	-- Initialize property variables on owning ship for backwards compatibility
	-- don't initialize them if they're already created after first save
	if not ship:hasprop("cargo_cap") then
		ship:setprop("cargo_cap", ShipDef[ship.shipId].cargo)
	end

	if not ship:hasprop("usedCargo") then
		ship:setprop("usedCargo", 0)
	end

	-- TODO: stored commodities should be represented as array of { name, count, meta } entries
	-- to allow for e.g. tracking stolen/scooped cargo, or special mission-related cargoes

	-- Commodity storage is implemented as simple hashtable of name -> { count=n } values
	-- to ease initial implementation
	---@type table<string, { count: number, life_support: number? }>
	self.commodities = {}

	-- Event listeners for changes to commodities stored in this manager
	self.listeners = {}
end

-- Method: OnShipTypeChanged
--
-- Reinitialize ship properties after changing the type of the ship
-- Note: cargo mass is not removed from ship.mass_cap when changing ship types
function CargoManager:OnShipTypeChanged()
	self.ship:setprop("cargo_cap", ShipDef[self.ship.shipId].cargo)
	self.ship:setprop("usedCargo", self.usedCargoSpace)

	self.ship:UpdateEquipStats()
end

-- Method: GetFreeSpace
--
-- Returns the available amount of cargo space currently present on the vessel.
function CargoManager:GetFreeSpace()
	return self:GetTotalSpace() - self.usedCargoSpace
end

-- Method: GetUsedSpace
--
-- Returns the amount of cargo space currently occupied on the vessel.
function CargoManager:GetUsedSpace()
	return self.usedCargoSpace
end

-- Method: GetTotalSpace
--
-- Returns the maximum amount of cargo that could be stored on the vessel.
function CargoManager:GetTotalSpace()
	return self.ship["cargo_cap"]
end

-- Method: AddCommodity
--
-- Add a specific number of the given commodity to this cargo manager.
-- Will return false if the total number specified cannot be removed from the
-- cargo manager.
--
-- Parameters:
--   type - CommodityType object of the commodity to add
--   count - number of commodities
--
-- Returns:
--   success - boolean indicating whether there was enough space on the vessel
--             to store the commodity
---@param type CommodityType
---@param count integer
function CargoManager:AddCommodity(type, count)
	-- TODO: use a cargo volume metric with variable mass instead of fixed 1t == 1m^3
	local required_space = (type.mass or 1) * (count or 1)

	if self:GetFreeSpace() < required_space then
		return false
	end

	self.usedCargoSpace = self.usedCargoSpace + required_space
	self.ship:setprop("usedCargo", self.usedCargoSpace)

	self.usedCargoMass = self.usedCargoMass + required_space
	self.ship:setprop("mass_cap", self.ship.mass_cap + required_space)

	local storage = self.commodities[type.name]

	if not storage then
		storage = { count = 0, life_support = type.life_support }
		self.commodities[type.name] = storage
	end

	storage.count = storage.count + count

	self.ship:UpdateEquipStats()

	-- Notify listeners that the cargo contents have changed
	for _, fn in pairs(self.listeners) do
		fn(type, count)
	end

	return true
end

-- Method: RemoveCommodity
--
-- Remove a specific number of the specified commodity from this cargo manager.
-- Will return the number of commodities removed, even if that number is less
-- than initially desired.
--
-- Parameters:
--   type - CommodityType object of the commodity to remove
--   count - maximum number of commodity items to remove
--
-- Returns:
--   numRemoved - total number of commodity items removed, or 0 if no items
--                were removed from the cargo
---@param type CommodityType
---@param count integer
function CargoManager:RemoveCommodity(type, count)
	local storage = self.commodities[type.name]

	if not storage or storage.count == 0 then
		return 0
	end

	local removed = math.min(storage.count, (count or 1))

	storage.count = storage.count - removed

	-- Remove the storage entry from the ship if the commodity is no longer stored here
	if storage.count == 0 then
		self.commodities[type.name] = nil
	end

	-- TODO: use a cargo volume metric with variable mass instead of fixed 1m^3 == 1t
	local freed_space = (type.mass or 1) * removed
	self.usedCargoSpace = self.usedCargoSpace - freed_space
	self.ship:setprop("usedCargo", self.usedCargoSpace)

	self.usedCargoMass = self.usedCargoMass - freed_space
	self.ship:setprop("mass_cap", self.ship.mass_cap - freed_space)

	self.ship:UpdateEquipStats()

	-- Notify listeners that the cargo contents have changed
	for _, fn in pairs(self.listeners) do
		fn(type, -removed)
	end

	return removed
end

-- Method: CountCommodity
--
-- Returns total amount of a commodity available in this cargo manager.
--
-- Parameters:
--   type - CommodityType object of the commodity to query
---@param type CommodityType
function CargoManager:CountCommodity(type)
	if not self.commodities[type.name] then
		return 0
	end

	return self.commodities[type.name].count
end

-- Method: Commodities
--
-- Return an iterator over { name, count } pairs of commodity cargo in this ship.
function CargoManager:Commodities()
	---@type fun(s: table, k: string): string, integer
	return function(s, k)
		k = next(s, k)
		if not k then return end
		return k, s[k].count
	end, self.commodities, nil
end

-- FORK: cs65 -- CustomCodeDoc/change-sets/cs65-parts-in-the-hold.md. Spare parts lie in the hold beside the goods, in a list of
-- their own: other scripts read the goods and expect a name and a number. Each spare is one EquipType instance, so it keeps its fuel.
-- A part takes the larger of its volume and its mass, because some are heavier than their volume, and the sum is rounded up once.

-- The hold that one part takes, not rounded
---@param part EquipType
function CargoManager.SpaceOfPart(part)
	return math.max(part.mass or 0, part.volume or 0)
end

local function spaceOfParts(parts, more)
	local sum = more or 0
	for _, part in ipairs(parts) do sum = sum + CargoManager.SpaceOfPart(part) end
	return math.ceil(sum - 1e-6)
end

-- Method: GetParts
--
-- The spare parts in the hold. Do not change the list
---@return EquipType[]
function CargoManager:GetParts()
	return self.parts or {} -- a game saved before cs65 has no list
end

-- Method: GetPartsSpace
--
-- The hold that all spare parts take, in whole units
-- 'more' is the space of further ones
---@param more number?
function CargoManager:GetPartsSpace(more)
	return spaceOfParts(self:GetParts(), more)
end

-- Method: HasRoomForPart
--
-- 'leaving' is a part of the hold that makes room for it
---@param part EquipType
---@param leaving EquipType?
function CargoManager:HasRoomForPart(part, leaving)
	local parts = self:GetParts()
	local more = CargoManager.SpaceOfPart(part) - (leaving and CargoManager.SpaceOfPart(leaving) or 0)
	return spaceOfParts(parts, more) - spaceOfParts(parts) <= self:GetFreeSpace()
end

function CargoManager:_PartsChanged(space, mass)
	self.usedCargoSpace = self.usedCargoSpace + space
	self.usedCargoMass = self.usedCargoMass + mass
	self.ship:setprop("usedCargo", self.usedCargoSpace)
	self.ship:setprop("mass_cap", self.ship.mass_cap + mass)
	self.ship:UpdateEquipStats()
end

-- Method: AddPart
--
-- Puts a part into the hold. It must be an instance that is installed nowhere. Returns false if there is no room
---@param part EquipType
function CargoManager:AddPart(part)
	assert(part:isInstance())
	if not self:HasRoomForPart(part) then return false end
	local before = self:GetPartsSpace()
	self.parts = self.parts or {}
	table.insert(self.parts, part)
	self:_PartsChanged(self:GetPartsSpace() - before, part.mass)
	return true
end

-- Method: RemovePart
--
-- Takes a part out of the hold. Returns false if it is not there
---@param part EquipType
function CargoManager:RemovePart(part)
	for n, one in ipairs(self:GetParts()) do
		if one == part then
			local before = self:GetPartsSpace()
			table.remove(self.parts, n)
			self:_PartsChanged(self:GetPartsSpace() - before, -part.mass)
			return true
		end
	end
	return false
end

-- Method: DoLifeSupportChecks
--
-- Check for commodities on this vessel which would perish under the given
-- cargo life-support level.
-- Returns the name of the first commodity found that would perish.
---@param supportLevel integer
---@return string?
function CargoManager:DoLifeSupportChecks(supportLevel)
	for name, info in pairs(self.commodities) do
		if (info.life_support or 0) > supportLevel then
			return name
		end
	end

	return nil
end

-- Method: AddListener
--
-- Register a callback function to be notified when the cargo stored in this manager is changed.
-- The provided key will be used to uniquely identify the callback function and can be used to
-- later remove the event listener.
--
-- The callback function receives two arguments:
--
--   cargoType - an object describing the type of cargo that was added or removed. Usually a CommodityType.
--   count     - a number specifying how many items were added (positive) or removed (negative).
--
-- Parameters:
--   key - a unique value identifying the listener function being added.
--   fn - a callback function following the above format to be notified of any changes in cargo manifest.
function CargoManager:AddListener(key, fn)
	self.listeners[key] = fn
end

-- Method: RemoveListener
--
-- Remove a previously-added listener by providing the same key as was used to register it.
--
-- Parameters:
--   key - a unique value identifiying a listener function previously added.
function CargoManager:RemoveListener(key)
	self.listeners[key] = nil
end

function CargoManager:Serialize()
	return utils.filter_table(self, function(k, v) return k ~= "listeners" end)
end

function CargoManager:Unserialize()
	setmetatable(self, CargoManager.meta)
	self.listeners = {}

	return self
end

Serializer:RegisterClass('CargoManager', CargoManager)

return CargoManager
