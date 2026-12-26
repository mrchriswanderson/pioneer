-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs03 -- CustomCodeDoc/change-sets/cs03-ai-bridge.md
--
-- The AI copilot, the game's side: a chat window, and a short list of commands that an AI sends through the MCP server
-- in copilot/. The requests come in through the game's local web server (src/aibridge).
-- What it never does: run scripts sent to it, steer the ship by hand, or fly before the player presses the button.

local AIBridge = require 'AIBridge'
local Engine = require 'Engine'
local Event = require 'Event'
local Game = require 'Game'
local Space = require 'Space'
local PlayerState = require 'PlayerState'
local ui = require 'pigui'

local QUIET_S = 20       -- after this long without a call the AI counts as idle
local CLIENT_S = 120    -- after this long without a call another AI may take over
local KEEP = 60          -- chat lines and events kept

-- ---------------------------------------------------------------------------------------------------------------------
-- JSON (the game's scripts have no writer of their own)

local ARRAY = {}
local function array(t) return setmetatable(t or {}, ARRAY) end

local escapes = { ['"'] = '\\"', ['\\'] = '\\\\', ['\n'] = '\\n', ['\r'] = '\\r', ['\t'] = '\\t' }
local function quote(s)
	return '"' .. s:gsub('[%c"\\]', function(c) return escapes[c] or string.format('\\u%04x', c:byte()) end) .. '"'
end

local function encode(v)
	local t = type(v)
	if t == 'string' then return quote(v) end
	if t == 'boolean' then return tostring(v) end
	if t == 'number' then
		if v ~= v or v == math.huge or v == -math.huge then return 'null' end
		if v == math.floor(v) and math.abs(v) < 1e15 then return string.format('%.0f', v) end
		return string.format('%.6g', v)
	end
	if t ~= 'table' then return 'null' end
	local out = {}
	if getmetatable(v) == ARRAY then
		for i = 1, #v do out[i] = encode(v[i]) end
		return '[' .. table.concat(out, ',') .. ']'
	end
	for k, x in pairs(v) do out[#out + 1] = quote(tostring(k)) .. ':' .. encode(x) end
	return '{' .. table.concat(out, ',') .. '}'
end

-- ---------------------------------------------------------------------------------------------------------------------
-- State. A new game or a loaded game starts it anew, so nothing of the AI's carries over by accident.

local S
local client, lastCall   -- the AI that is connected, and the real time of its last call
local waits = {}         -- the calls of 'wait' that are still open

local function newState()
	return {
		game = string.format('%x-%x', math.floor(Engine.nowTime * 1000), Engine.rand:Integer(0, 0x7fffffff)),
		allowed = false,  -- may the AI fly? Only the player's button sets it
		program = nil,    -- what the autopilot does for the AI
		last = nil,       -- how the AI's last program ended
		chat = {},        -- {id, from, text}
		messages = {},    -- the player's lines
		events = {},
		seen = 0,         -- the AI has every line and event up to this id
		nextId = 1,
		input = "",
		saved = false,
	}
end

local function push(list, item)
	item.id = S.nextId; S.nextId = S.nextId + 1
	list[#list + 1] = item
	if #list > KEEP then table.remove(list, 1) end
end

local function chatLine(from, text) push(S.chat, { from = from, text = text }); S.scroll = true end
-- 'wake' ends the AI's wait at once and says why; other events only ride along with the next answer
local function event(text, wake)
	local prev = S.events[#S.events]
	if prev and prev.text == text and Game.time - prev.game_time < 10 then return end
	if wake == true then wake = 'something happened' end
	push(S.events, { text = text, wake = wake or false, game_time = Game.time })
end

-- ---------------------------------------------------------------------------------------------------------------------
-- What the AI can know

local function round(x, n) local m = 10 ^ (n or 0); return math.floor(x * m + 0.5) / m end
local function km(m) return round(m / 1000, m < 1e7 and 1 or 0) end

local function kindOf(b)
	if b:IsStation() then return b:IsGroundStation() and 'ground_station' or 'orbital_station' end
	if b:IsPlanet() or b:IsMoon() then return b:IsMoon() and 'moon' or 'planet' end
	if b.superType == 'STAR' then return 'star' end
	return nil
end

local function handleOf(b) return b and b.path and ('body:' .. b.path.bodyIndex) or nil end

local function brief(b)
	if not b then return nil end
	return { handle = handleOf(b), name = b.label, kind = kindOf(b) }
end

local function places()
	local out = {}
	for _, b in ipairs(Space.GetBodies()) do
		if b.path and kindOf(b) then out[#out + 1] = b end
	end
	return out
end

local function findBody(handle)
	for _, b in ipairs(places()) do if handleOf(b) == handle then return b end end
	error("there is no place '" .. tostring(handle) .. "' in this system. Use pioneer_nearby to get handles.", 0)
end

local function programInfo(p)
	if not p then return nil end
	return { action = p.action, orbit = p.orbit, target = p.targetInfo, state = p.state, reason = p.reason,
		measured = p.measured or { distance_km = km(Game.player:DistanceTo(p.target)), relative_speed_m_s = round(Game.player:GetVelocityRelTo(p.target):length()) } }
end

-- Facts about the ship's place that a result can be checked against
local function measure(target)
	local P = Game.player
	local m = {}
	local dock = P:GetDockedWith()
	m.docked_with = dock and dock.label or nil
	if target and target:exists() then
		m.distance_km = km(P:DistanceTo(target))
		m.relative_speed_m_s = round(P:GetVelocityRelTo(target):length(), 1)
	end
	if P.frameBody and P:GetFlightState() == 'FLYING' then
		m.near = P.frameBody.label
		m.altitude_km = km(P:GetAltitudeRelTo(P.frameBody))
		local o = P:GetOrbit()
		if o and o.eccentricity >= 0 and o.eccentricity < 1 then
			m.orbit_low_point_km, m.orbit_high_point_km = km(o.perigee), km(o.apogee)
		end
	end
	return m
end

-- Other ships within 100 km, nearest first
local function shipsNear()
	local P, found = Game.player, {}
	for _, s in ipairs(Space.GetBodies('Ship')) do
		local d = P:DistanceTo(s)
		if s ~= P and d < 1e5 then
			found[#found + 1] = { name = s.label, type = s.shipId, flight_state = s:GetFlightState(), distance_km = km(d) }
		end
	end
	table.sort(found, function(x, y) return x.distance_km < y.distance_km end)
	local out = array()
	for i = 1, math.min(#found, 10) do out[i] = found[i] end
	return out
end

local function cargo()
	local out = array()
	local manager = Game.player:GetComponent('CargoManager')
	for name, info in pairs(manager.commodities) do out[#out + 1] = { name = name, count = info.count } end
	return { carried = out, free_space = manager:GetFreeSpace() }
end

local function nearby(a)
	local P, found = Game.player, {}
	local want = a.name and a.name:lower()
	for _, b in ipairs(places()) do
		local kind = kindOf(b)
		if (not want or b.label:lower():find(want, 1, true)) and (not a.kind or kind == a.kind) then
			local parent = b:GetSystemBody() and b:GetSystemBody().parent
			found[#found + 1] = { handle = handleOf(b), name = b.label, kind = kind, d = P:DistanceTo(b), at = parent and parent.name or nil }
		end
	end
	table.sort(found, function(x, y) return x.d < y.d end)
	local out = array()
	for i = 1, math.min(#found, a.limit or 15) do
		local f = found[i]; f.distance_km = km(f.d); f.d = nil; out[i] = f
	end
	return { places = out, found = #found, shown = #out }
end

local function status(a)
	local P = Game.player
	local y, mo, d, h, mi = Game.GetDateTime()
	local drive = P:GetInstalledHyperdrive()
	local out = {
		game_date = string.format('%04d-%02d-%02d %02d:%02d', y, mo, d, h, mi),
		system = Game.system and Game.system.name or 'hyperspace',
		time_acceleration = Game.GetTimeAcceleration(),
		time_acceleration_asked = Game.GetRequestedTimeAcceleration(),
		ai_may_fly = S.allowed,
		ship = {
			type = P.shipId, name = P.label, flight_state = P:GetFlightState(),
			hull_percent = round(P:GetHullPercent()), fuel_percent = round(P.fuel, 1),
			alert = P:GetAlertState(),
			autopilot_on_board = (P["autopilot_cap"] or 0) >= 1,
			hyperdrive = drive and drive:GetName() or nil,
			money = round(PlayerState.GetMoney()),
		},
		place = measure(nil),
		nav_target = brief(P:GetNavTarget()),
		program = programInfo(S.program),
		last_program = programInfo(S.last),
	}
	if a.all then out.places, out.ships_near, out.cargo = nearby({ limit = 10 }).places, shipsNear(), cargo() end
	return out
end

-- ---------------------------------------------------------------------------------------------------------------------
-- The AI's program: undock if needed, run the game's autopilot, check the goal

local function finish(state, reason)
	local p = S.program
	if not p then return end
	S.program = nil
	p.state, p.reason, p.measured = state, reason, measure(p.target)
	S.last = p
	if not Game.paused and Game.GetTimeAcceleration() ~= 'hyperspace' then Game.SetTimeAcceleration('1x') end
	event(string.format('%s %s: %s', p.label, state, reason), 'your program ended')
	chatLine('note', string.format('%s %s: %s', p.label, state, reason))
end

local orbitCall = { low = 'AIEnterLowOrbit', medium = 'AIEnterMediumOrbit', high = 'AIEnterHighOrbit' }

local function startAutopilot(p)
	local P = Game.player
	p.done, p.frames = nil, 0
	-- The control state comes first: setting it clears a running program.
	P:SetFlightControlState('CONTROL_AUTOPILOT')
	if p.action == 'dock' then P:AIDockWith(p.target)
	elseif p.action == 'orbit' then P[orbitCall[p.orbit]](P, p.target)
	else P:AIFlyTo(p.target) end
end

local function checkGoal(p)
	local P = Game.player
	if p.action == 'dock' then
		return P:GetDockedWith() == p.target, 'docked', 'the autopilot stopped, but the ship is not docked there'
	elseif p.action == 'orbit' then
		local o = P:GetOrbit()
		local air = p.target:GetSystemBody().hasAtmosphere and 100000 or 0
		local ok = P.frameBody == p.target and o.eccentricity >= 0 and o.eccentricity < 1 and o.perigee > air
		return ok, 'in orbit', 'the autopilot stopped, but this is not a safe orbit'
	end
	local limit = p.targetInfo.kind:find('station') and 200000 or 8 * p.target:GetPhysicalRadius()
	return P:DistanceTo(p.target) <= limit, 'arrived nearby. The ship now only coasts', 'the autopilot stopped far from the target'
end

local errors = {
	GRAV_TOO_HIGH = 'gravity there is too strong for this ship',
	REFUSED_PERM = 'the station refused permission to dock',
	PRESS_TOO_HIGH = 'the air pressure there is too high for this ship',
	ORBIT_IMPOSSIBLE = 'no such orbit is possible there',
}

local function updateProgram()
	local p, P = S.program, Game.player
	if not p then return end
	if not p.target:exists() then return finish('failed', 'the target is gone') end
	local flight = P:GetFlightState()
	if p.state == 'leaving' then
		-- the autopilot is already on: it lets the station or the ground push the ship out, then flies on
		if flight ~= 'FLYING' then return end
		if P:GetWheelState() == 1 then P:ToggleWheelState() end
		p.state = 'flying'
		if p.accel then Game.SetTimeAcceleration(p.accel) end
		return
	end
	p.frames = p.frames + 1
	if p.action == 'dock' and P:GetDockedWith() == p.target then return finish('reached', 'docked') end
	if flight == 'DOCKING' then return end
	if p.done and p.done ~= 'NONE' then return finish('failed', errors[p.done] or p.done) end
	if p.done then
		-- a docking bay takes the ship a moment after the autopilot lets go
		p.doneAt = p.doneAt or Game.time
		if p.action == 'dock' and Game.time - p.doneAt < 10 then return end
		local ok, yes, no = checkGoal(p)
		return finish(ok and 'reached' or 'ended', ok and yes or no)
	end
	if p.frames > 5 and not P:GetCurrentAICommand() and not Game.paused then
		finish('stopped', 'the autopilot was switched off in the game')
	end
end

local function stopProgram(reason)
	if not S.program then return false end
	finish('stopped', reason)
	local flight = Game.player:GetFlightState()
	if flight == 'FLYING' or flight == 'UNDOCKING' then
		-- "set speed" holds the ship's speed, so near a planet it does not simply fall
		Game.player:SetFlightControlState('CONTROL_FIXSPEED')
	end
	return true
end

-- ---------------------------------------------------------------------------------------------------------------------
-- The commands. Only these exist, each with the arguments that it knows.

local function mayFly()
	if not S.allowed then
		error("the player has the controls. Ask them to press 'Let the AI fly' in the AI copilot window. Nothing was done.", 0)
	end
	if Game.InHyperspace() then error('the ship is in hyperspace. Nothing was done.', 0) end
end

local accels = { paused = true, ['1x'] = true, ['10x'] = true, ['100x'] = true, ['1000x'] = true, ['10000x'] = true }

local commands = {
	status = { args = { all = 'boolean' }, run = status },

	nearby = { args = { name = 'string', kind = 'string', limit = 'number' }, run = nearby },

	target = { args = { target = 'string' }, run = function(a)
		mayFly()
		local b = findBody(a.target)
		Game.player:SetNavTarget(b)
		return { nav_target = brief(b), distance_km = km(Game.player:DistanceTo(b)) }
	end },

	fly = { args = { action = 'string', target = 'string', orbit = 'string' }, run = function(a)
		local P = Game.player
		if a.action == 'stop' then
			local stopped = stopProgram('stopped by the AI')
			return { stopped = stopped, note = stopped and 'the ship holds its speed' or 'no program of yours was running' }
		end
		mayFly()
		if (P["autopilot_cap"] or 0) < 1 then error('this ship has no autopilot. The player can buy one at a station, under equipment. Nothing was done.', 0) end
		if a.action ~= 'fly_to' and a.action ~= 'orbit' and a.action ~= 'dock' then error('unknown action. Nothing was done.', 0) end
		if not a.target then error('a target is needed. Nothing was done.', 0) end
		local b = findBody(a.target)
		local info = brief(b)
		local station = info.kind:find('station') ~= nil
		if a.action == 'dock' and not station then error(info.name .. ' is not a station. Nothing was done.', 0) end
		if a.action == 'orbit' and station then error(info.name .. ' is a station: dock there, or orbit its planet. Nothing was done.', 0) end
		if a.action == 'dock' and P:GetDockedWith() == b then error('the ship is already docked there. Nothing was done.', 0) end
		local state = P:GetFlightState()
		if state ~= 'FLYING' and state ~= 'DOCKED' and state ~= 'LANDED' then
			error('the ship is ' .. state .. '. Try again when that is over. Nothing was done.', 0)
		end
		if not S.saved then
			-- a way back, whatever the AI does. It replaces the last one of the same name
			local ok = pcall(Game.SaveGame, '_before_ai')
			S.saved = ok
			chatLine('note', ok and "Game saved as '_before_ai'" or 'The game could not be saved before the flight')
		end
		local replaced = S.program and S.program.label
		if S.program then stopProgram('replaced by a new program') end
		local orbit = a.action == 'orbit' and (a.orbit or 'low') or nil
		local label = ({ fly_to = 'Flight to ', dock = 'Docking at ', orbit = 'Orbit around ' })[a.action] .. info.name
		local p = { action = a.action, orbit = orbit, target = b, targetInfo = info, label = label, state = 'leaving' }
		P:SetNavTarget(b)
		-- The autopilot comes before the undocking. Without a running program the game takes the pilot for a human,
		-- and leaves the ship inside the station for them to fly out.
		startAutopilot(p)
		if state == 'FLYING' then
			p.state = 'flying'
		else
			Game.SetTimeAcceleration('1x')
			local left
			if state == 'DOCKED' then left = P:Undock() else P:BlastOff(); left = true end
			if not left then
				P:SetFlightControlState('CONTROL_MANUAL')
				error('the station did not let the ship go now. Try again in a minute. Nothing was done.', 0)
			end
		end
		S.program = p
		chatLine('note', label .. ' started')
		return { started = programInfo(p), replaced = replaced, next = 'use pioneer_wait; pioneer_time makes a long trip shorter' }
	end },

	time = { args = { acceleration = 'string' }, run = function(a)
		mayFly()
		if not accels[a.acceleration] then error('unknown time acceleration. Nothing was done.', 0) end
		-- the game drops back to 10x while a ship leaves a station, so ask again when it is out
		if S.program and S.program.state == 'leaving' then S.program.accel = a.acceleration end
		Game.SetTimeAcceleration(a.acceleration)
		return { asked = a.acceleration, note = 'near ships, stations and planets the game uses less by itself. It goes back to 1x when your program ends.' }
	end },

	say = { args = { text = 'string' }, run = function(a)
		local text = a.text:sub(1, 600)
		if #a.text > 600 then text = text:gsub('[\192-\255][\128-\191]*$', '') end -- no half letter at the end
		chatLine('ai', text)
		return { shown = true }
	end },
}

-- Returns the result, or nil and the reason why not
local function handle(req)
	local c = commands[req.method]
	if not c then return nil, 'unknown command. Nothing was done.' end
	local args = req.params or {}
	for k, v in pairs(args) do
		if not c.args[k] then return nil, "unknown argument '" .. tostring(k) .. "'. Nothing was done." end
		if type(v) ~= c.args[k] then return nil, "argument '" .. k .. "' must be a " .. c.args[k] .. '. Nothing was done.' end
	end
	local ok, r = pcall(c.run, args)
	if not ok then return nil, tostring(r) end
	return r
end

-- Lines and events stay here until the server says that it has them, so none is lost on the way.
local function unseen(list, seen)
	local out = array()
	for _, m in ipairs(list) do if m.id > seen then out[#out + 1] = m end end
	return out
end

-- Every answer has the player's words and the news with it.
local function reply(id, result, problem)
	return AIBridge.Reply(id, encode {
		ok = problem == nil, error = problem, result = result, game = S.game, busy = S.program ~= nil,
		player_messages = unseen(S.messages, S.seen), events = unseen(S.events, S.seen),
	})
end

local function refuse(id, problem) return AIBridge.Reply(id, encode { ok = false, error = problem .. ' Nothing was done.' }) end

-- An open 'wait' is answered when the player writes, when something happens, or when its time is up.
local function checkWaits()
	for i = #waits, 1, -1 do
		local w, why = waits[i], nil
		for _, e in ipairs(unseen(S.events, S.seen)) do why = why or e.wake or nil end
		if #unseen(S.messages, S.seen) > 0 then why = 'the player wrote' end
		if not why and Engine.nowTime >= w.ends then why = 'time is up' end
		if why or not AIBridge.IsWaiting(w.id) then
			table.remove(waits, i)
			lastCall = Engine.nowTime
			if why then
				local result = status({})
				result.ended_because = why
				reply(w.id, result)
			end
		end
	end
end

local function take(id, req)
	local now = Engine.nowTime
	if type(req.client) ~= 'string' then return refuse(id, "the request needs a 'client'.") end
	-- Two AIs at the same controls would undo each other's orders.
	if client and client ~= req.client and (#waits > 0 or now - lastCall < CLIENT_S) then
		return refuse(id, 'Another AI is connected to this game. Close that chat, or wait two minutes.')
	end
	if req.method == 'bye' then
		client = nil
		return AIBridge.Reply(id, encode { ok = true })
	end
	client, lastCall = req.client, now
	if req.game == S.game then
		S.seen = math.max(S.seen, tonumber(req.seen) or 0)
	elseif req.game ~= nil and req.method ~= 'status' then
		-- Only a look is safe when the game is a new one: an order may have been meant for the one before.
		return refuse(id, 'Another game was started or loaded. Call pioneer_status first.')
	end
	if req.method == 'wait' then
		local s = type(req.params) == 'table' and tonumber(req.params.max_s) or 20
		waits[#waits + 1] = { id = id, ends = now + math.max(0, math.min(s, 60)) }
		return
	end
	reply(id, handle(req))
end

local function poll()
	for _ = 1, 8 do -- a few in one frame, so that the game never stutters
		local id, req = AIBridge.Next()
		if not id then break end
		take(id, req)
	end
	checkWaits()
end

-- ---------------------------------------------------------------------------------------------------------------------
-- The window

local colors = ui.theme.colors

local function light()
	local green = colors.alertGreen or colors.reticuleCircle
	if #waits > 0 then return green, 'AI is listening' end
	if not client then return colors.fontDim, 'No AI connected yet' end
	if Engine.nowTime - lastCall > QUIET_S then return colors.alertYellow, 'AI idle: write in its own app to wake it' end
	return green, 'AI is working'
end

local who = { you = 'You: ', ai = 'AI: ', note = '- ' }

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

local function draw()
	local size = Vector2(ui.screenWidth * 0.24, ui.screenHeight * 0.36)
	ui.setNextWindowSize(size, 'FirstUseEver')
	ui.setNextWindowPos(Vector2(ui.screenWidth - size.x - 12, ui.screenHeight * 0.30), 'FirstUseEver')
	ui.window('AI copilot', { 'NoFocusOnAppearing', 'NoScrollbar' }, function()
		ui.withFont(ui.fonts.pionillium.details, function()
			local color, text = light()
			ui.textColored(color, text)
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
			ui.separator()
			local line = ui.getFrameHeightWithSpacing and (ui.getFrameHeightWithSpacing() + 6) or 38
			ui.child('chat', Vector2(0, -line), function()
				ui.pushTextWrapPos(0.0)
				for _, m in ipairs(S.chat) do
					ui.textColored(m.from == 'note' and colors.fontDim or colors.font, who[m.from] .. m.text)
				end
				ui.popTextWrapPos()
				if S.scroll then ui.setScrollHereY(1.0); S.scroll = false end
			end)
			local entered
			S.input, entered = ui.inputText('##aicopilot', S.input, 'Tell your copilot...', { 'EnterReturnsTrue' })
			ui.sameLine()
			if ui.button('Send', Vector2(0, 0)) or entered then send(S.input) end
		end)
	end)
end

-- ---------------------------------------------------------------------------------------------------------------------
-- Hooks into the game

Event.Register('onAICompleted', function(ship, err)
	if S and S.program and ship:IsPlayer() then S.program.done = err or 'NONE' end
end)

local function playerEvent(name, text, wake)
	Event.Register(name, function(ship, other)
		if S and ship:IsPlayer() then event(text(other), wake) end
	end)
end
playerEvent('onShipDocked', function(s) return 'docked at ' .. s.label end)
playerEvent('onShipUndocked', function(s) return 'left ' .. s.label end)
playerEvent('onShipAlertChanged', function(a) return 'alert: ' .. tostring(a) end, true)
playerEvent('onShipHit', function(by) return 'the ship was hit' .. (by and by.label and (' by ' .. by.label) or '') end, true)
playerEvent('onShipCollided', function(o) return 'the ship bumped into ' .. (o and o.label or 'something') end, true)
playerEvent('onEnterSystem', function() return 'arrived in ' .. Game.system.name end)
playerEvent('onLeaveSystem', function() return 'left the system' end)

Event.Register('onGameStart', function()
	S = newState()
	waits = {}
	chatLine('note', "Connect an AI, then write here. It flies only after you press 'Let the AI fly'.")
end)
Event.Register('onGameEnd', function()
	S = nil
	for _, w in ipairs(waits) do refuse(w.id, 'The flight has ended: the player left the game, or loads another one.') end
	waits = {}
end)

-- The window's code runs in every frame, also while the game is paused, so the AI gets its answers then too.
ui.registerModule('game', { id = 'ai-bridge', draw = function()
	if not S or not Game.player or not AIBridge.Port() then return end
	updateProgram()
	poll()
	if ui.shouldDrawUI() then draw() end
end })

return {}
