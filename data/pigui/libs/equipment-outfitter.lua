-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

local Economy   = require 'Economy'
local Equipment = require 'Equipment'
local EquipSet  = require 'EquipSet'
local Lang      = require 'Lang'
local utils     = require 'utils'
local PlayerState = require 'PlayerState'

local ui = require 'pigui'

local pionillium = ui.fonts.pionillium
local orbiteer = ui.fonts.orbiteer

local colors = ui.theme.colors
local icons = ui.theme.icons
local styles = ui.theme.styles

local Module = require 'pigui.libs.module'
local EquipCard = require 'pigui.libs.equip-card'

local l = Lang.GetResource("ui-core")
local le = Lang.GetResource("equipment-core")
-- FORK: cs65 -- CustomCodeDoc/change-sets/cs65-parts-in-the-hold.md
local SpareParts = require 'SpareParts'
local lsp = Lang.GetResource("module-spareparts")

local compare = function(a, b, invert)
	local n = invert and b - a or a - b
	if n > 0 then
		return colors.compareBetter
	elseif n == 0 then
		return colors.font
	else
		return colors.compareWorse
	end
end


local pigui = require 'Engine'.pigui

local framePadding = ui.rescaleUI(Vector2(10, 12))
local function getCustomButtonHeight()
	return framePadding.y * 2.0 + pionillium.heading.size * 1.5
end

local customButton = function(label, icon, infoText, variant)
	local lineHeight = pionillium.heading.size * 1.5
	local height = lineHeight + framePadding.y * 2.0
	local icon_size = Vector2(lineHeight)
	local size = Vector2(ui.getContentRegion().x, height)
	local rounding = styles.ItemCardRounding

	local iconOffset = framePadding + Vector2(rounding, 0)
	local textOffset = iconOffset   + Vector2(icon_size.x + framePadding.x, pionillium.heading.size * 0.25)
	local fontCol = variant == ui.theme.buttonColors.disabled and colors.fontDisabled or colors.font

	local startPos = ui.getCursorScreenPos()

	variant = variant or ui.theme.buttonColors.dark
	local clicked = false

	ui.withButtonColors(variant, function()
		pigui.PushStyleVar("FramePadding", framePadding)
		pigui.PushStyleVar("FrameRounding", rounding)
		clicked = pigui.Button("##" .. label, size)
		pigui.PopStyleVar(2)
	end)

	if ui.isItemHovered() then
		local tl, br = ui.getItemRect()
		ui.addRectFilled(tl, tl + Vector2(rounding, size.y), fontCol, 4, ui.RoundCornersLeft)
	end

	ui.withFont(pionillium.heading, function()
		ui.addIconSimple(startPos + iconOffset, icon, icon_size, fontCol)
		ui.addText(startPos + textOffset, fontCol, label)

		if infoText then
			local calcSize = ui.calcTextSize(infoText)
			local infoTextOffset = Vector2(size.x - (framePadding.x + calcSize.x), textOffset.y)
			ui.addText(startPos + infoTextOffset, fontCol, infoText)
		else
			local endOffset = size.x - framePadding.x
			local width = ui.getTextLineHeight() / 1.6
			ui.addRectFilled(
				startPos + Vector2(endOffset - width, framePadding.y),
				startPos + Vector2(endOffset, height - framePadding.y),
				variant.normal, 4, ui.RoundCornersNone)
		end
	end)

	return clicked
end

--=============================================================================

local EquipCardAvailable = EquipCard.New()
EquipCardAvailable.tooltipStats = false

---@param data UI.EquipmentOutfitter.EquipData
function EquipCardAvailable:tooltipContents(data, isSelected)
	EquipCard.tooltipContents(self, data, isSelected)
	ui.spacing()

	if data.installed then
		ui.withStyleColors({ Text = colors.fontDim }, function()
			ui.withFont(pionillium.details, function()
				ui.textWrapped(l.EQUIPMENT_ALREADY_INSTALLED_HERE)
			end)
		end)
	end
end

---@class UI.EquipmentOutfitter.EquipData : UI.EquipCard.Data
---@field canInstall boolean
---@field canReplace boolean
---@field outOfStock boolean
---@field available boolean
---@field installed boolean
---@field price number
---@field techLevel number

---@class UI.EquipmentOutfitter.EquipCard : UI.EquipCard
local EquipCardUnavailable = EquipCard.New()

EquipCardUnavailable.tooltipStats = false
EquipCardUnavailable.colors = ui.theme.buttonColors.deselected
EquipCardUnavailable.textColor = ui.theme.styleColors.danger_300

---@param data UI.EquipmentOutfitter.EquipData
function EquipCardUnavailable:tooltipContents(data, isSelected)
	EquipCard.tooltipContents(self, data, isSelected)

	ui.spacing()

	ui.withStyleColors({ Text = self.textColor }, function()
		ui.withFont(pionillium.details, function()

			if data.plan then -- FORK: cs66
				ui.textWrapped(lsp[data.plan.why]:interp(data.plan.about or {}))
			elseif not data.isCompatible then
				ui.textWrapped(l.NOT_SUPPORTED_ON_THIS_SHIP % { equipment = data.name } .. ".")
			elseif not data.canInstall then
				ui.textWrapped(l.NOT_ENOUGH_SPACE_FOR_EQUIPMENT)
			elseif not data.canReplace then
				ui.textWrapped(l.CANNOT_SELL_NONEMPTY_EQUIP)
			elseif data.outOfStock then
				ui.textWrapped(l.ITEM_IS_OUT_OF_STOCK)
			else
				ui.textWrapped(l.YOU_NOT_ENOUGH_MONEY .. ".")
			end

		end)
	end)
end

--=============================================================================

---@class UI.EquipmentOutfitter : UI.Module
---@field New fun(): self
local Outfitter = utils.class("UI.EquipmentOutfitter", Module)

Outfitter.SortKeys = {
	{ id = "name", label = l.NAME_OBJECT },
	{ id = "mass", label = l.MASS },
	{ id = "volume", label = l.VOLUME },
	{ id = "price", label = l.PRICE },
}

---@type table<string, fun(a: UI.EquipmentOutfitter.EquipData, b: UI.EquipmentOutfitter.EquipData): boolean>
Outfitter.SortFuncs = {
	name = function(a, b)
		return a.name < b.name
	end,
	mass = function(a, b)
		return a.equip.mass < b.equip.mass or (a.equip.mass == b.equip.mass and a.name < b.name)
	end,
	volume = function(a, b)
		return a.equip.volume < b.equip.volume or (a.equip.volume == b.equip.volume and a.name < b.name)
	end,
	price = function(a, b)
		return a.price < b.price or (a.price == b.price and a.name < b.name)
	end,
	default = function(a, b)
		-- FORK: cs65. The shop for the hold shows parts with and without a slot in one list
		local x, y = a.equip.slot and a.equip.slot.size or 0, b.equip.slot and b.equip.slot.size or 0
		return x < y or (x == y and a.name < b.name)
	end
}

function Outfitter:Constructor()
	Module.Constructor(self)

	self.ship = nil ---@type Ship
	self.station = nil ---@type SpaceStation
	self.filterSlot = nil ---@type HullConfig.Slot?
	self.replaceEquip = nil ---@type EquipType?
	self.canReplaceEquip = false
	self.canSellEquip = false
	-- FORK: cs65. 'shop': buy into the hold. 'spare': replaceEquip lies in the hold. nil: the places of the ship
	self.holdMode = nil ---@type string?

	self.sortId = nil ---@type string?
	self.sortState = nil ---@type integer?

	self.equipmentList = {} ---@type UI.EquipmentOutfitter.EquipData[]
	self.selectedEquip = nil ---@type UI.EquipmentOutfitter.EquipData?
	self.currentEquip = nil ---@type UI.EquipCard.Data?

	self.compare_stats = nil ---@type { label: string, a: EquipType.UI.Stats?, b: EquipType.UI.Stats? }[]?
end

--==================
-- Helper functions
--==================

function Outfitter:stationHasTech(level)
	if level == "MILITARY" then
		return self.station.techLevel == 11
	end
	return self.station.techLevel >= level
end

-- Override to support e.g. custom equipment shops
---@return EquipType[]
function Outfitter:getAvailableEquipment()
	local shipConfig = self.ship:GetComponent('EquipSet').config
	local slotCount = self.filterSlot and self.filterSlot.count
	if self.holdMode == 'spare' then return {} end -- FORK: cs65

	return utils.map_table(Equipment.new, function(id, equip)

		if not equip.purchasable or not self.station:GetEquipmentStock(equip) then
			return id, nil
		end

		-- FORK: cs65. The hold takes parts for every place
		if self.holdMode then
			if SpareParts.never(equip) then return id, nil end
		elseif not EquipSet.CompatibleWithSlot(equip, self.filterSlot) then
			return id, nil
		end

		-- Instance the equipment item if we need to modify it for the ship it's installed in
		if slotCount or equip.SpecializeForShip then
			equip = equip:Instance()
		end

		-- Some equipment items might change their details based on the ship they're installed in
		if equip.SpecializeForShip then
			equip:SpecializeForShip(shipConfig)
		end

		-- Some slots collapse multiple equipment items into a single logical item
		-- Those slots are treated as all-or-nothing for less confusion
		if slotCount then
			equip:SetCount(slotCount)
		end

		return id, equip
	end)
end

---@param e EquipType
function Outfitter:getStock(e)
	return self.station:GetEquipmentStock(e:GetPrototype())
end

-- Cost of the equipment item if buying
function Outfitter:getBuyPrice(e)
	-- If the item instance has a specific price, use that instead of the station price
	-- TODO: the station should instead have a price modifier that adjusts the price of an equipment item
	return rawget(e, "price") or self.station:GetEquipmentPrice(e:GetPrototype())
end

-- Money gained from equipment item if selling
function Outfitter:getSellPrice(e)
	-- If the item instance has a specific price, use that instead of the station price
	-- TODO: the station should instead have a price modifier that adjusts the price of an equipment item
	return (rawget(e, "price") or self.station:GetEquipmentPrice(e:GetPrototype())) * Economy.BaseResellPriceModifier
end

-- Purchase price of an item less the sale cost of the old item
function Outfitter:getInstallPrice(e)
	return self:getBuyPrice(e) - (self.replaceEquip and self:getSellPrice(self.replaceEquip) or 0)
end

local function fmt_number(val) return ui.Format.Number(val, 0) end
local function fmt_tech_level(val)
	return val == "MILITARY" and l.MILITARY or fmt_number(val)
end

-- Prepend information about the current station's stocking information to an equipment item's detailed stats
---@param data UI.EquipCard.Data
function Outfitter:modifyEquipmentStats(data)
	local stock = self:getStock(data.equip) or 0

	table.insert(data.stats, 1, { l.AVAILABLE_STOCK, icons.cargo_crate, stock, fmt_number })
	table.insert(data.stats, 2, { l.TECH_LEVEL, icons.station_orbital_large, data.equip.tech_level, fmt_tech_level })
end

function Outfitter:buildEquipmentList()
	local equipment = self:getAvailableEquipment()

	---@type EquipType[]
	local equipList = {}

	for _, v in pairs(equipment) do
		table.insert(equipList, v)
	end

	local currentProto = self.replaceEquip and self.replaceEquip:GetPrototype()
	local equipSet = self.ship:GetComponent("EquipSet")
	local money = PlayerState.GetMoney()

	self.currentEquip = self.replaceEquip and EquipCard.getDataForEquip(self.replaceEquip) or nil

	if self.currentEquip then
		self:modifyEquipmentStats(self.currentEquip)
	end

	-- FORK: cs66 -- CustomCodeDoc/change-sets/cs66-fit-from-the-hold.md. The parts in the hold that belong in this place
	local fromHold = {}
	if not self.holdMode then
		for _, part in ipairs(self.ship:GetComponent('CargoManager'):GetParts()) do
			if EquipSet.CompatibleWithSlot(part, self.filterSlot) then fromHold[part] = true; table.insert(equipList, part) end
		end
	end

	self.equipmentList = utils.map_array(equipList, function(equip)
		local data = EquipCard.getDataForEquip(equip, self.replaceEquip)
		---@cast data UI.EquipmentOutfitter.EquipData

		data.price = self:getBuyPrice(equip)
		data.count = self:getStock(equip)

		self:modifyEquipmentStats(data)

		data.noHold = SpareParts.cannotCarry(self.ship, equip) -- FORK: cs65
		if self.holdMode then
			data.isCompatible = true
			data.canInstall = not data.noHold
		elseif self.filterSlot then
			data.isCompatible = EquipSet.CompatibleWithSlot(equip, self.filterSlot)
			data.canInstall = data.isCompatible and equipSet:CanInstallInSlot(self.filterSlot, equip)
		else
			-- For loose install, "compatibility" means "is slotless equipment"
			data.isCompatible = not equip.slot
			data.canInstall = equipSet:CanInstallLoose(equip)
		end

		data.canReplace = not self.replaceEquip or self.canReplaceEquip

		data.outOfStock = data.count <= 0

		data.available = data.canInstall and data.canReplace and not data.outOfStock
		    and money >= self:getInstallPrice(equip)

		-- FORK: cs66
		if fromHold[equip] then
			data.plan = SpareParts.plan(self.ship, self.station, equip, self.filterSlot, self.replaceEquip, function(e) return self:getBuyPrice(e) end)
			if self.replaceEquip and not self.canReplaceEquip and not data.plan.why then data.plan.why = 'OLD_STAYS' end
			data.price, data.count, data.outOfStock = data.plan.cost, equip.count, false
			data.available = not data.plan.why
			data.type = lsp.IN_HOLD
		end

		-- Replace condition widget with price instead
		-- trim leading '$' character since we're drawing it with an icon instead
		data[#data] = { icons.money, ui.Format.Money(data.price):sub(2, -1) }

		if equip:GetPrototype() == currentProto and not data.plan then -- FORK: cs66
			data.type = l.INSTALLED
			data.installed = true
		end

		return data
	end)

	self:sortEquipmentList()
end

function Outfitter:sortEquipmentList()
	local sortFunc = self.sortId and Outfitter.SortFuncs[self.sortId] or Outfitter.SortFuncs.default

	table.sort(self.equipmentList, function(a, b)
		if not a.plan ~= not b.plan then return a.plan ~= nil end -- FORK: cs66. What lies in the hold comes first
		return not sortFunc(a, b) ~= (not self.sortState or self.sortState > 0)
	end)
end

local emptyStats = {}

function Outfitter:buildCompareStats()
	local a = self.selectedEquip and self.selectedEquip.stats or emptyStats
	local b = self.currentEquip and self.currentEquip.stats or emptyStats

	local out = {}

	if a and b then
		local s1 = 1
		local s2 = 1

		-- A bit messy, but essentially inserts the shared prefix of the array
		-- followed by the leftover values from A and then the leftover values
		-- from B.
		while s1 <= #a or s2 <= #b do
			local stat_a = a[s1]
			local stat_b = b[s2]

			if s1 == s2 and stat_a and stat_b and stat_a[1] == stat_b[1] then
				table.insert(out, { label = stat_a[1], a = stat_a, b = stat_b })
				s1 = s1 + 1
				s2 = s2 + 1
			elseif stat_a then
				table.insert(out, { label = stat_a[1], a = stat_a, b = nil })
				s1 = s1 + 1
			elseif stat_b then
				table.insert(out, { label = stat_b[1], a = nil, b = stat_b})
				s2 = s2 + 1
			end
		end
	elseif a then
		out = utils.map_array(a, function(v) return { label = v[1], a = v, b = nil } end)
	elseif b then
		out = utils.map_array(b, function(v) return { label = v[1], a = nil, b = v } end)
	end

	self.compare_stats = out
end

--==================
-- Message handlers
--==================

---@param item UI.EquipmentOutfitter.EquipData
function Outfitter:onSelectItem(item)
	self.selectedEquip = item
	self:buildCompareStats()
end

---@param item EquipType
function Outfitter:onBuyItem(item)
	self.selectedEquip = nil
end

---@param item EquipType
function Outfitter:onSellItem(item)
	self.selectedEquip = nil
end

-- FORK: cs65
function Outfitter:onBuyIntoHold(item)
	self.selectedEquip = nil
end

function Outfitter:onFitSpare(data) -- FORK: cs66
	self.selectedEquip = nil
end

function Outfitter:onTakeOut(item)
	self.selectedEquip = nil
end

function Outfitter:onSetSort(id, state)
	self.sortId = id
	self.sortState = state

	self:sortEquipmentList()
end

function Outfitter:onClose()
	return
end

function Outfitter:refresh()
	self.selectedEquip = nil

	if not self.ship or not self.station then
		self.equipmentList = {}
		return
	end

	self:buildEquipmentList()
	self:buildCompareStats()
end

--==================
-- Render functions
--==================

function Outfitter:drawEquipmentItem(data, isSelected)
	if data.available then
		return EquipCardAvailable:draw(data, isSelected)
	else
		return EquipCardUnavailable:draw(data, isSelected)
	end
end

---@param data UI.EquipmentOutfitter.EquipData
function Outfitter:drawBuyButton(data)
	local icon = icons.autopilot_dock
	local price_text = ui.Format.Money(self:getInstallPrice(data.equip))

	-- TODO: currently, you are prevented from buying a duplicate item
	-- This does not take into account per-item information like item condition (when implemented)
	local can_buy = data.available and not data.installed
	local variant = can_buy and ui.theme.buttonColors.dark or ui.theme.buttonColors.disabled

	if customButton(l.BUY_EQUIP % data, icon, price_text, variant) and data.available then
		self:message("onBuyItem", data.equip)
	end
end

---@param data UI.EquipCard.Data
function Outfitter:drawSellButton(data)
	local icon = icons.autopilot_undock_illegal
	local price_text = ui.Format.Money(self:getSellPrice(data.equip))

	local variant = self.canSellEquip and ui.theme.buttonColors.dark or ui.theme.buttonColors.disabled
	if customButton(l.SELL_EQUIP % data, icon, price_text, variant) and self.canSellEquip then
		self:message("onSellItem", data.equip)
	end
end

-- FORK: cs65. The hold: buy a part into it, and take the installed one out into it. 'why' says why not
local function holdButton(label, icon, info, why)
	local clicked = customButton(label, icon, info, why and ui.theme.buttonColors.disabled or ui.theme.buttonColors.dark)
	if why then ui.setItemTooltip(lsp[why]) end -- the button has no room for a sentence
	return clicked and not why
end

---@param data UI.EquipmentOutfitter.EquipData
function Outfitter:drawBuyIntoHoldButton(data)
	local price = self:getBuyPrice(data.equip)
	local label, info = lsp.BUY_INTO_HOLD:interp({ name = data.name }), ui.Format.Money(price)
	if data.outOfStock or PlayerState.GetMoney() < price then
		customButton(label, icons.cargo_crate, info, ui.theme.buttonColors.disabled)
	elseif holdButton(label, icons.cargo_crate, info, data.noHold) then
		self:message("onBuyIntoHold", data.equip)
	end
end

-- FORK: cs66
---@param data UI.EquipmentOutfitter.EquipData
function Outfitter:drawFitButton(data)
	local plan = data.plan
	local tip = plan.why and lsp[plan.why]:interp(plan.about or {}) or plan.old and lsp.FIT_SWAP:interp({ old = plan.old:GetName() })
	local clicked = customButton(lsp.FIT:interp({ name = data.name }), icons.autopilot_dock, ui.Format.Money(plan.cost), plan.why and ui.theme.buttonColors.disabled or ui.theme.buttonColors.dark)
	if tip then ui.setItemTooltip(tip) end
	if clicked and not plan.why then self:message("onFitSpare", data) end
end

---@param data UI.EquipCard.Data
function Outfitter:drawTakeOutButton(data)
	local why = not self.canSellEquip and 'NOT_WITHOUT' or SpareParts.cannotCarry(self.ship, data.equip)
	if holdButton(lsp.TAKE_OUT:interp({ name = data.name }), icons.cargo_crate, "", why) then
		self:message("onTakeOut", data.equip)
	end
end

function Outfitter:drawSortButton(id, label, state)
	local variant = state and ui.theme.buttonColors.dark or ui.theme.buttonColors.deselected
	local sortIcon = ""

	if state then
		sortIcon = (state > 0 and ui.get_icon_glyph(icons.chevron_up) or ui.get_icon_glyph(icons.chevron_down)) .. " "
	end

	local clicked = ui.button(sortIcon .. label, Vector2(ui.getContentRegion().x, 0), variant, nil, styles.IconButtonPadding)

	if clicked then
		state = (not state and 1) or (state > 0 and -1) or nil

		self:message("onSetSort", state and id, state)
	end
end

function Outfitter:drawSortRow()
	if ui.beginTable("sort", #Outfitter.SortKeys) then
		ui.tableNextRow()

		for i, sort in ipairs(Outfitter.SortKeys) do
			ui.tableSetColumnIndex(i - 1)
			self:drawSortButton(sort.id, sort.label, self.sortId == sort.id and self.sortState or nil)
		end

		ui.endTable()
	end
end

---@param label string
---@param stat_a EquipType.UI.Stats?
---@param stat_b EquipType.UI.Stats?
function Outfitter:renderCompareRow(label, stat_a, stat_b)
	ui.tableNextColumn()
	ui.text(label)

	local icon_size = Vector2(ui.getTextLineHeight())
	local default = type((stat_a or stat_b)[3]) == "number" and 0 or ""
	local cmp_a, cmp_b = 0, 0

	if stat_a then
		cmp_a = stat_a[3] == "MILITARY" and 11 or stat_a[3]
	end
	if stat_b then
		cmp_b = stat_b[3] == "MILITARY" and 11 or stat_b[3]
	end
	local color = compare(cmp_a, cmp_b, (stat_a or stat_b)[5])
		or colors.font

	local icon = (stat_a or stat_b)[2]
	local format = (stat_a or stat_b)[4]

	local val_a = stat_a and format(stat_a[3]) or (default ~= "" and format(default) or default)
	local val_b = stat_b and format(stat_b[3]) or (default ~= "" and format(default) or default)

	ui.tableNextColumn()
	ui.icon(icon, icon_size, colors.font)
	ui.sameLine()

	if stat_a and stat_a[3] == "MILITARY" then
		ui.icon(icons.shield_other, icon_size, color)
	else
		ui.textColored(color, val_a)
	end

	ui.tableNextColumn()
	ui.icon(icon, icon_size, colors.font)
	ui.sameLine()

	if stat_b and stat_b[3] == "MILITARY" then
		ui.icon(icons.shield_other, icon_size, color)
	else
		ui.textColored(color, val_b)
	end
end

function Outfitter:renderCompareStats()
	if self.selectedEquip then
		ui.group(function()
			ui.text(l.SELECTED .. ":")

			ui.withFont(pionillium.heading, function()
				ui.text(self.selectedEquip.name)
			end)
		end)
	end

	if self.currentEquip then
		ui.sameLine()

		ui.group(function()
			ui.textAligned((self.holdMode and lsp.IN_HOLD or l.EQUIPPED) .. ":", 1.0) -- FORK: cs65

			ui.withFont(pionillium.heading, function()
				ui.textAligned(self.currentEquip.name, 1.0)
			end)
		end)
	end

	ui.separator()
	ui.spacing()

	-- Draw the equipment description.
	-- If present, the tooltip is used as a heading followed by the description
	local equip = self.selectedEquip and self.selectedEquip.equip
	              or self.currentEquip and self.currentEquip.equip
	              or nil
	if equip then
		ui.textWrapped(equip:GetDescription())
		local flavour = equip:GetFlavourText()
		if flavour and flavour ~= "" then
			ui.spacing()
			ui.textWrapped(flavour)
		end
	end

	ui.spacing()

	if self.compare_stats then

		if ui.beginTable("##CompareEquipStats", 3) then

			ui.tableSetupColumn("##name", { "WidthStretch" })
			ui.tableSetupColumn("##selected", { "WidthFixed" })
			ui.tableSetupColumn("##current", { "WidthFixed" })

			for _, row in ipairs(self.compare_stats) do
				ui.tableNextRow()
				self:renderCompareRow(row.label, row.a, row.b)
			end

			ui.endTable()

		end -- render equipment stats

	end -- render equipment details

end

function Outfitter:render()

	local spacing = ui.getItemSpacing()
	local panelWidth = (ui.getContentRegion().x - spacing.x * 4.0) / 2

	ui.child("##ListPane", Vector2(panelWidth, 0), function()

		ui.withStyleVars({ FrameRounding = 4 }, function()
			ui.withFont(orbiteer.heading, function()
				if ui.iconButton("back", icons.decrease_thick, l.CLOSE, nil, nil, styles.IconButtonPadding * 1.5) then
					self:message("onClose")
				end

				ui.sameLine()

				ui.alignTextToFramePadding()
				ui.text(self.holdMode == 'shop' and lsp.SHOP or self.holdMode and lsp.ONE_SPARE -- FORK: cs65
					or self.replaceEquip and l.REPLACE_EQUIPMENT or l.AVAILABLE_FOR_PURCHASE)
			end)

			ui.withFont(pionillium.details, function()
				self:drawSortRow()
			end)
		end)


		ui.spacing()

		local buttonLineHeight = 0.0
		local spacing = ui.getItemSpacing()

		-- FORK: cs65. Two buttons for each, and one in the hold
		local buttons = self.holdMode and 1 or 2

		if self.selectedEquip then
			buttonLineHeight = buttonLineHeight + (getCustomButtonHeight() + spacing.y) * (self.selectedEquip.plan and 1 or buttons)
		end

		if self.currentEquip then
			buttonLineHeight = buttonLineHeight + (getCustomButtonHeight() + spacing.y) * buttons
		end

		if buttonLineHeight > 0.0 then
			buttonLineHeight = buttonLineHeight + spacing.y * 2.0
		end

		ui.child("##EquipmentList", Vector2(0, -buttonLineHeight), function()
			for _, data in ipairs(self.equipmentList) do
				local clicked = self:drawEquipmentItem(data, data == self.selectedEquip)

				if clicked then
					self:message("onSelectItem", data)
				end

				local doubleClicked = clicked and ui.isMouseDoubleClicked(0)

				if doubleClicked and data.available then
					if data.plan then -- FORK: cs66
						self:message("onFitSpare", data)
					else
						self:message(self.holdMode and "onBuyIntoHold" or "onBuyItem", data.equip) -- FORK: cs65
					end
				end
			end
		end)

		if self.selectedEquip or self.currentEquip then
			ui.separator()
			ui.spacing()
		end

		if self.selectedEquip then
			if self.selectedEquip.plan then -- FORK: cs66
				self:drawFitButton(self.selectedEquip)
			else
				if not self.holdMode then self:drawBuyButton(self.selectedEquip) end -- FORK: cs65
				self:drawBuyIntoHoldButton(self.selectedEquip)
			end
		end

		if self.currentEquip then
			self:drawSellButton(self.currentEquip)
			if not self.holdMode then self:drawTakeOutButton(self.currentEquip) end -- FORK: cs65
		end

	end)

	ui.sameLine(0, spacing.x * 4)

	local linePos = ui.getCursorScreenPos() - Vector2(spacing.x * 2, 0)
	ui.addLine(linePos, linePos + Vector2(0, ui.getContentRegion().y), ui.theme.styleColors.gray_500, 2.0)

	ui.group(function()
		local scannerSize = Vector2(panelWidth, (ui.getContentRegion().y - ui.getItemSpacing().y) / 2.0)

		ui.child("##EquipmentDetails", Vector2(panelWidth, scannerSize.y), function()

			if self.selectedEquip or self.currentEquip then

				ui.withFont(pionillium.body, function()
					self:renderCompareStats()
				end)

			end

		end)

		self:drawShipSpinner(scannerSize)
	end)

end

function Outfitter:drawShipSpinner(size)
	-- Override this in an owning widget to draw a ship spinner
end

return Outfitter
