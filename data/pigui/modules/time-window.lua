-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

local Engine = require 'Engine' -- FORK: cs56
local Game = require 'Game'
local Lang = require 'Lang'
local lc = Lang.GetResource("core");
local lui = Lang.GetResource("ui-core");
local ui = require 'pigui'
local TimeInfo = require 'pigui.modules.time-info' -- FORK: cs56, who set the speed, and why
local icons = ui.theme.icons
local Vector2 = _G.Vector2
local timefont = ui.fonts.pionillium.large
local button_size = ui.theme.styles.MainButtonSize
-- FORK: cs56 -- CustomCodeDoc/change-sets/cs56-time-speed.md
-- The button of the current speed is much lighter than the others, with a dark icon. It differs by brightness, not only by color.
-- It pulses softly while time does not run at 1x. The player can switch that off in the game options
local PULSE_S = 2 -- one pulse, in seconds of the player. Never make this fast: flashing light can harm people
local askedfont = ui.fonts.pionillium.medium
local DIM = 0.75 -- the darkest color of the pulse, as a part of the light one
local running_icon = { Text = ui.theme.colors.black }

local function runningButton(speed, light)
	local part = 1 -- of the light color
	-- not while paused: then nothing runs, and the text says so
	if speed ~= "1x" and speed ~= "paused" and Engine.SettingsGetInt("SteadyTimeButton") ~= 1 then
		part = 1 - (1 - DIM) * (1 - math.cos(ui.getTime() / PULSE_S * 2 * math.pi)) / 2
	end
	local color = _G.Color(light.r * part, light.g * part, light.b * part)
	return { normal = color, hovered = ui.theme.colors.white, active = ui.theme.colors.white }
end
-- names of the keys in lang/core/
local months = {"MONTH_JAN", "MONTH_FEB", "MONTH_MAR", "MONTH_APR", "MONTH_MAY", "MONTH_JUN", "MONTH_JUL", "MONTH_AUG", "MONTH_SEP", "MONTH_OCT", "MONTH_NOV", "MONTH_DEC"}

local window_height = timefont.size + button_size.y + ui.getItemSpacing().y + ui.getWindowPadding().y * 2

local windowFlags = ui.WindowFlags {"NoDecoration", "NoMove", "NoSavedSettings", "NoFocusOnAppearing", "NoBringToFrontOnFocus", "NoBackground"}

local function displayTimeWindow()
	-- HACK: Don't display the time window if we're in a bespoke view
	if Game.CurrentView() == nil or Game.CurrentView() == "WorldView" and not ui.shouldDrawUI() then return end

	local year, month_num, day, hour, minute, second = Game.GetDateTime()
	local month = lc[months[month_num]]
	local date = string.format("%04i %s %i - %02i:%02i:%02i", year, month, day, hour, minute, second)
	local current = Game.GetTimeAcceleration()
	local requested = Game.GetRequestedTimeAcceleration()

	-- FORK: cs56, translate only paused, the rest can stay
	local function speedName(name) return name == "paused" and lc.PAUSED or name end
	local who, line = TimeInfo.get()
	local speed = current ~= "hyperspace" and speedName(current) or nil
	local asked = speed and requested ~= current and string.interp(lui.HUD_TIME_ACCEL_ASKED, { time = speedName(requested) }) or nil

	local function accelButton(name, key)
		local tooltip = string.interp(lui.HUD_REQUEST_TIME_ACCEL, { time = speedName(name) })
		local icon = icons['time_accel_' .. name]
		local clicked
		if current == name then -- FORK: cs56, the tooltip comes after the button, because it must not get the dark text
			clicked = ui.withStyleColors(running_icon, function()
				return ui.iconButton(tooltip, icon, nil, runningButton(name, who.color), button_size)
			end)
			ui.setItemTooltip(tooltip)
		else
			clicked = ui.mainMenuButton(icon, tooltip, requested == name and ui.theme.buttonColors.disabled or nil)
			if requested == name then -- FORK: cs56, asked for, but time runs slower
				local top_left, bottom_right = ui.getItemRect()
				ui.addRect(top_left, bottom_right, TimeInfo.who.player.color, 0, 0, 2)
			end
		end
		if clicked
			or (ui.shiftHeld() and ui.isKeyReleased(key)) then
			Game.SetTimeAcceleration(name, ui.ctrlHeld() or ui.isMouseDown(1))
		end
		-- isItemHovered is true for ALL the buttons
		if ui.isItemHovered(0) and ui.isMouseDoubleClicked(0) and (name == "paused") then
			ui.optionsWindow:open()
		end
		ui.sameLine()
	end

	local text_size
	ui.withFont(timefont.name, timefont.size, function()
		text_size = ui.calcTextSize(date)
	end)
	local buttons_width = button_size.x * 6 + ui.getItemSpacing().x * 5
	local window_width = math.max(text_size.x, buttons_width) + ui.getWindowPadding().x * 2
	window_height = timefont.size + button_size.y + ui.getItemSpacing().y + ui.getWindowPadding().y * 2
	local window_size = Vector2(window_width, window_height)
	ui.timeWindowSize = window_size
	-- FORK: cs56, the text of the speed may be wider than the buttons. Other modules keep the size above
	local speed_width = 0
	if speed then
		ui.withFont(timefont, function() speed_width = ui.calcTextSize(speed).x + ui.getItemSpacing().x * 2 end)
		if asked then
			ui.withFont(askedfont, function() speed_width = speed_width + ui.calcTextSize(asked).x + ui.getItemSpacing().x end)
		end
	end
	local text_width, line_height = text_size.x + speed_width, 0
	if line then
		ui.withFont(askedfont, function() text_width = math.max(text_width, ui.calcTextSize(line).x) end)
		line_height = askedfont.size + ui.getItemSpacing().y
	end
	ui.setNextWindowSize(Vector2(math.max(window_width, text_width + ui.getWindowPadding().x * 2), window_height + line_height), "Always")
	local window_pos = Vector2(0, ui.screenHeight - window_size.y - line_height)
	ui.setNextWindowPos(window_pos, "Always")
	ui.window("Time", windowFlags, function()
		if line then -- FORK: cs56
			ui.withFont(askedfont, function()
				ui.withStyleColors({ Text = who.color }, function() ui.textShadowed(line) end)
			end)
		end
		ui.withFont(timefont.name, timefont.size, function()
			ui.textShadowed(date)
			if speed then -- FORK: cs56
				ui.sameLine(0, ui.getItemSpacing().x * 2)
				ui.textShadowed(speed)
			end
		end)
		if asked then -- FORK: cs56, on the same baseline as the larger text
			ui.sameLine()
			ui.withFont(askedfont, function()
				ui.addCursorPos(Vector2(0, (timefont.size - askedfont.size) * 0.8))
				ui.textShadowed(asked)
			end)
		end
		accelButton("paused", ui.keys.escape)
		accelButton("1x", ui.keys.f1)
		accelButton("10x", ui.keys.f2)
		accelButton("100x", ui.keys.f3)
		accelButton("1000x", ui.keys.f4)
		accelButton("10000x", ui.keys.f5)
	end)
end

ui.registerModule("game", { id = "time-window", draw = displayTimeWindow })

return { window_height = window_height }
