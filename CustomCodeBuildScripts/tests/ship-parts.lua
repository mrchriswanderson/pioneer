-- FORK: cs40 -- CustomCodeDoc/change-sets/cs40-ship-parts.md
-- Run by ship-parts.sh. The AI's orders about the parts of the ship, without the game: the real scripts of the copilot, the parts and the
-- ship's places, and stand-ins for the rest. The station, the money and the player are stand-ins, and the screen is never drawn.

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

local ship = json(read 'data/ships/coronatrix.json')
local stub = {}
stub.ShipDef = { coronatrix = { id = 'coronatrix', tag = 'SHIP', equipCapacity = 60, raw = ship, cargo = 16, basePrice = 50349, fuelTankMass = 20, atmosphericPressureLimit = 1.2 } }
stub.Serializer = setmetatable({}, { __index = function() return function() end end })
stub.Commodities = { hydrogen = { name = 'hydrogen' }, military_fuel = { name = 'military_fuel' }, radioactives = { name = 'radioactives' } }
stub.Economy = { BaseResellPriceModifier = 0.8, TradeFeeSplit = 2 }
stub.Format = { Money = function(x) return string.format('$%.2f', x) end, Date = function() return 'a day' end }
local texts = {}
stub.Lang = { GetResource = function(name)
	if not texts[name] then
		local path, all = 'data/lang/' .. name .. '/en.json', {}
		local f = io.open(path)
		if f then f:close(); for key, text in read(path):gmatch('"([%w_]+)"%s*:%s*{[^{}]-"message"%s*:%s*"(.-)"%s*}') do all[key] = text end end
		texts[name] = setmetatable(all, { __index = { get = function(self, key) return rawget(self, key) end } })
	end
	return texts[name]
end }
stub.Engine = setmetatable({ nowTime = 0, SettingsGetInt = function() return 0 end, frameTime = 0, rand = { Integer = function() return 1 end } }, { __index = anything })

local events = {}
stub.Event = setmetatable({ Register = function(name, run) events[name] = events[name] or {}; table.insert(events[name], run) end }, { __index = anything })
local function happens(name, ...) for _, run in ipairs(events[name] or {}) do run(...) end end

local cash = 0
stub.PlayerState = setmetatable({ GetMoney = function() return cash end, AddMoney = function(x) cash = cash + x end }, { __index = anything })

local missions, refreshed = {}, 0
stub.Character = { persistent = { player = { missions = missions } } }
stub['pigui.views.station-view'] = { currentTab = 1, tabs = { { id = 'equipmentMarketView' } }, refreshTab = function() refreshed = refreshed + 1 end }

-- The station: it has everything, at the usual price
local stocks = {}
local here = { type = 'STARPORT_SURFACE', parent = { surfacePressure = 0.01 } }
local station = { label = 'Cydonia', exists = function() return true end, GetSystemBody = function() return here end,
	GetEquipmentStock = function(_, e) return stocks[e.id] or 5 end, AddEquipmentStock = function(_, e, n) stocks[e.id] = (stocks[e.id] or 5) + n end, GetEquipmentPrice = function(_, e) return e.price end }

local P = setmetatable({ shipId = 'coronatrix', cargo_cap = 16, usedCargo = 0, label = 'TEST', fuel = 100 }, { __index = {
	setprop = function(self, k, v) rawset(self, k, v) end, unsetprop = function(self, k) rawset(self, k, nil) end, hasprop = function(self, k) return rawget(self, k) ~= nil end,
	UpdateEquipStats = function() end, IsPlayer = function() return true end, GetFlightState = function(self) return self.dock and 'DOCKED' or 'FLYING' end, GetDockedWith = function(self) return self.dock end,
	GetAlertState = function() return nil end, GetCurrentAICommand = function() return nil end, GetHullPercent = function() return 100 end,
} })
-- The window is drawn only for the buttons: 'pressed' is the one that the player clicks
local ui = { modules = {}, pressed = nil }
stub.pigui = setmetatable({ registerModule = function(_, m) ui.modules[m.id] = m end, shouldDrawUI = function() return ui.pressed ~= nil end, screenWidth = 1600, screenHeight = 900,
	fonts = { pionillium = { details = { name = 'x', size = 14 } } }, theme = { colors = {} }, window = function(_, _, draw) draw() end, withFont = function(_, _, draw) draw() end,
	button = function(label) return label == ui.pressed end, combo = function(_, at) return false, at end, inputText = function(_, text) return text, false end, collapsingHeader = function() return false end,
}, { __index = anything })
stub.Game = setmetatable({ player = P, time = 1000, paused = false, system = { name = 'Sol', path = {} } }, { __index = anything })
stub.Space = { GetBodies = function() return {} end, GetBodiesNear = function() return {} end }

-- The orders of an AI, as the MCP server sends them, and the answers
local queue, answers, saved = {}, {}, nil
stub.AIBridge = setmetatable({ Port = function() return 1 end, IsWaiting = function() return true end,
	Next = function() local q = table.remove(queue, 1); if q then return q.id, q.req, false end end, Reply = function(id, text) answers[id] = text end }, { __index = anything })
stub.Serializer = setmetatable({ Register = function(_, name, _, load) if name == 'AIBridgeFightLog' then saved = load end end }, { __index = function() return function() end end })
-- Our other scripts have nothing to say here
stub['modules.AIBridge.Practice'] = { active = false, fighting = function() return false end, carried = function() end, status = function() end, update = function() end, draw = function() end }
stub['modules.AIBridge.Memory'] = { start = function() end, update = function() end, touch = function() end, read = function() end, stop = function() end }
stub['modules.StoryMissions.Bridge'] = { update = function() end, draw = function() end }
for _, name in ipairs { 'TollTakers.TollTakers', 'PirateTypes.PirateTypes' } do stub['modules.' .. name] = { demand = function() end } end

local real = { utils = 'data/libs/utils.lua', HullConfig = 'data/libs/HullConfig.lua', EquipSet = 'data/libs/EquipSet.lua', EquipType = 'data/libs/EquipType.lua', Equipment = 'data/libs/Equipment.lua',
	['.Types'] = 'data/modules/Equipment/Types.lua', ['modules.AIBridge.Parts'] = 'data/modules/AIBridge/Parts.lua' }
local loaded = {}
package.core = stub
function logWarning(text) print('warning: ' .. text) end
function Color() return {} end
function Vector2(x, y) return { x = x, y = y } end
function Vector3() return anything end
function require(name)
	if stub[name] then return stub[name] end
	if not real[name] then return anything end
	if not loaded[name] then loaded[name] = dofile(real[name]) end
	return loaded[name]
end

for _, name in ipairs { 'Hyperdrive', 'Internal', 'Utility', 'Weapons' } do dofile('data/modules/Equipment/' .. name .. '.lua') end
local Equipment, EquipSet, Parts = require 'Equipment', require 'EquipSet', require 'modules.AIBridge.Parts'

-- ---------------------------------------------------------------------------------------------------------------------

local tests, failed = 0, 0
local function check(what, ok, got)
	tests = tests + 1
	if not ok then failed = failed + 1; print('FAIL  ' .. what .. (got ~= nil and ': ' .. tostring(got) or '')) end
end
local function has(what, text, part) check(what, type(text) == 'string' and text:find(part, 1, true) ~= nil, text) end

dofile 'data/modules/AIBridge/AIBridge.lua'

local set
local components = { GunManager = { MountWeapon = function() end, UnmountWeapon = function() end, SetGroupFireWithoutTargeting = function() end },
	CargoManager = { GetFreeSpace = function() return P.cargo_cap - P.usedCargo end, commodities = {} } }
P.GetComponent = function(_, name) return name == 'EquipSet' and set or components[name] end

local function install(id, slot)
	local e, handle = Equipment.Get(id):Instance(), slot and set:GetSlotHandle(slot)
	if handle and handle.count then e:SetCount(handle.count) end
	assert(set:Install(e, handle), id)
	return e
end

-- The player clicks a button. A question takes a click only after a moment
local function press(label)
	stub.Engine.nowTime = stub.Engine.nowTime + 1
	ui.pressed = label
	ui.modules['ai-bridge'].draw()
	ui.pressed = nil
end

-- A new flight, docked, with money. 'asks' and 'limit' are the two boxes in the window
local function begin(asks, limit, allowed)
	for k in pairs(P) do if type(k) == 'string' and k:find('_cap$') then P[k] = nil end end
	P.cargo_cap, P.usedCargo, P.equipVolume, P.totalVolume, P.dock = 16, 0, nil, nil, station
	stocks, cash, here.parent.surfacePressure = {}, 100000, 0.01
	for i = #missions, 1, -1 do missions[i] = nil end
	set = EquipSet.New(P)
	install('thruster.default_s1', 'thruster')
	install('misc.autopilot', 'computer_1')
	install('hyperspace.hyperdrive_1', 'hyperdrive')
	install('laser.pulsecannon_1mw', 'laser_front_s2')
	install('misc.cabin_s1', 'cabin_s1_1')
	happens('onGameEnd'); happens('onGameStart')
	saved { asks_about = asks, spend_limit = limit }
	if allowed ~= false then press 'Let the AI fly' end
end

local n = 0
-- Returns the answer as text, or false and the refusal
local function order(method, params)
	n = n + 1
	queue[1] = { id = n, req = { client = 'test', method = method, params = params } }
	ui.modules['ai-bridge'].draw()
	local text = answers[n]
	if text:find('"ok":true', 1, true) then return text end
	return false, text:match('"error":"(.-)"[,}]') or text
end
local function deal(params) return order('deal', params) end
local function handle(name)
	for _, p in ipairs(Parts.installed(function(t) return t or {} end).installed) do if p.name:lower():find(name:lower(), 1, true) then return p.part, p end end
end
local function installed(id) for _, e in pairs(set:GetInstalledEquipment()) do if e:GetPrototype() == Equipment.Get(id) then return e end end end
local function name(id) return Equipment.Get(id):GetName() end

local LASER1, LASER2, DRIVE1, DRIVE2 = 'laser.pulsecannon_1mw', 'laser.pulsecannon_2mw', 'hyperspace.hyperdrive_1', 'hyperspace.hyperdrive_2'

-- What the AI sees
begin('risky', 0)
local text = order('station', { show = 'installed' })
has('the list has the laser', text, name(LASER1))
has('the list has the empty shield places', text, 'empty_places')
local _, laser = handle(name(LASER1))
check('the laser brings four fifths', laser.sells_for == math.floor(Equipment.Get(LASER1).price * 0.8 + 0.5), laser.sells_for)
has('the thruster cannot be sold', select(2, handle(name 'thruster.default_s1')).cannot_be_sold, 'swapped')
text = order('station', { show = 'equipment', part = laser.part })
has('the shop has something for its place', text, name(LASER2))
has('with the cost after the sale', text, 'cost_of_the_swap')
check('but not a shield', not text:find(name 'shield.basic_s1', 1, true))
P.dock = nil
check('in flight there are no prices', select(2, handle(name(LASER1))).sells_for == nil)

-- The player is asked before a part leaves the ship, whatever may be spent
begin('none', 20000)
text = deal { action = 'sell_equipment', part = handle(name(LASER1)) }
has('a sale is asked', text, 'asked_the_player')
has('with what the ship loses', text, 'no weapon')
check('nothing is sold yet', installed(LASER1) and cash == 100000)
press 'Yes, do it'
check('after Yes it is sold', not installed(LASER1) and math.abs(cash - 100000 - Equipment.Get(LASER1).price * 0.8) < 0.01, cash)
check('and the station has it', stocks[LASER1] == 6)
check('and the screen of the shop is read anew', refreshed == 1, refreshed)

-- A swap after a No, and after a Yes
begin('none', 20000)
text = deal { action = 'swap_equipment', part = handle(name(LASER1)), name = name(LASER2) }
has('a swap is asked', text, 'asked_the_player')
press 'No'
check('after No nothing has changed', installed(LASER1) and not installed(LASER2) and cash == 100000)
deal { action = 'swap_equipment', part = handle(name(LASER1)), name = name(LASER2) }
press 'Yes, do it'
check('after Yes the new one is in the same place', set:GetItemInSlot(set:GetSlotHandle('laser_front_s2')) == installed(LASER2) and not installed(LASER1))
check('at the difference', math.abs(100000 - cash - Equipment.Get(LASER2).price + Equipment.Get(LASER1).price * 0.8) < 0.01, cash)

-- The player changes the ship before the Yes
begin('none', 20000)
deal { action = 'sell_equipment', part = handle(name(LASER1)) }
set:Remove(installed(LASER1)); install(LASER2, 'laser_front_s2')
press 'Yes, do it'
check('an old question sells no other part', installed(LASER2) and cash == 100000, cash)

-- The controls are the player's
begin('full', 0, false)
has('without the permission it is asked, also in full autonomy', deal { action = 'sell_equipment', part = handle(name(LASER1)) }, 'asked_the_player')

-- Full autonomy: nobody is asked, but what is lost must be known first
begin('full', 0)
local part = handle(name(LASER1))
local ok, why = deal { action = 'sell_equipment', part = part }
check('a loss stops it once', not ok and installed(LASER1)); has('and says why', why, 'no weapon')
check('with sure it goes', deal { action = 'sell_equipment', part = part, sure = true } and not installed(LASER1))
check('its handle is gone', not deal { action = 'sell_equipment', part = part, sure = true })
check('a better drive needs no sure', deal { action = 'swap_equipment', part = handle(name(DRIVE1)), name = name(DRIVE2) } and installed(DRIVE2))
check('a purchase still works', deal { action = 'buy_equipment', name = name 'shield.basic_s1' } and installed 'shield.basic_s1')

-- What is refused
begin('full', 0)
_, why = deal { action = 'sell_equipment', part = handle(name 'thruster.default_s1'), sure = true }
has('the thrusters stay', why, 'cannot be without it')
installed 'misc.cabin_s1':AddPassenger({})
_, why = deal { action = 'sell_equipment', part = handle(name 'misc.cabin_s1'), sure = true }
has('a cabin with a passenger stays', why, 'passenger')
_, why = deal { action = 'swap_equipment', part = handle(name(LASER1)), name = name 'shield.basic_s1', sure = true }
has('a shield does not go in the place of a laser', why, 'no equipment named')
_, why = deal { action = 'swap_equipment', part = handle(name(LASER1)), name = name(LASER1), sure = true }
has('the same again is no swap', why, 'same part')
_, why = deal { action = 'sell_equipment' }
has('a part is needed', why, "'part' is needed")
stocks[LASER2] = 0
_, why = deal { action = 'swap_equipment', part = handle(name(LASER1)), name = name(LASER2) }
has('sold out', why, 'sold out')
cash, stocks[LASER2] = 10, 5
_, why = deal { action = 'swap_equipment', part = handle(name(LASER1)), name = name(LASER2) }
has('too little money', why, 'the player has')
check('and the laser is still there', installed(LASER1) and cash == 10)
local more = Equipment.Get(LASER2).volume - installed(LASER1).volume
check('the test has a larger part', more > 0)
cash, P.totalVolume = 100000, P.equipVolume + more - 0.01
_, why = deal { action = 'swap_equipment', part = handle(name(LASER1)), name = name(LASER2) }
has('a full ship refuses a larger part', why, 'no room')
P.totalVolume = P.equipVolume + more
check('the room of the old part counts', deal { action = 'swap_equipment', part = handle(name(LASER1)), name = name(LASER2) } and installed(LASER2))

-- The new part does not go in, in two ways: the old one comes back
for _, how in ipairs { function() return false end, function() error('broken') end } do
	begin('full', 0)
	local before, volume, mass = installed(LASER1), P.equipVolume, P.mass_cap
	local good = set.Install
	set.Install = function(self, e, slot) if e ~= before then return how() end return good(self, e, slot) end
	_, why = deal { action = 'swap_equipment', part = handle(name(LASER1)), name = name(LASER2) }
	set.Install = nil
	has('a failed swap says so', why, 'old one is in its place again')
	check('the old part is back, and all is as before', installed(LASER1) == before and set:GetItemInSlot(set:GetSlotHandle('laser_front_s2')) == before and cash == 100000
		and math.abs(P.equipVolume - volume) < 1e-9 and math.abs(P.mass_cap - mass) < 1e-9 and (stocks[LASER1] or 5) == 5 and (stocks[LASER2] or 5) == 5)
end

-- What the ship and the missions need
local function mission(m) m.GetTypeDescription = function() return 'JOB' end; missions[#missions + 1] = m end
begin('risky', 0)
has('the autopilot', select(2, handle(name 'misc.autopilot')).ship_loses, 'cannot fly')
has('the hyperdrive', select(2, handle(name(DRIVE1))).ship_loses, 'other stars')
check('a free cabin is no loss', select(2, handle(name 'misc.cabin_s1')).ship_loses == nil)
mission { type = 'searchrescue', pickup_crew = 1, pickup_pass = 0 }
has('a rescue needs the cabin', select(2, handle(name 'misc.cabin_s1')).ship_loses, 'free cabins')
missions[1] = nil; mission { type = 'Combat' }
has('a fight needs the weapon', select(2, handle(name(LASER1))).ship_loses, 'JOB needs a weapon')
missions[1] = nil
install('hull.atmospheric_shielding_s1', 'hull_1')
check('shielding is no loss in thin air', select(2, handle(name 'hull.atmospheric_shielding_s1')).ship_loses == nil)
here.parent.surfacePressure = 2
has('it is in thick air', select(2, handle(name 'hull.atmospheric_shielding_s1')).ship_loses, 'crush')

print(string.format('%s  %d of %d checks', failed == 0 and 'PASS' or 'FAIL', tests - failed, tests))
os.exit(failed == 0 and 0 or 1)
