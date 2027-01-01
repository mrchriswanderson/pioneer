-- FORK: cs89 -- CustomCodeDoc/change-sets/cs89-deeds.md
-- Run by deeds.sh. The record of what the player did, without the game: the real scripts Deeds.lua, LogBook.lua and Mission.lua, and stand-ins
-- for the clock, the star system, the money and the saved game.

dofile 'data/libs/autoload.lua'
unpack = table.unpack

local failures, checks = 0, 0
local function check(what, got, want)
	checks = checks + 1
	if got ~= want then failures = failures + 1; print(string.format('FAIL  %s: %s, expected %s', what, tostring(got), tostring(want))) end
end

-- Stands in for everything that is not named below
local anything = {}
setmetatable(anything, { __index = function() return anything end, __call = function() return anything end })

local function read(path) local f = assert(io.open(path)); local s = f:read('*a'); f:close(); return s end
local function lang(name)
	local out, text = {}, read('data/lang/' .. name .. '/en.json')
	for key, body in text:gmatch('"([%w_]+)": (%b{})') do out[key] = body:match('"message": "(.-)"[\n,]') end
	return setmetatable(out, { __index = function(_, key) error('no text ' .. name .. '.' .. key) end })
end

local DAY = 86400
local events, saved, log, money = {}, {}, {}, 0
local path = { IsSameSystem = function() return true end }
local stub = {}
stub.Engine = { rand = { Integer = function(_, a, b) return math.random(a, b) end, Number = function() return math.random() end } }
stub.Event = { Register = function(name, f) events[name] = events[name] or {}; table.insert(events[name], f) end, Queue = function() end }
stub.Game = { time = 1000 * DAY, player = { GetHullPercent = function() return 100 end, GetDockedWith = function() return Docked end }, system = { path = path, name = 'Sol', DistanceTo = function() return 4.2 end } }
stub.Lang = { GetResource = function(name) return lang(name) end }
stub.Serializer = { RegisterClass = function() end, Register = function(_, name, s, u) saved[name] = { s, u } end }
stub.Character = { persistent = { player = { missions = {}, reputation = 0 } } }
stub.Character.New = function(t) return setmetatable(t or {}, { class = 'Character' }) end
stub.PlayerState = { AddMoney = function(x) money = money + x end, AddCrime = function() end, GetMoney = function() return money end }
stub.Format = { Money = function(x) return '$' .. x end, Date = function() return 'a day' end }
stub.Timer = { CallEvery = function() end }
stub['modules.AIBridge.Practice'] = { active = false }
stub['modules.FlightLog.FlightLog'] = { AddEntry = function(e) log[#log + 1] = e end }
stub['modules.FlightLog.FlightLogEntries'] = { Base = { meta = {}, Constructor = function() end } }
stub.utils = { class = function() local c = {}; c.New = function(...) local o = setmetatable({}, { __index = c }); c.Constructor(o, ...); return o end; return c end }

local REAL = { ['modules.Deeds.Deeds'] = 'data/modules/Deeds/Deeds.lua', Mission = 'data/libs/Mission.lua' }
local have = {}
function require(name)
	if have[name] == nil then
		if REAL[name] then have[name] = dofile(REAL[name]) else have[name] = stub[name] or anything end
	end
	return have[name]
end

local Mission = require 'Mission'
local LogBook = dofile 'data/modules/LogBook/LogBook.lua'
local Deeds = require 'modules.Deeds.Deeds'
local Game, Player, Practice = stub.Game, stub.Character.persistent.player, stub['modules.AIBridge.Practice']
local function event(name, ...) for _, f in ipairs(events[name] or {}) do f(...) end end
for _, type in ipairs { 'Taxi', 'Errand', 'Delivery', 'Combat', 'Assassination' } do Mission.RegisterType(type, type) end
event('onGameStart')

-- Takes a mission of 10 days, lets 'days' pass, and ends it. 'how' may pay, change the reputation, or say the outcome
local function play(type, days, how, extra)
	local t = { type = type, client = stub.Character.New { name = 'Amara Osei', title = 'Doctor' }, due = Game.time + 10 * DAY, reward = 100 }
	for k, v in pairs(extra or {}) do t[k] = v end
	local m = Mission.New(t)
	if how.hit then event('onShipHit', Game.player, {}) end
	Game.time = Game.time + days * DAY
	if how.pay then stub.PlayerState.AddMoney(how.pay) end
	Player.reputation = Player.reputation + (how.rep or 0)
	m.status, m.outcome = how.status or m.status, how.outcome
	m:Remove()
	local d = Deeds.find(nil, 1)[1]
	Game.time = Game.time + 1
	return d, log[#log].text
end

local d, text = play('Taxi', 2, { pay = 100, rep = 2 })
check('early', d.result .. d.happy .. d.why[1], 'done5early')
check('its words', Deeds.words(d), 'delighted: you came 8 days early')
check('the Log Book says it', text:find('Amara Osei was delighted: you came 8 days early', 1, true) ~= nil, true)
check('role of a taxi ride', d.role, 'driver')
check('pay', d.pay, 100)
check('client', d.client.name .. ', ' .. d.client.job, 'Amara Osei, Doctor')
check('a UUID of version 4', d.id:match('^%x%x%x%x%x%x%x%x%-%x%x%x%x%-4%x%x%x%-[89ab]%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$'), d.id)

d = play('Delivery', 8, { pay = 100, rep = 2 })
check('in time', d.happy .. Deeds.words(d), '4glad: you came in time')
check('role of a parcel', d.role, 'hauler')
d = play('Delivery', 12, { rep = -2 })
check('late', d.result .. d.happy .. Deeds.words(d), 'late2disappointed: you came 2 days late')
d = play('Combat', 12, { pay = 50, rep = 2 })
check('paid after the deadline is no complaint', d.result .. Deeds.words(d), 'doneglad: the work is done')
d = play('Assassination', 3, { status = 'FAILED' })
check('failed', d.result .. d.happy, 'failed1')
check('assassination has no role', d.role, nil)
d, text = play('Taxi', 3, {})
check('nobody judges what just ended', d.result .. tostring(d.happy), 'endednil')
check('and the Log Book says nothing of it', text:find(' was ', 1, true), nil)

d = play('Errand', 8, { pay = 10, outcome = 'done', hit = true }, { passenger = true, story = 'core/clockmaker' })
check('a passenger forgives a fight that ends well', d.happy .. Deeds.words(d), '4glad: you came in time, there was a fight on the way')
check('the story', d.story, 'core/clockmaker')
check('an errand with a passenger', d.role, 'driver')
d = play('Errand', 12, { outcome = 'late', hit = true }, { passenger = true })
check('but not when it ends badly', d.happy, 1)
d = play('Errand', 8, { pay = 10, outcome = 'done', hit = true })
check('crates do not mind a fight', d.role .. #d.why, 'hauler1')
d = play('Errand', 3, { outcome = 'cargo_lost', rep = -0.5 })
check('lost cargo', d.happy .. Deeds.words(d), '2disappointed: a part of the cargo was lost')
d = play('Errand', 3, { outcome = 'passenger_lost', rep = -0.5 })
check('lost passenger', d.happy, 1)

-- The ship is lost. Some scripts end their missions before Deeds.lua hears of it, others after
local a = Mission.New { type = 'Taxi', due = Game.time + DAY }
local b = Mission.New { type = 'Delivery', due = Game.time + DAY }
a:Remove(); event('onPlayerShipLost'); b:Remove()
for i, x in ipairs(Deeds.find(nil, 2)) do check('ship lost ' .. i, x.result .. tostring(x.happy), 'ship_lostnil') end
Game.time = Game.time + 1

-- The place is the station where the ship stands, else the star system
check('in space', Deeds.find(nil, 1)[1].place, path)
Docked = { path = { name = 'a station' } }
check('at a station', play('Delivery', 1, { pay = 1 }).place, Docked.path)
Docked = nil

-- Combat practice leaves no trace
local before = #Deeds.find()
Practice.active = true
Mission.New({ type = 'Taxi' }):Remove()
Practice.active = false
check('practice', #Deeds.find(), before)

check('find by role and client', #Deeds.find({ client = 'Amara Osei', role = 'fighter' }), 1)
local jobs, done = Deeds.counts('driver')
check('counts of the driver', jobs .. ' ' .. done, '5 2')

-- Old deeds are forgotten, those of a story and the counts are not
for _ = 1, 600 do play('Delivery', 1, { pay = 1 }) end
check('500 deeds and the one with a story', #Deeds.find(), 501)
check('the story stays', #Deeds.find({ story = 'core/clockmaker' }), 1)
check('the counts stay', (Deeds.counts('hauler')) > 600, true)

-- Saving, loading, and an older saved game
local function copy(x) if type(x) ~= 'table' or x == path then return x end; local out = {}; for k, v in pairs(x) do out[k] = copy(v) end; return out end
local old = copy(saved.Deeds[1]())
play('Taxi', 1, { pay = 7 })
check('a new deed', Deeds.find(nil, 1)[1].pay, 7)
event('onGameEnd'); check('nothing is left after a game', #Deeds.find(), 0)
saved.Deeds[2](old); event('onGameStart')
check('the older game has forgotten it', Deeds.find(nil, 1)[1].pay, 1)
event('onGameEnd'); saved.Deeds[2]({}); event('onGameStart')
check('a game from before this script', #Deeds.find(), 0)
play('Taxi', 1, { pay = 7 })
event('onGameEnd'); event('onGameStart')
check('a new game', #Deeds.find(), 0)

print(string.format('%s  %d checks of the record of deeds, %d failed', failures == 0 and 'PASS' or 'FAIL', checks, failures))
os.exit(failures == 0 and 0 or 1)
