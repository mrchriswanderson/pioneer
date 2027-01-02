-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs93 -- CustomCodeDoc/change-sets/cs93-split-ai-bridge.md
--
-- The AI's program: undock if needed, run the game's autopilot, check the goal. Also the jump to another star, and the slow moves.

local Game = require 'Game'
local PlayerState = require 'PlayerState'
local ShipData = require 'ShipData'
local Destination = require 'pigui.modules.destination'
local TimeInfo = require 'pigui.modules.time-info'
local Memory = require 'modules.AIBridge.Memory'
local Mining = require 'modules.AIBridge.Mining'
local Practice = require 'modules.AIBridge.Practice'
local Stars = require 'modules.AIBridge.Stars'
local Json = require 'modules.AIBridge.Json'
local State = require 'modules.AIBridge.State'
local Look = require 'modules.AIBridge.Look'
local Permission = require 'modules.AIBridge.Permission'

local array = Json.array
local S, chatLine, event, round, km, money = State.S, State.chatLine, State.event, State.round, State.km, State.money
local kindOf, handleOf, brief, findBody, programInfo = Look.kindOf, Look.handleOf, Look.brief, Look.findBody, Look.programInfo
local measure, findCargo = Look.measure, Look.findCargo
local mayFly, ask = Permission.mayFly, Permission.ask

local function finish(state, reason)
	local p = S.program
	if not p then return end
	if state ~= 'reached' then ShipData.keep(p.label .. ' ' .. state .. ': ' .. reason) end -- cs74
	S.program = nil
	p.state, p.reason, p.measured = state, reason, measure(p.target)
	S.last = p
	if not Game.paused and Game.GetTimeAcceleration() ~= 'hyperspace' then Game.SetTimeAcceleration('1x') end
	event(string.format('%s %s: %s', p.label, state, reason), 'your program ended')
	Memory.touch() -- cs19
	chatLine('note', string.format('%s %s: %s', p.label, state, reason))
end

local orbitCall = { low = 'AIEnterLowOrbit', medium = 'AIEnterMediumOrbit', high = 'AIEnterHighOrbit' }

local function startAutopilot(p)
	local P = Game.player
	p.done, p.frames = nil, 0
	-- The control state comes first: setting it clears a running program.
	P:SetFlightControlState('CONTROL_AUTOPILOT')
	if p.action == 'dock' then P:AIDockWith(p.target)
	elseif p.action == 'mine' then Mining.start(p) -- cs32
	elseif p.action == 'orbit' then P[orbitCall[p.orbit]](P, p.target)
	else P:AIFlyTo(p.target) end
end

local function checkGoal(p)
	local P = Game.player
	if p.action == 'dock' then
		return P:GetDockedWith() == p.target, 'docked', 'the autopilot stopped, but the ship is not docked there'
	elseif p.action == 'orbit' then
		-- Beside an orbital station the ship shares the station's orbit, and the game measures it from the station
		local by = P.frameBody
		if by and by:isa('SpaceStation') and by:GetSystemBody().parent == p.target:GetSystemBody() and not by:IsGroundStation()
			and P:GetVelocityRelTo(by):length() < 200 then
			return true, 'in orbit, in the orbit of ' .. by.label
		end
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

-- B-381: why the autopilot gave up, and what the ship does since then
-- PlayerShipController::StaticUpdate holds the ship's place beside a planet or a station that turns, and else lets it coast
function errors.tell(p)
	local P = Game.player
	local now = P.frameRotating and 'The ship ' .. (p.done == 'GRAV_TOO_HIGH' and 'tries to hold' or 'holds') .. ' its place now'
		or string.format('The ship coasts now, at %g m/s', round(P:GetVelocityRelTo(p.target):length()))
	return string.format('%s. %s, %g km from %s%s', errors[p.done] or p.done, now, km(P:DistanceTo(p.target)), p.target.label,
		p.done == 'REFUSED_PERM' and '. Nobody asks again by itself: give the order to dock again after a minute or two, or another order' or '')
end

-- A jump: away from the station or the planet, charge the drive, hyperspace, arrival (cs10)
local function updateJump(p)
	local P = Game.player
	local flight = P:GetFlightState()
	if Game.InHyperspace() then p.state = 'in hyperspace'; return end
	if Game.system.path:IsSameSystem(p.path) then
		return finish('reached', 'arrived in ' .. Game.system.name .. '. The handles of places are new here')
	end
	if flight == 'JUMPING' or flight == 'HYPERSPACE' then return end
	if p.state == 'charging' then
		p.frames = p.frames + 1
		if p.frames > 5 and P:GetHyperspaceCountdown() <= 0 then finish('stopped', 'the jump was broken off') end
		return
	end
	if flight ~= 'FLYING' then return end
	if P:GetWheelState() == 1 then P:ToggleWheelState() end
	if p.state == 'leaving' then
		p.state = 'getting away'
		if p.accel then Game.SetTimeAcceleration(p.accel) TimeInfo.set('ai') end -- cs56
	end
	if P:GetWheelState() ~= 0 then return end -- with the landing gear down the game breaks the jump off
	if not Stars.farEnough() then
		p.frames = p.frames + 1
		if p.done and p.done ~= 'NONE' then return finish('failed', errors[p.done] or p.done) end
		if p.frames > 5 and not P:GetCurrentAICommand() and not Game.paused then finish('stopped', 'the autopilot was switched off in the game') end
		return
	end
	Game.SetTimeAcceleration('1x')
	local result = P:HyperjumpTo(p.path)
	if result ~= 'OK' then return finish('failed', Stars.why(result)) end
	p.state, p.frames = 'charging', 0
end

-- Fight.lua sets these two: a fight goes on, and one of several attackers is beaten
local M = { updateFight = nil, nextAttacker = nil }

local function updateProgram()
	local p, P = S.program, Game.player
	if not p then return end
	if p.action == 'jump' then return updateJump(p) end
	if p.action == 'move' then -- cs79
		local state, reason = p.moves.update()
		p.step = p.moves.progress()
		if state ~= 'going' then finish(state == 'done' and 'reached' or 'stopped', reason) end
		return
	end
	if p.action == 'catch' or p.action == 'break' then -- cs52
		local state, reason = Mining.updateOne(p)
		if state then
			finish(state, reason)
			if P:GetFlightState() == 'FLYING' then Mining.hover() end
		end
		return
	end
	if not p.target:exists() then
		if p.action ~= 'attack' then return finish('failed', 'the target is gone') end
		finish(p.destroyed and 'reached' or 'ended', p.destroyed and 'the other ship is destroyed' or 'the other ship is gone')
		return M.nextAttacker()
	end
	local flight = P:GetFlightState()
	if p.action == 'attack' then return M.updateFight(p) end
	if p.state == 'leaving' then
		-- the autopilot is already on: it lets the station or the ground push the ship out, then flies on
		if flight ~= 'FLYING' then return end
		if P:GetWheelState() == 1 then P:ToggleWheelState() end
		p.state = 'flying'
		if p.accel then Game.SetTimeAcceleration(p.accel) TimeInfo.set('ai') end -- cs56
		return
	end
	if p.action == 'mine' then -- cs32
		local state, reason = Mining.update(p)
		if state then
			finish(state, reason)
			return Mining.hover()
		end
	end
	p.frames = p.frames + 1
	if p.action == 'dock' and P:GetDockedWith() == p.target then return finish('reached', 'docked') end
	if flight == 'DOCKING' then return end
	if p.done and p.done ~= 'NONE' then return finish('failed', errors.tell(p)) end
	if p.done and p.action ~= 'mine' then
		-- a docking bay takes the ship a moment after the autopilot lets go
		p.doneAt = p.doneAt or Game.time
		if p.action == 'dock' and Game.time - p.doneAt < 10 then return end
		local ok, yes, no = checkGoal(p)
		return finish(ok and 'reached' or 'ended', ok and yes or no)
	end
	-- a command of the mining may have ended in this very frame, and its event comes in the next one
	p.idle = not P:GetCurrentAICommand() and not Game.paused and not p.holding and (p.idle or 0) + 1 or 0
	if p.frames > 5 and p.idle > (p.action == 'mine' and 10 or 0) then
		finish('stopped', 'the autopilot was switched off in the game')
	end
end

local function stopProgram(reason)
	if not S.program then return false end
	if S.program.state == 'charging' then Game.player:AbortHyperjump() end
	if S.program.action == 'move' then -- cs79
		local moves = S.program.moves
		finish('stopped', reason)
		return moves.stop()
	end
	local mining = S.program.action == 'mine' or S.program.action == 'catch' or S.program.action == 'break' -- cs52
	finish('stopped', reason)
	local flight = Game.player:GetFlightState()
	if mining and flight == 'FLYING' then return Mining.hover() end -- cs32
	if flight == 'FLYING' or flight == 'UNDOCKING' then
		-- "set speed" holds the ship's speed, so near a planet it does not simply fall
		Game.player:SetFlightControlState('CONTROL_FIXSPEED')
	end
	return true
end

-- What is the same before every flight. Returns the ship's state, and the program that it ends
local function readyToGo()
	local P = Game.player
	if (P["autopilot_cap"] or 0) < 1 then error('this ship has no autopilot. The player can buy one at a station, under equipment. Nothing was done.', 0) end
	local state = P:GetFlightState()
	if state ~= 'FLYING' and state ~= 'DOCKED' and state ~= 'LANDED' then
		error('the ship is ' .. state .. '. Try again when that is over. Nothing was done.', 0)
	end
	if state == 'DOCKED' then
		-- the same two checks as the launch button in the station
		local _, fine = PlayerState.GetCrimeOutstanding()
		if fine > 0 then error('the station does not let the ship go: there is a fine of ' .. money(fine) .. '. pioneer_deal can ask the player to pay it. Nothing was done.', 0) end
		if not P:HasCorrectCrew() then error('the station does not let the ship go: it has too few or too many crew members. Nothing was done.', 0) end
	end
	if not S.saved and not Practice.active then
		-- a way back, whatever the AI does. It replaces the last one of the same name
		local ok = pcall(Game.SaveGame, '_before_ai')
		S.saved = ok
		chatLine('note', ok and "Game saved as '_before_ai'" or 'The game could not be saved before the flight')
	end
	local replaced = S.program and S.program.label
	if S.program then stopProgram('replaced by a new program') end
	return state, replaced
end

local function letGo(state)
	local P, left = Game.player, true
	Game.SetTimeAcceleration('1x')
	if state == 'DOCKED' then left = P:Undock() else P:BlastOff() end
	if not left then
		P:SetFlightControlState('CONTROL_MANUAL')
		error('the station did not let the ship go now. Try again in a minute. Nothing was done.', 0)
	end
end

-- A jump to another star (cs10). The rules of the game stay: fuel, range, the distance from a station, the time in hyperspace.
local function jump(a)
	mayFly()
	if Practice.active then error('not in a practice game. Nothing was done.', 0) end
	if not a.target then error('a target is needed. Nothing was done.', 0) end
	local path = Stars.path(a.target)
	local about, stranded = Stars.ready(path)
	local function go()
		mayFly()
		Stars.ready(path)
		local state, replaced = readyToGo()
		local label = 'Jump to ' .. about.name
		local p = { action = 'jump', path = path, targetInfo = { handle = about.handle, name = about.name, kind = 'star_system' }, label = label, state = 'leaving' }
		Stars.show({ { path = path } })
		local by = Stars.around()
		if by then startAutopilot({ action = 'orbit', orbit = 'low', target = by }) end
		p.frames = 0
		if state ~= 'FLYING' then letGo(state) end
		S.program = p
		chatLine('note', label .. ' started')
		return { started = programInfo(p), replaced = replaced, days_in_hyperspace = about.days, fuel_t = about.fuel_t, stations_there = about.stations,
			next = 'use pioneer_wait. The ship gets away from the station first, then it charges the drive' }
	end
	if not stranded then return go() end
	return ask('Jump to ' .. about.name .. ', where there is no fuel and no way back', function() go() end)
end

-- cs52: catch or break one chosen piece
local function oneRock(a)
	if Practice.active then error('not in a practice game. Nothing was done.', 0) end
	if not a.target then error("a target is needed: a handle from pioneer_radar with kind 'cargo'. Nothing was done.", 0) end
	local b = findCargo(a.target)
	local why = Mining.whyNot(b, a.action)
	if why then error(why .. '. Nothing was done.', 0) end
	local _, replaced = readyToGo()
	local p = { action = a.action, target = b, targetInfo = { handle = a.target, name = b.label, kind = 'cargo' }, label = (a.action == 'catch' and 'Catching ' or 'Breaking ') .. b.label, state = 'flying' }
	Mining.startOne(p)
	S.program = p
	chatLine('note', p.label .. ' started')
	return { started = programInfo(p), replaced = replaced, next = 'use pioneer_wait' }
end

local function fly(a)
	local P = Game.player
	if a.action == 'stop' then
		if Game.InHyperspace() then error('the ship is in hyperspace. It cannot stop there. Nothing was done.', 0) end
		local mining = S.program and (S.program.action == 'mine' or S.program.action == 'catch' or S.program.action == 'break') -- cs52: B-250
		local stopped = stopProgram('stopped by the AI')
		return { stopped = stopped, note = not stopped and 'no program of yours was running' or mining and 'the ship brakes, and then stays where it is' or 'the ship holds its speed' }
	end
	mayFly()
	if a.action == 'catch' or a.action == 'break' then return oneRock(a) end -- cs52
	if a.action ~= 'fly_to' and a.action ~= 'orbit' and a.action ~= 'dock' and a.action ~= 'mine' then error('unknown action. Nothing was done.', 0) end
	if not a.target then error('a target is needed. Nothing was done.', 0) end
	local b = findBody(a.target)
	local info = brief(b)
	local station = info.kind:find('station') ~= nil
	if a.action == 'dock' and not station then error(info.name .. ' is not a station. Nothing was done.', 0) end
	if a.action == 'orbit' and station then error(info.name .. ' is a station: dock there, or orbit its planet. Nothing was done.', 0) end
	if a.action == 'dock' and P:GetDockedWith() == b then error('the ship is already docked there. Nothing was done.', 0) end
	if a.action == 'mine' then -- cs32
		if Practice.active then error('not in a practice game. Nothing was done.', 0) end
		local why = Mining.why(b)
		if not why then a.keep, why = Mining.kinds(a.keep) end -- cs52
		if why then error(why .. '. Nothing was done.', 0) end
	end
	local state, replaced = readyToGo()
	local orbit = a.action == 'orbit' and (a.orbit or 'low') or nil
	local label = ({ fly_to = 'Flight to ', dock = 'Docking at ', orbit = 'Orbit around ', mine = 'Mining on ' })[a.action] .. info.name
	local p = { action = a.action, orbit = orbit, target = b, targetInfo = info, label = label, state = 'leaving', tons = a.tons, keep = a.keep, max_tons = a.max_tons, clean = a.clean ~= false, floating = a.floating ~= false } -- cs52: keep, max_tons, clean. cs61: floating
	P:SetNavTarget(b)
	Destination.setByAI(b) -- cs57
	-- The autopilot comes before the undocking. Without a running program the game takes the pilot for a human,
	-- and leaves the ship inside the station for them to fly out.
	startAutopilot(p)
	if state == 'FLYING' then p.state = 'flying' else letGo(state) end
	S.program = p
	chatLine('note', label .. ' started')
	local caught = state == 'FLYING' and require 'SlowMoves'.caught() -- cs79
	return { started = programInfo(p), replaced = replaced, next = 'use pioneer_wait; pioneer_time makes a long trip shorter',
		warning = caught and 'the ship is caught in ' .. caught.label .. '. The autopilot does not know how to get out of there and costs hull. Better: pioneer_move, look first' or nil }
end

-- cs79: without the autopilot. 'look' needs no permission
local function move(a)
	local moves = require 'SlowMoves'
	if a.action == 'look' then
		local seen, why = moves.look()
		if not seen then error(why .. '. Nothing was done.', 0) end
		if type(seen.way_out) == 'table' then array(seen.way_out.points) end
		return seen
	end
	mayFly()
	local why = moves.whyNot(a)
	if why then error(why .. '. Nothing was done.', 0) end
	local replaced = S.program and S.program.label
	if S.program then stopProgram('replaced by a slow move') end
	local ok, problem = moves.start(a)
	if not ok then error(problem .. '. The ship holds still.', 0) end
	local by = Game.player:GetMovePlace()
	local label = 'Slow move: ' .. (a.action == 'go' and 'to ' .. (#a.points == 1 and 'a point' or #a.points .. ' points') or a.action == 'still' and 'hold still'
		or a.action .. ' ' .. a.way .. (a.metres and a.action == 'push' and string.format(' %g m', a.metres) or a.degrees and a.way ~= 'exit' and string.format(' %g degrees', a.degrees) or ''))
	S.program = { action = 'move', moves = moves, targetInfo = { handle = handleOf(by), name = by.label, kind = kindOf(by) }, label = label, state = 'flying', step = moves.progress() }
	chatLine('note', label .. ' started')
	return { started = programInfo(S.program), replaced = replaced, next = 'use pioneer_wait. The move ends by itself, and the ship holds still then' }
end

M.finish = finish
M.updateProgram = updateProgram
M.stopProgram = stopProgram
M.jump = jump
M.fly = fly
M.move = move

return M

-- Change log (oldest first)
-- 2027-01-01 - cs93: First version. The code comes from AIBridge.lua, and does the same as before (B-333).
