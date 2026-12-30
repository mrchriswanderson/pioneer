-- FORK: cs49 -- CustomCodeDoc/change-sets/cs49-price-book.md
-- Run by price-book.sh, without the game: the real script of the price book, and stand-ins for the stations, the goods and the saved game.

dofile 'data/libs/autoload.lua'

local tests, failed = 0, 0
local function check(what, ok, got)
	tests = tests + 1
	if not ok then failed = failed + 1; print('FAIL  ' .. what .. (got ~= nil and ', got ' .. tostring(got) or '')) end
end

local events, save, load_ = {}, nil, nil
local function item(id, name, price, purchasable) return { name = id, price = price, mass = 1, purchasable = purchasable ~= false, GetName = function() return name end } end
local goods = { metal_ore = item('metal_ore', 'metal ore', 43), carbon_ore = item('carbon_ore', 'carbon ore', 21), rubbish = item('rubbish', 'rubbish', -4), narcotics = item('narcotics', 'narcotics', 1500), secret = item('secret', 'secret crate', 9, false) }
local carried = {}
local player = { IsPlayer = function() return true end, GetComponent = function() return { CountCommodity = function(_, g) return carried[g.name] or 0 end } end }
local Game = { time = 0, player = player, system = { name = 'Sol', IsCommodityLegal = function(_, id) return id ~= 'narcotics' end } }
local Practice = { active = false }
local stub = { Commodities = goods, Economy = { TradeFeeSplit = 2 }, Game = Game, ['modules.AIBridge.Practice'] = Practice,
	Event = { Register = function(name, run) events[name] = run end },
	Serializer = { Register = function(_, _, s, l) save, load_ = s, l end },
	SystemPath = { New = function(x, y, z, i, b) return { sectorX = x, sectorY = y, sectorZ = z, systemIndex = i, bodyIndex = b } end } }
function require(name) return assert(stub[name], name) end
local Book = dofile 'data/modules/AIBridge/PriceBook.lua'

local function station(n, ore, stock, system)
	return { label = 'Station ' .. n, path = { sectorX = system or 0, sectorY = 0, sectorZ = 0, systemIndex = 0, bodyIndex = n }, there = true, exists = function(self) return self.there end,
		GetCommodityPrice = function(_, g) return g.name == 'metal_ore' and ore or g.price end, GetCommodityStock = function() return stock or 10 end }
end
local function array() return {} end
local asked
local function where(path) asked = path; return { handle = 'body:' .. path.bodyIndex, distance_km = 5 } end
local function read(name) return Book.read({ name = name }, array, where) end
local function visit(s, day) Game.time = day * 86400; events.onPlayerDocked(player, s) end

events.onGameStart()
check('an empty book says so', read('metal ore').note:find 'empty' ~= nil)
local one, two, three = station(1, 40), station(2, 60, 0), station(3, 50)
visit(one, 1); visit(two, 2); visit(three, 4)
local out = read 'metal ore'
local g = out.goods[1]
check('one good', #out.goods == 1 and g.name == 'metal ore' and g.usual_price == 43)
check('three stations', out.stations_in_the_book == 3 and #g.best_buyers == 3)
check('the best buyer first', g.best_buyers[1].station == 'Station 2' and g.best_buyers[2].station == 'Station 3')
check('without the fee', g.best_buyers[1].sell == 58.8, g.best_buyers[1].sell)
check('how old the price is', g.best_buyers[1].days_ago == 2, g.best_buyers[1].days_ago)
check('where it is', g.best_buyers[1].handle == 'body:2' and g.best_buyers[1].system == 'Sol' and asked.bodyIndex ~= nil)
check('the cheapest seller that has some', #g.cheapest_sellers == 2 and g.cheapest_sellers[1].station == 'Station 1' and g.cheapest_sellers[1].buy == 40.8, g.cheapest_sellers[1].buy)
check('a part of a name finds both ores', #read('ore').goods == 2)
check('illegal goods are not written down', #read('narcotics').goods[1].best_buyers == 0)
check('goods that nobody trades are not known', #read('secret').goods == 0)
check('rubbish costs money, and the fee makes it dearer', read('rubbish').goods[1].best_buyers[1].sell == -4.08, read('rubbish').goods[1].best_buyers[1].sell)

check('nothing in the hold', #read().goods == 0)
carried.metal_ore = 7
check('the hold without a name', read().goods[1].carried == 7 and read().goods[1].cheapest_sellers == nil)
check('a better buyer elsewhere', Book.better('metal_ore', one, 39.2).station == 'Station 2')
check('none is better than the best', Book.better('metal_ore', two, 58.8) == nil)
check('the page of this station itself does not count', Book.better('metal_ore', two, 58) == nil)

two.GetCommodityPrice = function() return 10 end
Game.time = 5 * 86400; events.onShipUndocked({ IsPlayer = function() return false end }, two)
check('other ships write nothing', read('metal ore').goods[1].best_buyers[1].station == 'Station 2')
events.onShipUndocked(player, two)
check('leaving writes the new price', read('metal ore').goods[1].best_buyers[1].station == 'Station 3')

-- Saved and loaded
local function plain(t)
	for k, v in pairs(t) do
		for _, x in ipairs { k, v } do if type(x) == 'table' then if getmetatable(x) or not plain(x) then return false end elseif type(x) ~= 'string' and type(x) ~= 'number' then return false end end
	end
	return true
end
local function copy(t) if type(t) ~= 'table' then return t end; local c = {}; for k, v in pairs(t) do c[k] = copy(v) end; return c end
one.there, two.there, three.there = false, false, false
local data = copy(save())
check('only plain values are saved', plain(data))
events.onGameEnd()
check('another game begins empty', read('metal ore').stations_in_the_book == 0)
load_(data); events.onGameStart()
check('a loaded game has its book', read('metal ore').stations_in_the_book == 3 and read('metal ore').goods[1].best_buyers[1].sell == 49)
events.onGameEnd(); load_ {}; events.onGameStart()
check('an old saved game has an empty one', read('metal ore').stations_in_the_book == 0)

-- The limit
for n = 1, 100 do visit(station(n, n), n) end
out = read 'metal ore'
check('40 stations are kept', out.stations_in_the_book == 40 and #out.goods[1].best_buyers == 8, out.stations_in_the_book)
visit(station(61, 1), 200); visit(station(101, 1), 201)
local kept = save().pages
check('the one seen longest ago goes first', kept['0,0,0,0,61'] and kept['0,0,0,0,101'] and not kept['0,0,0,0,62'] and kept['0,0,0,0,63'])
visit(station(63, 1, 5, 1), 202)
check('the same number in another system is another station', save().pages['1,0,0,0,63'] ~= nil)
Practice.active = true; visit(station(500, 1), 300)
check('a practice game writes nothing', save().pages['0,0,0,0,500'] == nil)
visit({ exists = function() return false end }, 301)

print(string.format('%s  %d of %d checks', failed == 0 and 'PASS' or 'FAIL', tests - failed, tests))
os.exit(failed == 0 and 0 or 1)
