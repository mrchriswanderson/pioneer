-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs93 -- CustomCodeDoc/change-sets/cs93-split-ai-bridge.md
--
-- The window of the AI copilot: the buttons, the limits that the player sets, the question that is open, and the chat.

local AIBridge = require 'AIBridge'
local Engine = require 'Engine'
local Game = require 'Game'
local Lang = require 'Lang'
local ui = require 'pigui'
local AiButton = require 'pigui.modules.ai-button'
local ChatText = require 'modules.AIBridge.ChatText'
local Practice = require 'modules.AIBridge.Practice'
local Alliances = require 'modules.Alliances.Alliances'
local Masks = require 'modules.Masks.Masks'
local PirateTypes = require 'modules.PirateTypes.PirateTypes'
local Standing = require 'modules.Standing.Standing'
local StoryBridge = require 'modules.StoryMissions.Bridge'
local TollTakers = require 'modules.TollTakers.TollTakers'
local State = require 'modules.AIBridge.State'
local Permission = require 'modules.AIBridge.Permission'
local Deals = require 'modules.AIBridge.Deals'
local Program = require 'modules.AIBridge.Program'
local Bands = require 'modules.AIBridge.Bands'
local Sleep = require 'modules.AIBridge.Sleep'

local S, Link, QUIET_S, push, chatLine, event = State.S, State.Link, State.QUIET_S, State.push, State.chatLine, State.event
local money = State.money
local SPEND_STEPS, STOPS_IN_ALL, JOBS, purse = Permission.SPEND_STEPS, Permission.STOPS_IN_ALL, Permission.JOBS, Permission.purse
local jobs, jobStep, resetPurse, riskier = Permission.jobs, Permission.jobStep, Permission.resetPurse, Permission.riskier
local answerOffer = Deals.answerOffer
local stopProgram = Program.stopProgram
local proposeDeal = Bands.proposeDeal
local goToSleep = Sleep.goToSleep

local colors = ui.theme.colors
local la = Lang.GetResource('module-alliances') -- cs18

local function light()
	local green = colors.alertGreen or colors.reticuleCircle
	if #Link.waits > 0 then return green, 'AI is listening' end
	if not Link.client then return colors.fontDim, 'No AI connected yet' end
	if Engine.nowTime - Link.lastCall > QUIET_S then return colors.alertYellow, 'AI idle: write in its own app to wake it' end
	return green, 'AI is working'
end

local function send(text)
	text = text:match('^%s*(.-)%s*$')
	if text == '' then return end
	chatLine('you', text)
	push(S.messages, { text = text })
	S.input = ""
end

local function takeControls()
	S.allowed = false
	stopProgram('you took the controls')
	event('the player took the controls', true)
	chatLine('note', 'You have the controls')
end

-- cs35: the size of the text in this window, in percent. It is a setting of the player, in config.ini, and not part of a saved game
local TEXT_STEPS = { 80, 90, 100, 115, 130, 150, 175, 200 }
local TEXT_SETTING = 'AICopilotTextSize'
local textStep           -- the place in TEXT_STEPS
local resized            -- the window's new place and size, after a step
local START_Y, OLD_START_Y = 0.07, 0.30 -- cs96: the upper edge at the start, as a part of the screen's height

local function findTextStep()
	local kept = Engine.SettingsGetInt(TEXT_SETTING) -- 0 when the player never changed it
	textStep = 3
	for i, percent in ipairs(TEXT_STEPS) do if percent == kept then textStep = i end end
end

-- The whole window grows and shrinks with its text, so that nothing is cut off. It stays on the screen. The edges of the buttons do not
-- shrink, so it does not get lower than at the start, or the line to write in would be cut off
local function changeText(by)
	local to = textStep + by
	if not TEXT_STEPS[to] then return end
	local factor = TEXT_STEPS[to] / TEXT_STEPS[textStep]
	local pos, size = ui.getWindowPos(), ui.getWindowSize()
	local w, h = math.min(size.x * factor, ui.screenWidth - 24), math.min(math.max(size.y * factor, math.min(size.y, ui.screenHeight * 0.36)), ui.screenHeight - 24)
	resized = { size = Vector2(w, h), pos = Vector2(math.max(12, math.min(pos.x + size.x - w, ui.screenWidth - w - 12)), math.max(12, math.min(pos.y, ui.screenHeight - h - 12))) }
	textStep = to
	Engine.SettingsSetInt(TEXT_SETTING, TEXT_STEPS[to])
	Engine.SaveSettings()
end

-- cs55: the button with the brain hides and shows this window. It has a mark when something in the window waits for the player and cannot be
-- seen, because the window is hidden or folded.
AiButton.available = function() return S.game ~= nil and Game.player ~= nil and AIBridge.Port() ~= nil end
AiButton.news = function()
	if AiButton.contentShown then return nil end
	if TollTakers.demand() or PirateTypes.demand() then return 'danger', 'A pirate wants cargo' end
	if S.offer then return 'question', 'Your AI has a question' end
	if S.unread then return 'message', 'Your AI has written to you' end
end

-- cs34, cs36: the player's choice in the box 'AI asks about'
local function setJobs(asks)
	local before = jobs.asks
	jobs.asks = asks
	local _, step = jobStep()
	event("the player changed what you ask about to '" .. step.label .. "'. " .. (asks == 'full' and 'The game asks them about nothing any more: decide by yourself'
		or 'You may accept without a question: ' .. step.alone .. '. Money, attacks and other matters are still asked'), asks == 'full' and 'the player gave you full autonomy')
	if asks == 'full' and S.offer and not S.offer.byPlayer then
		event("the open question is gone, and nothing was done: '" .. S.offer.text .. "'. Decide by yourself")
		S.offer = nil
	end
	-- the player never said yes to a riskier order from that time
	if before == 'full' and riskier(S.orders) then
		S.orders = S.agreed
		event('the standing order is again the one that the player knows: ' .. S.orders.if_attacked)
		chatLine('note', 'The order for an attack is again the one you know: ' .. S.orders.if_attacked)
	end
end

local function draw()
	AiButton.contentShown, AiButton.window = false, nil
	if AiButton.isPanelHidden() then return end
	if not textStep then findTextStep() end
	local percent = TEXT_STEPS[textStep] / 100
	local size = Vector2(math.min(ui.screenWidth * 0.24 * percent, ui.screenWidth - 24), math.min(ui.screenHeight * 0.36 * math.max(percent, 1), ui.screenHeight - 24))
	ui.setNextWindowSize(resized and resized.size or size, resized and 'Always' or 'FirstUseEver')
	-- cs96: at the upper right, so that the panel of the target has the place under it
	ui.setNextWindowPos(resized and resized.pos or Vector2(ui.screenWidth - size.x - 12, math.min(ui.screenHeight * START_Y, ui.screenHeight - size.y - 12)), resized and 'Always' or 'FirstUseEver')
	resized = nil
	local font = ui.fonts.pionillium.details
	ui.window('AI copilot', { 'NoFocusOnAppearing', 'NoScrollbar' }, function()
		local pos, now_size = ui.getWindowPos(), ui.getWindowSize()
		AiButton.window = { pos = pos, size = now_size }
		-- cs96: it is still where older versions put it, so the player never moved it
		if not resized and math.abs(pos.y - ui.screenHeight * OLD_START_Y) < 2 and math.abs(pos.x + now_size.x + 12 - ui.screenWidth) < 2 then
			resized = { size = now_size, pos = Vector2(pos.x, ui.screenHeight * START_Y) }
		end
		AiButton.contentShown, S.unread = true, nil -- cs55: not when the window is folded
		ui.withFont(font.name, math.floor(font.size * percent + 0.5), function()
			-- cs35: '-' and '+' in the top right corner, and the state of the AI beside them. A long one goes on in the next line
			local left = ui.getCursorPos()
			local gap = ui.getItemSpacing().x
			local corner = left.x + ui.getContentRegion().x - ui.calcButtonSize('-').x - gap - ui.calcButtonSize('+').x
			ui.setCursorPos(Vector2(corner, left.y))
			local now = 'Text size ' .. TEXT_STEPS[textStep] .. '%'
			local smaller = ui.button('-##aicopilot-text', Vector2(0, 0), nil, 'Smaller text. ' .. now); ui.sameLine()
			local bigger = ui.button('+##aicopilot-text', Vector2(0, 0), nil, 'Bigger text. ' .. now)
			if smaller then changeText(-1) elseif bigger then changeText(1) end
			ui.sameLine(left.x)
			ui.pushTextWrapPos(corner - gap)
			local color, text = light()
			ui.textColored(color, text)
			ui.popTextWrapPos()
			if S.allowed then
				if ui.button('Take controls', Vector2(0, 0)) then takeControls() end
				ui.sameLine(); ui.text('The AI may fly')
			else
				if ui.button('Let the AI fly', Vector2(0, 0)) then
					S.allowed = true
					event('the player lets you fly', true); chatLine('note', 'The AI may fly now')
				end
				ui.sameLine(); ui.text('You have the controls')
			end
			if not Practice.active then -- cs19
				ui.sameLine()
				if ui.button('Sleep', Vector2(0, 0)) and not S.sleepy then goToSleep() end
			end
			ui.textColored(colors.fontDim, 'This is game number ' .. AIBridge.Port()) -- for the AI, when several copies are open
			if not Practice.active then
				local labels, at = {}, 1
				for i, n in ipairs(SPEND_STEPS) do
					labels[i] = n == 0 and 'Ask me about all money' or 'Up to ' .. money(n) .. ' for each stop'
					if n == purse.limit then at = i end
				end
				if jobs.asks == 'full' then ui.textColored(colors.fontDim, 'AI spends: no limit, full autonomy') else -- cs36
					ui.text('AI spends'); ui.sameLine()
					ui.nextItemWidth(-1) -- cs35: up to the edge, or a long choice is cut off
					local changed, now = ui.combo('##aicopilot-spends', at - 1, labels)
					if changed and SPEND_STEPS[now + 1] ~= purse.limit then
						resetPurse(SPEND_STEPS[now + 1])
						event('the player changed what you may spend without a question: ' .. (purse.limit == 0 and 'nothing' or money(purse.limit) .. ' for each stop at a station'))
					end
					if purse.total > 0 then
						ui.text('Spent by itself: ' .. money(purse.total) .. ' of ' .. money(purse.limit * STOPS_IN_ALL)); ui.sameLine()
						if ui.button('Count anew', Vector2(0, 0)) then resetPurse(purse.limit); event('the player set your spending back to zero') end
					end
				end
				ui.text('AI asks about'); ui.sameLine() -- cs34, cs36
				ui.nextItemWidth(-1) -- cs35: up to the edge, or a long choice is cut off
				local steps, step = {}, jobStep()
				for i, e in ipairs(JOBS) do steps[i] = e.label end
				local jobsChanged, jobsNow = ui.combo('##aicopilot-jobs', step - 1, steps)
				if jobsChanged and jobsNow ~= step - 1 then setJobs(JOBS[jobsNow + 1].id) end
				if jobs.asks == 'full' then
					ui.pushTextWrapPos(0.0)
					ui.textColored(colors.alertYellow, 'The AI asks about nothing: money, trade, attacks and all else')
					ui.popTextWrapPos()
				end
			end
			local toll = TollTakers.demand()
			if toll then
				ui.separator()
				ui.pushTextWrapPos(0.0)
				ui.textColored(colors.alertRed or colors.alertYellow, string.format('%s wants %d t of %s: %d s left', toll.ship.label, toll.tons, toll.goods, toll.seconds_left))
				ui.popTextWrapPos()
				if Game.player:GetFlightState() == 'FLYING' and ui.button('Drop it', Vector2(0, 0)) then
					TollTakers.pay(); S.offer = nil
					event('the player dropped the cargo that the pirate wanted', true)
				end
			end
			local mode = Masks.mode(Game.player) -- cs14
			if mode then
				local modes = { 'off', 'lion', 'lamb' }
				local at = mode == 'lion' and 1 or mode == 'lamb' and 2 or 0
				ui.text('Mask'); ui.sameLine()
				ui.nextItemWidth(-1) -- cs35: up to the edge, or a long choice is cut off
				local changed, now = ui.combo('##aicopilot-mask', at, { 'Off', 'Lion: look stronger', 'Lamb: look weaker' })
				if changed and now ~= at then
					Masks.set(Game.player, modes[now + 1])
					event('the player set the mask to ' .. modes[now + 1])
				end
			end
			local all = PirateTypes.demand() -- cs12
			if all then
				ui.separator()
				ui.pushTextWrapPos(0.0)
				ui.textColored(colors.alertRed or colors.alertYellow, string.format('%s wants your whole cargo, %d t', all.ship.label, all.tons))
				ui.popTextWrapPos()
				if Game.player:GetFlightState() == 'FLYING' and ui.button('Drop everything', Vector2(0, 0)) then
					PirateTypes.pay(); S.offer = nil
					event('the player dropped the whole cargo for the pirates', true)
				end
			end
			Practice.draw()
			if not Practice.active then StoryBridge.draw() end -- FORK: cs07
			local opinions = not Practice.active and Game.system and ui.collapsingHeader(Standing.heading, {}) -- cs15
			if S.offer then
				ui.separator()
				ui.pushTextWrapPos(0.0)
				ui.textColored(colors.alertYellow, S.offer.text .. '?')
				ui.popTextWrapPos()
				-- a click that was meant for something else must not hit a question that has just come up
				local ready = Engine.nowTime - S.offer.shown > 0.7
				local yes = ui.button('Yes, do it', Vector2(0, 0)); ui.sameLine()
				local no = ui.button('No', Vector2(0, 0))
				if ready and (yes or no) then answerOffer(yes) end
			end
			ui.separator()
			local line = ui.getFrameHeightWithSpacing and (ui.getFrameHeightWithSpacing() + 6) or 38
			ui.child('chat', Vector2(0, -line), function()
				ui.pushTextWrapPos(0.0)
				local running, offered = {}, {}
				if opinions then running, offered = Alliances.list() end
				for _, e in ipairs(opinions and Standing.lines() or {}) do -- in place of the chat, so that no button is pushed out of the window
					ui.text(e.text)
					for _, why in ipairs(e.because) do ui.textColored(colors.fontDim, '  ' .. why) end
					for _, d in ipairs(running) do if d.band == e.id then ui.text('  ' .. string.interp(la.UNTIL, { deal = d.title, date = d.ends })) end end
					for _, d in ipairs(offered) do
						if d.band == e.id and not S.offer and ui.button(string.interp(la.MAKE, { deal = d.title }), Vector2(0, 0)) then proposeDeal(d.band, d.deal, true) end
					end
				end
				local selecting = not opinions and ChatText.draw(S.chat) -- cs82: a new line must not move the text away under the mouse
				ui.popTextWrapPos()
				if S.scroll and not opinions and not selecting then
					ui.dummy(Vector2(0, 0)) -- it scrolls to the middle of the last thing drawn, and that would be all of the messages
					ui.setScrollHereY(1.0); S.scroll = false
				end
			end)
			local entered
			ui.nextItemWidth(-(ui.calcButtonSize('Send').x + ui.calcButtonSize('Copy all').x + 2 * gap)) -- cs82
			ui.withStyleColors({ Text = ChatText.player_color }, function()
				S.input, entered = ui.inputText('##aicopilot', S.input, 'Tell your copilot...', { 'EnterReturnsTrue' })
			end)
			ui.sameLine()
			if ui.button('Send', Vector2(0, 0)) or entered then send(S.input) end
			ui.sameLine()
			if ui.button('Copy all', Vector2(0, 0), nil, 'Copy all messages. To copy a part, select it with the mouse and press Cmd+C or Ctrl+C') then ui.setClipboardText(ChatText.all(S.chat)) end
		end)
	end)
end

return {
	draw = draw,
}

-- Change log (oldest first)
-- 2027-01-01 - cs93: First version. The code comes from AIBridge.lua, and does the same as before (B-333).
-- 2027-01-01 - cs96: The window starts at the upper right, and says where it is, for the panel of the target.
