-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs31 -- CustomCodeDoc/change-sets/cs31-strange-star.md
--
-- The window "Research" of the strange star. It appears when the ship has noticed the star.

local Format = require 'Format'
local Game = require 'Game'
local Stars = require 'modules.AIBridge.Stars'
local ui = require 'pigui'

local colors = ui.theme.colors
local W = {}
local R                  -- StrangeStar.lua
local ownList = false    -- the player wants the ship's own explanations, and not the AI's
local closed             -- the finding whose last page the player has closed

local function button(text) return ui.button(text, Vector2(0, 0)) end
local function dim(text) ui.textColored(colors.fontDim, text) end

local function drawCurve(S)
	local visible, infrared, both = {}, {}, false
	for _, p in ipairs(S.curve) do
		if p.infrared then both = true end
	end
	for _, p in ipairs(S.curve) do
		if both == (p.infrared ~= nil) then visible[#visible + 1] = p.visible * 100; infrared[#infrared + 1] = p.infrared and p.infrared * 100 or nil end
	end
	if #visible < 2 then return end
	local size = Vector2(ui.getContentRegion().x, ui.screenHeight * 0.06)
	dim('Visible light lost, up to 30%')
	ui.plotHistogram('##visible', visible, #visible, 0, '', 0, 30, size)
	if #infrared > 1 then
		dim('Infrared light lost, up to 30%')
		ui.plotHistogram('##infrared', infrared, #infrared, 0, '', 0, 30, size)
	end
end

local function drawNow(S)
	local why, light = R.blind(), R.now()
	if why then dim('The instrument sees the star ' .. (why:find('^the star') and 'no more: ' or '') .. why)
	elseif light > 0.01 then ui.textColored(colors.alertYellow, string.format('It is dimming now: %.0f%% of its light is gone', light * 100))
	else dim('Its light is normal now. The next dimming comes within a few days') end
	if S.watching and S.watching ~= 'close' then dim('It records only while the star dims. Fast time is fine') end
end

-- A button that starts the instrument, or how far it is
local function drawWatch(S, what, label, hours)
	local t = S[what]
	if S.watching == what then
		ui.progressBar(math.min(1, t.hours / hours), Vector2(ui.getContentRegion().x * 0.6, 0), string.format('%.1f of %d hours', t.hours, hours))
		ui.sameLine()
		if button('Stop##' .. what) then R.stop() end
	elseif button(label) then R.watch(what) end
end

local function onMap(path, id)
	if Game.system and not Game.system.path:IsSameSystem(path) then
		if button('Show on the star map##' .. id) then Stars.show({ { path = path } }) end
	end
end

local function drawExplanations(S)
	local offers = not ownList and S.offers
	if not offers and not ownList and R.aiListens() then
		ui.text('Your AI looks at the curve, and will offer explanations here.')
		if button("Show the ship's own list") then ownList = true end
		return
	end
	ui.text(offers and 'Your AI suggests. Which one do we test?' or 'What could it be? Choose one to test.')
	for _, cause in ipairs(R.CAUSES) do
		if not R.fits(cause) then dim('Ruled out: ' .. R.NAMES[cause])
		elseif not offers or offers[cause] then
			if button('Test: ' .. R.NAMES[cause]) then R.choose(cause); ownList = false end
			ui.text(offers and offers[cause] or R.TEXTS[cause])
		end
	end
	if offers and button("Show the ship's own list") then ownList = true end
end

local function drawTests(S)
	if not S.results.light then
		drawWatch(S, 'light', R.TESTS.light, R.LIGHT_H)
		dim('Is infrared light dimmed as much as visible light?')
	end
	if not S.results.close then
		if not R.tooFar() or S.watching == 'close' then drawWatch(S, 'close', R.TESTS.close, R.CLOSE_H)
		else ui.text(R.TESTS.close) end
		local why = R.tooFar()
		dim(why and 'For that ' .. why or 'We are near enough')
		onMap(S.star.path, 'star')
		local body = why and R.isThere() and R.starBody()
		if body and button('Set the star as the target') then Game.player:SetNavTarget(body) end
	end
end

local function drawWorlds()
	ui.separator()
	ui.text(R.strength() == 'proven' and 'Who gets the data? You can also keep it.' or 'Who gets the data? You can also keep it, or test more first: proven data pays more.')
	for _, w in ipairs(R.worlds()) do
		ui.text(string.format('%s%s: %s', w.name, w.faction and ' (' .. w.faction .. ')' or '', Format.Money(w.pays, false)))
		dim(w.how == 'open' and 'It tells everybody, with your name on it' or 'It keeps the data for itself. Others will not like that')
		if w.docked then
			if button('Give the data to ' .. w.name) then R.give(w.index) end
		else
			dim('Dock at a station there')
			onMap(w.path, w.index)
		end
	end
end

local function drawResearch(S)
	ui.text(S.star.name .. (R.distance() and not R.isThere() and string.format(', %.1f light years away', R.distance()) or ''))
	if S.finding then
		local f = S.finding
		ui.text(string.format('%s has our data: %s, %s.', f.to_name, R.NAMES[f.cause], f.strength))
		dim(f.checked and 'Other ships have looked. The Log Book says what they found' or 'Some day other ships will look, too')
		if button('Close') then closed = f end
		return
	end
	drawNow(S)
	drawCurve(S)
	for _, r in pairs(S.results) do ui.text('Found: ' .. R.FOUND[r]) end
	ui.separator()
	if not S.studied then
		ui.text(string.format('This star loses light, and nobody knows why. Record %d hours of dimming.', R.STUDY_H))
		drawWatch(S, 'study', 'Study the star', R.STUDY_H)
		return
	end
	local strength = R.strength()
	if not strength or strength == 'wrong' then
		if strength then ui.textColored(colors.alertYellow, 'It is not ' .. R.NAMES[S.choice] .. '. Now we know more.') end
		return drawExplanations(S)
	end
	ui.text('Our explanation: ' .. R.NAMES[S.choice] .. ' (' .. strength .. ')')
	if strength ~= 'proven' and button('Choose another') then R.chooseAgain(); return end
	if strength ~= 'proven' then drawTests(S) end
	if strength ~= 'guess' then drawWorlds() end
end

function W.start(research)
	R = research
	ui.registerModule('game', { id = 'strange-star', draw = function()
		local S = Game.player and Game.system and R.state()
		if not S or S.finding and closed == S.finding or not ui.shouldDrawUI() then return end
		local size = Vector2(ui.screenWidth * 0.24, ui.screenHeight * 0.46)
		ui.setNextWindowSize(size, 'FirstUseEver')
		ui.setNextWindowPos(Vector2(12, ui.screenHeight * 0.22), 'FirstUseEver')
		ui.window('Research', { 'NoFocusOnAppearing' }, function()
			ui.withFont(ui.fonts.pionillium.details, function()
				ui.pushTextWrapPos(0.0)
				drawResearch(S)
				ui.popTextWrapPos()
			end)
		end)
	end })
end

return W
