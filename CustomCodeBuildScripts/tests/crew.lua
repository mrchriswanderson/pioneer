-- FORK: cs70 -- CustomCodeDoc/change-sets/cs70-ai-hires-crew.md
-- Run by crew.sh. Hiring and dismissing, by the AI's orders and in the advert's window, without the game: the real scripts of the
-- copilot, the adverts, the people and the ship's crew. The dice, the money, the station and the player's window are stand-ins.

local function read(path) local f = assert(io.open(path)); local s = f:read('*a'); f:close(); return s end
dofile 'data/libs/autoload.lua'

-- Stands in for everything that is not named below: it can be called, and every field of it is one more of these
local anything = {}
setmetatable(anything, { __index = function() return anything end, __call = function() return anything end, __unm = function() return anything end,
	__concat = function() return '?' end, __div = function() return anything end, __mul = function() return anything end, __sub = function() return anything end, __add = function() return anything end })

-- JSON of the ship and of an order, turned into Lua
local function json(s)
	local texts = {}
	s = s:gsub('"([^"]*)"', function(t) texts[#texts + 1] = t; return '\1' .. #texts .. '\2' end)
	s = s:gsub('%[', '{'):gsub('%]', '}'):gsub('null', 'nil')
	s = s:gsub('\1(%d+)\2(%s*:)', function(n) return '[' .. string.format('%q', texts[tonumber(n)]) .. ']=' end)
	s = s:gsub('\1(%d+)\2', function(n) return string.format('%q', texts[tonumber(n)]) end)
	return assert(load('return ' .. s))()
end

local stub = { ShipDef = {} }
for _, id in ipairs { 'coronatrix', 'xylophis', 'natrix', 'lunarshuttle' } do
	local raw = json(read('data/ships/' .. id .. '.json'))
	stub.ShipDef[id] = { id = id, name = raw.name, tag = 'SHIP', equipCapacity = raw.capacity, raw = raw, cargo = raw.cargo, basePrice = raw.price, minCrew = raw.min_crew, maxCrew = raw.max_crew }
end
stub.Format = { Money = function(x) return string.format('$%.0f', x) end, Date = function() return 'a day' end }
local texts = {}
stub.Lang = { GetResource = function(name)
	if not texts[name] then
		local all, f = {}, io.open('data/lang/' .. name .. '/en.json')
		if f then f:close(); for key, text in read('data/lang/' .. name .. '/en.json'):gmatch('"([%w_]+)"%s*:%s*{%s*"description".-"message"%s*:%s*"(.-)"%s*}') do all[key] = text end end
		texts[name] = setmetatable(all, { __index = { get = function(self, key) return rawget(self, key) end } })
	end
	return texts[name]
end }
stub.Engine = setmetatable({ nowTime = 0, SettingsGetInt = function() return 0 end, frameTime = 0,
	rand = { Integer = function(_, a, b) return b and a or 1 end, Number = function() return 0.5 end, Poisson = function() return 3 end } }, { __index = anything })
stub.Rand = { New = function() return { Integer = function() return 6 end, Number = function() return 0.5 end } end }
stub.NameGen = { Names = function() return 'Some', 'Body' end }

local events, later = {}, {}
stub.Event = { Register = function(name, run) events[name] = events[name] or {}; table.insert(events[name], run) end, Queue = function(...) later[#later + 1] = { ... } end }
local function happens(name, ...) for _, run in ipairs(events[name] or {}) do run(...) end end
local function pump() while #later > 0 do happens(table.unpack(table.remove(later, 1))) end end
local timers = {}
stub.Commodities = { metal_alloys = { name = 'metal_alloys' } } -- cs73
local clock -- the look at the crew's work
stub.Timer = { CallEvery = function(_, _, run) clock = run end, CallAt = function(_, at, run) timers[#timers + 1] = { at = at, run = run } end }

local cash, crimes, said = 0, {}, nil
stub.PlayerState = setmetatable({ GetMoney = function() return cash end, AddMoney = function(x) cash = cash + x end, AddCrime = function(name, fine) crimes[#crimes + 1] = { name, fine } end,
	GetCrimeOutstanding = function() return {}, 0 end }, { __index = anything })
stub.Comms = { Message = function(text) said = text end }

-- The advert's window: what it shows, and the choices
local adverts = {}
local station = { label = 'Cydonia', type = 'STARPORT_SURFACE', exists = function() return true end, AddAdvert = function(_, ad) adverts[#adverts + 1] = ad; return #adverts end }
station.path = setmetatable({}, { __index = { GetSystemBody = function() return { parent = { population = 1 } } end } })
station.GetSystemBody = function() return { type = 'STARPORT_SURFACE', parent = { surfacePressure = 0 } } end

-- The ship is the game's own class with the functions of the program behind it as stand-ins
stub.Ship = { exists = function() return true end, IsPlayer = function(self) return self.isPlayer end, UpdateEquipStats = function() end,
	setprop = function(self, k, v) rawset(self, k, v) end, unsetprop = function(self, k) rawset(self, k, nil) end, hasprop = function(self, k) return rawget(self, k) ~= nil end,
	GetFlightState = function(self) return self.dock and 'DOCKED' or 'FLYING' end, GetDockedWith = function(self) return self.dock end, GetAlertState = function() return nil end,
	GetThrusterState = function() return { x = 0, y = 0, z = 0 } end,
	GetCurrentAICommand = function() return nil end, GetHullPercent = function() return 100 end }
local shipMeta = { __index = stub.Ship }
local P

local ui = { modules = {}, pressed = nil }
stub.pigui = setmetatable({ registerModule = function(_, m) ui.modules[m.id] = m end, shouldDrawUI = function() return ui.pressed ~= nil end, screenWidth = 1600, screenHeight = 900,
	fonts = { pionillium = { details = { name = 'x', size = 14 } } }, theme = { colors = {} }, window = function(_, _, draw) draw() end, withFont = function(_, _, draw) draw() end,
	button = function(label) return label == ui.pressed end, combo = function(_, at) return false, at end, inputText = function(_, text) return text, false end, collapsingHeader = function() return false end,
}, { __index = anything })
stub.Game = setmetatable({ time = 1e9, paused = false, system = { name = 'Sol', path = {} }, InHyperspace = function() return false end, GetPartsFromDateTime = function(t) return 0, 0, 0, 1, 1, math.floor(t / 31557600) end }, { __index = anything })
stub.Space = { GetBodies = function() return {} end, GetBodiesNear = function() return {} end }

local queue, answers, saved = {}, {}, nil
stub.AIBridge = setmetatable({ Port = function() return 1 end, IsWaiting = function() return true end,
	Next = function() local q = table.remove(queue, 1); if q then return q.id, q.req, false end end, Reply = function(id, text) answers[id] = text end }, { __index = anything })
stub.Serializer = setmetatable({ Register = function(_, name, _, load) if name == 'AIBridgeFightLog' then saved = load end end }, { __index = function() return function() end end })
local practice = { active = false, carried = function() end, status = function() end, update = function() end, draw = function() end }
stub['modules.AIBridge.Practice'] = practice
stub['modules.AIBridge.Memory'] = { start = function() end, update = function() end, touch = function() end, read = function() end, stop = function() end }
stub['modules.StoryMissions.Bridge'] = { update = function() end, draw = function() end }
for _, name in ipairs { 'TollTakers.TollTakers', 'PirateTypes.PirateTypes' } do stub['modules.' .. name] = { demand = function() end } end

local real = { utils = 'data/libs/utils.lua', HullConfig = 'data/libs/HullConfig.lua', EquipSet = 'data/libs/EquipSet.lua', EquipType = 'data/libs/EquipType.lua', Equipment = 'data/libs/Equipment.lua',
	['.Types'] = 'data/modules/Equipment/Types.lua', Passengers = 'data/libs/Passengers.lua', Character = 'data/libs/Character.lua', CharacterAge = 'data/libs/CharacterAge.lua', Ship = 'data/libs/Ship.lua',
	['modules.CrewWork.PartFit'] = 'data/modules/CrewWork/PartFit.lua', SpareParts = 'data/libs/SpareParts.lua', ShipTrade = 'data/libs/ShipTrade.lua',
	PartHealth = 'data/libs/PartHealth.lua', ['modules.CrewWork.PartMend'] = 'data/modules/CrewWork/PartMend.lua', ['modules.CrewWork.Rules'] = 'data/modules/CrewWork/Rules.lua', ['modules.CrewWork.CrewWork'] = 'data/modules/CrewWork/CrewWork.lua', ['modules.CrewWork.HullRepair'] = 'data/modules/CrewWork/HullRepair.lua',
	['modules.CrewContracts.CrewContracts'] = 'data/modules/CrewContracts/CrewContracts.lua', ['modules.AIBridge.Crew'] = 'data/modules/AIBridge/Crew.lua' }
local loaded = {}
package.core = { Ship = stub.Ship, Game = stub.Game }
function logWarning(text) print('warning: ' .. tostring(text)) end
function Color() return {} end
function Vector2(x, y) return { x = x, y = y } end
function Vector3() return anything end
function require(name)
	if real[name] then
		if not loaded[name] then loaded[name] = dofile(real[name]) end
		return loaded[name]
	end
	return stub[name] or anything
end

for _, name in ipairs { 'Hyperdrive', 'Internal', 'Utility', 'Weapons' } do dofile('data/modules/Equipment/' .. name .. '.lua') end
local Character, Equipment, EquipSet = require 'Character', require 'Equipment', require 'EquipSet'
require 'Ship'

local tests, failed = 0, 0
local function check(what, ok, got)
	tests = tests + 1
	if not ok then failed = failed + 1; print('FAIL  ' .. what .. (got ~= nil and ': ' .. tostring(got) or '')) end
end
local function has(what, text, part) check(what, type(text) == 'string' and text:find(part, 1, true) ~= nil, text) end

local quiet = print
local Hiring = require 'modules.CrewContracts.CrewContracts'
dofile 'data/modules/AIBridge/AIBridge.lua'

-- The dice: a low throw is a success. 9 to 59 leave the numbers of a person as they are
local dice = 20
Character.DiceRoll = function() return dice end

local function press(label)
	stub.Engine.nowTime = stub.Engine.nowTime + 1
	ui.pressed = label
	ui.modules['ai-bridge'].draw()
	ui.pressed = nil
	pump()
end

-- The places for a cabin in a ship
local function HullConfigSlots(id)
	local out = {}
	for k, slot in pairs(require 'HullConfig'.GetHullConfig(id).slots) do if slot.type:find '^cabin' then out[k] = slot end end
	return out
end

local function person(name, skill, title)
	local c = { name = name, title = title }
	c.engineering, c.piloting, c.navigation, c.sensors, c.intelligence, c.lawfulness, c.playerRelationship = skill, 34, 34, 34, 34, 34, 34
	return c
end

-- A new flight at the station, with Ana and Tom for hire
local ana, tom
local function begin(ship, asks, allowed)
	happens('onGameEnd')
	dice, crimes, said, later, timers, adverts, cash = 20, {}, nil, {}, {}, {}, 10000
	P = setmetatable({ shipId = ship, label = 'TEST', isPlayer = true, dock = station, usedCargo = 0, cargo_cap = 16, fuel = 100 }, shipMeta)
	stub.Game.player = P
	local set = EquipSet.New(P)
	local parts = { EquipSet = set, GunManager = { MountWeapon = function() end, UnmountWeapon = function() end, SetGroupFireWithoutTargeting = function() end, AddWeaponMount = function() return true end },
		CargoManager = { GetParts = function() return {} end, CountCommodity = function() return P.alloys end, RemoveCommodity = function(_, _, x) x = math.min(x, P.alloys); P.alloys = P.alloys - x; return x end, GetFreeSpace = function() return 16 end, OnShipTypeChanged = function() end, commodities = {} } }
	P.GetComponent = function(_, name) return parts[name] end
	happens('onGameStart')
	happens('onCreateBB', station)
	local people = Hiring.peopleAt(station)
	check('three people at the start', #people == 3, #people)
	ana, tom = people[1], people[2]
	for k, v in pairs(person('Ana', 45, 'Engineer')) do ana[k] = v end
	for k, v in pairs(person('Tom', 20)) do tom[k] = v end
	ana.estimatedWage, tom.estimatedWage = nil, nil
	saved { asks_about = asks or 'risky', spend_limit = 0 }
	pump()
	if allowed ~= false then press 'Let the AI fly' end
end

-- A passenger cabin in the ship (cs71)
local function cabin(id, slot)
	local set = P:GetComponent('EquipSet')
	local e = Equipment.Get(id):Instance()
	assert(set:Install(e, set:GetSlotHandle(slot)), id)
	return e
end

local n = 0
local function order(params)
	n = n + 1
	queue[1] = { id = n, req = { client = 'test', method = 'crew', params = params } }
	ui.modules['ai-bridge'].draw()
	pump()
	local text = answers[n]
	if text:find('"ok":true', 1, true) then return text end
	return false, text:match('"error":"(.-)"[,}]') or text
end
local function handle(name) -- from the answer to 'candidates' or 'list'
	for _, action in ipairs { 'candidates', 'list' } do
		local text = order { action = action }
		local best -- the smallest pair of brackets with this name in it
		for at in (text or ''):gmatch '(){' do
			local one = text:match('%b{}', at)
			if one and one:find('"name":"' .. name .. '"', 1, true) and (not best or #one < #best) then best = one end
		end
		if best then return best:match '"person":"(person:%d+)"' end
	end
end
local function aboard(c) for x in P:EachCrewMember() do if x == c then return true end end return false end

-- ---------------------------------------------------------------------------------------------------------------------
-- What the AI sees

begin 'xylophis'
local text = order { action = 'candidates' }
has('it sees who is for hire', text, '"name":"Ana"')
has('with the title', text, '"title":"Engineer"')
has('and the wage of the advert', text, '"asks_per_week":85') -- 45 + 3 x 34 = 147, and 87 x 87 / 100 + 10
check('but no skill before a test', not text:find 'engineering' and not text:find 'playerRelationship')
text = order { action = 'list' }
has('one place is free', text, '"free_places":1')
has('the player is on board', text, '"is_the_player":true')

-- A test, once
local a = handle 'Ana'
text = order { action = 'test', person = a }
has('the test shows the skill', text, '"engineering":100')
check('and Ana likes us a little less', ana.playerRelationship == 33, ana.playerRelationship)
local _, why = order { action = 'test', person = a }
has('only one test', why, 'already done a test')
has('the result stays in the list', order { action = 'candidates' }, '"engineering":100')

-- A lower wage, once
text = order { action = 'haggle', person = a, lower_by = 10 }
has('Ana goes down', text, '"asks_per_week":75')
_, why = order { action = 'haggle', person = a }
has('only one try', why, 'already heard')
dice = 55
text = order { action = 'haggle', person = handle 'Tom' }
has('Tom does not', text, '"agreed":false')
_, why = order { action = 'haggle', person = a, lower_by = 7 }
has('only the steps of the window', why, '5 or 10')

-- Hiring: a question, a No, a Yes
dice = 20
_, why = order { action = 'hire', person = a, wage = 50 }
has('no wage below the agreed one', why, 'asks for')
text = order { action = 'hire', person = a }
has('the player is asked', text, 'asked_the_player')
has('with name, age and wage', text, 'Hire Ana, Engineer, age ')
has('and the sum', text, '$75 a week')
check('nobody is hired yet', not aboard(ana))
press 'No'
check('after No nobody is hired', not aboard(ana) and #Hiring.peopleAt(station) == 3)
order { action = 'hire', person = a }
press 'Yes, do it'
check('after Yes Ana is on board', aboard(ana))
check('with the agreed wage', ana.contract and ana.contract.wage == 75, ana.contract and ana.contract.wage)
check('and is off the list', #Hiring.peopleAt(station) == 2)
check('no money is paid for it', cash == 10000)
check('one pay day is planned', #timers == 1, #timers)
text = order { action = 'list' }
has('now the skills are known', text, '"engineering":45')
has('and the wages', text, '"wages_per_week":75')
stub.Game.time = stub.Game.time + 604800
timers[1].run()
check('the wage is paid after a week', cash == 9925, cash)
_, why = order { action = 'hire', person = handle 'Tom' }
has('the ship is full', why, 'no free place')

-- Dismissing
a = handle 'Ana'
text = order { action = 'dismiss', person = a }
has('a dismissal is asked', text, 'asked_the_player')
check('Ana is still there', aboard(ana))
press 'Yes, do it'
check('after Yes Ana has left', not aboard(ana) and ana.contract == nil)
check('and says something', said ~= nil)
_, why = order { action = 'dismiss', person = a }
has('nobody is dismissed twice', why, 'nobody')
check('Ana can be hired again', handle 'Ana' ~= nil)

-- A crew that is owed money, and a ship that needs its crew
begin 'natrix'
order { action = 'hire', person = handle 'Ana' }; press 'Yes, do it'
ana.contract.outstanding = 600
text = order { action = 'dismiss', person = handle 'Ana' }
has('the debt is named', text, '$600')
has('and the crime', text, 'CRIME')
has('and that the ship cannot launch', text, 'cannot launch')
press 'Yes, do it'
check('it is a crime', crimes[1] and crimes[1][1] == 'CONTRACT_FRAUD' and math.abs(crimes[1][2] - 660) < 0.01)

-- A refusal: only a higher wage is a new offer
begin 'xylophis'
a = handle 'Ana'
order { action = 'hire', person = a }
dice = 55
press 'Yes, do it'
check('Ana can refuse', not aboard(ana))
_, why = order { action = 'hire', person = a }
has('the same offer does not count', why, 'said no to $85')
text = order { action = 'hire', person = a, wage = 95 }
has('a higher one does', text, '$95')
dice = 20
press 'Yes, do it'
check('and Ana comes for it', aboard(ana) and ana.contract.wage == 95, ana.contract and ana.contract.wage)
check('a better offer makes friends', ana.playerRelationship == 36, ana.playerRelationship)

-- Between the question and the Yes
begin 'xylophis'
order { action = 'hire', person = handle 'Ana' }
Hiring.raise(ana, 85, 10)
press 'Yes, do it'
check('the wage went up in the window: no hire at the old one', not aboard(ana))
begin 'xylophis'
order { action = 'hire', person = handle 'Ana' }
Hiring.signOn(station, tom, 20); pump()
press 'Yes, do it'
check('the place is taken in the meantime', aboard(tom) and not aboard(ana))
begin 'xylophis'
order { action = 'hire', person = handle 'Ana' }
P.dock = nil; happens('onShipUndocked', P, station)
press 'Yes, do it'
check('the ship has left', not aboard(ana))
_, why = order { action = 'candidates' }
has('no candidates in flight', why, 'not docked')
has('but the crew list works', order { action = 'list' }, '"crew"')

-- Money
begin 'xylophis'
cash = 200
has('little money is said', order { action = 'hire', person = handle 'Ana' }, 'CAREFUL: our money pays that for 2 weeks')
press 'Yes, do it'
cash = 50
has('the check before a launch warns', require 'modules.AIBridge.Crew'.warning(), '$85')

-- One seat, no permission, practice
begin 'coronatrix'
_, why = order { action = 'hire', person = handle 'Ana' }
has('a ship with one seat', why, 'no free place')
begin('xylophis', 'risky', false)
_, why = order { action = 'test', person = handle 'Ana' }
has('no test without the permission', why, 'has the controls')
has('a hire is only a question then', order { action = 'hire', person = handle 'Ana' }, 'asked_the_player')
begin 'xylophis'
practice.active = true
_, why = order { action = 'candidates' }
has('not in a practice game', why, 'practice')
practice.active = false
_, why = order { action = 'hire' }
has('a person is needed', why, "'person' is needed")
_, why = order { action = 'dismiss', person = 'person:9999' }
has('an unknown person', why, 'nobody')
_, why = order { action = 'fire' }
has('an unknown action', why, 'must be list')

-- Full autonomy: no question, but a dismissal has to be said twice
begin('xylophis', 'full')
a = handle 'Ana'
has('a hire without a question', order { action = 'hire', person = a }, '"done"')
check('and Ana is on board', aboard(ana))
_, why = order { action = 'dismiss', person = a }
has('a dismissal is stopped once', why, 'sure: true')
check('nothing has happened', aboard(ana))
order { action = 'dismiss', person = a, sure = true }
check('with sure Ana leaves', not aboard(ana))

-- The player's own window follows the same steps
begin 'xylophis'
local shown, options
local form = { ClearFace = function() end, SetFace = function() end, Clear = function() options = {} end, SetTitle = function() end, Close = function() end,
	SetMessage = function(_, text) shown = text end, AddOption = function(_, text, id) options[id] = text end }
local function click(id) print = function() end; adverts[1].onChat(form, 1, id); print = quiet; pump() end
click(0)
check('the window lists three people', options[1] and options[2] and options[3] and not options[4])
click(1); has('one of them', shown, 'Ana')
click(6); has('a test', shown, '100')
click(7); click(4)
has('five less', shown, "that's all right")
has('the new offer', shown, '$80')
click(3); has('five more', shown, '$85')
click(1); has('hired', shown, 'settled on board')
check('by hand it works as before', aboard(ana) and ana.contract.wage == 85 and #Hiring.peopleAt(station) == 2)
click(0); click(1); click(1)
has('no room for the next one', shown, 'space for me')

-- ---------------------------------------------------------------------------------------------------------------------
-- Crew in passenger cabins (cs71)

local Passengers = require 'Passengers'
begin 'coronatrix'
check('no place without a cabin', P:GetFreeCrewPlaces() == 0)
local one, two = cabin('misc.cabin_s1', 'cabin_s1_1'), cabin('misc.cabin_s1', 'cabin_s1_2')
check('two cabins are two places', P:GetFreeCrewPlaces() == 2, P:GetFreeCrewPlaces())
has('the list says where', order { action = 'candidates' }, 'would live in a passenger cabin')
text = order { action = 'hire', person = handle 'Ana' }
has('the question says it', text, 'Ana lives in a passenger cabin')
press 'Yes, do it'
check('Ana is on board, in a cabin', aboard(ana) and P:GetCrewInCabins() == 1 and Passengers.CheckEmbarked(P, { ana }) == 1)
check('one cabin is left for passengers', Passengers.CountFreeBerths(P) == 1)
check('the ship may launch', P:HasCorrectCrew())
local hers = one:HasPassenger(ana) and one or two
check('the cabin of Ana cannot be sold', not hers:CanBeSold())
local guest = person('Guest', 15)
Passengers.EmbarkPassenger(P, guest)
check('a passenger takes the last place', P:GetFreeCrewPlaces() == 0 and P:GetCrewInCabins() == 1)
_, why = order { action = 'hire', person = handle 'Tom' }
has('and then nobody can come', why, 'no free passenger cabin')
order { action = 'dismiss', person = handle 'Ana' }; press 'Yes, do it'
check('Ana leaves the cabin', not aboard(ana) and Passengers.CheckEmbarked(P, { ana }) == 0 and hers:CanBeSold())
check('the passenger stays', Passengers.CheckEmbarked(P, { guest }) == 1 and Passengers.CountOccupiedBerths(P) == 1)

-- Seats come first, and a seat that gets free is taken
begin 'xylophis'
cabin('misc.cabin_s1', next(HullConfigSlots 'xylophis'))
order { action = 'hire', person = handle 'Ana' }; press 'Yes, do it'
check('Ana has the seat', P:GetCrewInCabins() == 0)
order { action = 'hire', person = handle 'Tom' }; press 'Yes, do it'
check('Tom has the cabin', P:GetCrewInCabins() == 1 and Passengers.CheckEmbarked(P, { tom }) == 1)
check('three are a correct crew', P:HasCorrectCrew() and P:CrewNumber() == 3)
order { action = 'dismiss', person = handle 'Ana' }; press 'Yes, do it'
check('Tom moves to the seat', P:GetCrewInCabins() == 0 and Passengers.CountFreeBerths(P) == 1 and P:HasCorrectCrew())

-- The seat is taken between the question and the Yes
begin 'xylophis'
cabin('misc.cabin_s1', next(HullConfigSlots 'xylophis'))
order { action = 'hire', person = handle 'Ana' }
Hiring.signOn(station, tom, 20); pump()
press 'Yes, do it'
check('no cabin without saying so', not aboard(ana) and P:GetCrewInCabins() == 0)

-- Another ship: the cabins of the old one are gone. This is what the escape pod does
begin 'coronatrix'
cabin('misc.cabin_s1', 'cabin_s1_1'); cabin('misc.cabin_s1', 'cabin_s1_2')
order { action = 'hire', person = handle 'Ana' }; press 'Yes, do it'
order { action = 'hire', person = handle 'Tom' }; press 'Yes, do it'
check('three people in a Coronatrix', P:CrewNumber() == 3 and P:GetCrewInCabins() == 2)
P.shipId = 'lunarshuttle'
P:OnShipTypeChanged()
check('all are still crew, and nobody is in a cabin that is gone', P:CrewNumber() == 3 and P:GetCrewInCabins() == 0 and Passengers.CountOccupiedBerths(P) == 0, Passengers.CountOccupiedBerths(P))
check('two have no place', P:HouseCrew() == 2, P:HouseCrew())
check('so the ship cannot launch', not P:HasCorrectCrew())
cabin('misc.cabin_s1', 'cabin_s1_rear2')
check('with a cabin it is one', P:HouseCrew() == 1 and P:GetCrewInCabins() == 1)

-- Other ships know only seats
local other = setmetatable({ shipId = 'coronatrix', cabin_cap = 2 }, shipMeta)
check('a ship of somebody else has only its seats', other:GetFreeCrewPlaces() == 1 and other:Enroll(setmetatable(person('Pilot', 40), Character.meta)) and not other:Enroll(setmetatable(person('Second', 40), Character.meta)))

-- By hand
begin 'coronatrix'
cabin('misc.cabin_s1', 'cabin_s1_1')
click(0); click(1)
has('the window says it too', shown, 'live in one of your passenger cabins')
click(1)
check('and it works', aboard(ana) and P:GetCrewInCabins() == 1)

-- ---------------------------------------------------------------------------------------------------------------------
-- The hull repair that takes time (cs73). crew-work.lua tests the time line itself

local CrewWork = require 'modules.CrewWork.CrewWork'
for id, def in pairs(stub.ShipDef) do def.hullMass = def.raw.hull_mass end
local function broken(alloys)
	local mass = stub.ShipDef[P.shipId].hullMass
	P.hullMassLeft, P.alloys = mass / 2, alloys
	P.SetHullPercent = function(self, x) self.hullMassLeft = mass * x / 100 end
end
begin 'xylophis'
broken(2)
text = order { action = 'repair_hull' }
has('the repair is a question', text, 'asked_the_player')
has('with the alloys', text, '2 t of our metal alloys')
has('and the hours', text, 'hours')
check('nothing runs before the Yes', #CrewWork.jobs() == 0)
press 'Yes, do it'
check('after Yes it runs', #CrewWork.jobs() == 1)
check('the AI guides it', CrewWork.jobs()[1].guided == true)
text = order { action = 'list' }
has('the list shows it', text, '"hours_left"')
has('and who works', text, '"works_on"')
_, why = order { action = 'repair_hull' }
check('not twice', why ~= nil, why)
stub.Game.time = stub.Game.time + 100 * 3600; clock()
check('it ends', #CrewWork.jobs() == 0 and P.alloys == 0)
_, why = order { action = 'stop_work' }
has('nothing is left to stop', why, 'nobody works')
_, why = order { action = 'repair_hull' }
has('no alloys', why, 'metal alloys')

-- In flight, where there is no station
begin 'xylophis'
broken(2)
P.dock = nil
text, why = order { action = 'repair_hull' }
has('the captain is asked in flight too', text or why, 'asked_the_player')
press 'Yes, do it'
check('and the work starts there', #CrewWork.jobs() == 1)
text, why = order { action = 'list' }
has('the list works in flight', text or why, '"hours_left"')
has('and so does the stop', order { action = 'stop_work' }, '"stopped"')

-- In full autonomy the captain is asked all the same, and a hired engineer says yes by themselves
begin('xylophis', 'full')
broken(2)
text = order { action = 'repair_hull' }
has('the captain is asked', text, 'asked_the_player')
press 'No'
check('and may say no', #CrewWork.jobs() == 0)
begin('xylophis', 'full')
broken(2)
order { action = 'hire', person = handle 'Ana' }
check('Ana is there', aboard(ana))
text = order { action = 'repair_hull' }
has('Ana is not asked', text, '"done"')
check('and works alone', #CrewWork.jobs() == 1 and #CrewWork.jobs()[1].people == 1 and CrewWork.jobs()[1].people[1] == ana)

-- The crew page: every button that it has, and pressing one of them
local page, buttons, wanted
stub['pigui.views.info-view'] = { registerView = function(_, view) page = view end }
stub.pigui.withStyleVars = function(_, draw) draw() end
stub.pigui.withFont = function(a, b, c) (c or b)() end
stub.pigui.getColumnWidth = function() return 800 end
stub.pigui.theme.icons, stub.pigui.fonts = {}, anything
local realButton = stub.pigui.button
local function show(press)
	buttons, wanted = {}, press
	stub.pigui.button = function(label) buttons[#buttons + 1] = label; return wanted ~= nil and label:find(wanted, 1, true) ~= nil end
	page.draw(); pump()
	stub.pigui.button = realButton
	return table.concat(buttons, '|')
end
dofile 'data/pigui/modules/info-view/05-crew.lua'
has('the page has a pause', show(), 'Pause##pause1')
show 'Pause'
check('and it works', CrewWork.jobs()[1].paused == true)
has('then the job can go on', show 'Go on', 'Go on##pause1')
check('it goes on', not CrewWork.jobs()[1].paused)
show 'Stop'
check('the player can stop it', #CrewWork.jobs() == 0)
has('and start it, with the hours and the people', show 'Repair the hull', '2 t of metal alloys: ')
check('it runs', #CrewWork.jobs() == 1)
has('the AI can stop it', order { action = 'stop_work' }, '"stopped"')
check('and it has stopped', #CrewWork.jobs() == 0)

print(string.format('%s  %d of %d checks', failed == 0 and 'PASS' or 'FAIL', tests - failed, tests))
os.exit(failed == 0 and 0 or 1)
