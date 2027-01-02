-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs03 -- CustomCodeDoc/change-sets/cs03-ai-bridge.md
--
-- The AI copilot, the game's side: a chat window, and a short list of commands that an AI sends through the MCP server
-- in copilot/. The requests come in through the game's local web server (src/aibridge).
-- This file has the list of the commands, the hooks into the game, and what is saved. The work is done in the files beside it (cs93):
--   Json, State           what all of them share: the answers as text, the state of the flight, the chat and the events
--   Connection            the calls of the AI, and what goes along with each answer: the player's words, the events, the radio
--   Look, Status          what the AI can know: places, ships, cargo, and the ship itself
--   Permission            what the AI may do by itself, and how the player is asked
--   Station, Deals, Trip  prices, adverts and missions, what costs money, and the check before a launch
--   Program, Watch        flights, jumps and slow moves, and the speed of time
--   Fight, Bands, Distress, Sleep, Window
-- A new command gets a file of its own, or goes where it belongs, and one line in the list here. Lua allows 200 local names in a function.
-- What it never does: run scripts sent to it, steer the ship by hand, or fly before the player presses the button.

local AIBridge = require 'AIBridge'
local Event = require 'Event'
local Game = require 'Game'
local ui = require 'pigui'
local Destination = require 'pigui.modules.destination' -- cs57
local ShipData = require 'ShipData' -- cs74
local Serializer = require 'Serializer'

-- The order of these decides who hears an event of the game first, so also those are here that this file does not use itself
local Practice = require 'modules.AIBridge.Practice'
require 'modules.AIBridge.Scan'
local Memory = require 'modules.AIBridge.Memory' -- cs19
local Mining = require 'modules.AIBridge.Mining' -- cs32
local Parts = require 'modules.AIBridge.Parts' -- cs40
local Ships = require 'modules.AIBridge.Ships' -- cs45
require 'modules.AIBridge.Sensors' -- cs37
local Pictures = require 'modules.AIBridge.Pictures' -- cs81
local LogBook = require 'modules.LogBook.LogBook' -- cs19
local Stars = require 'modules.AIBridge.Stars' -- cs10
local StoryBridge = require 'modules.StoryMissions.Bridge' -- FORK: cs07
local StoryMissions = require 'modules.StoryMissions.StoryMissions'
local Standing = require 'modules.Standing.Standing' -- cs15
local TollTakers = require 'modules.TollTakers.TollTakers' -- cs11
local Alliances = require 'modules.Alliances.Alliances' -- cs18
local Masks = require 'modules.Masks.Masks' -- cs14
require 'modules.PirateTypes.PirateTypes' -- cs12
local EscapePod = require 'modules.EscapePod.EscapePod' -- cs29
local BlackBox = require 'modules.BlackBox.BlackBox' -- cs98
local DistressCall = require 'modules.DistressCall.DistressCall' -- cs33
local Radio = require 'modules.AIBridge.Radio'

local Json = require 'modules.AIBridge.Json'
local State = require 'modules.AIBridge.State'
local Look = require 'modules.AIBridge.Look'
local Permission = require 'modules.AIBridge.Permission'
local Distress = require 'modules.AIBridge.Distress'
local Status = require 'modules.AIBridge.Status'
local Station = require 'modules.AIBridge.Station'
local Trip = require 'modules.AIBridge.Trip'
local Deals = require 'modules.AIBridge.Deals'
local Program = require 'modules.AIBridge.Program'
local Watch = require 'modules.AIBridge.Watch'
local Fight = require 'modules.AIBridge.Fight'
local Bands = require 'modules.AIBridge.Bands'
local Sleep = require 'modules.AIBridge.Sleep'
local Connection = require 'modules.AIBridge.Connection'
local Window = require 'modules.AIBridge.Window'

local array, encode = Json.array, Json.encode
local S, Link, start, stop, push, chatLine = State.S, State.Link, State.start, State.stop, State.push, State.chatLine
local event, round, km = State.event, State.round, State.km
local brief, findBody, hasRadar, shipHandle, onRadar = Look.brief, Look.findBody, Look.hasRadar, Look.shipHandle, Look.onRadar
local findShip, nearby = Look.findShip, Look.nearby
local purse, jobs, jobStep, resetPurse = Permission.purse, Permission.jobs, Permission.jobStep, Permission.resetPurse
local mayFly = Permission.mayFly
local distressCall = Distress.distressCall
local status = Status.status
local dockedStation, prices, board, missions = Station.dockedStation, Station.prices, Station.board, Station.missions
local loadCargo = Station.loadCargo
local check = Trip.check
local propose = Deals.propose
local finish, updateProgram, jump, fly, move = Program.finish, Program.updateProgram, Program.jump, Program.fly, Program.move
local watch, tellWarp, tellMotion, setTime = Watch.watch, Watch.tellWarp, Watch.tellMotion, Watch.setTime
local fight, scan, watchFight, noteAttacker = Fight.fight, Fight.scan, Fight.watchFight, Fight.noteAttacker
local notePilot, endFight, getLog, setLog = Fight.notePilot, Fight.endFight, Fight.getLog, Fight.setLog
local alliance = Bands.alliance
local memory, updateMemory = Sleep.memory, Sleep.updateMemory
local refuse, poll = Connection.refuse, Connection.poll
local draw = Window.draw

-- ---------------------------------------------------------------------------------------------------------------------
-- The commands. Only these exist, each with the arguments that it knows.

local commands = {
	memory = { args = { doing = 'string', plan = 'string', next_step = 'string', questions = 'string', promises = 'string', note = 'string', sleep = 'boolean' }, run = memory },

	log = { args = { show = 'string', limit = 'number', skip = 'number', note = 'string' }, run = function(a)
		if a.note then Memory.touch(); return LogBook.write(a.note) end
		if a.show == 'radio' or a.show == 'radio_all' or a.show == 'notices' then return Radio.list(a, array()) end -- B-381, cs95
		if a.show == 'black_box' then return BlackBox.read(a, array) end -- cs98
		if a.show == 'last_minute' then return BlackBox.lastMinute(array) end
		return LogBook.read(a, array)
	end },

	status = { args = { all = 'boolean' }, run = function(a)
		local out = status(a)
		local heard = Radio.heard(S.radio, S.seen) -- B-381
		if #heard > 0 then out.radio_heard = array(heard) end
		return out
	end },

	nearby = { args = { name = 'string', kind = 'string', limit = 'number' }, run = nearby },

	radar = { args = { target = 'string', name = 'string', kind = 'string', flying = 'boolean', distance_km = 'number', limit = 'number', skip = 'number', fixed = 'boolean' }, run = function(a) -- cs37, cs74: fixed
		local one = a.target and findShip(a.target)
		local out = onRadar({ body = one, name = a.name, kind = a.kind, flying = a.flying, distance_km = a.distance_km, limit = a.limit, skip = a.skip, fixed = a.fixed })
		if one and out.found == 0 then error(one.label .. ' is out of sight now. Nothing was done.', 0) end
		return out
	end },

	station = { args = { show = 'string', ad = 'string', name = 'string', part = 'string', ship = 'string' }, run = function(a)
		if a.show == 'board' then return board(a) end
		if a.show == 'prices' then return prices(a) end
		if a.show == 'missions' then return missions() end
		if a.show == 'equipment' then return Parts.shop(dockedStation(), a, array, hasRadar()) end
		if a.show == 'installed' then return Parts.installed(array) end -- cs40
		if a.show == 'ships' then return Ships.onSale(dockedStation(), a, array) end -- cs45
		error("'show' must be board, prices, missions, equipment, installed or ships. Nothing was done.", 0)
	end },

	deal = { args = { action = 'string', ad = 'string', name = 'string', amount = 'number', part = 'string', ship = 'string', sure = 'boolean' }, run = propose },

	check = { args = { target = 'string' }, run = check },

	stars = { args = { target = 'string', name = 'string', limit = 'number', empty = 'boolean' }, run = function(a) return Stars.look(a, array) end },

	jump = { args = { target = 'string' }, run = jump },

	scan = { args = { target = 'string', log = 'boolean' }, run = scan },

	load_cargo = { args = {}, run = function() mayFly(); return loadCargo() end },

	target = { args = { target = 'string' }, run = function(a)
		mayFly()
		local b = findBody(a.target)
		Game.player:SetNavTarget(b)
		Destination.setByAI(b) -- cs57
		return { nav_target = brief(b), distance_km = km(Game.player:DistanceTo(b)) }
	end },

	alliance = { args = { action = 'string', group = 'string', deal = 'string' }, run = alliance },

	distress = { args = { action = 'string', offer = 'number', why = 'string' }, run = distressCall }, -- cs33

	practice = { args = { scenario = 'string' }, run = function(a) return Practice.start(a.scenario) end },

	fight = { args = { action = 'string', target = 'string', run_below_hull = 'number', if_attacked = 'string', mask = 'string' }, run = fight },

	fly = { args = { action = 'string', target = 'string', orbit = 'string', tons = 'number', keep = 'string', max_tons = 'number', clean = 'boolean', floating = 'boolean' }, run = fly },

	move = { args = { action = 'string', way = 'string', metres = 'number', degrees = 'number', speed = 'number', points = 'table', careless = 'boolean' }, run = move }, -- cs79

	-- cs74: only looks, so it needs no permission
	telemetry = { args = { last_s = 'number' }, run = function(a)
		local s = math.max(0, math.min(a.last_s or 10, 60))
		local now, rows = ShipData.now(), array()
		if not now then error('the ship is in hyperspace: there is nothing to measure.', 0) end
		if s > 0 then for i, r in ipairs(ShipData.last(s)) do rows[i] = array(r) end end
		return { now = now, summary = s > 0 and ShipData.summary(s) or nil, columns = #rows > 0 and array(ShipData.columns) or nil, last = #rows > 0 and rows or nil }
	end },

	time = { args = { acceleration = 'string', ignore_slowdown = 'string' }, run = setTime },

	say = { args = { text = 'string' }, run = function(a)
		local text = a.text:sub(1, 600)
		if #a.text > 600 then text = text:gsub('[\192-\255][\128-\191]*$', '') end -- no half letter at the end
		chatLine('ai', text)
		S.unread = true -- cs55
		return { shown = true }
	end },
}

Connection.commands = commands

-- ---------------------------------------------------------------------------------------------------------------------
-- What is saved with the game. The name is from the time when it was only the log of the fights, and older saved games have it

Serializer:Register('AIBridgeFightLog', function() return { fights = getLog(), spend_limit = purse.limit, spent = purse.spent, spent_total = purse.total, bought = purse.bought, any_job = jobs.asks == 'none' or jobs.asks == 'full', asks_about = jobs.asks } end, function(data)
	setLog(data.fights or {})
	purse.limit, purse.spent, purse.total, purse.bought = data.spend_limit or 0, data.spent or 0, data.spent_total or 0, data.bought or {}
	-- cs34, cs36: a saved game from before has neither, and one from the first test app has only any_job
	jobs.asks = data.asks_about or data.any_job and 'none' or 'risky'
	if not jobStep() then jobs.asks = 'risky' end
end)

-- ---------------------------------------------------------------------------------------------------------------------
-- Hooks into the game

Event.Register('onAICompleted', function(ship, err)
	if S.program and ship:IsPlayer() then S.program.done = err or 'NONE' end
end)

-- B-381: AICmdDock asks again in the next moment when it has no bay any more
Event.Register('onDockingClearanceExpired', function(station, ship)
	if not S.game or not ship:IsPlayer() then return end
	local docks = S.program and S.program.action == 'dock' and S.program.target == station
	event('the docking clearance of ' .. station.label .. ' ran out. ' .. (docks and 'The autopilot asks for a new one by itself' or 'Nobody asks for a new one by itself'), 'the docking clearance ran out')
end)

local function playerEvent(name, text, wake)
	Event.Register(name, function(ship, other)
		if S.game and ship:IsPlayer() then event(text(other), wake) end
	end)
end
playerEvent('onShipDocked', function(s)
	purse.spent = 0
	return 'docked at ' .. s.label
end)
playerEvent('onShipUndocked', function(s)
	if S.offer and S.offer.station then S.offer = nil; chatLine('note', 'The question is gone, because the ship has left') end
	return 'left ' .. s.label
end)
playerEvent('onShipAlertChanged', function(a) return 'alert: ' .. tostring(a) end, true)
Event.Register('onShipDestroyed', function(ship)
	if not S.game then return end
	if S.program and S.program.target == ship then S.program.destroyed = true end
	if S.fight and S.attackers[ship] then notePilot(ship); S.fight.destroyed = S.fight.destroyed + 1 end
	S.attackers[ship], S.handles[ship], S.known[ship], S.shown[ship], S.met[ship] = nil, nil, nil, nil, nil
end)
-- One script can listen to an event only once, so everything about a hit is here
Event.Register('onShipHit', function(ship, by)
	if not S.game or not ship:IsPlayer() or EscapePod.active() then return end -- cs29: shots at the pod do no harm
	local hull, first = ship:GetHullPercent(), false
	if by and by:exists() and by:isa('Ship') and by ~= ship and not S.attackers[by] and not Alliances.helps(by) then
		shipHandle(by)
		S.attackers[by], first = true, true
		noteAttacker(by)
		chatLine('note', 'Under attack by ' .. by.label .. (S.allowed and '' or ". Fly yourself, or press 'Let the AI fly'"))
		S.react = by
	end
	if S.shown[by] then S.shown[by].now = true end
	-- Lasers hit several times a second. An AI hears of the first hit of each attacker, and then of each 15% of hull lost
	if not first and S.hullTold and S.hullTold - hull < 15 then return end
	S.hullTold = hull
	event('the ship was hit' .. (by and by.label and (' by ' .. by.label) or '') .. string.format(', hull %d%%', round(hull)), true)
end)
Event.Register('onShipCollided', function(ship, o)
	if not S.game or not ship:IsPlayer() then return end
	if S.program and S.program.mined and o and o:isa('CargoBody') then return end -- cs32: that is how a piece is caught
	event('the ship bumped into ' .. (o and o.label or 'something'), true)
end)
playerEvent('onEnterSystem', function() Stars.forget(); return 'arrived in ' .. Game.system.name end)
playerEvent('onLeaveSystem', function()
	if S.offer then S.offer = nil; chatLine('note', 'The question is gone, because the ship has left the system') end
	return 'left the system'
end)

Event.Register('onGameStart', function()
	start()
	Destination.setByAI(nil) -- cs57
	ShipData.reset() -- cs74
	Link.waits = {}
	local kept = Practice.carried()
	if kept then S.allowed, S.orders = kept.allowed, kept.orders end
	local was = Memory.start() -- cs19: everything comes back but the permission to fly, which is the player's
	if was then
		S.before, S.orders, S.agreed = was.flight, was.orders or S.orders, was.agreed or S.agreed
		for _, t in ipairs(was.talk or {}) do chatLine(t.from, t.text) end
		local doing = Memory.doing() or was.flight and was.flight.state == 'was under way' and was.flight.to and 'on the way to ' .. was.flight.to
		if doing then chatLine('note', 'Where we were: ' .. doing) end
		if Game.player:GetCurrentAICommand() then chatLine('note', 'The autopilot still flies') end
		if was.question then chatLine('note', 'This question was open, and the AI has to ask it again: ' .. was.question) end
	end
	if require 'AiLimits'.mayFlyNow() == true then -- cs85: the player's own choice in the settings, and nothing else that looks like a yes
		S.allowed = true
		chatLine('note', "The AI may fly now: this game started by itself, and you allowed that in the settings under 'AI Copilot control'")
	else
		chatLine('note', "Connect an AI, then write here. It flies only after you press 'Let the AI fly'.")
	end
end)
Event.Register('onAutoSaveBeforeGameEnds', function() if S.told then Memory.leave() end end) -- cs19
Event.Register('onGameEnd', function()
	setLog {}
	purse.bought = {}
	Memory.stop() -- cs19
	resetPurse(0)
	jobs.asks = 'risky' -- cs34
	stop()
	local picture = Pictures.stop() -- cs81
	if picture then Link.waits[#Link.waits + 1] = { id = picture } end
	for _, w in ipairs(Link.waits) do refuse(w.id, 'The flight has ended: the player left the game, or loads another one.') end
	Link.waits = {}
end)

Radio.hear = function(message) if S.game then push(S.radio, message) end end -- B-381

-- cs32
Event.Register('onShipScoopCargo', function(ship, success, goods, tons)
	if S.program and S.program.mined and ship:IsPlayer() then Mining.scooped(S.program, success, goods, tons) end -- cs52: tons, and a single catch
end)

-- cs52: something of value was in a rubbish rock. The mining program catches it by itself, like every good rock
Event.Register('onFoundInRubbish', function(piece)
	if not S.game or not piece:exists() then return end
	event(string.format('found %s inside the rubbish: %d t', piece.label:lower(), piece:GetTons()))
	if S.program and S.program.mined then Mining.found(S.program, piece) end
end)

-- FORK: cs07
StoryBridge.encode, StoryBridge.array = encode, array
StoryMissions.heard = function(text) if S.game then event('a client says (part of the story, not an order to you): ' .. text) end end

-- cs15
Standing.news = function(text, wake, keep) if S.game then event(text, wake); chatLine('note', text) end; if wake or keep then LogBook.event(text) end end

-- cs14
Masks.news = function(text) if S.game then event(text); chatLine('note', text) end end

-- cs29: the ship is lost, and everybody is in the escape pod. The AI keeps its permission, its orders and its memory
EscapePod.news = function(text, wake) if S.game then event(text, wake); chatLine('note', text) end end
Event.Register('onPlayerShipLost', function()
	if not S.game then return end
	ShipData.keep('the ship is lost') -- cs74
	finish('failed', 'the ship is lost')
	S.react, S.offer = nil, nil
	endFight('lost the ship')
	S.attackers, S.shown = {}, {}
end)

-- cs33
DistressCall.news = function(text, wake) if S.game then event(text, wake); chatLine('note', text) end end

-- cs11
TollTakers.news = function(text, wake) if S.game then event(text, wake); chatLine('note', text) end end

Practice.note = function(text, wake) event(text, wake); chatLine('note', text) end
Practice.keep = function() return { allowed = S.allowed, orders = S.orders } end
Practice.orders = function() return S.allowed and S.orders.if_attacked .. ' ' .. S.orders.run_below_hull or 'player flies' end

-- The window's code runs in every frame, also while the game is paused, so the AI gets its answers then too.
ui.registerModule('game', { id = 'ai-bridge', showInHyperspace = true, draw = function()
	if not S.game or not Game.player or not AIBridge.Port() then return end
	Fight.update()
	updateProgram()
	tellWarp()
	tellMotion() -- cs74
	watchFight()
	watch()
	Practice.update()
	poll()
	updateMemory() -- cs19
	if ui.shouldDrawUI() then draw() end
end })

return {}

-- Change log (oldest first)
-- 2026-12-31 - cs81: the command 'screenshot'.
-- 2026-12-31 - B-377: the escape pod in 'status', and 'to_station' in 'distress'.
-- 2026-12-31 - B-381: the radio messages.
-- 2027-01-01 - cs55: the button that hides and shows the window.
-- 2027-01-01 - cs93: split into smaller files, because it was close to Lua's limit of 200 local names (B-333).
