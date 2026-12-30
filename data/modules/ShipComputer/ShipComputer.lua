-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs28 -- CustomCodeDoc/change-sets/cs28-ship-computer.md
--
-- The ship computer: a program decides what the ship does, and a chain of parts decides how late. The radar looks, a port reads, the
-- CPU thinks, a port sends the order. In this first piece it works only in combat practice. The program itself runs shut in a room
-- of its own (src/shipcomputer), and the autopilot still flies.

local Engine = require 'Engine'
local Game = require 'Game'
local ShipComputer = require 'ShipComputer'
local ui = require 'pigui'

local colors = ui.theme.colors

local M = {}

-- The parts that come with every ship. Balance, not physics: these are the numbers to change when the reaction feels wrong
M.parts = {
	port_in = 100,      -- words in a second
	cpu = 200,          -- steps in a second
	port_out = 20,      -- words in a second
	memory = 4096,      -- bytes
}
-- cs44: how often the radar looks comes from the radar in the ship. A test can still set parts.radar_s
local function radarSeconds() return M.parts.radar_s or M.ship.radar_s() end
local OWN_WORDS, TRACK_WORDS, ORDER_WORDS = 8, 8, 4
local MOST_STEPS = 2000 -- a look that takes more is stopped
local MOST_FAILS = 3    -- failed looks in a row, then the program is switched off
local LINES = 4         -- decisions that the window shows

M.programs = { { id = 'careful-fighter', name = 'Careful fighter',
	about = 'It attacks a ship that shoots at us, and runs when the hull gets low and the other ship is in a better state.' } }

-- cs43 -- CustomCodeDoc/change-sets/cs43-ai-programs.md
local LOAD_S_PER_KB = 1.0 -- a new program comes through the port. The old one flies until then
local FIGHTS = 10         -- finished fights that the AI can look at
local MOST_LINES = 30     -- decisions of one fight that are kept for that
local chosen = M.programs[1] -- the program that the computer has, or gets when it is switched on: { id or text, name, about, by }
local coming                 -- the next one, on its way: { program, ready, took }
local fights = {}            -- the newest first

-- AIBridge.lua fills this in: readings(), tracks(count), attack(id), escape(), hold(), ecm(), take(), stop(), note(text, wake), ready()
M.ship = {}

M.wanted = false        -- the player has switched it on. It stays so for the next practice fight
local C                 -- the computer while a program is loaded
local last = {}         -- the decisions of the last fight in which it did something
local why               -- why the program is off, when the player did not do that

local function round(x, n) local m = 10 ^ (n or 0); return math.floor(x * m + 0.5) / m end

local function clearChain(c)
	c.nextScan, c.waiting, c.arrived, c.out = nil, nil, nil, {}
	c.portFree, c.cpuFree, c.outFree = 0, 0, 0
end

local function load()
	local program = chosen
	local text = program.text or ShipComputer.Read(program.id)
	if not text then return nil, 'the program is not there' end
	local result = ShipComputer.Load(text, MOST_STEPS, M.parts.memory)
	if result.problem then return nil, result.problem .. (result.line > 0 and ', line ' .. result.line or '') end
	-- 'most' are the largest delays of this fight, because the window promises 'at most'
	local c = { program = program, memory = result.memory, tracks = result.tracks, fails = 0, most = { read = 0, think = 0, send = ORDER_WORDS / M.parts.port_out }, lines = {}, all = {}, programs = { program.name } }
	clearChain(c)
	return c
end

function M.isOn() return C ~= nil end
function M.name() return C and C.program.name end
function M.program() return chosen end

-- Switches the program off. Its ship is left to the one who does that
function M.off(reason)
	M.wanted = false
	if not C then return end
	C, why = nil, reason
	ShipComputer.Unload()
	if coming then chosen, coming = coming.program, nil end
	M.ship.note('Ship computer off: ' .. (reason or 'the player has the controls'), true)
end

-- The button of the player
function M.takeControls() M.ship.stop(); M.off() end

function M.on()
	local problem = M.ship.ready()
	if problem then why = problem; return false end
	local c
	c, why = load()
	if not c then return false end
	M.ship.take()
	C, M.wanted = c, true
	M.ship.note('Ship computer on: ' .. c.program.name .. '. It flies by itself')
	return true
end

-- A new game has a new ship, and an empty computer
function M.newGame(practice)
	C, why = nil, nil
	if coming then chosen, coming = coming.program, nil end -- it had time enough to arrive
	ShipComputer.Unload()
	if practice and M.wanted then M.on() end
end

local function line(c, entry)
	table.insert(c.lines, 1, entry)
	c.lines[LINES + 1] = nil
	if #c.all < MOST_LINES then c.all[#c.all + 1] = entry end
	last = c.lines
	print(string.format('[ShipComputer] %.2f s: %s (%s), %.2f s ' .. (entry.loaded and 'to load' or 'after the look') .. '%s. Shields seen %s, now %s. Hull seen %s, now %s', entry.at, entry.what, entry.why or '', entry.late,
		entry.after_hit and string.format(', %.2f s after the first hit', entry.after_hit) or '', tostring(entry.saw.shields), tostring(entry.now.shields), tostring(entry.saw.hull), tostring(entry.now.hull)))
end

local WHAT = { attack = 'attack', escape = 'run away', hold = 'stop', ecm = 'ECM against missiles', tell = 'says' }

-- The change comes between two looks. Orders that are on their way still count, and the ship goes on with what it does
local function change(c, now)
	local program = coming.program
	local result = ShipComputer.Load(program.text or ShipComputer.Read(program.id), MOST_STEPS, M.parts.memory)
	chosen = program
	if result.problem then coming = nil; M.ship.stop(); return M.off('the new program does not load: ' .. result.problem) end -- it was checked, so this does not happen
	c.program, c.memory, c.tracks, c.fails, c.problem = program, result.memory, result.tracks, 0, nil
	c.programs[#c.programs + 1] = program.name
	c.most.think = 0
	if c.started then
		local r = M.ship.readings()
		line(c, { what = 'new program', why = program.name, late = coming.took, loaded = true, at = now - c.started, saw = r, now = r })
	end
	M.ship.note('Ship computer: the program ' .. program.name .. ' flies now', true)
	coming = nil
end

local function carryOut(c, o, now)
	local entry = { what = WHAT[o.name], why = o.why ~= '' and o.why or nil, late = o.at - o.seen.at, at = o.at - c.started, saw = o.seen.ship, now = M.ship.readings() }
	if o.name == 'tell' then
		entry.why = o.value
	else
		local ok, result = pcall(M.ship[o.name], o.value)
		if not ok then entry.refused = tostring(result) end
		if ok and o.name == 'attack' then
			entry.what = 'attack ' .. (result or '')
			-- only for the first one: later, the program knows of a ship and goes for another one first
			if c.firstHit and not c.answered then entry.after_hit = o.at - c.firstHit end
			c.answered = true
		end
		if ok and o.name ~= 'ecm' then c.doing = entry.what end
		if ok and o.name == 'ecm' and not result then return end -- it is still charging, and the program asks at every look
	end
	line(c, entry)
end

local function failed(c, result)
	c.fails = c.fails + 1
	c.problem = result.problem .. (result.line > 0 and ', line ' .. result.line or '')
	print('[ShipComputer] the program stopped: ' .. c.problem)
	if c.all[MOST_LINES] == nil then c.all[#c.all + 1] = { failed = c.problem, at = Game.time - c.started } end
	if c.fails >= MOST_FAILS then
		M.ship.stop()
		M.off('the program failed ' .. MOST_FAILS .. ' times: ' .. c.problem)
	end
end

-- Moves everything through the chain up to this moment. All parts work at the same time. A frame of the game is short, but not
-- nothing, so each part begins when the one before it was really done, and not at the next frame.
local function chain(c, now)
	local parts = M.parts
	if not c.nextScan then c.nextScan = now end
	if now >= c.nextScan then
		c.waiting = { at = now, ship = M.ship.readings(), tracks = M.ship.tracks(c.tracks) } -- an older look that still waits is lost
		c.nextScan = math.max(c.nextScan + radarSeconds(), now)
	end
	if c.waiting and c.portFree <= now and not c.arrived then
		local s = c.waiting; c.waiting = nil
		local took = (OWN_WORDS + TRACK_WORDS * #s.tracks) / parts.port_in
		s.arrives = math.max(s.at, c.portFree) + took
		c.portFree, c.arrived = s.arrives, s
		c.most.read = math.max(c.most.read, took)
	end
	local s = c.arrived
	if s and s.arrives <= now and c.cpuFree <= now then
		c.arrived = nil
		local start = math.max(s.arrives, c.cpuFree)
		for _, t in ipairs(s.tracks) do t.age = start - s.at end
		local result = ShipComputer.Look(s.ship, s.tracks)
		if not result then return end
		local took = result.steps / parts.cpu
		c.cpuFree, c.steps, c.memory, c.seen = start + took, result.steps, result.memory, s
		c.most.think = math.max(c.most.think, took)
		if result.problem then return failed(c, result) end
		c.fails, c.problem, c.tracks = 0, nil, result.tracks
		for _, o in ipairs(result.orders) do
			c.outFree = math.max(c.cpuFree, c.outFree) + ORDER_WORDS / parts.port_out
			o.at, o.seen = c.outFree, s
			c.most.send = math.max(c.most.send, o.at - c.cpuFree)
			c.out[#c.out + 1] = o
		end
	end
	while C == c and c.out[1] and c.out[1].at <= now do carryOut(c, table.remove(c.out, 1), now) end
end

-- Called in every frame. 'fighting' is false while a practice fight is still being prepared, or when there is none
function M.update(fighting)
	if not C or Game.paused then return end
	if coming and Game.time >= coming.ready and C.cpuFree <= Game.time then change(C, Game.time); if not C then return end end
	if not fighting then return clearChain(C) end
	if Game.GetTimeAcceleration() ~= '1x' then return clearChain(C) end -- at fast time it only waits
	if C.over then return end
	C.started = C.started or Game.time
	chain(C, Game.time)
end

-- The game knows when the first shot hit. The program does not, until its radar looks again
function M.hit() if C then C.firstHit = C.firstHit or Game.time end end

-- What the window shows: the delay of each part, their sum and the slowest one
function M.delays(c)
	c = c or C
	local list = { { 'radar', radarSeconds() }, { 'port in', c.most.read }, { 'CPU', c.most.think }, { 'port out', c.most.send } }
	local sum, slowest = 0, list[1]
	for _, part in ipairs(list) do
		sum = sum + part[2]
		if part[2] > slowest[2] then slowest = part end
	end
	return list, sum, slowest[1]
end

-- ---------------------------------------------------------------------------------------------------------------------
-- For the AI (cs43): what the computer can do, a check, a new program, and how the fights went

-- A small fight, look by look. A program is tried on it before it may fly
local function track(n, t)
	local out = { id = 'ship:' .. n, hostile = true, kind = 'Pumpkinseed', distance = 1000 * n, error = 0, closing = 50, bearing = 10 * n, hull = 100, shields = 100, age = 0.3 }
	for k, v in pairs(t or {}) do out[k] = v end
	return out
end
local function own(t)
	local out = { hull = 100, shields = 100, fuel = 90, attacked = true, missile_near = false }
	for k, v in pairs(t) do out[k] = v end
	return out
end
local EXAMPLES = {
	{ 'nobody is near', { attacked = false }, {} },
	{ 'a ship is near that has done nothing', { attacked = false }, { track(1, { hostile = false }) } },
	{ 'that ship attacks', { shields = 90 }, { track(1) } },
	{ 'a missile comes', { shields = 80, missile_near = true }, { track(1) } },
	{ 'our shields are at 25%', { shields = 25 }, { track(1, { shields = 40 }) } },
	{ 'our shields are gone, hull 45%', { shields = 0, hull = 45 }, { track(1, { shields = 40 }) } },
	{ 'three attackers', { shields = 60 }, { track(1), track(2), track(3) } },
	{ 'an attacker of unknown strength, and we have no shields on board', { shields = false, hull = 80 }, { track(1, { hull = false, shields = false }) } },
	{ 'the attackers are gone', { attacked = false, shields = 30, hull = 45 }, {} },
}
for i, e in ipairs(EXAMPLES) do
	local ship = own(e[2])
	ship.time = i * 5
	if ship.shields == false then ship.shields = nil end
	for _, t in ipairs(e[3]) do if t.hull == false then t.hull, t.shields = nil, nil end end
	EXAMPLES[i] = { about = e[1], ship = ship, tracks = e[3] }
end

local function reaction(steps, ships)
	local p = M.parts
	return round(radarSeconds() + (OWN_WORDS + TRACK_WORDS * ships) / p.port_in + steps / p.cpu + ORDER_WORDS / p.port_out, 1)
end

local function orderText(o) return o.name .. (o.value ~= '' and ' ' .. o.value or '') .. (o.why ~= '' and ': ' .. o.why or '') end
local function problemText(r) return r.problem .. (r.line > 0 and ', line ' .. r.line or '') end

-- Answers what the program did in the small fight, and whether it may fly
function M.check(text, array)
	local loaded, looks = ShipComputer.Check(text, MOST_STEPS, M.parts.memory, EXAMPLES)
	local out = { passed = loaded.problem == nil, bytes_of_text = #text }
	if loaded.problem then out.problem = problemText(loaded); return out end
	local steps, memory, ships = 0, loaded.memory, loaded.tracks
	out.looks = array()
	for i, r in ipairs(looks) do
		local orders = array()
		for k, o in ipairs(r.orders) do orders[k] = orderText(o) end
		out.looks[i] = { when = EXAMPLES[i].about, orders = orders, steps = r.steps, problem = r.problem and problemText(r) or nil }
		if r.problem then out.passed = false end
		steps, memory = math.max(steps, r.steps), math.max(memory, r.memory)
	end
	out.most_steps, out.memory_bytes, out.memory_limit = steps, memory, M.parts.memory
	out.reacts_within_s = reaction(steps, math.min(ships, 3))
	return out
end

-- The AI sends a program. It flies only when the player has switched the computer on
function M.load(name, about, text, array)
	local out = M.check(text, array)
	if not out.passed then
		out.loaded, out.next = false, 'nothing has changed' .. (C and ', and the old program flies on' or '') .. '. Mend the problem and send it again'
		return out
	end
	local program = { name = name, about = about, text = text, by = 'the AI' }
	out.loaded, out.looks = true, nil -- they are in 'check'
	if C then
		local took = #text / 1024 * LOAD_S_PER_KB
		coming = { program = program, took = took, ready = Game.time + took }
		out.flies_in_s = round(took, 1)
		out.next = 'the old program flies until then'
	else
		chosen = program
		out.next = "the player starts it with 'Let the computer fly' in the window 'Ship computer', in combat practice"
	end
	return out
end

-- Back to the program that comes with the ship
function M.loadOwn()
	local program = M.programs[1]
	if C then
		local took = #ShipComputer.Read(program.id) / 1024 * LOAD_S_PER_KB
		coming = { program = program, took = took, ready = Game.time + took }
		return { loaded = true, flies_in_s = round(took, 1) }
	end
	chosen = program
	return { loaded = true }
end

function M.show(withText)
	local p = M.parts
	return { flies_the_ship = M.isOn(), program = { name = chosen.name, about = chosen.about, by = chosen.by or 'comes with the ship',
			text = withText and (chosen.text or ShipComputer.Read(chosen.id)) or nil },
		loading = coming and coming.program.name or nil,
		computer = { memory_bytes = p.memory, steps_in_a_second = p.cpu, most_steps_in_one_look = MOST_STEPS, a_look_each_s = radarSeconds(), words_in_a_second = p.port_in,
			words_out_a_second = p.port_out, words = 'own ship 8, each track 8, an order 4', load_s_per_kb = LOAD_S_PER_KB },
		works = 'only in combat practice yet' }
end

local function fightInfo(c, out, array)
	local decisions = array()
	for i, e in ipairs(c.all) do
		if e.failed then decisions[i] = string.format('%.1f s: the program stopped: %s', e.at, e.failed)
		else
			decisions[i] = string.format('%.1f s: %s (%s), %.1f s ' .. (e.loaded and 'to load' or 'after the look') .. '%s. Shields seen %s, true %s. Hull seen %s, true %s', e.at, e.what, e.why or 'no reason', e.late,
				e.after_hit and string.format(', %.1f s after the first hit', e.after_hit) or '', tostring(e.saw.shields or 'none'), tostring(e.now.shields or 'none'), tostring(e.saw.hull), tostring(e.now.hull))
		end
	end
	local _, sum = M.delays(c)
	return { fight = out and out.scenario or nil, result = out and out.result or 'still running', seconds = out and out.seconds or c.started and math.floor(Game.time - c.started) or 0,
		hull_percent = out and out.hull_percent or math.floor(Game.player:GetHullPercent()), enemies_destroyed = out and out.enemies_destroyed or nil,
		programs = array({ table.unpack(c.programs) }), reacted_within_s = round(sum, 1), decisions = decisions }
end

-- Practice.lua calls this at the end of a fight
function M.fightOver(out)
	if not C or not C.started then return end
	table.insert(fights, 1, { c = C, out = out })
	fights[FIGHTS + 1] = nil
	C.over = true
end

function M.log(limit, array)
	local out = array()
	if C and C.started and not C.over then out[1] = fightInfo(C, nil, array) end
	for i = 1, math.min(#fights, limit or 3) do out[#out + 1] = fightInfo(fights[i].c, fights[i].out, array) end
	return { fights = out, note = #out == 0 and 'no fight of the ship computer since the game was opened' or nil }
end

-- ---------------------------------------------------------------------------------------------------------------------
-- The window

local function percent(x) return x and string.format('%d%%', round(x)) or 'none' end
local function state(r) return string.format('shields %s, hull %s', percent(r.shields), percent(r.hull)) end

local function drawChain(c)
	local list, sum, slowest = M.delays(c)
	local width = ui.getContentRegion().x
	for _, part in ipairs(list) do
		ui.progressBar(part[2] / math.max(sum, 0.01), Vector2(width * 0.45, 0), string.format('%.1f s', part[2]))
		ui.sameLine()
		ui.textColored(part[1] == slowest and colors.alertYellow or colors.font, part[1] .. (part[1] == slowest and ', the slowest' or ''))
	end
	ui.text(string.format('It reacts at most %.1f s after something happens', sum))
end

local function drawLines(lines)
	for i, e in ipairs(lines) do
		ui.textColored(i == 1 and colors.alertYellow or colors.font, string.format('%.1f s  %s: %s', e.at, e.what, e.why or 'no reason given'))
		local late = string.format(e.loaded and '    it took %.1f s to load' or '    %.1f s after the radar looked', e.late)
		if e.after_hit then late = string.format('    %.1f s after the first hit', e.after_hit) end
		if e.refused then late = '    not done: ' .. e.refused
		elseif e.saw.shields and e.now.shields and round(e.saw.shields) ~= round(e.now.shields) then
			late = late .. string.format('. Shields %s by then', percent(e.now.shields))
		end
		ui.textColored(colors.fontDim, late)
	end
end

local function drawDecisions(c)
	if not c.started then return ui.textColored(colors.fontDim, 'It waits for the fight') end
	if c.seen and not c.over then
		local age = Game.time - c.seen.at
		ui.text('It is deciding on:  ' .. state(c.seen.ship) .. string.format('  (%.1f s ago)', age))
		ui.text('True right now:  ' .. state(M.ship.readings()))
	end
	ui.text('It does now:  ' .. (c.doing or 'watch'))
	ui.separator()
	drawLines(c.lines)
end

-- After a lost fight the game ends at once. The main menu then shows what the computer did
function M.drawLast()
	if #last == 0 then return end
	ui.setNextWindowPos(Vector2(ui.screenWidth * 0.02, ui.screenHeight * 0.66), 'Always')
	ui.window('ship-computer-last', { 'NoTitleBar', 'NoResize', 'AlwaysAutoResize', 'NoFocusOnAppearing' }, function()
		ui.withFont(ui.fonts.pionillium.details, function()
			ui.text('The last decisions of the ship computer:')
			drawLines(last)
		end)
	end)
end

function M.draw()
	local size = Vector2(ui.screenWidth * 0.25, ui.screenHeight * 0.46)
	ui.setNextWindowSize(size, 'FirstUseEver')
	ui.setNextWindowPos(Vector2(12, ui.screenHeight * 0.20), 'FirstUseEver')
	ui.window('Ship computer', { 'NoFocusOnAppearing' }, function()
		ui.withFont(ui.fonts.pionillium.details, function()
			ui.pushTextWrapPos(0.0)
			local c = C
			if c then
				if ui.button('Take controls', Vector2(0, 0)) then M.takeControls() end
				ui.sameLine(); ui.textColored(colors.alertGreen or colors.font, c.program.name .. (c.program.by and ' (by ' .. c.program.by .. ')' or '') .. ' flies')
				if coming then ui.textColored(colors.alertYellow, string.format('A new program is loading: %s, %.1f s', coming.program.name, math.max(0, coming.ready - Game.time))) end
				ui.textColored(colors.fontDim, string.format('Memory %.1f of %.1f KB. Last look: %d steps', c.memory / 1024, M.parts.memory / 1024, c.steps or 0))
				if c.problem then ui.textColored(colors.alertRed or colors.alertYellow, 'The program stopped: ' .. c.problem) end
				ui.separator()
				if c.steps then drawChain(c); ui.separator() end
				drawDecisions(c)
			else
				if ui.button('Let the computer fly', Vector2(0, 0)) then M.on() end
				ui.sameLine(); ui.text(chosen.name .. (chosen.by and ' (by ' .. chosen.by .. ')' or ''))
				ui.text(chosen.about .. ' Switch it on, then start a practice fight.')
				if chosen ~= M.programs[1] and ui.button('Back to ' .. M.programs[1].name, Vector2(0, 0)) then chosen = M.programs[1] end
				if why then ui.textColored(colors.alertYellow, 'Off: ' .. why) end
			end
			ui.popTextWrapPos()
		end)
	end)
end

return M
