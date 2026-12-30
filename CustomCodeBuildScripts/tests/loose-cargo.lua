-- FORK: cs48 -- CustomCodeDoc/change-sets/cs48-traders-drop-cargo.md
-- Run by loose-cargo.sh, without the game: the real scripts of the traders, of Ship:Jettison and of picking up, and stand-ins for the rest.

dofile 'data/libs/autoload.lua'

local anything = {}
setmetatable(anything, { __index = function() return anything end, __call = function() return anything end })
local tests, failed = 0, 0
local function check(what, ok, got)
	tests = tests + 1
	if not ok then failed = failed + 1; print('FAIL  ' .. what .. (got ~= nil and ', got ' .. tostring(got) or '')) end
end

local events, queued, dice = {}, {}, 0
local stub = {}
stub.Event = { Register = function(name, run) events[name] = run end, Queue = function(name, ...) queued[#queued + 1] = { name, ... } end }
stub.Engine = { rand = { Number = function() return dice end, Integer = function(_, low) return low end } }
stub.Game = { time = 1000, paused = false, system = { IsCommodityLegal = function(_, name) return name ~= 'narcotics' end } }
stub.ShipDef = { trader = { equipCapacity = 100, cargo = 1000, hullMass = 50 }, small = { equipCapacity = 60, cargo = 16 } }
stub.Serializer = setmetatable({}, { __index = function() return function() end end })
local said = {}
stub.Comms = { ImportantMessage = function(text) said[#said + 1] = text end }
stub.Lang = { GetResource = function() return setmetatable({ get = function() end }, { __index = function(_, key) return key:lower():gsub('_', ' ') end }) end }
local Core = { AU = 149598000000.0, ships = {}, params = { local_routes = {} }, attackers = { add = function() end }, log = { add = function() end } }
stub['modules.TradeShips.Core'], stub['modules.TradeShips.Flow'], stub['modules.TradeShips.Trader'] = Core, anything, { getSystemAndJump = function() return 'NO' end }
stub.Ship = {}

local real = { utils = 'data/libs/utils.lua', CargoManager = 'data/libs/CargoManager.lua', CommodityType = 'data/libs/CommodityType.lua' }
local loaded = {}
package.core = stub
function require(name)
	if stub[name] then return stub[name] end
	if not real[name] then return anything end
	if not loaded[name] then loaded[name] = dofile(real[name]) end
	return loaded[name]
end

local CommodityType, CargoManager = require 'CommodityType', require 'CargoManager'
for name, price in pairs { metal_ore = 43, computers = 800, rubbish = -4, narcotics = 1500 } do CommodityType.RegisterCommodity(name, { l10n_key = name:upper(), price = price }) end
stub.Commodities = CommodityType.registry
dofile 'data/libs/Ship.lua'
dofile 'data/modules/TradeShips/Events.lua'

local space = {}
local function newShip(id)
	local s = setmetatable({ shipId = id, flightState = 'FLYING', label = id, usedCargo = 0, mass_cap = 0, fuel = 100, cargo_scoop_cap = 1 }, { __index = function(_, key) return stub.Ship[key] end })
	function s:hasprop(key) return rawget(self, key) ~= nil end
	function s:setprop(key, v) rawset(self, key, v) end
	function s:UpdateEquipStats() end
	function s:SpawnCargo(goods, life, tons) space[#space + 1] = { goods = goods, life = life, tons = tons } end
	local hold = CargoManager.New(s)
	function s:GetComponent() return hold end
	return s, hold
end
local pirate = { label = 'PIRATE' }

-- 1. A trader that is hit
local function hit(tons, state, luck)
	local trader, hold = newShip 'trader'
	hold:AddCommodity(CommodityType.GetCommodity 'computers', tons)
	trader.flightState = state or 'FLYING'
	Core.ships = { [trader] = { status = 'inbound', ship_name = 'trader', chance = 0.4 } }
	space, said, queued, dice = {}, {}, {}, luck or 0
	events.onShipHit(trader, pirate)
	return hold:CountCommodity(CommodityType.GetCommodity 'computers'), Core.ships[trader].chance
end
local left, chance = hit(60)
check('a trader drops one container', #space == 1, #space)
check('with 3 of 60 t', space[1] and space[1].tons == 3 and left == 57, left)
check('that floats for half an hour', space[1] and space[1].life == 1800)
check('it says so', #said == 1 and said[1]:find 'take this' ~= nil, said[1])
check('and is less likely to do it again', math.abs(chance - 0.4) < 1e-9, chance)
check('other scripts hear of it', queued[1] and queued[1][1] == 'onJettison')
left = hit(4)
check('a little cargo: 1 t', space[1] and space[1].tons == 1 and left == 3, left)
left = hit(900)
check('never more than 5 t', space[1] and space[1].tons == 5 and left == 895, left)
hit(60, nil, 0.99)
check('with bad luck nothing falls', #space == 0 and #said == 0)
hit(60, 'DOCKED')
check('nor in a station', #space == 0 and #said == 0)
hit(1)
check('the last ton stays on board', #space == 0)

-- 2. Ship:Jettison answers as its description says
local ship, hold = newShip 'trader'
hold:AddCommodity(CommodityType.GetCommodity 'metal_ore', 5)
check('dropped: true', ship:Jettison(CommodityType.GetCommodity 'metal_ore', 2, 60) == true)
check('without an amount: false', ship:Jettison(CommodityType.GetCommodity 'metal_ore') == false)
check('goods that are not there: false', ship:Jettison(CommodityType.GetCommodity 'computers', 1, 60) == false)

-- 3. Picking it up
local me, mine, catching, bodies, speed, alert, stations = nil, nil, nil, {}, '1x', nil, {}
local Collect = dofile 'data/modules/AIBridge/Collect.lua'
stub.Space = nil
local function container(name, tons, d, ground)
	local c = { label = CommodityType.GetCommodity(name):GetProperName(), goods = CommodityType.GetCommodity(name), tons = tons, d = d, there = true }
	function c:exists() return self.there end
	function c:DistanceTo(s) return s.at and math.abs(s.at - self.d) or self.d end
	function c:GetAltitudeRelTo() return ground end
	c.frameBody = ground and { label = 'Mars', IsPlanet = function() return true end, IsMoon = function() return false end } or nil
	bodies[#bodies + 1] = c
	return c
end
local function begin()
	bodies, stations, catching, speed, alert = {}, {}, nil, '1x', nil
	me, mine = newShip 'small'
	function me:GetFlightState() return self.flightState end
	function me:GetAlertState() return alert end
	function me:DistanceTo(b) return b.d or math.abs(b.at) end
	function me:SetFlightControlState() end
	function me:AICatch(c) catching = c end
	function me:GetCurrentAICommand() return catching and catching.there and 'CMD_KAMIKAZE' or nil end
	stub.Game.player = me
end
anything.GetBodies = nil
rawset(anything, 'GetBodies', function() return stations end)
rawset(anything, 'GetBodiesNear', function(_, reach) local out = {}; for _, b in ipairs(bodies) do if b.there and b.d < reach then out[#out + 1] = b end end; return out end)
stub.Game.GetRequestedTimeAcceleration = function() return speed end
stub.Game.SetTimeAcceleration = function(x) speed = x end

-- The scoop touches the container, as Ship::OnCollision does it
local function touch(p)
	local c = catching
	local ok = mine:AddCommodity(c.goods, c.tons)
	if ok then c.there = false end
	Collect.scooped(p, ok, c.goods)
end
local function frames(p, n) for _ = 1, n or 3 do local state, why = Collect.update(p); if state then return state, why end end end

begin()
local far, near = container('computers', 5, 30e3), container('metal_ore', 3, 4e3)
container('rubbish', 2, 1e3); container('narcotics', 2, 2e3); container('computers', 5, 90e3)
check('the ship may pick up', Collect.why() == nil, Collect.why())
local p = {}
Collect.start(p)
check('the nearest good one first', catching == near)
speed = '1000x'; frames(p)
check('at 1x near it', speed == '1x', speed)
touch(p); frames(p)
check('then the next one', catching == far)
speed = '1000x'; frames(p)
check('at 10x far from it', speed == '10x', speed)
touch(p)
local state, why = frames(p)
check('until none is left', state == 'reached' and why == 'no more cargo in reach', why)
check('8 t are on board', p.picked.tons == 8 and mine:GetFreeSpace() == 8, p.picked.tons)
local name = CommodityType.GetCommodity('computers'):GetName()
check('and the goods are counted in tons', p.picked.goods[name] == 5, p.picked.goods[name])

begin()
container('computers', 20, 1e3); local small = container('metal_ore', 16, 2e3)
p = {}; Collect.start(p); touch(p); frames(p)
check('one that is too big is left', p.picked.too_big == 1 and catching == small)
touch(p); state, why = frames(p)
check('a full hold ends it', state == 'reached' and why == 'the hold is full', why)

begin()
container('computers', 5, 1e3); p = {}; Collect.start(p); catching.there = false
state = frames(p)
check('one that disappears is no success', state == 'failed', state)

begin()
local lost, other = container('computers', 5, 1e3), container('metal_ore', 5, 3e3)
p = {}; Collect.start(p); stub.Game.time = stub.Game.time + 500; frames(p, 1)
check('one that takes too long is given up', p.picked.missed == 1 and catching == other and p.left[lost])
alert = 'ship-firing'; state = frames(p)
check('shooting stops it', state == 'stopped', state)
alert, me.fuel = nil, 20; state = frames(p)
check('so does low fuel', state == 'stopped', state)
me.fuel = 100; me.GetCurrentAICommand = function() return nil end
state, why = frames(p, 40)
check('and the player who takes the controls', state == 'stopped' and why:find 'switched off' ~= nil, why)

begin()
container('rubbish', 1, 1e3)
check('only rubbish', Collect.why() and Collect.why():find 'rubbish' ~= nil, Collect.why())
bodies = {}
check('nothing there', Collect.why() == 'there is no loose cargo within 50 km', Collect.why())
container('computers', 1, 1e3, 5e3)
check('too near to the ground', Collect.why() ~= nil)
bodies = {}; container('computers', 1, 40e3); stations[1] = { label = 'Mars High', at = 41e3, GetPhysicalRadius = function() return 500 end }
check('too near to a station', Collect.why() ~= nil)
stations = {}; me.cargo_scoop_cap = 0
check('without a scoop', Collect.why() and Collect.why():find 'no cargo scoop' ~= nil)

print(string.format('%s  %d of %d checks', failed == 0 and 'PASS' or 'FAIL', tests - failed, tests))
os.exit(failed == 0 and 0 or 1)
