-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs76 -- CustomCodeDoc/change-sets/cs76-ship-view.md
--
-- "Ships and parts" in the main menu: every ship, turning, with its engines, its landing gear, its paint, its numbers,
-- and the parts that fit each slot. It needs no game that is running, and changes nothing in one.

local EquipCard = require 'pigui.libs.equip-card'
local EquipSet = require 'EquipSet'
local Engine = require 'Engine'
local Equipment = require 'Equipment'
local Format = require 'Format'
local HullConfig = require 'HullConfig'
local Lang = require 'Lang'
local ModalWindow = require 'pigui.libs.modal-win'
local ModelSkin = require 'SceneGraph.ModelSkin'
local ModelSpinner = require 'PiGui.Modules.ModelSpinner'
local ShipDef = require 'ShipDef'
local ui = require 'pigui'

-- The numbers on the cards of the parts
require 'modules.Equipment.Stats'

local l = Lang.GetResource('module-shipview')
local lui = Lang.GetResource('ui-core')
local le = Lang.GetResource('equipment-core')
local ls = Lang.GetResource('ships')

local colors, icons = ui.theme.colors, ui.theme.icons
local pionillium, orbiteer = ui.fonts.pionillium, ui.fonts.orbiteer

local GEAR = 'gear_down'     -- the name of the animation in every ship model
local GEAR_SECONDS = 3
local DOOR = 'scoop_door'    -- only in a model whose scoop has a door
local ENGINE_SECONDS = 2     -- how long each direction burns when all are shown in turn
local TOUR_SECONDS = 3       -- how long the tour stays at a slot
local G = 9.8106

-- What each choice does to the thrusters. The axes are those of Model::SetThrust: x right, y up, z back.
local ENGINES = {
	{ name = l.ENGINES_OFF },
	{ name = l.ENGINES_FORWARD, linear = Vector3(0, 0, -1) },
	{ name = l.ENGINES_REVERSE, linear = Vector3(0, 0, 1) },
	{ name = l.ENGINES_UP, linear = Vector3(0, 1, 0) },
	{ name = l.ENGINES_DOWN, linear = Vector3(0, -1, 0) },
	{ name = l.ENGINES_LEFT, linear = Vector3(-1, 0, 0) },
	{ name = l.ENGINES_RIGHT, linear = Vector3(1, 0, 0) },
	{ name = l.ENGINES_PITCH, angular = Vector3(1, 0, 0) },
	{ name = l.ENGINES_YAW, angular = Vector3(0, 1, 0) },
	{ name = l.ENGINES_ROLL, angular = Vector3(0, 0, 1) },
}
local ENGINES_IN_TURN = #ENGINES + 1
local engineNames = {}
for i, mode in ipairs(ENGINES) do engineNames[i] = mode.name end
engineNames[ENGINES_IN_TURN] = l.ENGINES_IN_TURN
local NO_THRUST = Vector3(0, 0, 0)

-- The order of the slots. A type that is not here comes last.
local SLOT_ORDER = {}
for i, type in ipairs { 'weapon', 'turret', 'missile_bay', 'missile', 'pylon', 'utility', 'fuel_scoop', 'vehicle_bay',
	'shield', 'hull', 'structure', 'thruster', 'engine', 'hyperdrive', 'sensor', 'computer', 'cabin' } do
	SLOT_ORDER[type] = i
end

local ShipView = { label = l.TITLE, tooltip = l.TOOLTIP }

---@class ShipView.Slot
---@field slot HullConfig.Slot
---@field name string
---@field marked boolean  whether the model has the place of this slot
---@field parts UI.EquipCard.Data[]

local spinner, skin
local ships = {}       ---@type { id: string, name: string }[]
local shipNames = {}
local current = 1      -- the ship, an index of ships
local slots = {}       ---@type ShipView.Slot[]
local selected = nil   ---@type integer?
local scrollToSelected = false
local paint = { Color(200, 200, 200), Color(60, 80, 140), Color(230, 140, 30) }
local pattern, numPatterns = 1, 0
local engines = 2
local engineTime, tourTime = 0, 0
local tour = false
local gearDown, gear = false, 0
local doorOpen, door = false, 0

local function shipDef() return ShipDef[ships[current].id] end

local function baseType(slot) return slot.type:match('^[^.]+') end

local function slotName(slot)
	if slot.i18n_key then return Lang.GetResource(slot.i18n_res)[slot.i18n_key] end
	local type = baseType(slot)
	-- Pioneer has no words for these two
	if type == 'turret' then return l.SLOT_TURRET end
	if type == 'vehicle_bay' then return l.SLOT_VEHICLE_BAY end
	return le[(slot.hardpoint and 'HARDPOINT_' or 'SLOT_') .. type:upper()]
end

-- The parts that a shop could sell for this slot, the smallest first, with the price and the mass that they have in this ship
local function partsFor(slot, config)
	local parts = {}
	for _, equip in pairs(Equipment.new) do
		if equip.purchasable and EquipSet.CompatibleWithSlot(equip, slot) and equip.slot.hardpoint == slot.hardpoint then
			local part = equip:Instance()
			if part.SpecializeForShip then part:SpecializeForShip(config) end
			if slot.count then part:SetCount(slot.count) end
			table.insert(parts, EquipCard.getDataForEquip(part))
		end
	end
	for _, card in ipairs(parts) do card.type = Format.Money(card.equip.price, false) end
	table.sort(parts, function(a, b)
		local x, y = a.equip, b.equip
		if x.slot.size ~= y.slot.size then return x.slot.size < y.slot.size end
		if x.price ~= y.price then return x.price < y.price end
		return a.name < b.name
	end)
	return parts
end

local function selectSlot(index)
	selected, tourTime, scrollToSelected = index, 0, true
end

local function buildSlots()
	local config = HullConfig.GetHullConfig(ships[current].id)
	slots = {}
	for _, slot in pairs(config.slots) do
		table.insert(slots, {
			slot = slot,
			name = slotName(slot),
			marked = slot.tag ~= nil and spinner:hasTag(slot.tag),
			parts = partsFor(slot, config),
		})
	end
	table.sort(slots, function(a, b)
		local x, y = SLOT_ORDER[baseType(a.slot)] or 99, SLOT_ORDER[baseType(b.slot)] or 99
		if x ~= y then return x < y end
		if a.name ~= b.name then return a.name < b.name end
		return a.slot.id < b.slot.id
	end)
	selectSlot(#slots > 0 and 1 or nil)
end

-- Show the ship with its paint. The spinner takes a new copy of the model, so the colors of the flames are set again.
local function refreshModel()
	local def = shipDef()
	skin:SetColors({ primary = paint[1], secondary = paint[2], trim = paint[3] })
	skin:SetDecal(def.manufacturer)
	spinner:setModel(def.modelName, skin, pattern)
	spinner:setThrusterColors(def.id)
end

local function showShip(index)
	current = (index - 1) % #ships + 1
	numPatterns = Engine.GetModel(shipDef().modelName).numPatterns
	pattern = math.min(pattern, math.max(numPatterns, 1))
	refreshModel()
	buildSlots()
end

-- The first time only, because the ships are needed only when somebody looks at them
local function prepare()
	if spinner then return end
	for id, def in pairs(ShipDef) do
		if def.tag == 'SHIP' then table.insert(ships, { id = id, name = ls[def.i18n_key] }) end
	end
	table.sort(ships, function(a, b) return a.name < b.name or a.name == b.name and a.id < b.id end)
	for i, ship in ipairs(ships) do shipNames[i] = ship.name end
	spinner, skin = ModelSpinner(), ModelSkin.New()
	spinner:setBackground(colors.modalBackground)
	showShip(current)
end

-- Move the engines, the landing gear and the tour on
local function advance()
	local seconds = Engine.frameTime

	local mode = engines
	if engines == ENGINES_IN_TURN then
		engineTime = engineTime + seconds
		mode = 2 + math.floor(engineTime / ENGINE_SECONDS) % (#ENGINES - 1)
	end
	spinner:setThrust(ENGINES[mode].linear or NO_THRUST, ENGINES[mode].angular or NO_THRUST)

	local step = seconds / GEAR_SECONDS
	gear = gearDown and math.min(1, gear + step) or math.max(0, gear - step)
	door = doorOpen and math.min(1, door + step) or math.max(0, door - step)
	spinner:setAnimation(GEAR, gear)
	spinner:setAnimation(DOOR, door)

	if tour then
		tourTime = tourTime + seconds
		if tourTime >= TOUR_SECONDS then
			if selected and selected < #slots then selectSlot(selected + 1) else showShip(current + 1) end
		end
	end
	return mode
end

--
-- What is drawn
--

local function row(label, value)
	ui.tableNextRow()
	ui.tableNextColumn()
	ui.text(label)
	ui.tableNextColumn()
	ui.text(value)
end

local function drawNumbers(def)
	if not ui.beginTable('##shipNumbers', 2, { 'NoSavedSettings' }) then return end
	ui.tableSetupColumn('##name', { 'WidthStretch' })
	ui.tableSetupColumn('##value', { 'WidthFixed' })
	local mass = def.hullMass + def.fuelTankMass
	local function acceleration(direction) return Format.AccelG(def.linearThrust[direction] / (G * 1000 * mass)) end
	local drive = Equipment.new['hyperspace.hyperdrive_' .. def.hyperdriveClass]
	row(lui.PRICE, def.basePrice > 0 and Format.Money(def.basePrice, false) or l.NOT_FOR_SALE)
	row(lui.WEIGHT_EMPTY, Format.MassTonnes(def.hullMass))
	row(lui.FUEL_WEIGHT, Format.MassTonnes(def.fuelTankMass))
	row(lui.CARGO_SPACE, ui.Format.Cargo(def.cargo))
	row(lui.EQUIPMENT_CAPACITY, ui.Format.Volume(def.equipCapacity))
	row(lui.FORWARD_ACCEL_EMPTY, acceleration('FORWARD'))
	row(lui.REVERSE_ACCEL_EMPTY, acceleration('REVERSE'))
	row(lui.UP_ACCEL_EMPTY, acceleration('UP'))
	row(lui.DELTA_V_EMPTY, string.format('%d km/s', def.effectiveExhaustVelocity * math.log(mass / def.hullMass) / 1000))
	row(lui.HYPERDRIVE_FITTED, drive and drive:GetName() or lui.NONE)
	row(lui.ATMO_PRESS_LIMIT, string.format('%d atm', def.atmosphericPressureLimit))
	row(lui.MINIMUM_CREW, tostring(def.minCrew))
	row(lui.MAXIMUM_CREW, tostring(def.maxCrew))
	ui.endTable()
end

local function drawPaint()
	for i = 1, 3 do
		if i > 1 then ui.sameLine() end
		local changed, color = ui.colorEdit('##paint' .. i, paint[i], { 'NoAlpha', 'NoInputs' })
		if changed then
			paint[i] = color
			refreshModel()
		end
	end
	ui.sameLine()
	if ui.button(lui.RANDOM_COLORS) then
		for i = 1, 3 do paint[i] = Color(Engine.rand:Integer(0, 255), Engine.rand:Integer(0, 255), Engine.rand:Integer(0, 255)) end
		refreshModel()
	end
	if numPatterns > 1 then
		local step = 0
		if ui.button('<##pattern') then step = -1 end
		ui.sameLine()
		ui.text(lui.PATTERN .. ' ' .. pattern .. '/' .. numPatterns)
		ui.sameLine()
		if ui.button('>##pattern') then step = 1 end
		if step ~= 0 then
			pattern = (pattern - 1 + step) % numPatterns + 1
			refreshModel()
		end
	end
end

local function drawShipColumn()
	if ui.button('<##ship') then showShip(current - 1) end
	ui.sameLine()
	ui.nextItemWidth(ui.getContentRegion().x - ui.calcButtonSize('>').x - ui.getItemSpacing().x)
	local changed, index = ui.combo('##ships', current - 1, shipNames)
	if changed then showShip(index + 1) end
	ui.sameLine()
	if ui.button('>##ship') then showShip(current + 1) end

	local def = shipDef()
	ui.withFont(orbiteer.heading, function() ui.text(ls[def.i18n_key]) end)
	ui.text(lui[def.shipClass:upper()] or '')
	ui.separator()
	drawNumbers(def)
	ui.separator()
	drawPaint()
end

-- A ring at the place of each slot on the hull. The place can be behind the hull, so a ring on the far side is dim.
local function drawMarkers(corner)
	local mouse, overModel = ui.getMousePos(), ui.isItemHovered()
	local radius = pionillium.body.size * 0.35
	for i, entry in ipairs(slots) do
		if entry.marked then
			local at = corner + spinner:getTagPos(entry.slot.tag)
			local front = spinner:isTagInFront(entry.slot.tag)
			local hovered = overModel and (mouse - at):length() < radius * 1.5
			if i == selected then
				ui.addCircle(at, radius * 1.6, colors.alertYellow, 24, 3)
				ui.addTextShadowed(at + Vector2(radius * 2.2, -pionillium.body.size / 2), colors.alertYellow, entry.name, colors.modalBackground)
			else
				ui.addCircle(at, radius, front and colors.white or colors.fontDim, 16, front and 2 or 1)
			end
			if hovered then
				ui.setTooltip(entry.name)
				if ui.isMouseClicked(0) then selectSlot(i) end
			end
		end
	end
end

local function drawModelColumn()
	local controls = (ui.getButtonHeight(pionillium.body) + ui.getItemSpacing().y) * 2
	local corner = ui.getCursorScreenPos()
	spinner:setSize(ui.getContentRegion() - Vector2(0, controls))
	spinner:draw()
	drawMarkers(corner)

	local changed, value = ui.checkbox(l.TURN, spinner.spinning)
	if changed then spinner.spinning = value end
	ui.sameLine()
	if spinner:hasAnimation(GEAR) then
		changed, value = ui.checkbox(l.LANDING_GEAR, gearDown)
		if changed then gearDown = value end
		ui.sameLine()
	end
	if spinner:hasAnimation(DOOR) then
		changed, value = ui.checkbox(l.SCOOP_DOOR, doorOpen)
		if changed then doorOpen = value end
		ui.sameLine()
	end
	ui.text(l.ENGINES)
	ui.sameLine()
	ui.nextItemWidth(ui.getContentRegion().x)
	local index
	changed, index = ui.combo('##engines', engines - 1, engineNames)
	if changed then engines, engineTime = index + 1, 0 end
	ui.withFont(pionillium.details, function() ui.textColored(colors.fontDim, l.HINT) end)
end

local function drawSlotList()
	for i, entry in ipairs(slots) do
		local slot = entry.slot
		local size = 'S' .. slot.size .. (slot.count and ' x' .. slot.count or '')
		local mark = entry.marked and 'o  ' or '    '
		if ui.selectable(mark .. entry.name .. '  ' .. size .. '##' .. slot.id, i == selected, {}) then selectSlot(i) end
		if i == selected and scrollToSelected then
			ui.setScrollHereY(0.5)
			scrollToSelected = false
		end
	end
end

local function drawParts()
	local entry = selected and slots[selected]
	if not entry then return end
	ui.withFont(pionillium.heading, function() ui.text(entry.name) end)
	if entry.slot.hardpoint and not entry.marked then ui.textWrapped(l.NO_PLACE) end
	if #entry.parts == 0 then ui.textWrapped(l.NO_PARTS) end
	for i, card in ipairs(entry.parts) do
		ui.withID('part' .. i, function() EquipCard:draw(card, false) end)
	end
end

local function drawSlotColumn()
	local changed, value = ui.checkbox(l.TOUR, tour)
	if changed then tour, tourTime = value, 0 end
	ui.child('##slots', Vector2(0, ui.getContentRegion().y * 0.45), drawSlotList)
	ui.separator()
	ui.child('##parts', Vector2(0, 0), drawParts)
end

local window
window = ModalWindow.New('ShipView', function()
	advance()
	ui.withFont(pionillium.body, function()
		local size = ui.getContentRegion() - Vector2(0, ui.getButtonHeight(pionillium.body) + ui.getItemSpacing().y)
		local side, partsSide = size.x * 0.25, size.x * 0.30
		local middle = size.x - side - partsSide - 2 * ui.getItemSpacing().x
		ui.child('##ship', Vector2(side, size.y), drawShipColumn)
		ui.sameLine()
		ui.child('##model', Vector2(middle, size.y), { 'NoScrollbar', 'NoScrollWithMouse' }, drawModelColumn)
		ui.sameLine()
		ui.child('##slotsAndParts', Vector2(partsSide, size.y), drawSlotColumn)
		if ui.button(lui.CLOSE) then window:close() end
	end)
end, function(_, drawPopup)
	ui.setNextWindowSize(Vector2(ui.screenWidth, ui.screenHeight) * 0.92, 'Always')
	ui.setNextWindowPosCenter('Always')
	ui.withStyleColors({ PopupBg = colors.modalBackground }, drawPopup)
end)

function ShipView.open()
	prepare()
	window:open()
end

function ShipView.close() window:close() end

-- For the test in CustomCodeBuildScripts/tests/ship-view.sh
function ShipView.state()
	return { ships = ships, current = current, slots = slots, selected = selected, spinner = spinner, gear = gear, pattern = pattern }
end
ShipView.show = showShip
ShipView.select = selectSlot
function ShipView.set(what)
	if what.engines then engines, engineTime = what.engines, 0 end
	if what.tour ~= nil then tour, tourTime = what.tour, 0 end
	if what.gearDown ~= nil then gearDown = what.gearDown end
	if what.doorOpen ~= nil then doorOpen = what.doorOpen end
end

return ShipView

-- Change log (oldest first)
-- 2026-12-30 - cs76: first version, with a switch for the scoop door.
