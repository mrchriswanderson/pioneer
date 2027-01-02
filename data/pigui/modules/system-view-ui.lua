-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

local Game = require 'Game'
local Engine = require 'Engine'
local Event = require 'Event'
local Lang = require 'Lang'
local ui = require 'pigui'
local Constants = _G.Constants

local Vector2 = _G.Vector2
local lc = Lang.GetResource("core")
local luc = Lang.GetResource("ui-core")
local layout = require 'pigui.libs.window-layout'
local Sidebar = require 'pigui.libs.sidebar'

local systemEconView = require 'pigui.modules.system-econ-view'.New()
local FindMyShip = require 'pigui.modules.find-my-ship' -- FORK: cs38 -- CustomCodeDoc/change-sets/cs38-find-my-ship.md
local AiButton = require 'pigui.modules.ai-button' -- FORK: cs55 -- CustomCodeDoc/change-sets/cs55-ai-button.md

local Destination = require 'pigui.modules.destination' -- FORK: cs57 -- CustomCodeDoc/change-sets/cs57-destination.md
local ObjectData = require 'pigui.modules.object-data' -- FORK: cs96 -- CustomCodeDoc/change-sets/cs96-data-panel.md
local ObjectPanel = require 'pigui.modules.object-panel' -- FORK: cs96

local player = nil
local colors = ui.theme.colors
local icons = ui.theme.icons
local styles = ui.theme.styles

local systemView = Game and Game.systemView -- for hot-reload

local indicatorSize = Vector2(30, 30)
local bodyIconSize = Vector2(18, 18)

local selectedObject -- object, centered in SystemView

local hudfont = ui.fonts.pionillium.small
local hudfont_highlight = ui.fonts.pionillium.medium
local detailfont = ui.fonts.pionillium.medium
local winfont = ui.fonts.pionillium.medlarge

local atlasfont = ui.fonts.pionillium.medium
local atlasfont_highlight = ui.fonts.pionillium.medlarge

local atlas_line_length = ui.rescaleUI(24)
local atlas_label_offset = ui.rescaleUI(Vector2(12, -8))

local comboStyle = require 'pigui.styles'.combo

--load enums Projectable::types and Projectable::bases in one table "Projectable"
local Projectable = {}
for _, key in pairs(Constants.ProjectableTypes) do Projectable[key] = Engine.GetEnumValue("ProjectableTypes", key) end
for _, key in pairs(Constants.ProjectableBases) do Projectable[key] = Engine.GetEnumValue("ProjectableBases", key) end

-- all colors, used in this module
local svColor = {
	COMBAT_TARGET = colors.combatTarget,
	FONT = colors.font,
	GRID = colors.systemMapGrid,
	GRID_LEG = colors.systemMapGridLeg,
	LAGRANGE = colors.systemMapLagrangePoint,
	NAV_TARGET = colors.navTarget,
	OBJECT = colors.systemMapObject,
	PLANNER = colors.systemMapPlanner,
	PLANNER_ORBIT = colors.systemMapPlannerOrbit,
	PLAYER = colors.systemMapPlayer,
	PLAYER_ORBIT = colors.systemMapPlayerOrbit,
	SELECTED = ui.theme.colors.font,
	SELECTED_SHIP_ORBIT = colors.systemMapSelectedShipOrbit,
	SHIP = colors.systemMapShip,
	SHIP_ORBIT = colors.systemMapShipOrbit,
	SYSTEMBODY = colors.systemMapSystemBody,
	SYSTEMBODY_ICON = colors.systemMapSystemBodyIcon,
	SYSTEMBODY_ORBIT = colors.systemMapSystemBodyOrbit,
	UNKNOWN = colors.unknown
}

-- button states
local colorset = ui.theme.buttonColors

local buttonState = {
	[true]        = {                                  state = colorset.default },
	[false]       = {                                  state = colorset.transparent },
	DISABLED      = {                                  state = colorset.dark }
}

--- @param s string A string to test
--- @return boolean if string "s" is nil or the empty string
local function isEmptyString(s)
	return s == nil or s == ""
end

--- A helper-class to represent a combo dropdown state used to control the
--- visibility of something in the system view. Whenever the update() function
--- is called the visibility of the managed item is updated in the system view.
--- Options in the drop-down map to direct systemview visibility settings and
--- optionally there is support for a separate on/off toggle as well.
local SystemViewComboState = {
	new = function(self, o)
		o = o or {}
		setmetatable(o, self)
		self.__index = self
		return o
	end,

	--- The currently selected item
	selectedItem = 0,
	--- The human-readable strings to be displayed in the combo box
	items = {
	},
	--- The system view display modes corresponding to each item in items.
	displayModes = {
	},
	--- Whether the system view item should be displayed or not. This is only
	--- used when "displayModeOff" is not nil or empty.
	--- If "displayModeOff" is nil or empty, the "Off" system view mode should
	--- be part of "displayModes".
	doDisplay = false,
	--- The system view setting for when the item should not be displayed. When
	--- this is set, "configKeyDoDisplay" should also be set in order to
	--- correctly save the configuration.
	displayModeOff = nil,

	--- The game configuration key
	configKeySelectedItem = "",
	--- FORK: cs97 -- the item from the start, when nothing is saved under the key. Only with it the saved number is the item + 1
	startItem = nil,
	--- The game configuration key for doDisplay, should only be set if
	--- "displayModeOff" has been set.
	configKeyDoDisplay = nil,

	-- Returns the currently-selected mode
	getMode = function(self)
		if not self.doDisplay and not isEmptyString(self.displayModeOff) then
			return self.displayModeOff
		end
		return self.displayModes[self.selectedItem+1]
	end,

	-- update current mode and update the system view
	update = function(self, args)
		if args.doDisplay ~= nil then
			self.doDisplay = args.doDisplay
		end
		self.selectedItem = args.selectedItem or self.selectedItem
		systemView:SetVisibility(self:getMode())
	end,

	-- loads the configuration and applies it
	loadConfig = function(self)
		local selectedItemSetting = Game.GetConfigInt("SystemView", self.configKeySelectedItem)
		if self.startItem then selectedItemSetting = selectedItemSetting > 0 and selectedItemSetting - 1 or self.startItem end -- FORK: cs97
		local doDisplaySetting = false
		if not isEmptyString(self.configKeyDoDisplay) then
			doDisplaySetting = Game.GetConfigBool("SystemView", self.configKeyDoDisplay)
		end
		self:update{
			doDisplay = doDisplaySetting,
			selectedItem = selectedItemSetting
		}
	end,

	-- saves the configuration
	saveConfig = function(self)
		Game.SetConfigInt("SystemView", self.configKeySelectedItem, self.selectedItem + (self.startItem and 1 or 0)) -- FORK: cs97
		if not isEmptyString(self.configKeyDoDisplay) then
			Game.SetConfigBool("SystemView", self.configKeyDoDisplay, self.doDisplay)
		end
	end,

	--- Toggle visibility on/off
	--- This function is only active if the "displayModeOff" member is set
	toggleDisplay = function(self)
		self:update{doDisplay = not self.doDisplay}
	end
}

local shipDisplayMode = SystemViewComboState:new{
	items = {
		lc.SHIPS_DISPLAY_MODE_SHIPS_ONLY,
		lc.SHIPS_DISPLAY_MODE_SHIPS_ORBITS,
		'Ships, Path of the Clicked One' -- FORK: cs97 -- CustomCodeDoc/change-sets/cs97-calm-map.md
	},
	displayModes = {
		"SHIPS_ON",
		"SHIPS_ORBITS",
		"SHIPS_SELECTED_ORBIT" -- FORK: cs97
	},
	displayModeOff = "SHIPS_OFF",
	configKeySelectedItem = "ShipDisplayChoice", -- FORK: cs97 -- a new name, so that the new choice counts for everybody (Chris). It was "ShipDisplayMode"
	startItem = 2, -- FORK: cs97
	configKeyDoDisplay = "ShipDisplayModeOn"
}

local cloudDisplayMode = SystemViewComboState:new{
	items = {
		lc.HYPERSPACE_CLOUDS_DISPLAY_MODE_ALL,
		lc.HYPERSPACE_CLOUDS_DISPLAY_MODE_ARRIVAL_ONLY,
		lc.HYPERSPACE_CLOUDS_DISPLAY_MODE_DEPARTURE_ONLY
	},
	displayModes = {
		"CLOUDS_ON",
		"CLOUDS_ARRIVAL",
		"CLOUDS_DEPARTURE"
	},
	displayModeOff = "CLOUDS_OFF",
	configKeySelectedItem = "CloudDisplayMode",
	configKeyDoDisplay = "CloudDisplayModeOn"
}

local gridDisplayMode = SystemViewComboState:new{
	items = {
		lc.GRID_DISPLAY_MODE_OFF,
		lc.GRID_DISPLAY_MODE_GRID_ONLY,
		lc.GRID_DISPLAY_MODE_GRID_AND_LEGS
	},
	displayModes = {
		"GRID_OFF",
		"GRID_ON",
		"GRID_AND_LEGS"
	},
	configKeySelectedItem = "GridDisplayMode",
}

local l4l5DisplayMode = SystemViewComboState:new{
	items = {
		lc.L4L5_DISPLAY_MODE_OFF,
		lc.L4L5_DISPLAY_MODE_ICONS_ONLY,
		lc.L4L5_DISPLAY_MODE_ICONS_AND_TEXT
	},
	displayModes = {
		"LAG_OFF",
		"LAG_ICON",
		"LAG_ICONTEXT"
	},
	configKeySelectedItem = "L4L5DisplayMode",
}

local onGameStart = function ()
	--connect to class SystemView
	systemView = Game.systemView
	--export several colors to class SystemView (only those which mentioned in the enum SystemViewColorIndex)
	for _, key in pairs(Constants.SystemViewColorIndex) do
		systemView:SetColor(key, svColor[key])
	end
	-- update visibility states
	shipDisplayMode:loadConfig()
	cloudDisplayMode:loadConfig()
	gridDisplayMode:loadConfig()
	l4l5DisplayMode:loadConfig()
end

local onGameEnd = function ()
	-- save visibility states
	shipDisplayMode:saveConfig()
	cloudDisplayMode:saveConfig()
	gridDisplayMode:saveConfig()
	l4l5DisplayMode:saveConfig()
	Engine.SaveSettings()
end

local onEnterSystem = function (ship)
	Game.systemView:SetVisibility("RESET_VIEW");
end

-- all windows in this view
local Windows = {
	systemName = layout.NewWindow("SystemMapSystemName"),
	edgeButtons = layout.NewWindow("SystemMapEdgeButtons"),
	timeButtons = layout.NewWindow("SystemMapTimeButtons"),
	unexplored = layout.NewWindow("SystemMapUnexplored"),
	notNow = layout.NewWindow("SystemMapNotNow") -- FORK: cs97
}

Windows.systemName.style_colors["WindowBg"] = colors.transparent

local systemViewLayout = layout.New(Windows)
systemViewLayout.mainFont = winfont

local leftSidebar = Sidebar.New("##SystemMapLeft", "left")
local rightSidebar = Sidebar.New("##SystemMapRight", "right")

local systemOverviewWidget = require 'pigui.modules.system-overview-window'.New()
systemOverviewWidget.visible = true

function systemOverviewWidget:onBodySelected(sBody)
	systemView:SetSelectedObject(Projectable.OBJECT, Projectable.SYSTEMBODY, sBody)
end

function systemOverviewWidget:onBodyDoubleClicked(sBody)
	systemView:ViewSelectedObject()
end

--
-- Helper functions
--

local function showDvLine(leftIcon, resetIcon, rightIcon, key, Formatter, leftTooltip, resetTooltip, rightTooltip)
	local wheel = function()
		if ui.isItemHovered() then
			local w = ui.getMouseWheel()
			if w ~= 0 then
				systemView:TransferPlannerAdd(key, w * 10)
			end
		end
	end
	local id =  "##" .. key

	local press = ui.mainMenuButton(leftIcon, leftTooltip..id)
	if press or (key ~= "factor" and ui.isItemActive()) then
		systemView:TransferPlannerAdd(key, -10)
	end
	wheel()
	ui.sameLine()
	if ui.mainMenuButton(resetIcon, resetTooltip..id) then
		systemView:TransferPlannerReset(key)
	end
	wheel()
	ui.sameLine()
	press = ui.mainMenuButton(rightIcon, rightTooltip..id)
	if press or (key ~= "factor" and ui.isItemActive()) then
		systemView:TransferPlannerAdd(key, 10)
	end
	wheel()
	ui.sameLine()
	local speed, speed_unit = Formatter(systemView:TransferPlannerGet(key))
	ui.text(speed .. " " .. speed_unit)
	return 0
end

local time_selected_button_icon = icons.time_center

-- FORK: cs38 -- the map shows the ship where it is now
function FindMyShip.onFound()
	selectedObject = Game.player
	time_selected_button_icon = icons.time_center
end

local function timeButton(icon, tooltip, factor)
	if ui.mainMenuButton(icon, tooltip) then
		time_selected_button_icon = icon
	end
	local active = ui.isItemActive()
	if active then
		systemView:AccelerateTime(factor)
	end
	ui.sameLine()
	return active
end

-- FORK: cs96 -- the lines about the selected object were here. They are in object-data.lua, for the flight screen too

local _getBodyIcon = require 'pigui.modules.flight-ui.body-icons'
local function getBodyIcon(obj, forWorld, isOrrery)
	if obj.type == Projectable.APOAPSIS then return icons.apoapsis
	elseif obj.type == Projectable.PERIAPSIS then return icons.periapsis
	elseif obj.type == Projectable.L4 then return icons.lagrange_marker
	elseif obj.type == Projectable.L5 then return icons.lagrange_marker
	elseif obj.base == Projectable.PLAYER or obj.base == Projectable.PLANNER then
		local shipClass = obj.ref:GetShipClass()
		if icons[shipClass] then
			return icons[shipClass]
		else
			return icons.ship
		end
	elseif forWorld and not isOrrery and obj.ref.superType ~= "STARPORT" and obj.ref.type ~= "PLANET_ASTEROID" then
		return icons.empty
	else
		return _getBodyIcon(obj.ref, forWorld)
	end
end


--
-- The sidebar views
--

---@type UI.Sidebar.Module
local overviewView = {
	showInHyperspace = false,
	icon = icons.system_overview,
	tooltip = luc.TOGGLE_OVERVIEW_WINDOW,
	exclusive = true,

	drawTitle = function()
		if Windows.unexplored.visible then
			ui.text(lc.UNEXPLORED_SYSTEM_NO_SYSTEM_VIEW)
		else
			systemOverviewWidget:displaySidebarTitle(systemView:GetSystem())
		end
	end,

	drawBody = function()
		local system = systemView:GetSystem() ---@type StarSystem
		if not system or Windows.unexplored.visible then
			return
		end

		systemOverviewWidget:displaySearch()

		systemOverviewWidget.size.y = math.max(ui.getContentRegion().y, ui.screenHeight / 1.6)

		local root = system.rootSystemBody
		local selected = { [systemView:GetSelectedObject().ref or 0] = true }

		systemOverviewWidget:display(Game.system, root, selected)
	end
}

---@type UI.Sidebar.Module
local economyView = {
	showInHyperspace = false,
	icon = icons.money,
	tooltip = luc.ECONOMY_TRADE,
	exclusive = true,

	drawTitle = function()
		ui.text(luc.ECONOMY_TRADE)
	end,

	drawBody = function()
		local selected = systemView:GetSelectedObject().ref ---@type SystemBody?
		local docked = Game.player:GetDockedWith()
		local current

		if docked then
			if not selected or not selected.isStation then
				selected = docked:GetSystemBody()
			else
				current = docked:GetSystemBody()
			end
		end

		if not selected or not selected.isStation then
			systemEconView:drawSystemComparison(systemView:GetSystem())
		else
			systemEconView:drawStationComparison(selected, current)
		end
	end
}

---@type UI.Sidebar.Module
local settingsView = {
	icon = icons.settings,
	tooltip = luc.SETTINGS,
	title = luc.SETTINGS,

	drawBody = function(self)
		if systemView:GetDisplayMode() == "Orrery" then
			comboStyle:withStyle(function()
				local c,ret

				ui.text(lc.SHIPS_DISPLAY_MODE)
				c,ret = ui.combo("##Ships", shipDisplayMode.selectedItem, shipDisplayMode.items)
				if c then
					shipDisplayMode:update{selectedItem = ret}
				end

				ui.text(lc.L4L5_DISPLAY_MODE)
				c,ret = ui.combo("##LagrangePoint", l4l5DisplayMode.selectedItem, l4l5DisplayMode.items)
				if c then
					l4l5DisplayMode:update{selectedItem = ret}
				end

				ui.text(lc.GRID_DISPLAY_MODE)
				c,ret = ui.combo("##Grid", gridDisplayMode.selectedItem, gridDisplayMode.items)
				if c then
					gridDisplayMode:update{selectedItem = ret}
				end

				ui.text(lc.HYPERSPACE_CLOUDS_DISPLAY_MODE)
				c,ret = ui.combo("##Cloud", cloudDisplayMode.selectedItem, cloudDisplayMode.items)
				if c then
					cloudDisplayMode:update{selectedItem = ret}
				end
			end)
		end
	end
}

-- FORK: cs96 -- what a click on it does on the flight screen
local function setTarget(body)
	if body:IsShip() or body:IsMissile() then
		if player:GetNavTarget() == body then player:SetNavTarget(nil) end
		player:SetCombatTarget(body)
	else
		player:SetNavTarget(body)
	end
	ui.playSfx("OK")
end

---@type UI.Sidebar.Module
local infoView = {
	icon = icons.info,
	tooltip = lc.OBJECT_INFO,
	showInHyperspace = false,
	--exclusive = true,

	drawTitle = function()
		local obj = systemView:GetSelectedObject()
		if obj ~= nil and obj.ref ~= nil then
			local isSystemBody = obj.base == Projectable.SYSTEMBODY
			local body = obj.ref
			ui.text(ui.get_icon_glyph(getBodyIcon(obj)) .. " " .. (isSystemBody and body.name or body.label))
		end
	end,

	drawBody = function()
		local obj = systemView:GetSelectedObject()

		if obj ~= nil and obj.ref ~= nil then
			local body = obj.ref

			-- FORK: cs96 -- the same lines as on the flight screen
			local data = ObjectData.of(body)
			ui.textWrapped(data.kind)
			ui.separator()
			ui.spacing()
			if data.body and math.abs((systemView:GetOrbitPlannerTime() or Game.time) - Game.time) > 60 then ui.textColored(colors.fontDim, 'Distance, speed and orbit are for now') end -- the map shows another time
			ObjectPanel.draw(data, ui.getContentRegion().x - ui.getWindowPadding().x, true)
			if data.body and data.body ~= player then
				ui.spacing()
				if ui.button('Set as target') then setTarget(data.body) end
				ui.sameLine()
				ObjectPanel.flyButton(data.body)
			end
		else
			ui.textColored(colors.fontDim, lc.SELECT_A_TARGET .. "...")
		end
	end
}

---@type UI.Sidebar.Module
local plannerView = {
	icon = icons.semi_major_axis,
	tooltip = lc.ORBIT_PLANNER,
	title = lc.ORBIT_PLANNER,
	disabled = false,

	drawBody = function(self)
		showDvLine(icons.decrease, icons.delta, icons.increase, "factor", function(i) return i, "x" end, luc.DECREASE, lc.PLANNER_RESET_FACTOR, luc.INCREASE)
		showDvLine(icons.decrease, icons.clock, icons.increase, "starttime",
			function(_)
				local now = Game.time
				local start = systemView:GetOrbitPlannerStartTime()
				if start then
					return ui.Format.Duration(math.floor(start - now)), ""
				else
					return lc.NOW, ""
				end
			end,
			luc.DECREASE, lc.PLANNER_RESET_START, luc.INCREASE)
		showDvLine(icons.decrease, icons.orbit_prograde, icons.increase, "prograde", ui.Format.SpeedUnit, luc.DECREASE, lc.PLANNER_RESET_PROGRADE, luc.INCREASE)
		showDvLine(icons.decrease, icons.orbit_normal, icons.increase, "normal", ui.Format.SpeedUnit, luc.DECREASE, lc.PLANNER_RESET_NORMAL, luc.INCREASE)
		showDvLine(icons.decrease, icons.orbit_radial, icons.increase, "radial", ui.Format.SpeedUnit, luc.DECREASE, lc.PLANNER_RESET_RADIAL, luc.INCREASE)
	end
}

table.insert(leftSidebar.modules, infoView)
table.insert(leftSidebar.modules, economyView)
table.insert(leftSidebar.modules, settingsView)

table.insert(rightSidebar.modules, overviewView)
table.insert(rightSidebar.modules, plannerView)

--
-- Window functions
--

-- FORK: cs97 -- one click on a time button stops the map's clock, and then everything on the map is from another time. That was not to be seen (B-407)
function Windows.notNow.ShouldShow()
	return systemView:GetDisplayMode() == 'Orrery' and not systemView:IsRealTime()
end

function Windows.notNow.Dummy() ui.text('') end

function Windows.notNow.Show()
	local shift = systemView:GetOrbitPlannerTime() - Game.time
	local time = Destination.duration(math.abs(shift))
	ui.textColored(colors.alertYellow, shift > 0 and 'This map shows the future, in ' .. time or 'This map shows the past, ' .. time .. ' ago')
	ui.sameLine()
	if ui.button('Back to now') then
		time_selected_button_icon = icons.time_center
		systemView:AccelerateTime(nil)
	end
	if systemView:DrawsPlayerNow() then ui.text('Your engines run, so your ship stays where it is now') end
end

function Windows.edgeButtons.ShouldShow()
	return true
end

function Windows.timeButtons.ShouldShow()
	return systemView:GetDisplayMode() == 'Orrery'
end

function Windows.edgeButtons.Show()
	local isCurrent = systemView:GetSystemSelectionMode() == "CURRENT_SYSTEM"
	local isOrrery = systemView:GetDisplayMode() == "Orrery"

	ui.horizontalGroup(function()
		-- system selection button (current/selected)
		if not isCurrent and ui.mainMenuButton(icons.planet_grid, luc.HUD_BUTTON_SWITCH_TO_CURRENT_SYSTEM) then
			systemView:SetSystemSelectionMode("CURRENT_SYSTEM")
		end
		if isCurrent and ui.mainMenuButton(icons.galaxy_map, luc.HUD_BUTTON_SWITCH_TO_SELECTED_SYSTEM) then
			systemView:SetSystemSelectionMode("SELECTED_SYSTEM")
		end

		FindMyShip.button() -- FORK: cs38

		-- view control buttons (reset, rotate, zoom)
		if ui.mainMenuButton(icons.reset_view, luc.RESET_ORIENTATION_AND_ZOOM) then
			systemView:SetVisibility("RESET_VIEW")
		end
		if isOrrery then
			ui.mainMenuButton(icons.rotate_view, luc.ROTATE_VIEW)
		else
			ui.mainMenuButton(icons.distance, luc.TRANSLATE_VIEW)
		end
		systemView:SetRotateMode(ui.isItemActive())
		ui.mainMenuButton(icons.search_lens, luc.ZOOM)
		systemView:SetZoomMode(ui.isItemActive())

		-- view settings buttons
		if isOrrery then
			ui.spacing()
			if ui.mainMenuButton(icons.ships_no_orbits, lc.SHIPS_DISPLAY_MODE_TOGGLE, buttonState[shipDisplayMode.doDisplay].state) then
				shipDisplayMode:toggleDisplay()
			end
			if ui.mainMenuButton(icons.hyperspace, lc.HYPERSPACE_CLOUDS_DISPLAY_MODE_TOGGLE, buttonState[cloudDisplayMode.doDisplay].state) then
				cloudDisplayMode:toggleDisplay()
			end
		end

		AiButton.button() -- FORK: cs55
	end)
end

-- time conntrol buttons
function Windows.timeButtons.Show()
	local t = systemView:GetOrbitPlannerTime()
	ui.text(t and ui.Format.Datetime(t) or lc.NOW)
	local r = false
	r = timeButton(icons.time_backward_100x, "-10,000,000x",-10000000) or r
	r = timeButton(icons.time_backward_10x, "-100,000x", -100000) or r
	r = timeButton(icons.time_backward_1x, "-1,000x", -1000) or r
	r = timeButton(icons.time_center, lc.NOW, nil) or r
	r = timeButton(icons.time_forward_1x, "1,000x", 1000) or r
	r = timeButton(icons.time_forward_10x, "100,000x", 100000) or r
	r = timeButton(icons.time_forward_100x, "10,000,000x", 10000000) or r
	if not r then
		if time_selected_button_icon == icons.time_center then
			systemView:AccelerateTime(nil)
		else
			systemView:AccelerateTime(0.0)
		end
	end
end

local function getLabel(obj)
	if obj.type == Projectable.OBJECT then
		if obj.base == Projectable.SYSTEMBODY then return obj.ref.name
		elseif obj.base == Projectable.PLANNER then return ""
		else return obj.ref:GetLabel() end
	--elseif obj.type == Projectable.L4 and show_lagrange == "LAG_ICONTEXT" then return "L4"
	elseif obj.type == Projectable.L4 and l4l5DisplayMode:getMode() == "LAG_ICONTEXT" then return "L4"
	--elseif obj.type == Projectable.L4 and show_lagrange == "LAG_ICONTEXT" then return "L4"
	elseif obj.type == Projectable.L5 and l4l5DisplayMode:getMode() == "LAG_ICONTEXT" then return "L5"
	else return ""
	end
end

local function getColor(obj)
	if obj.type == Projectable.OBJECT then
		if obj.base == Projectable.SYSTEMBODY then return svColor.SYSTEMBODY_ICON
		elseif obj.base == Projectable.SHIP then return svColor.SHIP
		elseif obj.base == Projectable.PLAYER then return svColor.PLAYER
		elseif obj.base == Projectable.PLANNER then return svColor.PLANNER
		else return svColor.OBJECT
		end
	elseif obj.type == Projectable.APOAPSIS or obj.type == Projectable.PERIAPSIS then
		if obj.base == Projectable.SYSTEMBODY then return svColor.SYSTEMBODY_ORBIT
		elseif obj.base == Projectable.SHIP then
			if obj.ref == selectedObject then return svColor.SELECTED_SHIP_ORBIT
			else return svColor.SHIP_ORBIT
			end
		elseif obj.base == Projectable.PLAYER then return svColor.PLAYER_ORBIT
		elseif obj.base == Projectable.PLANNER then return svColor.PLANNER_ORBIT
		else return svColor.UNKNOWN -- unknown base
		end
	elseif obj.type == Projectable.L4 or obj.type == Projectable.L5 then return svColor.LAGRANGE
	else return svColor.UNKNOWN
	end
end

function Windows.systemName.Show()
	local path
	if systemView:GetSystemSelectionMode() == "SELECTED_SYSTEM" then
		path = Game.sectorView:GetSelectedSystemPath()
	else
		path = systemView:GetSystem().path
	end
	ui.text(ui.Format.SystemPath(path))
end

local function drawGroupIcons(coords, icon, color, iconSize, group, isSelected)
	-- indicators
	local stackedSize = indicatorSize
	local stackStep = Vector2(10, 10)
	if isSelected then
		ui.addIcon(coords, icons.square, svColor.SELECTED, stackedSize, ui.anchor.center, ui.anchor.center)
		stackedSize = stackedSize + stackStep
	end
	if group.hasPlayer then
		ui.addIcon(coords, icons.square, svColor.PLAYER, stackedSize, ui.anchor.center, ui.anchor.center)
		stackedSize = stackedSize + stackStep
	end
	if group.hasNavTarget then
		ui.addIcon(coords, icons.square, Destination.targetColor(player:GetNavTarget()), stackedSize, ui.anchor.center, ui.anchor.center)
		stackedSize = stackedSize + stackStep
	end
	-- FORK: cs57 -- the ship can fly to something else than the navigation target
	if group.destinationColor then
		ui.addIcon(coords, icons.square, group.destinationColor, stackedSize, ui.anchor.center, ui.anchor.center)
		stackedSize = stackedSize + stackStep
	end
	if group.hasCombatTarget then
		ui.addIcon(coords, icons.square, svColor.COMBAT_TARGET, stackedSize, ui.anchor.center, ui.anchor.center)
		stackedSize = stackedSize + stackStep
	end
	if group.hasPlanner then
		ui.addIcon(coords, icons.square, svColor.PLANNER, stackedSize, ui.anchor.center, ui.anchor.center)
		stackedSize = stackedSize + stackStep
	end

	ui.addIcon(coords, icon, color, iconSize, ui.anchor.center, ui.anchor.center)
end

-- handle positioning and drawing a label for the given object in Atlas mode
local function drawAtlasBodyLabel(label, screenSize, mainCoords, isHovered, isSelected)
	-- Larger font for hovered bodies, slight emphasis on the selected body
	local font = isHovered and atlasfont_highlight or atlasfont
	local fontColor = isSelected and colors.systemAtlasLabelActive or colors.systemAtlasLabel
	local lineColor = isSelected and colors.systemAtlasLineActive or colors.systemAtlasLine

	local textSize = ui.calcTextSize(label, font)
	-- lineOffset is half the screen-size radius of the body
	local lineOffsetSize = math.max(screenSize * 0.66, bodyIconSize.x * 0.5) -- most icons use about 60% of the actual radius
	-- lineLength is how long to draw the "pointer" line between the label and the edge of the body
	local lineLength = (atlas_line_length / math.max(systemView:GetZoom(), 1.0)) * (isHovered and 1.0 or 0.6)

	local lineStartPos = mainCoords + Vector2(lineOffsetSize, -lineOffsetSize * 0.667)
	local lineEndPos = lineStartPos + Vector2(lineLength, -lineLength)
	local underlinePos = lineEndPos + Vector2(textSize.x + atlas_label_offset.x * 2, 0)

	-- draw a background behind the label, then an indicator line
	if isHovered then
		ui.addRectFilled(lineEndPos - Vector2(0, -atlas_label_offset.y + textSize.y), underlinePos, colors.lightBlackBackground, 4, ui.RoundCornersNone)
		ui.addLine(lineStartPos, lineEndPos, lineColor, 2)
		ui.addLine(lineEndPos, underlinePos, lineColor, 3)
	end

	-- draw the label and it's shadow for clarity
	local labelPos = (isHovered and lineEndPos or lineStartPos) + atlas_label_offset
	local shadowPos = labelPos + Vector2(2, 1)

	ui.addStyledText(shadowPos, ui.anchor.left, ui.anchor.baseline, label, colors.black, font)
	ui.addStyledText(labelPos, ui.anchor.left, ui.anchor.baseline, label, fontColor, font)
end

Windows.unexplored.visible = false
function Windows.unexplored.Show()
	ui.text(lc.UNEXPLORED_SYSTEM_NO_SYSTEM_VIEW)
end

local function checkSurfPorts(sbody)
	local children = sbody.children
	if #children == 0 then return nil end
	local ports = {}
	local has_indicators
	local navTarget = Game.player:GetNavTarget()
	local selected = systemView:GetSelectedObject().ref
	for _, child in ipairs(children) do
		if child.type == "STARPORT_SURFACE" then
			table.insert(ports, child)
			local body = child.physicsBody
			has_indicators = has_indicators or body and body == navTarget or child == selected
		end
	end
	if #ports == 0 then return nil end
	return ports, has_indicators
end

local function displaySurfPorts(center, radius, ports, mouseover)
	local nports = #ports
	if nports == 0 then return nil end
	local icon_size = bodyIconSize.x
	-- pretty rough estimate
	local min_rad = icon_size * nports / ui.twoPi
	local pixPerUnit = systemView:AtlasViewPixelPerUnit()
	local gap = systemView:AtlasViewPlanetGap(radius / pixPerUnit) * pixPerUnit
	local icons_radius = math.max(icon_size, min_rad, radius + icon_size / 2)
	local can_show_ring = icons_radius + icon_size / 2 < radius + gap or nports < 3

	local start_ang = math.deg2rad(225)
	local step_ang = ui.twoPi / nports
	local hover_i = 0
	local hover_center
	local select_i = 0
	local select_center
	local navtarget_in_ring = false
	for i = 1, nports do
		local ang = start_ang + step_ang * (i - 1)
		local p_center = center + Vector2(math.cos(ang), math.sin(ang)) * icons_radius
		-- HACK we pretend to be a group, to use drawGroupIcons
		local body = ports[i].physicsBody
		local group = { hasNavTarget = body and body == Game.player:GetNavTarget() }
		local isSelected = ports[i] == systemView:GetSelectedObject().ref
		if can_show_ring then
			drawGroupIcons(p_center, _getBodyIcon(ports[i]), svColor.SYSTEMBODY_ICON, bodyIconSize, group, isSelected)
			-- hover mouse
			if (ui.getMousePos() - p_center):length() < icon_size / 2 then
				hover_i = i
				hover_center = p_center
			end
		else
			navtarget_in_ring = navtarget_in_ring or group.hasNavTarget
		end
		if isSelected then
			select_i = i
			select_center = p_center
		end
	end
	if not can_show_ring then
		local p_center = center + Vector2(math.cos(start_ang), math.sin(start_ang)) * icons_radius
		local group = { hasNavTarget = navtarget_in_ring }
		drawGroupIcons(p_center, icons.plus, svColor.SYSTEMBODY_ICON, bodyIconSize, group, select_i ~= 0)
		return nil
	end
	if hover_i ~= 0 then
		return ports[hover_i], hover_center
	elseif select_i ~= 0 and not mouseover then
		return ports[select_i], select_center
	else
		return nil
	end
end

-- FORK: cs62 -- CustomCodeDoc/change-sets/cs62-show-in-system-map.md
-- From the atlas to the system map, with this body in the middle, and near enough that it is not hidden in the icon of its planet
local function showInSystemMap(body)
	systemView:SetDisplayMode('Orrery')
	selectedObject = body
	systemView:SetSelectedObject(Projectable.OBJECT, Projectable.SYSTEMBODY, body)
	local parent = body.parent
	if parent then
		systemView:ZoomToDistance(math.max(body.apoapsis, parent.radius * 2)) -- what it orbits stays in view
	else
		systemView:ResetViewpoint() -- the star: the whole system
	end
	systemView:ViewSelectedObject()
end

-- FORK: cs96 -- the same from the flight screen, for ships and hyperspace clouds too. The map forgets its selection when it goes to another
-- star system, so this waits until it is there
local show_next
ObjectPanel.showOnMap = function(body)
	systemView:SetSystemSelectionMode("CURRENT_SYSTEM")
	show_next = body
	Game.SetView("SystemView")
end
local function showNext()
	if not show_next or not systemView:GetSystem() or systemView:GetSystem().path ~= Game.system.path then return end
	local body = show_next
	show_next = nil
	if not body:exists() then return end
	if not infoView.active and not leftSidebar.active then leftSidebar:MakeActive(infoView) end
	if body:GetSystemBody() then return showInSystemMap(body:GetSystemBody()) end
	local isShip = body:IsShip()
	local display = isShip and shipDisplayMode or cloudDisplayMode
	if not display.doDisplay then display:toggleDisplay() end
	systemView:SetDisplayMode("Orrery")
	selectedObject = body
	systemView:SetSelectedObject(Projectable.OBJECT, isShip and Projectable.SHIP or Projectable.BODY, body)
	systemView:ZoomToDistance(math.max(player:DistanceTo(body) * 2, 1e7)) -- our ship stays in view
	systemView:ViewSelectedObject()
end

-- FORK: cs96 -- several things on one spot: a click takes the main one, and a list offers the others. A double click zooms in, so the list
-- waits until it is sure that there is no second click
local LIST_AFTER_S = 0.35
local list_objects, list_at
local function drawList()
	if list_at and ui.getTime() > list_at then
		list_at = nil
		ui.openPopup("system-view-ui-list")
	end
	ui.popup("system-view-ui-list", function()
		for i, object in ipairs(list_objects or {}) do
			if object.base == Projectable.SYSTEMBODY or object.ref:exists() then
				ui.icon(getBodyIcon(object), bodyIconSize, getColor(object))
				ui.sameLine()
				if ui.selectable(ObjectData.short(object.ref) .. "##" .. i, object.ref == selectedObject, {}) then
					selectedObject = object.ref
					systemView:SetSelectedObject(object.type, object.base, object.ref)
				end
			end
		end
	end)
end

local popup_object
function makePopup()
	ui.popup("system-view-ui-popup", function()
		-- FORK: cs54 -- a ship or a cloud can go away while its menu is open
		if not popup_object.ref:exists() then
			ui.closeCurrentPopup()
			return
		end
		local isOrrery = systemView:GetDisplayMode() == "Orrery"
		local combatTarget = player:GetCombatTarget()
		local navTarget = Game.player:GetNavTarget()
		local isObject = popup_object.type == Projectable.OBJECT
		local isSystemBody = isObject and popup_object.base == Projectable.SYSTEMBODY
		local isShip = isObject and not isSystemBody and popup_object.ref:IsShip()
		local isCloud = isObject and not isSystemBody and popup_object.ref:IsHyperspaceCloud()
		ui.text(getLabel(popup_object))
		ui.separator()
		if isOrrery and ui.selectable(lc.CENTER, false, {}) then
			selectedObject = popup_object.ref
			systemView:SetSelectedObject(popup_object.type, popup_object.base, popup_object.ref)
			systemView:ViewSelectedObject()
		end
		if not isOrrery and isSystemBody and ui.selectable(luc.SHOW_IN_SYSTEM_MAP, false, {}) then showInSystemMap(popup_object.ref) end -- FORK: cs62
		if (isShip or isCloud or isSystemBody and popup_object.ref.physicsBody) and ui.selectable(lc.SET_AS_TARGET, false, {}) then
			if isSystemBody then
				player:SetNavTarget(popup_object.ref.physicsBody)
				ui.playSfx("OK")
			elseif isCloud then
				player:SetNavTarget(popup_object.ref)
				ui.playSfx("OK")
			else
				if combatTarget == popup_object.ref then player:SetCombatTarget(nil) end
				player:SetNavTarget(popup_object.ref)
				ui.playSfx("OK")
			end
		end
		if isShip and ui.selectable(lc.SET_AS_COMBAT_TARGET, false, {}) then
			if navTarget == popup_object.ref then player:SetNavTarget(nil) end
			player:SetCombatTarget(popup_object.ref)
		end
	end)
end

local expanded_hover_body = nil -- body with expanded hover area (atlas view only)
-- forked from data/pigui/views/game.lua
local function displayOnScreenObjects()
	local isOrrery = systemView:GetDisplayMode() == 'Orrery'

	Windows.unexplored.visible = not systemView:GetSystem().explored
	if Windows.unexplored.visible then return end

	local should_show_label = isOrrery and ui.shouldShowLabels()

	local label_offset = 14 -- enough so that the target rectangle fits
	local collapse = bodyIconSize -- size of clusters to be collapsed into single bodies
	local click_radius = collapse:length() * 0.5
	if not isOrrery then
		click_radius = collapse:length() * 0.8 / systemView:GetZoom()
	end
	-- make click_radius sufficiently smaller than the cluster size
	-- to prevent overlap of selection regions
	local objectCounter = 0
	local objects_grouped = systemView:GetProjectedGrouped(collapse, 1e64)

	local hoveredObject = nil
	local hoveredObjects = nil -- FORK: cs96 -- all that share its spot
	local was_hovered = false
	local atlas_label_objects = {}
	local destination, who = Destination.flight() -- FORK: cs57
	local destination_lines = {}

	for _,group in ipairs(objects_grouped) do
		local mainObject = group.mainObject

		local mainCoords = Vector2(group.screenCoordinates.x, group.screenCoordinates.y)
		local isSelected = mainObject.type == Projectable.OBJECT and mainObject.ref == systemView:GetSelectedObject().ref
		group.hasPlanner = mainObject.type == Projectable.OBJECT and mainObject.base == Projectable.PLANNER
		local hoverSize = group.screenSize

		local ports = {} -- ground ports
		local should_show_ports = false -- if we want to show ports even if we are not hovered
		if not isOrrery and mainObject.type == Projectable.OBJECT and mainObject.base == Projectable.SYSTEMBODY then
			-- should show ports if there is some indicators
			ports, should_show_ports = checkSurfPorts(mainObject.ref)
			-- or if the central body is selected
			should_show_ports = should_show_ports or isSelected
			-- if we hover over a body with ports, we expand its hover radius to make it easier to hover ports
			if mainObject.ref == expanded_hover_body or should_show_ports then hoverSize = group.screenSize + bodyIconSize.x end
		end

		-- FORK: cs57 -- what stands at the destination, and at the navigation target
		local navTarget = player:GetNavTarget()
		local here = {}
		if destination and Destination.isIn(destination, mainObject, group.objects, not isOrrery) then
			table.insert(here, destination)
			if destination ~= navTarget then group.destinationColor = who.color end
		end
		if navTarget and navTarget ~= destination and Destination.isIn(navTarget, mainObject, group.objects, not isOrrery) then table.insert(here, navTarget) end
		if here[1] then table.insert(destination_lines, { mainCoords, isOrrery and indicatorSize.y / 2 or group.screenSize, here }) end

		drawGroupIcons(mainCoords, getBodyIcon(mainObject, true, isOrrery), getColor(mainObject), bodyIconSize, group, isSelected)

		-- FORK: cs38 -- the atlas has no ships, there it is the body that FindPlayerShip selected
		if isOrrery and group.hasPlayer then
			FindMyShip.mark(mainCoords, 0)
		elseif not isOrrery and FindMyShip.isAtlasBody(mainObject.ref) then
			FindMyShip.mark(mainCoords, group.screenSize)
		end

		local mp = ui.getMousePos()
		local label = getLabel(mainObject)
		local mouseover = ui.isWindowHovered() and
			(mp - mainCoords):length() < (isOrrery and click_radius or math.max(click_radius, hoverSize))

		if #label > 0 and (should_show_label or mouseover or should_show_ports) then
			if group.objects then
				label = label .. " (" .. #group.objects .. ")"
			end

			if isOrrery then
				local pos = mainCoords + Vector2(label_offset, 0)
				local hovered = mouseover and mainObject.type == Projectable.OBJECT
				local font = (hovered or isSelected) and hudfont_highlight or hudfont
				ui.addStyledText(pos + Vector2(2, 1), ui.anchor.left, ui.anchor.center, label , ui.theme.colors.black, font)
				ui.addStyledText(pos, ui.anchor.left, ui.anchor.center, label , getColor(mainObject), font)
			else
				local labeled = nil -- hovered or selected
				local labeled_center = nil
				if ports then
					if mouseover then
						was_hovered = true
						expanded_hover_body = mainObject.ref
					end
					labeled, labeled_center = displaySurfPorts(mainCoords, group.screenSize, ports, mouseover)
				end
				if labeled then
					-- HACK we just replace the current object with its selected or hovered ground port (if has)
					mainObject.type = Projectable.OBJECT
					mainObject.base = Projectable.SYSTEMBODY
					mainObject.ref = labeled
					mainCoords = labeled_center
					group.screenSize = bodyIconSize.x
					isSelected = labeled == systemView:GetSelectedObject().ref
					label = labeled.name
				end
				table.insert(atlas_label_objects, { label, group.screenSize, mainCoords, mouseover, isSelected })
			end
		end

		if mainObject.type == Projectable.OBJECT and (mainObject.base == Projectable.SYSTEMBODY or mainObject.base == Projectable.SHIP or mainObject.base == Projectable.PLAYER or mainObject.base == Projectable.OBJECT) then
			-- mouse release handler for right button
			if mouseover then
				if ui.isWindowHovered() and ui.isMouseReleased(1) then
					popup_object = mainObject
					ui.openPopup("system-view-ui-popup")
				end
			end
		end
		-- mouse release handler for left button
		if mouseover and mainObject.type == Projectable.OBJECT then
			hoveredObject = mainObject
			hoveredObjects = isOrrery and group.objects -- FORK: cs96
		end
		objectCounter = objectCounter + 1
	end
	makePopup()
	drawList() -- FORK: cs96
	if not was_hovered then expanded_hover_body = nil end

	-- atlas body labels have to be drawn after icons for proper ordering
	for _, v in ipairs(atlas_label_objects) do
		drawAtlasBodyLabel(table.unpack(v))
	end

	-- FORK: cs57 -- above everything else on the map
	for _, v in ipairs(destination_lines) do Destination.drawOnMap(table.unpack(v)) end

	-- click once: select or deselect a body
	-- double click: zoom to body or reset viewpoint
	local clicked = ui.isWindowHovered() and (ui.isMouseClicked(0) or ui.isMouseDoubleClicked(0))
	if clicked then
		if hoveredObject then
			selectedObject = hoveredObject.ref
			systemView:SetSelectedObject(hoveredObject.type, hoveredObject.base, hoveredObject.ref)
			if ui.isMouseDoubleClicked(0) then systemView:ViewSelectedObject() end
			-- FORK: cs96 -- a click always opens the panel. Not when the trade panel is open, which shows the selected station too
			if not infoView.active and not leftSidebar.active then leftSidebar:MakeActive(infoView) end
			list_objects, list_at = {}, nil
			for _, object in ipairs(hoveredObjects or {}) do
				if object.type == Projectable.OBJECT and object.base ~= Projectable.PLANNER then table.insert(list_objects, object) end
			end
			if #list_objects > 1 and not ui.isMouseDoubleClicked(0) then list_at = ui.getTime() + LIST_AFTER_S end
		else
			selectedObject = nil
			systemView:ClearSelectedObject()
			if ui.isMouseDoubleClicked(0) then systemView:ResetViewpoint() end
		end
	end
end

function systemViewLayout:onUpdateWindowPivots(w)
	w.systemName.anchors   = { ui.anchor.center, ui.anchor.top }
	w.edgeButtons.anchors  = { ui.anchor.center,  ui.anchor.bottom }
	w.timeButtons.anchors  = { ui.anchor.right,  ui.anchor.bottom }
	w.unexplored.anchors   = { ui.anchor.center, ui.anchor.center }
	w.notNow.anchors       = { ui.anchor.center, ui.anchor.top } -- FORK: cs97
end

function systemViewLayout:onUpdateWindowConstraints(w)
	-- resizing, aligning windows - static
	w.systemName.pos.x = ui.screenWidth * 0.5
	w.systemName.pos.y = styles.MainButtonSize.y + styles.WindowPadding.y * 2 -- matches fx-window.lua
	w.systemName.size.x = 0 -- adaptive width

	w.edgeButtons.size.x = 0 -- adaptive width

	-- FORK: cs97
	w.notNow.pos = w.systemName.pos + Vector2(0, w.systemName.size.y)
	w.notNow.size = Vector2(0, 0)
end

local systemViewContents = ui.makeFullScreenHandler("SystemView", displayOnScreenObjects)

local function displaySystemViewUI(delta_t, refresh)
	if not systemView then onGameStart() end

	if refresh then
		leftSidebar:Refresh()
		rightSidebar:Refresh()

		if not leftSidebar.active and not infoView.active then
			leftSidebar:MakeActive(infoView)
		end
	end

	if not ui.shouldDrawUI() then return end

	player = Game.player
	showNext() -- FORK: cs96

	if ui.isKeyReleased(ui.keys.tab) then
		systemViewLayout.enabled = not systemViewLayout.enabled
	end

	plannerView.disabled = systemView:GetDisplayMode() ~= "Orrery"
	plannerView.icon = plannerView.disabled and icons.square_dashed or icons.semi_major_axis

	systemViewLayout:display()
	if systemViewLayout.enabled then
		ui.withStyleColors({ WindowBg = colors.transparent }, function()
			leftSidebar:Draw()
			rightSidebar:Draw()
		end)
	end

	systemViewContents()

	if ui.escapeKeyReleased() then
		Game.SetView("SectorView")
	end

	if ui.ctrlHeld() and ui.isKeyReleased(ui.keys.delete) then
		package.reimport 'pigui.libs.sidebar'
		package.reimport 'pigui.modules.system-overview-window'
		systemEconView = package.reimport('pigui.modules.system-econ-view').New()
		package.reimport()
	end
end

Event.Register("onGameStart", onGameStart)
Event.Register("onGameEnd", onGameEnd)
Event.Register("onEnterSystem", onEnterSystem)
ui.registerHandler("SystemView", displaySystemViewUI)

return {}
