-- FORK: cs50 -- CustomCodeDoc/change-sets/cs50-ore-orders.md
-- Run by ore-orders.sh, without the game: the real script of the ore orders and its real texts, and stand-ins for the rest.

dofile 'data/libs/autoload.lua'

local tests, failed = 0, 0
local function check(what, ok, got)
	tests = tests + 1
	if not ok then failed = failed + 1; print('FAIL  ' .. what .. (got ~= nil and ', got ' .. tostring(got) or '')) end
end

-- The texts: every one that the script asks for must be there, and no gap may stay open
local texts = {}
for key, text in io.open('data/lang/module-oreorders/en.json'):read('*a'):gmatch('"([%u%d_]+)": {%s*"description": "[^"]*",%s*"message": "([^"]*)"') do texts[key] = text end
local l = setmetatable({}, { __index = function(_, key) return texts[key] or error('no text ' .. tostring(key)) end })

local events, timers, save, load_, page = {}, {}, nil, nil, nil
local money, said, reputation = 0, {}, nil
local carried, space = {}, 16
local function item(id, name, price) return { name = id, price = price, mass = 1, GetName = function() return name end } end
local goods = { metal_ore = item('metal_ore', 'Metal ore', 43), carbon_ore = item('carbon_ore', 'Carbon ore', 21) }
local hold = {
	CountCommodity = function(_, g) return carried[g.name] or 0 end, GetTotalSpace = function() return space end,
	RemoveCommodity = function(_, g, n) n = math.min(n, carried[g.name] or 0); carried[g.name] = (carried[g.name] or 0) - n; return n end,
}
local player = { reputation = 0, killcount = 0, missions = {} }
local Game = { time = 1000, player = { GetComponent = function() return hold end }, system = { name = 'Sol', IsCommodityLegal = function() return true end } }
local rand = { number = function(a, b) return (a + b) / 2 end, integer = function(a) return a end }
local roll = 0
rand.Number = function(_, a, b) if not b then return roll end; return rand.number(a, b) end
rand.Integer = function(_, a, b) return rand.integer(a, b) end
local function planet(name, kind, d) return { label = name, GetSystemBody = function() return { type = kind } end, DistanceTo = function() return d end } end
local bodies = { planet('Mars', 'PLANET_TERRESTRIAL', 10), planet('Phobos', 'PLANET_ASTEROID', 5000), planet('Deimos', 'PLANET_ASTEROID', 2e7), planet('Ceres', 'PLANET_ASTEROID', 2e11) }
local Mission = { RegisterType = function(_, _, f) page = f end, New = function(m)
	m.Remove = function(self) for i, o in ipairs(player.missions) do if o == self then table.remove(player.missions, i) end end end
	table.insert(player.missions, m); return m
end }
local stub = {
	Character = { New = function() return { name = 'Kim Doe' } end, persistent = { player = player } }, Comms = { ImportantMessage = function(text, from) said[#said + 1] = from .. ': ' .. text end },
	Commodities = goods, Engine = { rand = rand }, Event = { Register = function(n, f) events[n] = f end, Queue = function(n, _, _, new) if n == 'onReputationChanged' then reputation = new end end },
	Format = { Money = function(x) return '$' .. string.format('%g', x) end, Date = function(x) return 'day ' .. math.floor(x / 86400) end }, Game = Game, Lang = { GetResource = function() return l end },
	Mission = Mission, PlayerState = { AddMoney = function(x) money = money + x end }, Serializer = { Register = function(_, _, s, f) save, load_ = s, f end },
	Space = { GetBodies = function() return bodies end }, Timer = { CallAt = function(_, at, f) timers[#timers + 1] = { at = at, run = f } end },
	utils = { round = function(x, n) return math.floor(x / n + 0.5) * n end },
}
function require(name) return assert(stub[name], name) end
local Orders = dofile 'data/modules/OreOrders/OreOrders.lua'

local nextRef = 0
local function station(name, stock, price)
	local s = { label = name, path = name, ads = {} }
	s.GetCommodityStock = function() return stock or 0 end
	s.GetCommodityPrice = function(_, g) return price or g.price end
	s.AddAdvert = function(self, ad) nextRef = nextRef + 1; self.ads[nextRef] = ad; return nextRef end
	s.RemoveAdvert = function(self, ref) self.ads[ref].onDelete(ref); self.ads[ref] = nil end
	return s
end
local form = setmetatable({}, { __index = function() return function() end end })
function form:SetMessage(text) form.text = text end
function form:Clear() form.text, form.options = nil, {} end
function form:AddOption(text, n) form.options[text] = n end
function form:RemoveAdvertOnClose() form.removed = true end
local function ask(s, ref, option) s.ads[ref].onChat(form, ref, option); return form.text end
local function full(text) return type(text) == 'string' and #text > 0 and not text:find('[{}]') end
local function clock(to) Game.time = to; for i = #timers, 1, -1 do if timers[i].at <= to then table.remove(timers, i).run() end end end

events.onGameStart()
local home = station 'Home'
local ref = Orders.offer(home)
local ad = home.ads[ref]
check('an order is on the board', ad and ad.isEnabled(ref) and full(ad.title) and full(ad.description), ad and ad.description)
check('the amount fits the ship', ad.title == 'ORE WANTED: 30 t of metal ore', ad.title)
check('a fixed price above the market', ad.reward == 30 * 80, ad.reward)
local days = (ad.due - Game.time) / 86400
check('time for two trips', days > 13 and days < 14, days)
check('one order for a station', Orders.offer(home) == nil)
for i = 0, 4 do if i ~= 3 then check('answer ' .. i, full(ask(home, ref, i)), form.text) end end
check('the asteroid is one where weapons are allowed', ask(home, ref, 4):find 'Deimos' ~= nil, form.text)
for key, text in pairs(texts) do if key:find '^REQUEST_' or key == 'OK_AGREED' then check(key .. ' is used', key ~= 'OK_AGREED' or form.options[text] == 3) end end

-- Accept it, with some ore on board already
carried.metal_ore = 4
check('agreed', full(ask(home, ref, 3)) and form.removed and not ad.isEnabled(ref))
local m = player.missions[1]
check('what is on board goes at once', m.left == 26 and carried.metal_ore == 0 and money == 320, money)
check('the rest of the pay', m.reward == 26 * 80, m.reward)
check('the client says so', full(said[1]) and said[1]:find 'still need 26 t' ~= nil, said[1])
local p = page(m)
check('the mission screen', full(p.description) and p.location == 'Home')
for _, row in ipairs(p.details) do check('row ' .. row[1], full(row[1]) and full(tostring(row[2])), row[2]) end
check('no second order from a client that waits', Orders.offer(home) == nil)

carried.metal_ore, carried.carbon_ore = 16, 9
events.onPlayerDocked(nil, station 'Elsewhere')
check('another station takes nothing', carried.metal_ore == 16)
events.onPlayerDocked(nil, home)
check('a part', m.left == 10 and money == 320 + 1280 and carried.carbon_ore == 9 and #player.missions == 1)

-- Saved and loaded in the middle
local data = save()
events.onGameEnd(); timers = {}; load_(data); events.onGameStart()
check('the date is watched again', #timers == 1 and timers[1].at == m.due)
carried.metal_ore = 15
events.onPlayerDocked(nil, home)
check('no more than was ordered', carried.metal_ore == 5 and money == 2400, money)
check('done', #player.missions == 0 and reputation == 1 and full(said[#said]) and said[#said]:find 'complete' ~= nil, said[#said])
local before = #said
clock(m.due + 1)
check('the date does nothing to a finished order', #said == before and reputation == 1)

-- Too late
local function accept(s) local r = Orders.offer(s); ask(s, r, 3); return player.missions[#player.missions] end
carried = {}
m = accept(home); clock(m.due)
check('too late, with nothing', #player.missions == 0 and reputation == 0 and full(said[#said]), reputation)
m = accept(home); carried.metal_ore = 15; events.onPlayerDocked(nil, home); clock(m.due)
check('too late, with half of it', #player.missions == 0 and reputation == -0.5 and said[#said]:find '15 t of metal ore are missing' ~= nil, reputation)

-- When there is no order
check('none where the market has enough', Orders.offer(station('Full', 20)) == nil)
check('some where it has a little', Orders.offer(station('Little', 5)) ~= nil)
local asteroids = bodies; bodies = { asteroids[1], asteroids[2] }
check('none without an asteroid', Orders.offer(station 'Far') == nil)
bodies = asteroids
local dear = station('Dear', 0, 100); check('a dear market makes a dear order', dear.ads[Orders.offer(dear)].reward == 30 * 185, 0)
local cheap = station('Cheap', 0, 10); check('a cheap one does not go below the usual price', cheap.ads[Orders.offer(cheap)].reward == 30 * 80)
space = 0; local tiny = station 'Tiny'; check('a ship without a hold', tiny.ads[Orders.offer(tiny)].title:find ' 5 t ' ~= nil)
space = 2000; local big = station 'Big'; check('at most 150 t', big.ads[Orders.offer(big)].title:find ' 150 t ' ~= nil)

-- The board
space, roll = 16, 0.9
local s = station 'Board'
events.onCreateBB(s); events.onUpdateBB(s); check('the dice say no', next(s.ads) == nil)
roll = 0; events.onCreateBB(s); local r = next(s.ads); check('the dice say yes', r ~= nil)
data = save(); events.onGameEnd(); s.ads = {}; load_(data); events.onGameStart()
r = next(s.ads); check('an advert is there after loading', r ~= nil and s.ads[r].isEnabled(r))
roll = 0.9; Game.time = Game.time + 10 * 86400; events.onUpdateBB(s); check('it goes away', next(s.ads) == nil)
load_ {}; events.onGameStart(); check('an old saved game', next(save().ads) == nil and #save().missions == 0)

print(string.format('%s  %d of %d checks', failed == 0 and 'PASS' or 'FAIL', tests - failed, tests))
os.exit(failed == 0 and 0 or 1)
