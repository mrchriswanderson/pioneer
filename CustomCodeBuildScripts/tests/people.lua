-- FORK: cs90 -- CustomCodeDoc/change-sets/cs90-people.md
-- Run by people.sh. People who remember the player, and a mission that follows another one, without the game: the real scripts People.lua,
-- Deeds.lua, LogBook.lua, Mission.lua, StoryMissions.lua and Check.lua with the real mission files, and stand-ins for the world around them.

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

-- As much JSON as the mission files have
local function json(s)
	local at = 1
	local value
	local function skip() at = s:find('[^%s,:]', at) end
	local function str()
		local out = {}
		at = at + 1
		while s:sub(at, at) ~= '"' do
			local c = s:sub(at, at)
			if c == '\\' then at = at + 1; c = s:sub(at, at); c = c == 'n' and '\n' or c end
			out[#out + 1] = c; at = at + 1
		end
		at = at + 1
		return table.concat(out)
	end
	function value()
		skip()
		local c = s:sub(at, at)
		if c == '"' then return str() end
		if c == '{' or c == '[' then
			local out = {}
			at = at + 1; skip()
			while not s:sub(at, at):find('[%]}]') do
				if c == '{' then local k = value(); out[k] = value() else out[#out + 1] = value() end
				skip()
			end
			at = at + 1
			return out
		end
		local word = s:match('^[%w%.%-]+', at)
		at = at + #word
		if word == 'true' then return true elseif word == 'false' then return false end
		return tonumber(word)
	end
	return value()
end

local DAY = 86400
local events, saved, log, heard, money = {}, {}, {}, {}, 0
local function event(name, ...) for _, f in ipairs(events[name] or {}) do f(...) end end

-- One star system with three stations, and the board of each
local sol = { name = 'Sol' }
local pathMeta = { __eq = function(a, b) return a.name == b.name end }
pathMeta.__index = { IsSameSystem = function() return true end, GetSystemBody = function(p) return { name = p.name } end, GetStarSystem = function() return sol end, IsStation = function() return true end }
local function path(name, i) return setmetatable({ name = name, bodyIndex = i }, pathMeta) end
local stations = {}
for i, name in ipairs { 'Home', 'There', 'Elsewhere' } do
	local s = { path = path(name, i), label = name, board = {}, x = i * 1e10, type = 'STARPORT_ORBITAL' }
	s.DistanceTo = function(a, b) return math.abs(a.x - b.x) end
	s.AddAdvert = function(self, ad) local ref = #log + math.random(1e9); self.board[ref] = ad; return ref end
	s.RemoveAdvert = function(self, ref) local ad = self.board[ref]; self.board[ref] = nil; ad.onDelete(ref) end
	s.seed = 'seed' .. i
	s.GetCommodityPrice = function(_, c) return c.price * (i == 2 and c.name == 'tea' and 0.5 or 1) end
	s.GetCommodityStock = function(_, c) return c.name ~= 'gone' and 10 or nil end
	s.IsGroundStation = function() return i == 3 end
	stations[i] = s
end
sol.path = path('Sol', 0)
sol.DistanceTo = function() return 0 end
sol.IsCommodityLegal = function() return true end

local stub = {}
stub.Engine = { rand = { Integer = function(_, a, b) return math.random(a, b) end, Number = function(_, a, b) return b and a + math.random() * (b - a) or math.random() * (a or 1) end }, nowTime = 0 }
stub.Event = { Register = function(name, f) events[name] = events[name] or {}; table.insert(events[name], f) end, Queue = function() end }
stub.Game = { time = 1000 * DAY, system = sol }
local player = { cabin_cap = 1, hull = 100, state = 'DOCKED', GetHullPercent = function(p) return p.hull end, GetFlightState = function(p) return p.state end, IsPlayer = function() return true end,
	GetDockedWith = function() return Docked end,
	GetComponent = function() return { GetInstalledOfType = function() return {} end, GetFreeSpace = function() return 100 end, AddCommodity = function() end, RemoveCommodity = function() end, CountCommodity = function() return 100 end } end }
stub.Game.player = player
stub.Lang = { GetResource = function(name) return lang(name) end }
stub.Serializer = { RegisterClass = function() end, Register = function(_, name, s, u) saved[name] = { s, u } end }
stub.Character = { persistent = { player = { missions = {}, reputation = 0, killcount = 0 } } }
local seed = 0
stub.Character.New = function(t) t = t or {}; seed = seed + 1; t.seed = seed; t.name = t.name or t.firstname and t.firstname .. ' ' .. t.surname or 'Stranger ' .. seed; return setmetatable(t, { class = 'Character' }) end
stub.PlayerState = { AddMoney = function(x) money = money + x end, AddCrime = function() end, GetMoney = function() return money end }
stub.Format = { Money = function(x) return '$' .. x end, Date = function() return 'a day' end }
stub.Timer = { CallEvery = function() end }
stub.Comms = { Message = function(t, who) heard[#heard + 1] = who .. ': ' .. t end, ImportantMessage = function(t, who) heard[#heard + 1] = who .. ': ' .. t end }
stub.Space = { GetBodies = function() return stations end }
stub.FileSystem = { ReadDirectory = function(folder)
	local out = {}
	local list = io.popen('ls ' .. (folder and folder:gsub('^data://', 'data/') or 'data/missions/errands'))
	for name in list:lines() do out[#out + 1] = { name = name } end
	list:close()
	return out
end }
stub.Rand = { New = function(seed)
	local x = 0
	for i = 1, #seed do x = (x * 31 + seed:byte(i)) % 1000003 end
	return { Integer = function(_, a, b) x = (x * 7919 + 17) % 1000003; return a + x % (b - a + 1) end }
end }
local function goods(name) return { name = name, price = 10, purchasable = true, GetName = function() return name end } end
stub.CommodityType = { registry = { tea = goods 'tea', gone = goods 'gone' }, RegisterCommodity = function() return goods 'crates' end }
stub.Json = { LoadJson = function(name) return json(read('data/' .. name)) end }
stub['modules.Standing.Standing'] = { band = function() end, value = function() return 0 end }
stub['modules.MissionUtils'] = { AU = 1.5e11, TravelTime = function() return DAY end, TravelTimeLocal = function() return 3 * DAY end, SetupOverdueTimer = function() end }
stub['modules.AIBridge.Practice'] = { active = false }
stub['modules.FlightLog.FlightLog'] = { AddEntry = function(e) log[#log + 1] = e end }
stub['modules.FlightLog.FlightLogEntries'] = { Base = { meta = {}, Constructor = function() end } }
local cabin = {}
stub.Passengers = { CountFreeBerths = function(p) return p.cabin_cap - #cabin end, EmbarkPassenger = function(_, c) cabin[#cabin + 1] = c end,
	DisembarkPassenger = function(_, c) stub.utils.remove_elem(cabin, c) end,
	CheckEmbarked = function(_, list) local n = 0; for _, c in ipairs(list) do for _, x in ipairs(cabin) do if x.name == c.name then n = n + 1; break end end end; return n end }
local function contains(t, x) for _, y in pairs(t) do if x == y then return true end end return false end
stub.utils = { contains = contains, remove_elem = function(t, x) for i, y in ipairs(t) do if y == x then return table.remove(t, i) end end end,
	round = function(x, n) return math.floor(x / n + 0.5) * n end,
	class = function() local c = {}; c.New = function(...) local o = setmetatable({}, { __index = c }); c.Constructor(o, ...); return o end; return c end }
function logWarning(text) print('warning: ' .. text); failures = failures + 1 end

local REAL = { ['modules.Deeds.Deeds'] = 'data/modules/Deeds/Deeds.lua', ['modules.People.People'] = 'data/modules/People/People.lua',
	['modules.People.Search'] = 'data/modules/People/Search.lua', ['modules.People.Here'] = 'data/modules/People/Here.lua',
	['modules.Roles.Roles'] = 'data/modules/Roles/Roles.lua', ['modules.Roles.Rides'] = 'data/modules/Roles/Rides.lua',
	['modules.LogBook.LogBook'] = 'data/modules/LogBook/LogBook.lua',
	['modules.StoryMissions.Check'] = 'data/modules/StoryMissions/Check.lua', Mission = 'data/libs/Mission.lua' }
local have = {}
function require(name)
	if have[name] == nil then
		if REAL[name] then have[name] = dofile(REAL[name]) else have[name] = stub[name] or anything end
	end
	return have[name]
end

local Mission = require 'Mission'
require 'modules.LogBook.LogBook'
local Deeds, People = require 'modules.Deeds.Deeds', require 'modules.People.People'
dofile 'data/modules/StoryMissions/StoryMissions.lua'
local Search, Here = require 'modules.People.Search', require 'modules.People.Here'
local Roles, Rides = require 'modules.Roles.Roles', require 'modules.Roles.Rides'
local Game, missions = stub.Game, stub.Character.persistent.player.missions
event('onGameStart')

local function dock(s) heard, Docked = {}, s; event('onPlayerDocked', player, s) end
local function board(s, title) for ref, ad in pairs(s.board) do if ad.title == title then return ad, ref end end end
-- What the client says, and with option 3 the advert is accepted
local said
local form = setmetatable({ SetMessage = function(_, t) said = t end, SetFace = function(f, c) f.face = c end }, { __index = function() return function() end end })
local function ask(s, title, option)
	local ad, ref = board(s, title)
	ad.onChat(form, ref, option)
	if option == 3 then s.board[ref] = nil end
	return said
end
-- Fills the board at Home until the mission hangs there
local function offer(title)
	for _ = 1, 400 do
		if board(stations[1], title) then return true end
		for ref, ad in pairs(stations[1].board) do stations[1].board[ref] = nil; ad.onDelete(ref) end
		event('onCreateBB', stations[1])
	end
end
local function goes(m) for _, s in ipairs(stations) do if s.path == m.location then return s end end end

local function copy(x) if type(x) ~= 'table' or getmetatable(x) == pathMeta or x == player then return x end; local out = {}; for k, v in pairs(x) do out[k] = copy(v) end; return setmetatable(out, getmetatable(x)) end

local function newGame()
	event('onGameEnd'); for i = #missions, 1, -1 do missions[i] = nil end
	for _, s in ipairs(stations) do s.board = {} end
	cabin, player.hull = {}, 100
	event('onGameStart')
end

-- A first mission, then its second chapter. 'days' pass before the first one is delivered
local FIRST, SECOND = 'Chess by freighter', 'The pawn of the fourth year'
local function chapter(days)
	newGame()
	check('the first mission is offered', offer(FIRST), true)
	check('the second is not, before the first', board(stations[1], SECOND), nil)
	ask(stations[1], FIRST, 3)
	local to = goes(missions[1])
	Game.time = Game.time + days * DAY
	dock(to)
	event('onUpdateBB', stations[1])
	check('the second needs some days', board(stations[1], SECOND), nil)
	Game.time = Game.time + 4 * DAY
	event('onUpdateBB', stations[2]); event('onUpdateBB', stations[3])
	check('it hangs only where the client lives', board(stations[2], SECOND) or board(stations[3], SECOND), nil)
	event('onUpdateBB', stations[1])
	return to
end

local to = chapter(1)
local viktor = People.known('Viktor Lindqvist')
check('the client is known', viktor ~= nil, true)
check('home', viktor.home.name, 'Home')
check('delighted counts 15', People.value(viktor), 15)
check('in words', People.words(viktor):match('^friendly: you came %d+ %a+ early$') ~= nil, true)
local face = viktor.char
dock(stations[2]); local there = #heard
dock(stations[1])
check('nobody greets elsewhere', there, 0)
check('a greeting at home, with the reason', heard[1]:match('^Viktor Lindqvist: .*you came .* early') ~= nil, true)
dock(stations[1])
check('and only once', #heard, 0)
check('the second chapter thanks', ask(stations[1], SECOND, 0):find('There you are, the pilot with my envelope!', 1, true), 1)
check('the same face', form.face, face)
ask(stations[1], SECOND, 3)
check('it goes where the first one ended', missions[1].location.name, to.path.name)
Game.time = Game.time + 30 * DAY
dock(stations[1])
check('who waits for the player does not greet', #heard, 0)
dock(to)
check('late this time', Deeds.find(nil, 1)[1].result, 'late')
check('one person, two deeds', #Deeds.find({ person = viktor.id }), 2)
check('the opinion falls', People.value(viktor) < 15, true)
Game.time = Game.time + 30 * DAY
event('onUpdateBB', stations[1])
check('a chapter comes once', board(stations[1], SECOND), nil)
dock(stations[1])
check('he remembers the last one', heard[1]:find('late', 1, true) ~= nil, true)

-- Saving and an older game
local old = { People = copy(saved.People[1]()), Deeds = copy(saved.Deeds[1]()) }
local value = People.value(viktor)
event('onGameEnd'); check('nobody is left after a game', People.known('Viktor Lindqvist'), nil)
for name, data in pairs(old) do saved[name][2](data) end
event('onGameStart')
check('loaded', People.value(People.known('Viktor Lindqvist')), value)
check('at the station', #People.at(stations[1].path), 1)
event('onGameEnd'); saved.People[2]({}); event('onGameStart')
check('a game from before this script', #People.at(stations[1].path), 0)

-- Time heals, and slower what is strong
chapter(1); viktor = People.known('Viktor Lindqvist')
Game.time = Game.time + 30 * 10 * DAY
check('after ten months', People.value(viktor) <= 5, true)
viktor.value, viktor.at = 40, Game.time
Game.time = Game.time + 30 * 4 * DAY
check('a strong feeling fades slower', People.value(viktor), 38)
Game.time = Game.time + 30 * 500 * DAY
check('and not below nothing', People.value(viktor), 0)

-- The other ways the first one can end
chapter(60)
check('late: he complains', ask(stations[1], SECOND, 0):find('You had my envelope. It came too late', 1, true), 1)
check('cold', People.words(People.known('Viktor Lindqvist')):match('^unsure: you came .* late$') ~= nil, true)

-- A ship that is lost: nobody is angry. Who was brought somewhere lives there now
newGame()
offer('Grandmother wants to see the sea'); ask(stations[1], 'Grandmother wants to see the sea', 3)
to = goes(missions[1]); Game.time = Game.time + DAY; dock(to)
check('grandmother stays by the sea', People.known('Wilhelmina Oduya').home.name, to.path.name)
offer('Medicine for ward four'); ask(stations[1], 'Medicine for ward four', 3)
Game.time = Game.time + DAY; event('onPlayerShipLost')
local amara = People.known('Amara Osei')
check('ship lost', People.value(amara) .. People.words(amara), '0unsure: your ship was lost on the way')
check('she is glad that the player lives', People.greeting(amara):find('ship', 1, true) ~= nil, true)

-- Combat practice leaves no trace
stub['modules.AIBridge.Practice'].active = true
dock(stations[1]); check('no greeting in practice', #heard, 0)
stub['modules.AIBridge.Practice'].active = false

-- People here, and the search for a person (cs91)
local options
local window = setmetatable({ Clear = function() options = {} end, SetMessage = function(_, t) said = t end, SetFace = function(f, c) f.face = c end,
	AddOption = function(_, t, i) options[#options + 1] = { t, i } end }, { __index = function() return function() end end })
local function who(s, note) for _, w in ipairs(Here.list(s)) do if w.note == note then return w end end end
local function talk(w, option) w.talk(window, 0, option or 0); return said end

newGame()
local function met(s) local out = {}; for _, w in ipairs(Here.list(s)) do if w.note == 'you have not met' then out[#out + 1] = w end end; return out end
local list = met(stations[2])
check('two or three strangers', #list == 2 or #list == 3, true)
check('they stay for the week', met(stations[2])[1].char, list[1].char)
check('the first one knows a low price', talk(list[1]):find('tea', 1, true) ~= nil, true)
check('nothing is cheap at home', talk(met(stations[1])[1]):find('cheap', 1, true), nil)
check('without a search there is nothing to ask', #options, 0)
offer('Medicine for ward four'); ask(stations[1], 'Medicine for ward four', 3)
to = goes(missions[1]); Game.time = Game.time + DAY; dock(to)
check('a friend is in the list', Here.list(stations[1])[2].note:match('^friendly: ') ~= nil, true)
check('she does not ask at once', who(stations[1], 'wants to ask you something'), nil)
Game.time = Game.time + 4 * DAY
local w = who(stations[1], 'wants to ask you something')
check('then she does', w.char.name, 'Amara Osei')
check('only at home', who(stations[2], 'wants to ask you something'), nil)
talk(w); check('listening is a choice', #missions, 0)
talk(w, 1)
local m = Search.current()
check('a search has begun', m ~= nil and #m.trail, 2)
check('she says where to begin', said:find(m.trail[1].name, 1, true) ~= nil, true)
local function at(p) for _, s in ipairs(stations) do if s.path == p then return s end end end
local first, last = at(m.trail[1]), at(m.trail[2])
check('the person is not shown too early', who(last, 'you were looking for them'), nil)
local stranger = met(last)[1]
talk(stranger); talk(stranger, 1)
check('a stranger sends the player on', said:find('I would ask at ' .. first.label, 1, true) ~= nil, true)
w = who(first, 'may know something'); talk(w)
check('a tip for the next place', said:find(last.label, 1, true) ~= nil, true)
check('the way is set', m.location.name, last.label)
check('the tip can be heard again', talk(who(first, 'told you what they know')), m.heard[1])

-- Saved and loaded in the middle
local middle = { People = copy(saved.People[1]()), Deeds = copy(saved.Deeds[1]()) }
event('onGameEnd'); for name, data in pairs(middle) do saved[name][2](data) end; event('onGameStart')
w = who(last, 'you were looking for them')
check('found', w.char.name, 'Jonas Reuter')
talk(w); check('three choices', #options, 3)
talk(w, 3); check('one answer', said:find('A letter.', 1, true), 1)
check('and no second choice', #options, 0)
talk(w, 1); check('the choice stays', m.choice, 'write')
check('he remembers it', People.value(People.known('Jonas Reuter')), 15)
w = who(stations[1], 'waits for your news')
talk(w); check('she hears of it', said:find('He wrote this himself?', 1, true), 1)
talk(w); check('and the talk can go on', said:find('He wrote this himself?', 1, true), 1)
check('the search is over', #missions, 0)
local d = Deeds.find(nil, 1)[1]
check('the record', d.kind .. d.choice .. d.happy, 'Searchwrite4')
check('she likes the player more', People.value(People.known('Amara Osei')) > 15, true)
Game.time = Game.time + 30 * DAY
check('it comes once', who(stations[1], 'wants to ask you something'), nil)
dock(last); check('he greets', heard[1]:find('She wrote back.', 1, true) ~= nil, true)
dock(stations[1]); check('she greets', heard[1]:match('^Amara Osei: .* asks?') ~= nil or heard[1]:find('asked', 1, true) ~= nil, true)
check('with five there is no stranger more', #Here.list(stations[1]) <= 5, true)

-- One other station is enough, and none is not
local function again()
	newGame()
	offer('Medicine for ward four'); ask(stations[1], 'Medicine for ward four', 3)
	local there = goes(missions[1]); Game.time = Game.time + DAY; dock(there); Game.time = Game.time + 4 * DAY
end
again()
local all = { stations[1], stations[2], stations[3] }
stations[3] = nil
talk(who(stations[1], 'wants to ask you something'), 1)
check('one other station', #Search.current().trail, 1)
check('the person is there', who(stations[2], 'you were looking for them') ~= nil, true)
stations[3] = all[3]; again(); stations[2], stations[3] = nil, nil
talk(who(stations[1], 'wants to ask you something'), 1)
check('no other station', Search.current(), nil)
stations[2], stations[3] = all[2], all[3]

for _, f in ipairs(stub.FileSystem.ReadDirectory('data://missions/searches')) do
	local def = json(read('data/missions/searches/' .. f.name))
	check(f.name, table.concat(Search.problems(def), '; '), '')
	def.tips[1].message, def.choices[1].trust, def.found = 'No.', 50, nil
	check(f.name .. ', three mistakes', #Search.problems(def), 3)
end

-- The work of a driver (cs92)
newGame()
local N = Roles.numbers
local function office(s, option) return talk(who(s, Roles.onDuty('driver') and 'you are on duty as a driver' or 'looks for drivers'), option) end
local function guests(s) local out = {}; for _, w in ipairs(Here.list(s)) do if w.note:find('^wants to go to ') then out[#out + 1] = w end end; return out end
check('off duty nobody waits', #guests(stations[1]), 0)
player.cabin_cap = 0; office(stations[1], 1)
check('a driver needs a cabin', Roles.onDuty('driver'), false)
player.cabin_cap = 4; office(stations[1], 1)
check('on duty', Roles.onDuty('driver'), true)
check('passengers wait', #guests(stations[1]) >= 1 and #guests(stations[1]) <= 2, true)
check('the same a moment later', guests(stations[1])[1].char, guests(stations[1])[1].char)
check('a rank without work', Roles.rankName('driver') .. ', ' .. Roles.pointsLine('driver'), 'New driver, 0 points, Driver at 100')

-- One ride. 'how' may say the wish, what happens, and how long it takes
local function ride(how)
	local station, g = stations[1], nil
	if how.fresh ~= false then Game.time = Game.time + 2 * DAY end
	Docked = station
	for _ = 1, 50 do
		g = guests(station)[1]
		if g then break end
		Game.time = Game.time + 3 * 3600
	end
	talk(g); talk(g, 1)
	local m = missions[#missions]
	if how.wish ~= nil then m.wish = how.wish or nil end
	if how.far ~= nil then m.far = how.far or nil end
	if how.to then m.location, m.destination = how.to.path, how.to.path end
	if how.hit then event('onShipHit', player, {}) end
	if how.hull then player.hull = player.hull - how.hull end
	Game.time = Game.time + (how.hours or 1) * 3600
	if how.stop then dock(stations[1]) end
	money = 0
	dock(goes(m))
	return Deeds.find({ role = 'driver' }, 1)[1], m
end
local d, m = ride { wish = false, far = false }
check('a ride without a wish', d.kind .. d.happy .. d.why[1] .. d.points, 'Ride4on_time10')
check('paid', money, m.reward)
check('nobody is left in the cabin', #cabin, 0)
check('the third ride the same day', (function() ride { wish = false, far = false, to = stations[2] }
	ride { fresh = false, wish = false, far = false, to = stations[2] }; return ride({ fresh = false, wish = false, far = false, to = stations[2] }).points end)(), 5)
d = ride { wish = 'quiet', far = false }
check('a wish that is kept', d.happy .. Deeds.words(d) .. d.points, '5delighted: you did as they asked15')
d = ride { wish = 'quiet', hit = true, far = false }
check('not quiet', d.happy .. Deeds.words(d) .. d.points, '2disappointed: the flight was not quiet5')
d = ride { wish = 'gentle', hull = 5, far = true }
check('not gentle, but far', d.why[1] .. d.points, 'broke_gentle10')
d = ride { wish = 'direct', stop = true }
check('not direct', d.why[1], 'broke_direct')
d, m = ride { wish = 'hurry', hours = 1000, far = false }
check('late', d.result .. d.happy .. d.points, 'late20')
check('late pays half', math.abs(money - m.reward / 2) <= 5, true)
player.hull = 100

-- The rating
local rating, n = Roles.rating('driver')
check('the rating is the average', string.format('%.2f of %d', rating, n), string.format('%.2f of %d', (4 * 4 + 5 + 2 * 4) / 9, 9))
check('in words', Roles.ratingLine('driver'):match('^Rating %d%.%d of 5, from 9 clients$') ~= nil, true)

-- Ranks
for _, x in ipairs { { 0, 0 }, { 99, 0 }, { 100, 1 }, { 399, 1 }, { 400, 2 }, { 1200, 3 }, { 3000, 4 }, { 7000, 5 }, { 99999, 5 } } do check('rank at ' .. x[1], Roles.rankAt(x[1]), x[2]) end
local said1
for _ = 1, 30 do
	if Roles.rank('driver') > 0 then break end
	ride { wish = 'quiet', far = false }
	said1 = table.concat(heard, '|')
end
check('a new rank is said', said1:find('You have a new rank: Driver.', 1, true) ~= nil, true)
check('and stands in the Log Book', (function() for i = #log, 1, -1 do if log[i].text == 'You have a new rank: Driver.' then return true end end end)(), true)
check('the page', Roles.pages()[1][1], 'Driver:')
local before = Roles.points('driver')
ride { wish = 'quiet', hit = true, hours = 1000 }
check('points never fall', Roles.points('driver') >= before, true)

-- A call by radio, from rank 1 on, one at a time
event('onLeaveSystem', player)
Game.time = Game.time + 3 * DAY; heard = {}
Rides.radio(); check('no call at a station', #heard, 0)
player.state = 'FLYING'
Rides.radio(); check('a call', heard[1]:find('Are you the driver on duty? I am at ', 1, true) ~= nil, true)
Game.time = Game.time + 1.5 * DAY
Rides.radio(); check('one at a time', #heard, 1)
local from = heard[1]:match('I am at (%w+)')
for _, s in ipairs(stations) do if s.label == from then check('who called waits there', #guests(s) >= 1, true) end end
Game.time = Game.time + DAY; office(stations[1], 2)
Rides.radio(); check('off duty is silence', #heard, 1)
player.state = 'DOCKED'; office(stations[1], 1)

-- A passenger who is brought nowhere, and a lost ship
local function take() Docked = stations[1]; Game.time = Game.time + 2 * DAY; local g; repeat Game.time = Game.time + DAY / 2; g = guests(stations[1])[1] until g; talk(g); talk(g, 1); return missions[#missions] end
m = take(); m.location = stations[3].path; Game.time = m.due + 1; dock(stations[2])
check('too late and elsewhere', Deeds.find(nil, 1)[1].result .. #missions .. #cabin, 'failed00')
m = take(); Game.time = Game.time + 60; event('onPlayerShipLost')
check('ship lost', Deeds.find(nil, 1)[1].result .. tostring(Deeds.find(nil, 1)[1].happy) .. #missions, 'ship_lostnil0')
m = take(); check('a full cabin', (function() player.cabin_cap = #cabin; Game.time = Game.time + 2 * DAY; talk(guests(stations[1])[1], 1); return said end)(), 'There is no free place in your cabins. What a pity.')
player.cabin_cap = 4

-- Saved with the game
local kept = { Roles = copy(saved.Roles[1]()), Rides = copy(saved.Rides[1]()), Deeds = copy(saved.Deeds[1]()) }
before = Roles.points('driver')
event('onGameEnd'); event('onGameStart')
check('a new game begins without points', Roles.points('driver') .. tostring(Roles.onDuty('driver')) .. #Roles.pages(), '0false0')
event('onGameEnd'); for name, data in pairs(kept) do saved[name][2](data) end; event('onGameStart')
check('loaded', Roles.points('driver') .. tostring(Roles.onDuty('driver')), before .. 'true')
event('onGameEnd'); saved.Roles[2]({}); saved.Rides[2]({}); event('onGameStart')
check('a game from before this script', Roles.points('driver') .. #guests(stations[1]), '00')

-- Regular passengers and groups, from rank 2 on
newGame(); office(stations[1], 1)
saved.Roles[1]().points.driver = 400
local again, groups = false, false
for _ = 1, 60 do
	local g; repeat Game.time = Game.time + DAY / 2; g = guests(stations[1])[1] until g
	talk(g); again = again or said:find('It is you again', 1, true) ~= nil; groups = groups or said:find('We are %d') ~= nil
	talk(g, 1); local m = missions[#missions]; m.wish = 'quiet'; dock(goes(m)); Docked = stations[1]
end
check('regular passengers', again, true)
check('groups', groups, true)

-- The numbers
check('six ranks, rising', #N.ranks == 6 and (function() for i = 2, 6 do if N.ranks[i] <= N.ranks[i - 1] then return false end end return true end)(), true)
check('five feelings', #N.happy, 5)

-- The rules for the files
local Check = require 'modules.StoryMissions.Check'
local function problems(change)
	local def = json(read('data/missions/errands/chess-rematch.json'))
	change(def)
	return #Check.problems(def, true)
end
check('the file is good', problems(function() end), 0)
check('after itself', problems(function(d) d.after = d.id end), 1)
check('station:before without after', problems(function(d) d.after, d.if_unhappy = nil, nil end), 1)
check('if_unhappy without after', problems(function(d) d.after, d.stops[1].place = nil, 'station:other' end), 1)
check('if_unhappy without the place', problems(function(d) d.if_unhappy = 'No.' end), 1)
check('station:before later', problems(function(d) d.stops[2] = d.stops[1]; d.stops[1] = { place = 'station:other', message = 'a' } end), 1)
local ids, lost = {}, 0
for _, f in ipairs(stub.FileSystem.ReadDirectory()) do local d = json(read('data/missions/errands/' .. f.name)); ids[d.id] = d end
for _, d in pairs(ids) do if d.after and not (ids[d.after] and ids[d.after].client.name == d.client.name) then lost = lost + 1 end end
check('each chapter follows a mission of the same client', lost, 0)

print(string.format('%s  %d checks of the people who remember, %d failed', failures == 0 and 'PASS' or 'FAIL', checks, failures))
os.exit(failures == 0 and 0 or 1)
