-- FORK: cs73 -- CustomCodeDoc/change-sets/cs73-hull-repair-takes-time.md
-- Run by crew-work.sh. The time line of the crew's work and the hull repair, without the game: the real CrewWork.lua and HullRepair.lua. The
-- clock, the ship, the hold and the people are stand-ins. crew.lua tests the AI's orders for it.

dofile 'data/libs/autoload.lua'
local function read(path) local f = assert(io.open(path)); local s = f:read('*a'); f:close(); return s end

local texts = {}
for key, text in read('data/lang/module-crewwork/en.json'):gmatch('"([%w_]+)"%s*:%s*{%s*"description".-"message"%s*:%s*"(.-)"%s*}') do texts[key] = text end
local events, timer, save, load_, said, dice = {}, nil, nil, nil, {}, 0.9
local P, people, hold
local Game = { time = 1e9 }
local stub = {
	Lang = { GetResource = function() return setmetatable(texts, { __index = function(_, k) error('no text ' .. k) end }) end },
	Comms = { Message = function(text) said[#said + 1] = text end },
	Engine = { rand = { Number = function() return dice end } },
	Event = { Register = function(name, run) events[name] = run end },
	Game = Game, Commodities = { metal_alloys = { name = 'metal_alloys' } },
	Serializer = { Register = function(_, _, s, l) save, load_ = s, l end },
	Timer = { CallEvery = function(_, every, run) timer = { every = every, run = run } end },
	ShipDef = { coronatrix = { hullMass = 21 }, malabar = { hullMass = 607 } },
}
local loaded = {}
function require(name)
	local file = name:match '^modules%.CrewWork%.(%w+)$'
	if not file then return assert(stub[name], name) end
	loaded[name] = loaded[name] or dofile('data/modules/CrewWork/' .. file .. '.lua')
	return loaded[name]
end
local Work, Hull = require 'modules.CrewWork.CrewWork', require 'modules.CrewWork.HullRepair'

local tests, failed = 0, 0
local function check(what, ok, got)
	tests = tests + 1
	if not ok then failed = failed + 1; print('FAIL  ' .. what .. (got ~= nil and ': ' .. tostring(got) or '')) end
end
local function near(what, x, y) check(what, type(x) == 'number' and math.abs(x - y) < 0.01, x) end

local function begin(hull, tons, ...)
	people, hold, said, dice = { ... }, tons, {}, 0.9
	P = { shipId = 'coronatrix', hullMassLeft = 21 * hull / 100, state = 'LANDED', thrust = { x = 0, y = 0, z = 0 } }
	P.EachCrewMember = function() local i = 0; return function() i = i + 1; return people[i] end end
	P.GetComponent = function() return { CountCommodity = function() return hold end, RemoveCommodity = function(_, _, n) n = math.min(n, hold); hold = hold - n; return n end } end
	P.SetHullPercent = function(_, x) assert(x <= 100); P.hullMassLeft = 21 * x / 100 end
	P.GetAlertState = function() return P.alert end
	P.GetFlightState = function() return P.state end
	P.GetThrusterState = function() return P.thrust end
	Game.player = P
	if events.onGameEnd then events.onGameEnd() end
	events.onGameStart()
end
-- Lets game time pass, in steps as the timer makes them
local function pass(hours, step)
	step = step or timer.every
	for _ = 1, math.floor(hours * 3600 / step + 0.5) do Game.time = Game.time + step; timer.run() end
end
local function who(name, engineering, player) return { name = name, engineering = engineering, player = player } end

-- The hours of the table in the design
local captain, ana, tom, eve = who('Captain', 15, true), who('Ana', 34), who('Tom', 34), who('Eve', 45)
local test = { need = 1, tons = 2.1 }
Work.register('test', { need = function(d) return d.need end, tons = function(d) return d.tons end, outside = function(d) return d.outside end, key = function(d) return d.key or 'test' end,
	label = function() return 'Test' end, finish = function(d, ok, job) d.ok, d.job = ok, job; return ok and 'good' or 'bad' end })
begin(90, 5, captain, ana, tom, eve)
local function hoursOf(need, tons, list) local plan, why = Work.plan('test', { need = need, tons = tons }, list); return plan and plan.hours, plan and plan.may_fail or why end
near('the captain without an AI', hoursOf(1, 2.1, { captain }), 9.36)
Work.guided = function() return true end
near('the captain, guided', hoursOf(1, 2.1, { captain }), 8.32)
near('an average engineer', hoursOf(1, 2.1, { ana }), 7.28)
near('a very good one', hoursOf(1, 2.1, { eve }), 6.24)
near('two average ones are twice as fast', hoursOf(1, 2.1, { ana, tom }), 3.64)
near('a helper who is not good enough counts half', hoursOf(4, 1, { ana, captain }), 4)
local h, risk = hoursOf(5, 25, { ana })
near('one level short takes twice as long', h, 204); check('and may fail', risk == true)
h, risk = hoursOf(5, 25, { captain })
check('two short is not possible', h == nil and risk:find 'level 5', risk)
check('two at a small job', #Work.plan('test', { need = 1, tons = 4 }).people == 2)
check('four at a large one', #Work.plan('test', { need = 1, tons = 5 }).people == 4)
check('the best first', Work.plan('test', { need = 1, tons = 4 }).people[1] == eve)
check('no three at a small job', not Work.plan('test', test, { ana, tom, eve }))
for _, c in ipairs(Work.plan('test', { need = 1, tons = 5 }, 'crew').people) do check('without the player', not c.player) end

-- The hull: a ton at a time
begin(80, 10, captain) -- 4.2 t are missing
local plan = Hull.plan()
check('five tons for 4.2', plan.data.tons == 5 and plan.from == 80 and plan.to == 100, plan.data.tons)
near('hours for five tons', plan.hours, 22 * 0.8)
local job = assert(Work.start(plan))
check('nothing is used at the start', hold == 10 and P.hullMassLeft == 21 * 0.8)
check('not twice at once', not Hull.plan())
pass(plan.hours / 5 + 0.05)
check('a ton is in the hull', hold == 9, hold); near('and the hull is better', P.hullMassLeft, 17.8)
near('hours left', Work.hoursLeft(job), plan.hours * 4 / 5 - 0.05)

-- What interrupts it
local function stands(what, change, back)
	local before = job.done; change(); pass(2)
	check(what .. ' stops it', job.done == before and Work.waits(job) ~= nil); back()
	pass(0.1); check('after ' .. what .. ' it goes on', job.done > before and not Work.waits(job))
end
stands('a fight', function() P.alert = 'ship-firing' end, function() P.alert = nil end)
stands('a missile', function() P.alert = 'missile-detected' end, function() P.alert = nil end)
stands('a jump', function() P.state = 'HYPERSPACE' end, function() P.state = 'FLYING' end)
stands('the main engines', function() P.thrust = { x = 0, y = 0, z = -0.8 } end, function() P.thrust = { x = 0, y = 0.01, z = 0 } end)
stands('docking', function() P.state = 'DOCKING' end, function() P.state = 'DOCKED' end)
stands('a pause', function() Work.pause(job, true) end, function() Work.pause(job, false) end)
P.alert = 'ship-nearby'; check('a ship nearby does not', not Work.waits(job)); P.alert = nil

-- Saving and loading. The player comes back as another object
local saved, done = save(), job.done
local jobs = {}
for i, j in ipairs(saved.jobs) do jobs[i] = j end
events.onGameEnd(); check('no work without a game', #Work.jobs() == 0)
local captain2 = who('Captain', 15, true); people = { captain2 }
load_ { jobs = jobs }; events.onGameStart()
job = Work.jobs()[1]
check('it is there after loading', job and job.done == done and job.people[1] == captain2)
pass(20)
check('it ends', #Work.jobs() == 0 and P.hullMassLeft == 21 and hold == 5, hold)
check('and says so', #said == 1 and said[1]:find '100%%', said[1])
check('a whole hull needs no repair', select(2, Hull.plan()):find 'no repair')

-- Alloys
begin(50, 0, ana); check('no alloys, no repair', not Hull.plan())
begin(50, 3, ana)
plan = Hull.plan(); check('as much as there are alloys', plan.data.tons == 3)
job = Work.start(plan); hold = 1 -- two were sold
pass(100)
check('it waits without alloys', #Work.jobs() == 1 and Work.waits(job):find 'alloys' and hold == 0, Work.waits(job))
near('one ton is in', P.hullMassLeft, 11.5)
hold = 5; pass(100)
check('and goes on with new ones', #Work.jobs() == 0 and hold == 3); near('three in all', P.hullMassLeft, 13.5)
begin(50, 11, ana); Work.start(Hull.plan()); pass(60, 7200 * 15)
check('one long step is the same', #Work.jobs() == 0 and hold == 0 and P.hullMassLeft == 21, hold)
begin(50, 11, ana); Work.start(Hull.plan()); P.hullMassLeft = 21; pass(100)
check('a station has repaired it: no alloys are lost', #Work.jobs() == 0 and hold == 11, hold)

begin(50, 11, ana); job = Work.start(Hull.plan()); hold = 4; pass(500, 3600 * 500)
check('a long step without enough alloys does not end it', #Work.jobs() == 1 and hold == 0 and math.abs(job.done - 4 / 11) < 1e-6, job.done)
begin(50, 9, ana, tom)
Work.start(Work.plan('test', { need = 1, tons = 1, key = 'a' }, { ana })); Work.start(Work.plan('test', { need = 1, tons = 1, key = 'b' }, { tom })); pass(9, 3600 * 9)
check('two jobs end at the same moment', #Work.jobs() == 0 and #said == 2, #said)

-- One person, one job
begin(50, 9, captain, ana, tom)
Work.start(Work.plan('test', { need = 1, tons = 1 }, { ana }))
check('Ana is busy', Work.jobOf(ana) and not Work.plan('hull', { tons = 1, used = 0 }, { ana }))
plan = Hull.plan(); check('so the others do the hull', #plan.people == 2 and plan.people[1] == tom and plan.people[2] == captain)
Work.start(plan); check('two parts at once', #Work.jobs() == 2)
check('and then nobody is free', select(2, Work.plan('test', { need = 1, tons = 1, key = 'other' })):find 'free')

-- Somebody leaves
job = Work.jobOf(tom); people = { captain, ana }; pass(0.1)
check('the captain goes on alone', #job.people == 1 and job.people[1] == captain)
people = { captain }; pass(0.1)
check("Ana's work has ended", #Work.jobs() == 1 and said[1]:find 'nobody', said[1])
check('a stopped job is gone', Work.stop(job) and #Work.jobs() == 0 and P.hullMassLeft > 0)

-- Failing, and what the job knows at the end
for _, d in ipairs { 0.1, 0.9 } do
	begin(50, 9, ana); dice = d
	local data = { need = 5, tons = 0 }
	Work.start(Work.plan('test', data)); pass(4.1)
	check('a throw of ' .. d, data.ok == (d > 0.25) and data.job.people[1] == ana, data.ok)
	begin(50, 9, ana); dice = d
	data = { need = 4, tons = 0 }
	Work.start(Work.plan('test', data)); pass(2.1)
	check('good enough never fails', data.ok == true)
end

-- Inside goes on during a jump. Another ship ends all work
begin(50, 9, ana)
job = Work.start(Work.plan('test', { need = 1, tons = 1 })); P.state = 'HYPERSPACE'; pass(1)
check('work inside goes on during a jump', job.done > 0)
P.shipId = 'malabar'; pass(0.1)
check('another ship ends it', #Work.jobs() == 0 and #said == 0)

print(string.format('%s  %d of %d checks', failed == 0 and 'PASS' or 'FAIL', tests - failed, tests))
os.exit(failed == 0)
