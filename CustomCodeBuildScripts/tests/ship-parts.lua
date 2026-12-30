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
-- For the trade of a whole ship (cs45): the real ships
local function shipDef(id)
	local raw = json(read('data/ships/' .. id .. '.json'))
	local thrust = { FORWARD = 2e7, REVERSE = 1e7, UP = 1e7 }
	stub.ShipDef[id] = { id = id, name = raw.name, tag = 'SHIP', shipClass = raw.ship_class, equipCapacity = raw.capacity, raw = raw, cargo = raw.cargo, basePrice = raw.price, minCrew = raw.min_crew, maxCrew = raw.max_crew,
		hyperdriveClass = raw.hyperdrive_class or 0, hullMass = raw.hull_mass, fuelTankMass = raw.fuel_tank_mass, atmosphericPressureLimit = raw.atmospheric_pressure_limit, effectiveExhaustVelocity = 1e7, linearThrust = thrust }
end
local own, allShips = stub.ShipDef.coronatrix, { 'coronatrix', 'natrix', 'pumpkinseed', 'varada', 'molamola', 'dsminer', 'skipjack', 'malabar', 'xylophis',
	'ac33', 'bluenose', 'bowfin', 'deneb', 'kanara_civ', 'lodos', 'lunarshuttle', 'molaramsayi', 'nerodia', 'sinonatrix', 'storeria', 'vatakara', 'venturestar', 'wave' }
for _, id in ipairs(allShips) do shipDef(id) end
for k, v in pairs(own) do stub.ShipDef.coronatrix[k] = v end
stub.Serializer = setmetatable({}, { __index = function() return function() end end })
stub.Commodities = { hydrogen = { name = 'hydrogen' }, military_fuel = { name = 'military_fuel' }, radioactives = { name = 'radioactives' }, metal_alloys = { name = 'metal_alloys' } }
stub.Economy = { BaseResellPriceModifier = 0.8, TradeFeeSplit = 2 }
stub.Format = { Money = function(x) return string.format('$%.2f', x) end, Date = function() return 'a day' end }
local texts = {}
stub.Lang = { GetResource = function(name)
	if not texts[name] then
		local path, all = 'data/lang/' .. name .. '/en.json', {}
		local f = io.open(path)
		if f then f:close(); for key, text in read(path):gmatch('"([%w_]+)"%s*:%s*{%s*"description"%s*:%s*".-"%s*,%s*"message"%s*:%s*"(.-)"%s*}') do all[key] = text end end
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
local station = { label = 'Cydonia', techLevel = 8, exists = function() return true end, GetSystemBody = function() return here end,
	GetEquipmentStock = function(_, e) return stocks[e.id] or 5 end, AddEquipmentStock = function(_, e, n) stocks[e.id] = (stocks[e.id] or 5) + n end, GetEquipmentPrice = function(_, e) return e.price end }

local P = setmetatable({ shipId = 'coronatrix', cargo_cap = 16, usedCargo = 0, label = 'TEST', fuel = 100 }, { __index = {
	setprop = function(self, k, v) rawset(self, k, v) end, unsetprop = function(self, k) rawset(self, k, nil) end, hasprop = function(self, k) return rawget(self, k) ~= nil end,
	UpdateEquipStats = function() end, IsPlayer = function() return true end, GetFlightState = function(self) return self.dock and 'DOCKED' or 'FLYING' end, GetDockedWith = function(self) return self.dock end,
	EachCrewMember = function() return function() end end, -- nobody, before the tests of cs67
	GetAlertState = function() return nil end, GetCurrentAICommand = function() return nil end, GetHullPercent = function() return 100 end, GetCrewInCabins = function() return 0 end,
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
stub['modules.AIBridge.Practice'] = { active = false, carried = function() end, status = function() end, update = function() end, draw = function() end }
stub['modules.AIBridge.Memory'] = { start = function() end, update = function() end, touch = function() end, read = function() end, stop = function() end }
stub['modules.StoryMissions.Bridge'] = { update = function() end, draw = function() end }
for _, name in ipairs { 'TollTakers.TollTakers', 'PirateTypes.PirateTypes' } do stub['modules.' .. name] = { demand = function() end } end

-- The time line of the crew's work (cs73)
local ticks, heard, dice, crewSave, crewLoad = {}, {}, 0.9, nil, nil
stub.Timer = setmetatable({ CallEvery = function(_, every, run) if every == 60 then ticks[1] = run elseif every == 30 then ticks[2] = run end end }, { __index = anything })
stub.Comms = setmetatable({ Message = function(text) heard[#heard + 1] = text end }, { __index = anything })
stub.Engine.rand.Number = function() return dice end
local register = stub.Serializer.Register
stub.Serializer = setmetatable({ Register = function(self, name, save, load) if name == 'CrewWork' then crewSave, crewLoad = save, load end return register(self, name, save, load) end }, { __index = function() return function() end end })
local real = { utils = 'data/libs/utils.lua', HullConfig = 'data/libs/HullConfig.lua', EquipSet = 'data/libs/EquipSet.lua', EquipType = 'data/libs/EquipType.lua', Equipment = 'data/libs/Equipment.lua',
	['.Types'] = 'data/modules/Equipment/Types.lua', ['modules.AIBridge.Parts'] = 'data/modules/AIBridge/Parts.lua', ['modules.AIBridge.Ships'] = 'data/modules/AIBridge/Ships.lua', Passengers = 'data/libs/Passengers.lua',
	CargoManager = 'data/libs/CargoManager.lua', SpareParts = 'data/libs/SpareParts.lua', ShipTrade = 'data/libs/ShipTrade.lua', ['modules.AIBridge.Crew'] = 'data/modules/AIBridge/Crew.lua', PartHealth = 'data/libs/PartHealth.lua', ['modules.CrewWork.PartMend'] = 'data/modules/CrewWork/PartMend.lua', ['modules.CrewWork.PartDamage'] = 'data/modules/CrewWork/PartDamage.lua', ['modules.CrewWork.Rules'] = 'data/modules/CrewWork/Rules.lua', ['modules.CrewWork.CrewWork'] = 'data/modules/CrewWork/CrewWork.lua',
	['modules.CrewWork.HullRepair'] = 'data/modules/CrewWork/HullRepair.lua', ['modules.CrewWork.PartFit'] = 'data/modules/CrewWork/PartFit.lua', ['pigui.libs.keep-parts'] = 'data/pigui/libs/keep-parts.lua' }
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
	CargoManager = nil }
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
	P.usedCargo = nil
	set, components.CargoManager = EquipSet.New(P), require 'CargoManager'.New(P)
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

-- ---------------------------------------------------------------------------------------------------------------------
-- cs45: a trade of the whole ship

local old = stub.ShipDef.coronatrix
for id, def in pairs(stub.ShipDef) do
	local drive
	for _, slot in pairs(def.raw.equipment_slots) do if slot.default and slot.default:find '^hyperspace' then drive = true end end
	check(id .. ': a ship with a drive is sold with it. If not, Ships.lua needs the second pass of the ship market', drive or def.hyperdriveClass == 0)
end

local sales, crew, skin
station.GetShipsOnSale = function() return sales end
station.ReplaceShipOnSale = function(_, was, new) for n, s in ipairs(sales) do if s == was then sales[n] = new; return end end; table.insert(sales, new) end
P.GetSkin = function() return skin end
P.SetSkin = function(_, s) skin = s end
P.SetLabel = function(_, s) P.label = s end
P.SetFuelPercent = function(_, x) P.fuel = x end
P.CrewNumber = function() return crew end
P.model = { pattern = 7, SetPattern = function(self, n) self.pattern = n end }
P.GetInstalledHyperdrive = function() return set:GetInstalledOfType('hyperdrive')[1] end
P.SetShipType = function(_, id)
	P.shipId = id
	set:OnShipTypeChanged()
	P.cargo_cap, P.hullPercent = stub.ShipDef[id].cargo, 100
end
local oldPrice = old.basePrice

local function market(asks, limit, allowed)
	P.shipId, P.label, P.hullPercent, P.fuel, crew, skin = 'coronatrix', 'MINE', 100, 50, 1, 'my skin'
	P.model.pattern = 7
	begin(asks, limit, allowed)
	here.parent.gravity = 3.7
	refreshed, sales = 0, {}
	stub['pigui.views.station-view'].tabs[1].id = 'shipMarketView'
	for n, id in ipairs(allShips) do sales[n] = { def = stub.ShipDef[id], skin = 'skin ' .. id, label = 'NEW-' .. id, pattern = n } end
	order('station', { show = 'ships' })
	cash = 1000000
end
local Ships = require 'modules.AIBridge.Ships'
local function listed(id, one)
	for _, s in ipairs(Ships.onSale(station, {}, function(t) return t or {} end).ships) do
		if s.type == stub.ShipDef[id].name then return one and Ships.onSale(station, { ship = s.ship }, function(t) return t or {} end).ships[1] or s end
	end
end
-- The same sums as in 04-shipMarket.lua
local function newPrice(id)
	local sum = stub.ShipDef[id].basePrice
	for _, slot in pairs(require 'HullConfig'.GetHullConfig(id).slots) do
		local e = slot.default and Equipment.Get(slot.default):Instance()
		if e then
			if e.SpecializeForShip then e:SpecializeForShip(require 'HullConfig'.GetHullConfig(id)) end
			if slot.count then e:SetCount(slot.count) end
			sum = sum + e.price
		end
	end
	return sum
end
local function oldValue()
	local sum = oldPrice * 0.65 * P.hullPercent / 100
	for _, e in pairs(set:GetInstalledEquipment()) do sum = sum + e.price * 0.8 end
	return math.ceil(sum)
end

-- What the AI sees
market('risky', 0)
text = order('station', { show = 'ships' })
has('the list has a ship', text, 'Natrix')
has('and what ours brings', text, 'trade_in')
local natrix = listed('natrix', true)
check('at the right price', natrix.price == math.floor(newPrice 'natrix' + 0.5), natrix.price)
check('and the right cost', natrix.cost_after_trade_in == math.floor(newPrice 'natrix' - oldValue() + 0.5), natrix.cost_after_trade_in)
check('and its hold', natrix.cargo_t == 124)
has('it says that a crew is missing', natrix.before_you_buy, 'hires 1')
has('and the autopilot', natrix.before_you_buy, 'no autopilot')
has('and the weapon', natrix.before_you_buy, 'without: weapon')
check('it has the parts it comes with', #natrix.comes_with >= 2)
check('a name narrows the list', #Ships.onSale(station, { name = 'pumpk' }, function(t) return t or {} end).ships == 1)

-- No, and Yes
market('none', 5000000)
text = deal { action = 'trade_ship', ship = listed('molamola').ship }
has('a trade is always asked', text, 'asked_the_player')
has('with the name of our ship', text, 'MINE')
has('and what is missing', text, 'CAREFUL')
press 'No'
check('after No nothing has changed', P.shipId == 'coronatrix' and P.label == 'MINE' and cash == 1000000 and installed(LASER1) and #sales == #allShips)
local cost = newPrice 'molamola' - oldValue()
P.usedCargo = 10
deal { action = 'trade_ship', ship = listed('molamola').ship }
press 'Yes, do it'
check('after Yes it is the new ship', P.shipId == 'molamola' and P.label == 'NEW-molamola' and skin == 'skin molamola' and P.model.pattern == 5, P.shipId)
check('at the difference', math.abs(1000000 - cash - cost) < 0.01, cash)
check('the old parts are gone', not installed(LASER1) and not installed 'misc.autopilot')
check('the new ones are in it', installed 'thruster.default_s2' and installed(DRIVE2))
check('the tank is full, and the cargo is still there', P.fuel == 100 and P.usedCargo == 10)
local mine
for _, s in ipairs(sales) do if s.label == 'MINE' then mine = s end end
check('our old ship is on sale now', mine and mine.def.id == 'coronatrix' and mine.skin == 'my skin' and mine.pattern == 7 and #sales == #allShips)
check('and the screen of the market is read anew', refreshed == 1, refreshed)

-- A cheaper ship brings money. Damage makes ours cheaper
market('full', 0)
cost = newPrice 'varada' - oldValue()
check('the test has a cheaper ship', cost < 0)
local ship1 = listed('varada').ship
ok, why = deal { action = 'trade_ship', ship = ship1 }
check('in full autonomy it is refused once', not ok and P.shipId == 'coronatrix'); has('with the reasons', why, 'sure: true')
check('with sure it goes', deal { action = 'trade_ship', ship = ship1, sure = true } and P.shipId == 'varada')
check('and brings money', math.abs(cash - 1000000 + cost) < 0.01 and cash > 1000000, cash)
check('an old handle buys nothing', not deal { action = 'trade_ship', ship = ship1, sure = true } and P.shipId == 'varada')
market('risky', 0)
local whole = listed('varada').cost_after_trade_in
P.hullPercent = 50
check('a damaged hull brings less', math.abs(listed('varada').cost_after_trade_in - whole - oldPrice * 0.65 / 2) <= 1)

-- What is refused
local function refused(what, id, part)
	local before, had = P.shipId, cash
	local _, no = deal { action = 'trade_ship', ship = listed(id).ship, sure = true }
	has(what, no, part)
	check(what .. ', and nothing has changed', P.shipId == before and cash == had and installed(LASER1) ~= nil)
end
market('full', 0)
P.usedCargo = 5
refused('too much cargo', 'pumpkinseed', '5 t of cargo')
check('the list says so too', listed('pumpkinseed').cannot_be_bought ~= nil and listed('natrix').cannot_be_bought == nil)
P.usedCargo, crew = 0, 2
refused('too much crew', 'varada', 'crew of 1')
crew, P.cabin_occupied_cap = 1, 1
refused('passengers', 'natrix', 'passengers')
P.cabin_occupied_cap, cash = nil, 100
refused('too little money', 'natrix', 'the player has')
_, why = deal { action = 'trade_ship' }
has('a ship is needed', why, "'ship' is needed")
_, why = deal { action = 'trade_ship', ship = 'sale:9999' }
has('an unknown ship', why, 'no ship')

-- Between the question and the Yes
market('none', 0)
deal { action = 'trade_ship', ship = listed('molamola').ship }
P.shipId, P.label = 'natrix', 'BOUGHT BY HAND'
press 'Yes, do it'
check('the Yes was not for another ship of the player', P.shipId == 'natrix' and cash == 1000000, P.shipId)
market('none', 0)
deal { action = 'trade_ship', ship = listed('molamola').ship }
P.usedCargo = 100
press 'Yes, do it'
check('new cargo that has no room stops it', P.shipId == 'coronatrix' and cash == 1000000)
market('none', 0)
deal { action = 'trade_ship', ship = listed('molamola').ship }
table.remove(sales, 5)
press 'Yes, do it'
check('a ship that is sold in the meantime stops it', P.shipId == 'coronatrix' and cash == 1000000)

-- The place and the missions
market('risky', 0)
check('no danger in thin air', not listed('molamola', true).before_you_buy:find 'DANGER')
here.parent.surfacePressure = 500
has('thick air', listed('molamola', true).before_you_buy, 'would crush')
here.parent.surfacePressure, here.parent.gravity = 0.01, 5000
has('strong gravity', listed('molamola', true).before_you_buy, 'too weak to rise')
here.parent.gravity = 3.7
has('no hyperdrive', listed('varada', true).before_you_buy, 'no hyperdrive')
mission { type = 'Combat' }
has('a fight', listed('molamola', true).before_you_buy, 'JOB needs a weapon')
missions[1] = nil; mission { type = 'CargoRun', pickup = true, amount = 20 }
has('a cargo to pick up', listed('varada', true).before_you_buy, 'more cargo space')
check('and a ship with room for it', not listed('natrix', true).before_you_buy:find 'more cargo space')
missions[1] = nil; mission { type = 'Taxi' }
check('other missions need nothing', not listed('natrix', true).before_you_buy:find 'JOB')

-- ---------------------------------------------------------------------------------------------------------------------
-- cs65: spare parts in the hold

local CargoManager, SpareParts, EquipmentAll = require 'CargoManager', require 'SpareParts', Equipment.new
local function hold() return components.CargoManager end
local function spare(id) for _, e in ipairs(hold():GetParts()) do if e:GetPrototype() == Equipment.Get(id) then return e end end end
local function spareHandle(id)
	for _, p in ipairs(Parts.installed(function(t) return t or {} end).spares_in_the_hold) do if p.name == name(id) then return p.part, p end end
end
local function near(a, b) return math.abs(a - b) < 1e-6 end

for id, part in pairs(EquipmentAll) do
	check(id .. ': a spare has a size, so that it cannot be carried for nothing', SpareParts.never(part) or CargoManager.SpaceOfPart(part) > 0)
end

-- The space: the larger of volume and mass, and the sum is rounded up once
begin('full', 0)
local mass = P.mass_cap
local function add(id) return hold():AddPart(Equipment.Get(id):Instance()) end
check('two small ones', add 'misc.autopilot' and add 'misc.trade_computer' and hold():GetPartsSpace() == 1 and P.usedCargo == 1, P.usedCargo)
check('with their true mass', near(P.mass_cap - mass, 0.4), P.mass_cap - mass)
check('goods beside them', hold():AddCommodity({ name = 'ore' }, 5) and P.usedCargo == 6 and hold():GetFreeSpace() == 10)
check('a drive of class 3 has no room', not add 'hyperspace.hyperdrive_3' and P.usedCargo == 6 and #hold():GetParts() == 2)
check('one of class 2 has', add 'hyperspace.hyperdrive_2' and P.usedCargo == 12)
check('the goods know nothing of the parts', (function() local n = 0; for _ in hold():Commodities() do n = n + 1 end; return n end)() == 1)
while hold():GetParts()[1] do hold():RemovePart(hold():GetParts()[1]) end
hold():RemoveCommodity({ name = 'ore' }, 5)
check('and all is as before', P.usedCargo == 0 and near(P.mass_cap, mass) and hold():GetPartsSpace() == 0)

-- A saved game, and one from before the spares
add 'misc.autopilot'
local kept = hold():Serialize()
check('a saved game has the spares', kept.parts and #kept.parts == 1)
kept.parts = nil
check('an old one loads without', #CargoManager.Unserialize(kept):GetParts() == 0 and kept:AddPart(Equipment.Get 'misc.autopilot':Instance()))

-- The first officer buys one, takes one out, and sells it
begin('full', 0)
check('a radar goes into the hold', deal { action = 'buy_spare', name = name 'sensor.radar' } and spare 'sensor.radar' and not installed 'sensor.radar')
check('for its price', near(cash, 100000 - Equipment.Get 'sensor.radar'.price) and stocks['sensor.radar'] == 4, cash)
check('the list shows it', select(2, spareHandle 'sensor.radar').hold == 1)
check('and it is not installed', not handle(name 'sensor.radar'))
part = handle(name(LASER1))
ok, why = deal { action = 'store_equipment', part = part }
check('a loss stops it once', not ok and installed(LASER1)); has('and says why', why, 'no weapon')
local laser1, ship_mass = installed(LASER1), P.mass_cap
check('with sure it goes', deal { action = 'store_equipment', part = part, sure = true } and not installed(LASER1) and spare(LASER1) == laser1)
check('the ship weighs the same', near(P.mass_cap, ship_mass))
check('nobody can sell it as an installed part', not deal { action = 'sell_equipment', part = part, sure = true } and spare(LASER1))
local had = cash
check('it sells for four fifths', deal { action = 'sell_spare', part = spareHandle(LASER1) } and near(cash - had, laser1.price * 0.8) and not spare(LASER1), cash - had)
check('only once', not deal { action = 'sell_spare', part = part })
check('one that does not fit the ship can be bought', deal { action = 'buy_spare', name = name 'laser.miningcannon_5mw' } ~= false)
_, why = deal { action = 'buy_spare', name = name 'hyperspace.hyperdrive_4', size = 4 }
has('a drive of class 4 is too large', why, 'no room')
_, why = deal { action = 'store_equipment', part = handle(name 'thruster.default_s1'), sure = true }
has('thrusters stay', why, 'cannot be without it')
_, why = deal { action = 'store_equipment', part = handle(name 'misc.cabin_s1'), sure = true }
has('a cabin is too bulky', why, 'bulky')
_, why = deal { action = 'buy_spare' }
has('a name is needed', why, "'name' is needed")
_, why = deal { action = 'sell_spare' }
has('a part is needed for a sale', why, "'part' is needed")
stocks['sensor.radar'] = 0
_, why = deal { action = 'buy_spare', name = name 'sensor.radar' }
has('sold out', why, 'sold out')
cash, stocks['sensor.radar'] = 10, 5
_, why = deal { action = 'buy_spare', name = name 'sensor.radar' }
has('too little money', why, 'the player has')

-- The player is asked
begin('none', 20000)
has('before a part goes into the hold', deal { action = 'store_equipment', part = handle(name(LASER1)) }, 'asked_the_player')
check('and nothing happens yet', installed(LASER1) and #hold():GetParts() == 0)
press 'Yes, do it'
check('after Yes it does', spare(LASER1) and not installed(LASER1))
hold():AddCommodity({ name = 'ore' }, 14)
has('the hold is full', select(2, deal { action = 'buy_spare', name = name 'sensor.radar' }), 'no room')

-- A drive keeps its fuel, and its weight counts
begin('full', 0)
local drive = installed(DRIVE1)
drive:SetFuel(P, drive:GetMaxFuel())
local fuel, heavy = drive.storedFuel, P.mass_cap
check('the drive goes into the hold', deal { action = 'store_equipment', part = handle(name(DRIVE1)), sure = true } and spare(DRIVE1) == drive)
check('with its fuel', fuel > 0 and drive.storedFuel == fuel and near(P.mass_cap, heavy))

-- They move to the new ship like cargo
market('full', 0)
add 'sensor.radar'
check('a trade of the ship keeps the spares', deal { action = 'trade_ship', ship = listed('natrix').ship, sure = true } and P.shipId == 'natrix' and spare 'sensor.radar')

-- The shop on the screen: its real scripts, with the messages that a click sends. Nothing is drawn
stub['PiGui.Modules.ModelSpinner'] = function() return anything end
for name, path in pairs { ['pigui.libs.module'] = 'module', ['pigui.libs.item-card'] = 'item-card', ['pigui.libs.equip-card'] = 'equip-card', ['pigui.libs.equipment-outfitter'] = 'equipment-outfitter' } do
	real[name] = 'data/pigui/libs/' .. path .. '.lua'
end
local theme, fonts = stub.pigui.theme, stub.pigui.fonts
stub.pigui.theme, stub.pigui.fonts = anything, anything
dofile 'data/modules/Equipment/Stats.lua'
local widget = dofile('data/pigui/libs/ship-equipment.lua').New('test')
stub.pigui.theme, stub.pigui.fonts = theme, fonts
local function click(on, ...) on:message(...); widget:update(); widget.market:update() end
local function offered(id) for _, data in ipairs(widget.market.equipmentList) do if data.equip:GetPrototype() == Equipment.Get(id) then return data end end end

P.shipId = 'coronatrix'
begin('full', 0)
widget.ship, widget.station = P, station
widget:refresh()
check('the screen has no spares yet', #widget.spares.items == 0)
click(widget, 'onSelectSpare', nil)
check('the shop for the hold has parts of all kinds', offered 'sensor.radar' and offered(DRIVE2) and offered 'laser.miningcannon_17mw' and offered 'misc.trade_computer')
check('but no cabins, racks and thrusters', not offered 'misc.cabin_s1' and not offered 'misc.cargo_hold_s1' and not offered 'thruster.default_s1')
check('one that is too large cannot be bought', not offered 'hyperspace.hyperdrive_4'.available and offered 'hyperspace.hyperdrive_4'.noHold == 'NO_ROOM' and offered 'sensor.radar'.available)
click(widget.market, 'onBuyIntoHold', offered 'sensor.radar'.equip)
check('a click buys a radar into the hold', spare 'sensor.radar' and #widget.spares.items == 1 and near(cash, 100000 - Equipment.Get 'sensor.radar'.price) and P.usedCargo == 1, cash)
check('and the shop for the hold stays open', widget.selectionActive and offered 'sensor.radar')
click(widget.market, 'onBuyIntoHold', offered 'sensor.radar'.equip)
check('a second one is another part', #hold():GetParts() == 2 and hold():GetParts()[1] ~= hold():GetParts()[2])
click(widget, 'onSelectSpare', spare 'sensor.radar')
check('a spare can be sold', widget.market.replaceEquip == spare 'sensor.radar' and widget.market.canSellEquip and #widget.market.equipmentList == 0)
click(widget.market, 'onSellItem', spare 'sensor.radar')
check('a click sells one', #hold():GetParts() == 1 and near(cash, 100000 - 1.2 * Equipment.Get 'sensor.radar'.price) and not widget.selectionActive, cash)

local place = set:GetSlotHandle 'laser_front_s2'
laser1 = installed(LASER1)
click(widget, 'onSelectSlot', { equip = laser1, slot = place })
check('a place of the ship shows its own shop again', widget.market.holdMode == nil and offered(LASER2) and not offered 'sensor.radar')
click(widget.market, 'onTakeOut', laser1)
check('a click takes the laser out into the hold', spare(LASER1) == laser1 and not set:GetItemInSlot(place) and #widget.spares.items == 2 and widget.market.replaceEquip == nil)
click(widget.market, 'onBuyItem', offered(LASER2).equip)
check('and the normal shop still fills the place', set:GetItemInSlot(place) == installed(LASER2))
had = cash
click(widget.market, 'onBuyIntoHold', offered(LASER1).equip)
check('from there a part can go into the hold too', #hold():GetParts() == 3 and near(had - cash, Equipment.Get(LASER1).price) and installed(LASER2))
click(widget.market, 'onSellItem', installed(LASER2))
check('and the normal sale still works', not installed(LASER2) and #hold():GetParts() == 3)

-- ---------------------------------------------------------------------------------------------------------------------
-- cs66: from the hold into the ship

local function money() return cash end
-- The first officer: a swap keeps both parts
begin('full', 0)
station.techLevel = 8
hold():AddPart(Equipment.Get(LASER2):Instance())
local l1, l2, m0, v0 = installed(LASER1), spare(LASER2), P.mass_cap, P.equipVolume
text = deal { action = 'fit_spare', part = spareHandle(LASER2), instead_of = handle(name(LASER1)) }
check('a swap from the hold', text and installed(LASER2) == l2 and spare(LASER1) == l1)
has('the yard does it, and not the AI', text, 'The yard fits'); has('and the AI hears that it has to say so', text, 'I asked the yard')
P.dock = nil
check('in flight no order of the AI moves a part', not deal { action = 'fit_spare', part = spareHandle(LASER1), instead_of = handle(name(LASER2)), sure = true }
	and not deal { action = 'store_equipment', part = handle(name(LASER2)), sure = true } and installed(LASER2) == l2 and spare(LASER1) == l1)
P.dock = station
check('the same place', set:GetItemInSlot(set:GetSlotHandle 'laser_front_s2') == l2)
check('for a tenth of the price', near(money(), 100000 - 0.1 * l2.price), money())
check('and the ship weighs the same', near(P.mass_cap, m0) and near(P.equipVolume - v0, l2.volume - l1.volume))
check('nothing is there twice', #hold():GetParts() == 1 and P.usedCargo == hold():GetPartsSpace())
check('and back again', deal { action = 'fit_spare', part = spareHandle(LASER1), instead_of = handle(name(LASER2)), sure = true } and installed(LASER1) == l1 and spare(LASER2) == l2)
_, why = deal { action = 'fit_spare', part = spareHandle(LASER2), instead_of = handle(name(DRIVE1)), sure = true }
has('a laser does not go in the place of a drive', why, 'no free place')

-- Out, and in again: a drive with its fuel, and a part without a place of its own
begin('full', 0)
drive = installed(DRIVE1); drive:SetFuel(P, drive:GetMaxFuel()); fuel = drive.storedFuel
deal { action = 'store_equipment', part = handle(name(DRIVE1)), sure = true }
check('the drive comes back with its fuel', deal { action = 'fit_spare', part = spareHandle(DRIVE1) } and installed(DRIVE1) == drive and drive.storedFuel == fuel)
local loose = 'misc.laser_cooling_booster'
check('the test has a part without a place', Equipment.Get(loose) and not Equipment.Get(loose).slot)
hold():AddPart(Equipment.Get(loose):Instance())
check('it goes in too', deal { action = 'fit_spare', part = spareHandle(loose) } and installed(loose) and #hold():GetParts() == 0)

-- What is refused, with nothing changed
begin('full', 0)
add(DRIVE2)
station.techLevel = 0
_, why = deal { action = 'fit_spare', part = spareHandle(DRIVE2), instead_of = handle(name(DRIVE1)) }
has('a yard without the level', why, 'tech level 0'); has('says which it needs', why, 'needs 1')
station.techLevel = 8
hold():AddCommodity({ name = 'ore' }, 10)
check('the hold is full, and the swap still goes, because the new part makes room', P.usedCargo == 16 and deal { action = 'fit_spare', part = spareHandle(DRIVE2), instead_of = handle(name(DRIVE1)) } and P.usedCargo == 13, P.usedCargo)
hold():AddCommodity({ name = 'ore' }, 3)
_, why = deal { action = 'fit_spare', part = spareHandle(DRIVE1), instead_of = handle(name(DRIVE2)), sure = true }
has('a larger old one has no room', why, 'no room for the part in its place')
check('and nothing has changed', installed(DRIVE2) and spare(DRIVE1) and P.usedCargo == 16)
hold():RemoveCommodity({ name = 'ore' }, 13)
cash = 1
_, why = deal { action = 'fit_spare', part = spareHandle(DRIVE1), instead_of = handle(name(DRIVE2)), sure = true }
has('too little money', why, 'not enough money')
cash = 100000
_, why = deal { action = 'fit_spare' }
has('a part is needed', why, "'part' is needed")

-- It breaks half way: all is as before
for _, how in ipairs { function() return false end, function() error('broken') end } do
	begin('full', 0)
	add(LASER2)
	local before, new, mass0, used = installed(LASER1), spare(LASER2), P.mass_cap, P.usedCargo
	local good = set.Install
	set.Install = function(self, e, slot) if e == new then return how() end return good(self, e, slot) end
	_, why = deal { action = 'fit_spare', part = spareHandle(LASER2), instead_of = handle(name(LASER1)), sure = true }
	set.Install = nil
	has('a failed fitting says so', why, 'All is as before')
	check('and it is true', installed(LASER1) == before and spare(LASER2) == new and #hold():GetParts() == 1 and near(P.mass_cap, mass0) and P.usedCargo == used and cash == 100000)
end

-- A cargo scoop is made for its ship. Moving it brings no money, and it is not made twice
local scoop
for id, e in pairs(Equipment.new) do if e.SpecializeForShip then scoop = id end end
market('full', 0)
check('a scoop for the small ship', deal { action = 'buy_spare', name = name(scoop) })
local small = spare(scoop).price
deal { action = 'trade_ship', ship = listed('natrix').ship, sure = true }
local big = Equipment.Get(scoop):Instance(); big:SpecializeForShip(set.config)
had = cash
check('goes into the large ship', big.price > small and deal { action = 'fit_spare', part = spareHandle(scoop) } and near(installed(scoop).price, big.price) and near(installed(scoop).mass, big.mass))
check('and the player pays the difference and the fee', near(had - cash, big.price - small + 0.1 * big.price), had - cash)
deal { action = 'store_equipment', part = handle(name(scoop)), sure = true }
deal { action = 'fit_spare', part = spareHandle(scoop) }
check('out and in again it is the same', near(installed(scoop).price, big.price) and near(installed(scoop).mass, big.mass) and near(installed(scoop).volume, big.volume))

-- On the screen
P.shipId = 'coronatrix'
begin('full', 0)
widget.ship, widget.station = P, station
widget:refresh()
add(LASER2); add 'misc.autopilot'
place, l1, l2 = set:GetSlotHandle 'laser_front_s2', installed(LASER1), spare(LASER2)
click(widget, 'onSelectSlot', { equip = l1, slot = place })
local first = widget.market.equipmentList[1]
check('what lies in the hold comes first', first.equip == l2 and first.plan and first.available and first.plan.old == l1)
check('and the shop has it too', #widget.market.equipmentList > 3 and not widget.market.equipmentList[2].plan)
click(widget.market, 'onFitSpare', first)
check('a click swaps them', installed(LASER2) == l2 and spare(LASER1) == l1 and near(cash, 100000 - 0.1 * l2.price) and widget.selectedEquip == l2 and widget.market.replaceEquip == l2)
click(widget.market, 'onFitSpare', first)
check('an old click does nothing', installed(LASER2) == l2 and spare(LASER1) == l1 and near(cash, 100000 - 0.1 * l2.price))
for _, sort in ipairs(widget.market.SortKeys) do for _, way in ipairs { 1, -1 } do
	widget.market:onSetSort(sort.id, way)
	check('in every order the hold is first: ' .. sort.id, widget.market.equipmentList[1].plan)
end end

-- ---------------------------------------------------------------------------------------------------------------------
-- cs64: keep parts when the ship is traded in

local ShipTrade, HullConfig = require 'ShipTrade', require 'HullConfig'
local function part(id) local h = handle(name(id)); return h end
local function ours(id, to) for _, p in ipairs(listed(to, true).our_parts) do if p.name == name(id) then return p end end end

-- The first officer. The autopilot goes into the new ship, the laser too if there is a place
market('none', 0)
local pilot, laserOld = installed 'misc.autopilot', installed(LASER1)
local plain = newPrice 'molamola' - oldValue()
local row = ours('misc.autopilot', 'molamola')
check('the list says where a part goes', row.goes_into_the == 'ship' and row.costs == math.floor(0.9 * pilot.price + 0.5), row.costs)
has('a cabin stays', ours('misc.cabin_s1', 'molamola').not_into_the_ship_because, 'bulky')
text = deal { action = 'trade_ship', ship = listed('molamola').ship, keep = part 'misc.autopilot' .. ' ' .. part(LASER1) }
has('the question names the parts', text, 'The yard moves into the new ship')
check('and does not miss the autopilot any more', not text:find('no autopilot', 1, true))
press 'No'
check('after No all is as before', installed 'misc.autopilot' == pilot and installed(LASER1) == laserOld and cash == 1000000 and P.shipId == 'coronatrix')
deal { action = 'trade_ship', ship = listed('molamola').ship, keep = part 'misc.autopilot' .. ' ' .. part(LASER1) }
press 'Yes, do it'
check('after Yes the same parts are in the new ship', P.shipId == 'molamola' and installed 'misc.autopilot' == pilot and installed(LASER1) == laserOld)
check('at the fee and the lower trade-in', 1000000 - cash == plain + math.ceil(0.9 * (pilot.price + laserOld.price) - 1e-6), 1000000 - cash)
check('and the factory parts too', installed 'thruster.default_s2' and installed(DRIVE2))

-- A part that does not fit goes into the hold
market('full', 0)
set:Remove(installed(LASER1)); local two = install(LASER2, 'laser_front_s2')
row = ours(LASER2, 'molamola')
check('a laser of size 2 goes into the hold of a Mola Mola', row.goes_into_the == 'hold' and row.costs == math.floor(0.8 * two.price + 0.5) and row.not_into_the_ship_because, row.goes_into_the)
plain = newPrice 'molamola' - oldValue()
text = deal { action = 'trade_ship', ship = listed('molamola').ship, keep = part(LASER2), sure = true }
has('and the AI hears it', text, 'puts into the hold')
check('it is there', spare(LASER2) == two and 1000000 - cash == plain + math.ceil(0.8 * two.price - 1e-6) and P.usedCargo == hold():GetPartsSpace())

-- All that fits, and what is refused
market('full', 0)
plain = newPrice 'molamola' - oldValue()
deal { action = 'trade_ship', ship = listed('molamola').ship, keep = 'all_that_fits', sure = true }
check('all that fits', P.shipId == 'molamola' and installed 'misc.autopilot' and installed(LASER1) and #hold():GetParts() == 0)
check('the better drive of the factory stays', installed(DRIVE2) and not installed(DRIVE1))
local function nothing(what, keep, why)
	local _, no = deal { action = 'trade_ship', ship = listed('molamola').ship, keep = keep, sure = true }
	has(what, no, why)
	check(what .. ': nothing has changed', P.shipId == 'coronatrix' and cash == 1000000 and installed 'misc.autopilot' and #hold():GetParts() == 0)
end
market('full', 0)
nothing('a cabin', part 'misc.cabin_s1', 'bulky')
nothing('the thrusters', part 'thruster.default_s1', 'belong to the hull')
nothing('a wrong handle', 'part:9999', "no part 'part:9999'")
station.techLevel = 0
row = ours('misc.autopilot', 'molamola')
check('a yard without the level puts it into the hold', row.goes_into_the == 'hold' and row.not_into_the_ship_because:find 'needs', row.goes_into_the)
station.techLevel = 8

-- The ship changes between the question and the Yes
market('none', 0)
deal { action = 'trade_ship', ship = listed('molamola').ship, keep = part 'misc.autopilot' }
set:Remove(installed 'misc.autopilot')
press 'Yes, do it'
check('a part that is gone stops the trade', P.shipId == 'coronatrix' and cash == 1000000)
market('none', 0)
deal { action = 'trade_ship', ship = listed('molamola').ship, keep = part 'misc.autopilot' }
station.techLevel = 0
press 'Yes, do it'
check('another place for a part stops it too', P.shipId == 'coronatrix' and cash == 1000000 and installed 'misc.autopilot')
station.techLevel = 8

-- Between all ships: what is kept is there once, and money is never made. 'worth' is what all of it brings when it is sold
local function worth()
	local sum = 0
	for _, e in pairs(set:GetInstalledEquipment()) do sum = sum + 0.8 * e.price end
	for _, e in ipairs(hold():GetParts()) do sum = sum + 0.8 * e.price end
	return sum
end
local traded = 0
for _, to in ipairs(allShips) do for _, all in ipairs { true, false } do
	market('full', 0); cash = 10000000
	install('sensor.radar', set:GetFreeSlotForEquip(Equipment.Get 'sensor.radar').id)
	local new = Equipment.Get(scoop):Instance(); new:SpecializeForShip(set.config); set:Install(new)
	local drive = installed(DRIVE1); drive.storedFuel = 1
	local factory, bare = {}, 0
	for _, slot in pairs(HullConfig.GetHullConfig(to).slots) do
		local e = slot.default and Equipment.Get(slot.default):Instance()
		if e then
			if e.SpecializeForShip then e:SpecializeForShip(HullConfig.GetHullConfig(to)) end
			if slot.count then e:SetCount(slot.count) end
			factory[#factory + 1] = { place = slot.id, part = e }; bare = bare + 0.8 * e.price
		end
	end
	local before, handles, keep = worth(), {}, {}
	for _, p in ipairs(ShipTrade.parts(P)) do
		if ShipTrade.plan(P, station, stub.ShipDef[to], factory, { p }).items[1].to then keep[#keep + 1] = p; handles[#handles + 1] = handle(p:GetName()) end
	end
	plain = newPrice(to) - oldValue()
	local ok, no = deal { action = 'trade_ship', ship = listed(to).ship, keep = all and 'all_that_fits' or table.concat(handles, ' '), sure = true }
	if ok then
		traded = traded + 1
		check(to .. ': money is not made', worth() - (10000000 - cash - plain) <= bare + 1e-6, worth() - (10000000 - cash - plain) - bare)
		check(to .. ': the volume and the hold add up', P.equipVolume <= P.totalVolume + 1e-6 and P.usedCargo == hold():GetPartsSpace() and P.usedCargo <= P.cargo_cap)
		local slots = 0
		for _, f in ipairs(factory) do if set:GetItemInSlot(set:GetSlotHandle(f.place)) then slots = slots + 1 end end
		check(to .. ': no factory place is empty', slots == #factory, slots)
		if not all then for _, p in ipairs(keep) do
			local n = 0
			for _, e in pairs(set:GetInstalledEquipment()) do if e == p or p.SpecializeForShip and e:GetPrototype() == p:GetPrototype() then n = n + 1 end end
			for _, e in ipairs(hold():GetParts()) do if e == p then n = n + 1 end end
			check(to .. ': ' .. p:GetName() .. ' is there once', n == 1, n)
		end end
	else
		check(to .. ': refused, and nothing has changed', P.shipId == 'coronatrix' and cash == 10000000 and (tostring(no):find 'cannot be bought' or tostring(no):find 'cannot be kept'), no)
	end
end end
check('most ships can be bought in this test', traded >= 30, traded)

-- A part breaks on the way in: it is in the hold, and the fee comes back
market('full', 0)
pilot, plain = installed 'misc.autopilot', newPrice 'molamola' - oldValue()
local good = set.Install
set.Install = function(self, e, slot) if e == pilot then error('broken') end return good(self, e, slot) end
text = deal { action = 'trade_ship', ship = listed('molamola').ship, keep = part 'misc.autopilot', sure = true }
set.Install = nil
has('a failed move says so', text, 'did not go in, and is in the hold')
check('and costs no fee', spare 'misc.autopilot' == pilot and near(1000000 - cash, plain + math.ceil(0.9 * pilot.price - 1e-6) - 0.1 * pilot.price), cash)

-- The real ship market of the game. Its window is drawn with stand-ins, and the test clicks its buttons and boxes
local view, list, clicked, shownText, popup = nil, nil, nil, {}, { open = function() end }
stub['pigui.libs.table'] = { New = function(_, _, t) list = t; t.popup, t.style = popup, {}; t.render = function(self) for _, i in ipairs(self.items) do self:renderItem(i) end end; return t end }
stub['pigui.views.station-view'].registerView = function(_, v) view = v end
local some = setmetatable({}, {}) -- stands for every size, color and font
getmetatable(some).__index = function() return some end
for _, op in ipairs { '__add', '__sub', '__mul', '__div', '__call' } do getmetatable(some)[op] = function() return some end end
local function show(t) shownText[#shownText + 1] = t end
local function drawIt(_, draw) draw() end
local screenUi = setmetatable({ fonts = some, theme = some, rescaleUI = function(t) return t end, withFont = drawIt, withStyleVars = drawIt, getContentRegion = function() return some end,
	child = function(id, _, draw) if id ~= 'ShipSpecs' then draw() end end, text = show, textColored = function(_, t) show(t) end, collapsingHeader = function(t) show(t); return true end,
	button = function(t) return t ~= nil and t == clicked end,
	checkbox = function(t, on) show((on and '[x] ' or '[ ] ') .. t); if clicked and t:find(clicked, 1, true) == 1 then clicked = nil; return true, not on end return false, on end,
}, { __index = function() return function() return some end end })
local lsp, core = require 'Lang'.GetResource 'module-spareparts', require 'Lang'.GetResource 'ui-core'
local plainUi, plainVector = stub.pigui, Vector2
local function onScreen(run) stub.pigui, Vector2 = screenUi, function() return some end; run(); stub.pigui, Vector2 = plainUi, plainVector end
onScreen(function() dofile 'data/pigui/modules/station-view/04-shipMarket.lua' end)
-- Clicks, and returns the window as it is after that
local function draw(click)
	onScreen(function() clicked = click; view.draw(); clicked, shownText = nil, {}; view.draw() end)
	return table.concat(shownText, '\n')
end
local function pick(id) for _, s in ipairs(sales) do if s.def.id == id then onScreen(function() list:onClickItem(s) end) end end return draw() end
local function open() market('full', 0); cash = 10000000; onScreen(view.refresh); draw() end

open()
pilot, laserOld, plain = installed 'misc.autopilot', installed(LASER1), newPrice 'molamola' - oldValue()
text = pick 'molamola'
has('the page shows the price without a choice', text, string.format('$%.2f', plain))
has('no part is chosen', text, 'Keep parts of your ship: 0')
has('it warns', text, 'The new ship has no: '); has('of the autopilot', text, name 'misc.autopilot')
has('a cabin says why it stays', text, 'sold with the ship (cabins')
draw(core.BUY_SHIP)
check('without a choice the trade is as always', P.shipId == 'molamola' and 10000000 - cash == plain and not installed 'misc.autopilot' and #hold():GetParts() == 0, 10000000 - cash)

open(); pick 'molamola'
pilot, laserOld, plain = installed 'misc.autopilot', installed(LASER1), newPrice 'molamola' - oldValue()
text = draw(name 'misc.autopilot')
has('a click chooses a part', text, '[x] ' .. name 'misc.autopilot'); has('and it is counted', text, 'Keep parts of your ship: 1')
has('and paid', text, string.format('$%.2f', plain + math.ceil(0.9 * pilot.price - 1e-6)))
text = draw(name 'misc.autopilot')
has('another click takes it back', text, 'Keep parts of your ship: 0')
text = draw(lsp.KEEP_ALL)
has('all that fits', text, '[x] ' .. name(LASER1))
draw(core.BUY_SHIP)
check('and the parts are in the new ship', P.shipId == 'molamola' and installed 'misc.autopilot' == pilot and installed(LASER1) == laserOld)
check('at the price on the screen', 10000000 - cash == plain + math.ceil(0.9 * (pilot.price + laserOld.price) - 1e-6), 10000000 - cash)
check('and the drive of the factory is there', installed(DRIVE2) and installed 'thruster.default_s2')

open(); pick 'molamola'; draw(name 'misc.autopilot')
set:Remove(installed 'misc.autopilot')
draw(core.BUY_SHIP)
check('a part that is gone stops the trade on the screen', P.shipId == 'coronatrix' and cash == 10000000)
open(); pick 'natrix'; cash = 1; draw(name 'misc.autopilot'); draw(core.BUY_SHIP)
check('too little money: nothing has changed', P.shipId == 'coronatrix' and cash == 1 and installed 'misc.autopilot')

-- ---------------------------------------------------------------------------------------------------------------------
-- cs67: people on board fit a part, without a yard

local CrewWork, PartFit = require 'modules.CrewWork.CrewWork', require 'modules.CrewWork.PartFit'
local captain = { name = 'Captain', engineering = 15, player = true }
local ana, eve = { name = 'Ana', engineering = 34 }, { name = 'Eve', engineering = 56 }
local people, thrust = {}, 0
P.EachCrewMember = function() local i = 0; return function() i = i + 1; return people[i] end end
P.GetThrusterState = function() return { x = 0, y = 0, z = thrust } end
for _, c in ipairs { captain, ana, eve } do c.GetAge = function() return 30 end end
P.shipId, P.GetCrewInCabins = 'coronatrix', function() return 0 end
local function flight(state, ...)
	people = { ... }
	begin('full', 0)
	CrewWork.guided = function() return false end
	P.GetFlightState = function() return state end
	thrust, dice, heard = 0, 0.9, {}
	if state == 'FLYING' then P.dock = nil end
end
local function pass(hours) for _ = 1, math.floor(hours * 60 + 0.5) do stub.Game.time = stub.Game.time + 60; ticks[1]() end end
local function lastWords() return heard[#heard] end
-- Everything that must stay the same
local function all() return string.format('%.6f %.6f %d %.2f %d', P.mass_cap, P.equipVolume, P.usedCargo, cash, #hold():GetParts()) end
local function radarPlace() for _, slot in pairs(set.slotCache) do if EquipSet.CompatibleWithSlot(Equipment.Get 'sensor.radar', slot) then return slot end end end

flight('FLYING', captain)
add 'sensor.radar'
local radar, start = spare 'sensor.radar', all()
local job = PartFit.plan(radar)
check('the captain can fit a radar in flight', job and near(job.hours, 0.9 * (2 + 4 * radar.mass)) and not job.may_fail, job and job.hours)
CrewWork.start(job)
check('nobody fits it twice', select(2, PartFit.plan(radar)) == lsp.FIT_RUNS)
pass(job.hours - 0.1)
check('nothing changes before it is done', all() == start and #CrewWork.jobs() == 1)
thrust = 1; pass(5)
check('it waits while the engines burn', #CrewWork.jobs() == 1 and all() == start)
thrust = 0; pass(0.2)
check('then the radar is in its place, for no money', installed 'sensor.radar' == radar and #hold():GetParts() == 0 and cash == 100000 and #CrewWork.jobs() == 0)
has('and the game says so', lastWords(), 'is fitted, and it works')

flight('FLYING', captain)
add 'sensor.radar'
CrewWork.start(PartFit.plan(spare 'sensor.radar')); pass(3)
start = all()
CrewWork.stop(CrewWork.jobs()[1]); pass(10)
check('a job that is stopped changes nothing', all() == start and not installed 'sensor.radar')

-- Weight and place
flight('FLYING', eve)
add(LASER1); add(LASER2); add(DRIVE1); add(DRIVE2)
place, l1, l2 = set:GetSlotHandle 'laser_front_s2', installed(LASER1), spare(LASER1)
local function whyNot(p, old) local plan, why = PartFit.plan(p, old); return plan and 'possible' or why end
check('nobody works on the hull in flight', whyNot(l2) == lsp.OUTSIDE_IN_FLIGHT, whyNot(l2))
check('a good engineer fits a class 1 or 2 hyperdrive in flight', whyNot(spare(DRIVE1)) == 'possible' and whyNot(spare(DRIVE2)) == 'possible', whyNot(spare(DRIVE1)))
P.GetFlightState = function() return 'LANDED' end
check('on the ground both are possible', whyNot(l2) == 'possible' and whyNot(spare(DRIVE1)) == 'possible', whyNot(l2))
has('a heavy laser needs a yard', whyNot(spare(LASER2)), 'only a yard'); check('but not a class 2 hyperdrive', whyNot(spare(DRIVE2)) == 'possible', whyNot(spare(DRIVE2)))
hold():RemovePart(spare(LASER2)); hold():RemovePart(spare(DRIVE2))
check('the hold has room for the shielding', add 'hull.atmospheric_shielding_s1')
P.GetFlightState = function() return 'FLYING' end
check('hull shielding is outside too', whyNot(spare 'hull.atmospheric_shielding_s1') == lsp.OUTSIDE_IN_FLIGHT)
P.GetFlightState = function() return 'LANDED' end
job = PartFit.plan(l2)
check('it knows what comes out', job.old == l1)
CrewWork.start(job); pass(job.hours + 0.1)
check('a swap keeps the old part', installed(LASER1) == l2 and spare(LASER1) == l1 and set:GetItemInSlot(place) == l2)

-- A spare hyperdrive in space (Chris)
flight('FLYING', captain, ana)
add(DRIVE2)
local drive, was = spare(DRIVE2), installed(DRIVE1) or installed(DRIVE2)
local crewPlan = PartFit.plan(drive)
check('ana can do it', crewPlan and crewPlan.old == was)
local alone, notAlone = PartFit.plan(drive, nil, { captain })
check('a new captain alone cannot', not alone and notAlone:find('level 4', 1, true), notAlone)
CrewWork.start(crewPlan); pass(crewPlan.hours + 0.1)
check('the spare drive is in, and the old one in the hold', installed(DRIVE2) == drive and #hold():GetParts() == 1 and hold():GetParts()[1] == was)
flight('LANDED', captain)
add(DRIVE1)
CrewWork.start(PartFit.plan(spare(DRIVE1)))
P.GetFlightState = function() return 'FLYING' end
start = all(); pass(30)
has('work of a new captain on the ground waits after the start', CrewWork.waits(CrewWork.jobs()[1]) or 'no wait', 'level 4')
check('and nothing has changed', all() == start)

-- The skill
flight('LANDED', captain)
local light = Equipment.Get(LASER1):Instance()
hold():AddPart(light)
light.tech_level = 7 -- to fit: 4
has('two levels short is refused', whyNot(light), 'level 4')
light.tech_level = 6
job = PartFit.plan(light)
check('one level short takes twice as long, and may fail', job.may_fail and near(job.hours, 20), job.hours)
local worthNew, before = light.price, installed(LASER1)
dice = 0.1
CrewWork.start(job); pass(20.1)
check('bad luck: it works, and is worth half', installed(LASER1) == light and near(light.price, worthNew / 2) and spare(LASER1) == before)
has('and the game says so', lastWords(), 'worth half')

-- The ship changes while they work
flight('FLYING', captain)
add 'sensor.radar'
radar = spare 'sensor.radar'
CrewWork.start(PartFit.plan(radar)); pass(1)
local other = Equipment.Get 'sensor.radar':Instance()
set:Install(other, radarPlace())
start = all(); pass(20)
check('a place that somebody has filled stops the work', all() == start and installed 'sensor.radar' == other and CrewWork.waits(CrewWork.jobs()[1]) == lsp.NO_PLACE)
set:Remove(other); hold():RemovePart(radar)
start = all(); pass(20)
check('so does a part that is gone', all() == start and CrewWork.waits(CrewWork.jobs()[1]) == lsp.NOT_IN_HOLD)

-- A saved game: afterwards the parts are other objects, with the same fields
flight('FLYING', captain)
add 'sensor.radar'
radar = spare 'sensor.radar'
CrewWork.start(PartFit.plan(radar)); pass(3)
local data = crewSave()
for _, j in ipairs(data.jobs) do for k, v in pairs(j.data) do check('a job saves no part: ' .. k, type(v) == 'string' or type(v) == 'number', type(v)) end end
local copy = setmetatable({}, getmetatable(radar))
for k, v in pairs(radar) do rawset(copy, k, v) end
hold():RemovePart(radar); hold():AddPart(copy)
happens 'onGameEnd'; crewLoad(data); happens 'onGameStart'
pass(3.1)
check('the work goes on after loading, with the part of the saved game', installed 'sensor.radar' == copy)

-- A scoop of another ship
flight('LANDED', eve)
local foreign = Equipment.Get(scoop):Instance(); foreign:SpecializeForShip(HullConfig.GetHullConfig 'natrix')
hold():AddPart(foreign)
check('a scoop of another ship needs a yard', whyNot(foreign) == lsp.YARD_MAKES_IT, whyNot(foreign))

-- The first officer asks. The captain is always asked, also in full autonomy; the crew say yes by themselves
local function crewOrder(params) return order('crew', params) end
flight('FLYING', captain)
add 'sensor.radar'
text = order('station', { show = 'installed' })
has('the list says how long it takes', text, 'crew_can_fit_in_hours')
text, why = crewOrder { action = 'fit_part', part = spareHandle 'sensor.radar' }
check('the captain is asked in full autonomy', text and #CrewWork.jobs() == 0, why)
press 'No'
check('and may say no', #CrewWork.jobs() == 0)
crewOrder { action = 'fit_part', part = spareHandle 'sensor.radar' }
press 'Yes, do it'
check('after Yes the work starts, and is not done yet', #CrewWork.jobs() == 1 and not installed 'sensor.radar')
pass(10)
check('and ends in its time', installed 'sensor.radar' ~= nil)
flight('FLYING', captain, ana)
add 'sensor.radar'
crewOrder { action = 'fit_part', part = spareHandle 'sensor.radar' }
check('a hired engineer starts without a question', #CrewWork.jobs() == 1 and CrewWork.jobs()[1].people[1] == ana and #CrewWork.jobs()[1].people == 1)
check('but an order never finishes the work', not installed 'sensor.radar')
flight('FLYING', eve)
add(LASER1)
_, why = crewOrder { action = 'fit_part', part = spareHandle(LASER1) }
has('the AI hears why not', why, 'on the hull')
_, why = crewOrder { action = 'fit_part' }
has('it needs a part', why, "'part' is needed")

-- ---------------------------------------------------------------------------------------------------------------------
-- cs74: damaged parts and their repair

local PartHealth, PartMend, alloys = require 'PartHealth', require 'modules.CrewWork.PartMend', stub.Commodities.metal_alloys
require 'modules.CrewWork.PartDamage'
local function hits(name, ...) events[name][#events[name]](...) end -- only the script of the damage hears of it
local hull = 100
P.GetHullPercent = function() return hull end
local function damaged() return #PartHealth.damaged(P) end
local function fresh(state, ...)
	hull = 100
	flight(state, ...)
	hits 'onGameEnd'; hits 'onGameStart'
	heard = {}
end

-- Hits
fresh('FLYING', captain)
start = all()
hull = 96; hits('onShipHit', P)
check('a small hit damages no part', damaged() == 0)
hull = 94; hits('onShipHit', {})
check('a hit on another ship is not ours', damaged() == 0)
hits('onShipHit', P)
check('5% of the hull damage one part', damaged() == 1)
local hurt = PartHealth.damaged(P)[1].part
check('it loses 10 to 30%', near(PartHealth.of(hurt), 1 - 0.1 - 0.2 * 0.9), PartHealth.of(hurt))
check('and is worth less', near(hurt.price, hurt:GetPrototype().price * PartHealth.of(hurt)))
check('nothing else has changed: it still works', all() == start)
has('the game says so', lastWords(), 'is damaged')
hull = 100; ticks[2](); hull = 97; ticks[2]()
check('a repaired hull does not count as damage', damaged() == 1 and near(PartHealth.of(hurt), 0.72))
for _ = 1, 40 do hull = 100; ticks[2](); hull = 20; hits('onShipCollided', P) end
for _, d in ipairs(PartHealth.damaged(P)) do
	local cap = d.part.capabilities or {}
	check('never below 10%, and no drive, thruster or room: ' .. d.part:GetName(), PartHealth.of(d.part) >= 0.1 and not cap.hyperclass and not SpareParts.never(d.part), PartHealth.of(d.part))
end
P.shipId = 'molamola'; hull = 10; local count = damaged(); local worst = PartHealth.of(hurt); ticks[2]()
check('another ship with a weak hull is no hit', damaged() == count and PartHealth.of(hurt) == worst)
P.shipId = 'coronatrix'

-- The yard
fresh('DOCKED', captain)
cash = 100000
local laser = installed(LASER1)
PartHealth.set(laser, 0.4)
local full = laser:GetPrototype().price
text = order('station', { show = 'installed' })
has('the AI sees it', text, 'condition_percent'); has('and what the yard asks', text, 'yard_repairs_for')
P.dock.techLevel = 1
_, why = deal { action = 'repair_part', part = handle(laser:GetName()) }
check('a yard with a low level cannot', PartHealth.level(laser) == 1 or type(why) == 'string' and why:find('tech level', 1, true), why)
P.dock.techLevel = 11
check('the yard repairs it', deal { action = 'repair_part', part = handle(laser:GetName()) })
check('for what is missing', PartHealth.of(laser) == 1 and near(cash, 100000 - full * 0.6) and near(laser.price, full), cash)
_, why = deal { action = 'repair_part', part = handle(laser:GetName()) }
has('a good part is not repaired', why, 'not damaged')

-- The crew
fresh('FLYING', captain)
add 'sensor.radar'
radar = spare 'sensor.radar'
PartHealth.set(radar, 0.5)
local function noMend(p, who) local plan, reason = PartMend.plan(p, who); return plan and 'possible' or reason end
has('it takes metal alloys', noMend(radar), '1 t of metal alloys')
hold():AddCommodity(alloys, 2)
job = PartMend.plan(radar)
check('the captain can repair a radar in flight', job and near(job.hours, 2 + 4 * radar.mass * 0.5), job and job.hours)
CrewWork.start(job); pass(job.hours - 0.1)
check('nothing changes before it is done', PartHealth.of(radar) == 0.5 and hold():CountCommodity(alloys) == 2)
data = crewSave()
for _, j in ipairs(data.jobs) do for k, v in pairs(j.data) do check('the job saves no part: ' .. k, type(v) == 'string' or type(v) == 'number', type(v)) end end
pass(0.2)
check('then it is at 75%, for 1 t of alloys', PartHealth.of(radar) == 0.75 and hold():CountCommodity(alloys) == 1)
has('better than that takes a yard', noMend(radar), 'only a yard')
PartHealth.set(radar, 0.5); radar.tech_level = 4 -- repairing takes 3
dice = 0.1; job = PartMend.plan(radar); CrewWork.start(job)
check('one level short may fail', job.may_fail)
pass(job.hours + 0.1)
check('bad luck costs the alloys only', PartHealth.of(radar) == 0.5 and hold():CountCommodity(alloys) == 0)
hold():AddCommodity(alloys, 2); dice = 0.9
laser = installed(LASER1); PartHealth.set(laser, 0.5)
check('a laser on the hull waits for a landing', noMend(laser) == lsp.OUTSIDE_IN_FLIGHT, noMend(laser))
P.GetFlightState = function() return 'LANDED' end
has('a new captain is not good enough for a laser with a high level', (function() laser.tech_level = 9; local r = noMend(laser); laser.tech_level = nil; return r end)(), 'level')
crewOrder { action = 'repair_part', part = spareHandle 'sensor.radar' }
check('the captain is asked in full autonomy', #CrewWork.jobs() == 0)
press 'Yes, do it'
check('and the work starts after Yes', #CrewWork.jobs() == 1)
hold():RemovePart(radar); pass(20)
has('a part that is gone stops the work', CrewWork.waits(CrewWork.jobs()[1]) or 'no wait', 'not on board')

print(string.format('%s  %d of %d checks', failed == 0 and 'PASS' or 'FAIL', tests - failed, tests))
os.exit(failed == 0 and 0 or 1)
