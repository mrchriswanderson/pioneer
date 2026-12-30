-- FORK: cs46 -- CustomCodeDoc/change-sets/cs46-pirate-sensors.md
-- Run by pirate-chase.sh. Pirates look for the player behind a moon and in open space, without the game: the real Chase.lua and
-- Tracks.lua, and stand-ins for the rest. All bodies are in one frame, in meters.

local anything = {}
setmetatable(anything, { __index = function() return anything end, __call = function() return anything end })

local V = {}
V.__index = V
local function vec(x, y, z) return setmetatable({ x = x, y = y, z = z }, V) end
V.__add = function(a, b) return vec(a.x + b.x, a.y + b.y, a.z + b.z) end
V.__sub = function(a, b) return vec(a.x - b.x, a.y - b.y, a.z - b.z) end
V.__mul = function(a, k) return vec(a.x * k, a.y * k, a.z * k) end
V.__unm = function(a) return vec(-a.x, -a.y, -a.z) end
function V.dot(a, b) return a.x * b.x + a.y * b.y + a.z * b.z end
function V.length(a) return math.sqrt(a:dot(a)) end

local Body = {}
Body.__index = Body
local function body(label, x, y, z) return setmetatable({ label = label, at = vec(x, y, z) }, Body) end
function Body:GetPositionRelTo(o) return self.at - o.at end
function Body:DistanceTo(o) return (self.at - o.at):length() end
function Body:exists() return not self.dead end
function Body:IsShip() return true end
function Body:IsPlayer() return self.label == 'player' end
function Body:hasprop(k) return rawget(self, k) ~= nil end
function Body:setprop(k, v) rawset(self, k, v) end
function Body:GetFlightState() return 'FLYING' end
function Body:GetSystemBody() return { radius = self.radius } end
function Body:GetComponent() return { GetInstalledOfType = function() return { { GetPrototype = function() return { id = 'sensor.radar' } end, GetName = function() return 'Radar' end } } end } end
function Body:GetCombatTarget() end
Body.GetNavTarget = Body.GetCombatTarget
function Body:GetCurrentAICommand() return self.does end
function Body:AIKill(o) self.does = 'kill ' .. o.label end
function Body:AIFlyTo(o) self.does = 'fly to ' .. o.label end
function Body:AIEnterMediumOrbit(o) self.does = 'orbit ' .. o.label end
function Body:CancelAI() self.does = nil end

local MOON_R = 1.7e6
local moon = body('moon', 0, 0, 0)
moon.radius = MOON_R
local P = body('player', 0, 2e6, 0)
local ships = {}
local function pirate(label, x, y, z)
	local s = body(label, x, y, z)
	s.silent, s.radar_cap = 1, 1
	ships[#ships + 1] = s
	return s
end

local events, saved = {}, {}
local stub = {
	Game = { player = P, system = {}, time = 0 },
	Event = { Register = function(name, run) events[name] = events[name] or {}; table.insert(events[name], run) end },
	Timer = { CallEvery = function() end },
	Serializer = { Register = function(_, name, save, load) saved[name] = { save = save, load = load } end },
	Space = { GetBodies = function(class) return class == 'Planet' and { moon } or class == 'Ship' and ships or {} end },
	Lang = { GetResource = function() return anything end },
	HullConfig = { Slot = { clone = function(_, t) return t end } },
	Equipment = { Register = function() end, Get = function() return {} end },
	['modules.Equipment.Types'] = { SensorType = { New = function(t) return t end } },
	['modules.MissionUtils.ShipTemplates'] = { GenericPirate = {}, StrongPirate = {}, WeakPirate = {} },
	['modules.MissionUtils.OutfitRules'] = { DefaultRadar = {} },
	['modules.Standing.Standing'] = { with = function() end },
}
for _, name in ipairs { 'Near', 'Orbit', 'Landed', 'Docked', 'AroundStar' } do
	stub['modules.MissionUtils.ShipBuilder'] = stub['modules.MissionUtils.ShipBuilder'] or {}
	stub['modules.MissionUtils.ShipBuilder']['MakeShip' .. name] = function() end
end
local real, loaded = { ['modules.Sensors.Tracks'] = 'data/modules/Sensors/Tracks.lua', ['modules.Sensors.Chase'] = 'data/modules/Sensors/Chase.lua' }, {}
function require(name)
	if stub[name] then return stub[name] end
	if not real[name] then return anything end
	if not loaded[name] then loaded[name] = dofile(real[name]) end
	return loaded[name]
end
local Chase, Tracks = require 'modules.Sensors.Chase', require 'modules.Sensors.Tracks'

local tests, failed = 0, 0
local function check(what, got, want)
	tests = tests + 1
	if got ~= want then failed = failed + 1; print(string.format('FAIL  %s: %s, not %s', what, tostring(got), tostring(want))) end
end
local function wait(seconds) for _ = 1, seconds do stub.Game.time = stub.Game.time + 1; Tracks.update(); Chase.update() end end
local gaveUp = {}
Chase.onGiveUp[1] = function(ship) gaveUp[ship] = true end

-- What a pirate sees
local a = pirate('A', 5e4, 2e6, 0)
check('50 km away, by radar', Chase.how(a), 'radar')
a.radar_cap = 0
check('without a radar, by the transponder', Chase.how(a), 'transponder')
a.radar_cap = 1
a.at = vec(5e3, 2e6, 0)
check('5 km away, by eye', Chase.how(a), 'eyes')
a.at = vec(0, 9e8, 0)
check('far away, by the transponder', Chase.how(a), 'transponder')
P.silent = 1
check('far away, and our transponder is off', Chase.how(a), nil)
a.at = vec(5e4, 2e6, 0)
check('near, and our transponder is off', Chase.how(a), 'radar')
P.silent = nil
a.at = vec(0, -2e6, 0)
check('behind the moon', Chase.how(a), nil)
check('the moon is between', Tracks.between(a, P), moon)
a.at = vec(2.2e6, 0, 0)
P.at = vec(1.8e6, 1e6, 0)
check('beside the moon', Tracks.between(a, P), nil)

-- Our own sensors: the same moon
P.at, a.at = vec(0, 1.701e6, 0), vec(2e4, 1.701e6, 0)
check('we see it beside us', Tracks.how(a), 'radar')
moon.radius = 5e3; moon.at = vec(1e4, 1.701e6, 0)
check('we do not see it behind a small moon', Tracks.how(a), nil)
moon.radius = MOON_R; moon.at = vec(0, 0, 0)

-- A chase around the moon
P.at, a.at = vec(0, 2e6, 0), vec(5e4, 2e6, 0)
wait(1)
Chase.attack(a)
check('it attacks', a.does, 'kill player')
a.does = 'still at it'
Chase.attack(a)
check('a second order changes nothing', a.does, 'still at it')
a.at = vec(0, -2e6, 0)
wait(8)
check('out of sight for 8 s', a.does, 'still at it')
wait(4)
check('out of sight for 12 s', a.does, 'orbit moon')
check('it searches', Chase.isSearching(a), true)
Chase.attack(a)
check('an order does not give it eyes', a.does, 'orbit moon')
a.at = vec(5e4, 2e6, 0)
wait(1)
check('found again', a.does, 'kill player')
a.at = vec(0, -2e6, 0)
wait(150)
check('not yet given up', gaveUp[a], nil)
wait(60)
check('given up', gaveUp[a], true)
check('and forgotten', Chase.isSearching(a), false)

-- Two of one party tell each other. A third one is alone
local b, c = pirate('B', 5e4, 2e6, 0), pirate('C', 0, -2e6, 0)
Chase.attack(a, 'raider'); Chase.attack(b, 'raider'); Chase.attack(c)
wait(1)
check('told by the other one', a.does, 'kill player')
check('alone behind the moon', c.does, 'orbit moon')
b.dead = true
wait(12)
check('the other one is gone', a.does, 'orbit moon')

-- Open space, with our transponder off
moon.at = vec(0, 0, 1e9)
P.silent = 1
a.at = vec(9e4, 2e6, 0)
wait(1)
check('near again', a.does, 'kill player')
a.at = vec(3e5, 2e6, 0)
wait(12)
check('it keeps its course', a.does, nil)
check('and searches', Chase.isSearching(a), true)

-- A saved game. A ship that is gone must not be in it
b.dead = nil
Chase.attack(b)
b.dead = true
local kept = saved.PirateChase.save()
check('a ship that is gone is not saved', kept[b], nil)
check('the others are', kept[a] ~= nil, true)
saved.PirateChase.load(saved.PirateChase.save())
for _, run in ipairs(events.onGameEnd) do run() end
for _, run in ipairs(events.onGameStart) do run() end
check('loaded: it still searches', Chase.isSearching(a), true)
Chase.drop(a)
check('dropped', Chase.isSearching(a), false)
saved.PirateChase.load({})
check('the engine is told how often our radar looks', P.radar_every, 1.0)

print(string.format('%d checks, %d failed', tests, failed))
os.exit(failed == 0 and 0 or 1)
