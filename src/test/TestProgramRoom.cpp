// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs28 -- CustomCodeDoc/change-sets/cs28-ship-computer.md
// The room of the ship computer: bad programs are stopped, quickly, and the program that comes with the ship decides well.

#include "Json.h"
#include "doctest/doctest.h"
#include "shipcomputer/ProgramRoom.h"

#include <algorithm>
#include <chrono>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>

namespace {
	using Result = ProgramRoom::Result;

	const Json SHIP = { { "hull", 100 }, { "shields", 100 }, { "attacked", false }, { "missile_near", false } };

	Json Ship(const Json &changes)
	{
		Json ship = SHIP;
		ship.update(changes);
		return ship;
	}

	// 'count' ships, the first one farthest away
	Json Tracks(int count, bool hostile = true)
	{
		Json tracks = Json::array();
		for (int i = 1; i <= count; i++)
			tracks.push_back({ { "id", "ship:" + std::to_string(i) }, { "hostile", hostile }, { "distance", 5000 - 100 * i }, { "closing", 20 }, { "hull", 100 }, { "shields", 100 }, { "bearing", 10 }, { "age", 0.3 }, { "error", 0 }, { "kind", "Pumpkinseed" } });
		return tracks;
	}

	std::string CarefulFighter()
	{
		std::ifstream file("data/programs/careful-fighter.lua");
		std::stringstream text;
		text << file.rdbuf();
		return text.str();
	}

	ProgramRoom::Limits Limits(int steps, size_t memory)
	{
		ProgramRoom::Limits limits;
		limits.steps = steps;
		limits.memory = memory;
		return limits;
	}

	// What look() says with order.tell
	std::vector<std::string> Told(const std::string &body, ProgramRoom::Limits limits = Limits(2000, 1 << 20))
	{
		ProgramRoom room(limits);
		Result result = room.Load("function look()\n" + body + "\nend");
		if (result.problem.empty()) result = room.Look(SHIP, Tracks(3));
		if (!result.problem.empty()) return { "line " + std::to_string(result.line) + ": " + result.problem };
		std::vector<std::string> out;
		for (const auto &order : result.orders) out.push_back(order.value);
		return out;
	}
} // namespace

TEST_CASE("Ship computer: bad programs are stopped before a player notices")
{
	struct Bad {
		const char *name, *text;
	};
	const Bad all[] = {
		{ "endless loop", "function look() while true do end end" },
		{ "endless loop while it is loaded", "while true do end" },
		{ "a function that catches the stop", "function look() while true do pcall(function() while true do end end) end end" },
		{ "a loop in a clean-up function", "function look() setmetatable({}, { __gc = function() while true do end end }) end" },
		{ "a slow text search", "function look() local s = ('a'):rep(30000); s:find(('a*'):rep(30) .. 'b') end" },
		{ "a text that doubles", "function look() local s = 'x' while true do s = s .. s end end" },
		{ "many long texts", "function look() local s = '' for i = 1, 900 do s = s .. 'x' end while true do local t = s .. 'y' end end" },
		{ "comparing long texts", "function look() local s, t = '', '' for i = 1, 900 do s = s .. 'x' t = t .. 'x' end while true do local b = s < t end end" },
		{ "a table that grows", "function look() local t = {} while true do t[#t + 1] = {} end end" },
		{ "memory nearly full, then garbage", "local t = {} for i = 1, 1000 do t[i] = { i } end function look() while true do local g = { {}, {} } end end" },
		{ "a function that calls itself", "function look() look() end" },
		{ "one that keeps values while it calls itself", "local function f(n) local a, b, c = {}, {}, {} return f(n + 1) + n end function look() f(1) end" },
		{ "a call without an end that needs no room", "local function f() return f() end function look() f() end" },
		{ "more and more arguments", "local function f(...) return f(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, ...) end function look() f() end" },
		{ "inserting at the front", "local t = {} function look() while true do table.insert(t, 1, 0) end end" },
		{ "removing from the front", "function look() local t = {} for i = 1, 500 do t[i] = i end while true do table.remove(t, 1) table.insert(t, 1) end end" },
		{ "sorting for ever", "function look() local t = {} for i = 1, 500 do t['k' .. i] = i end while true do pairs(t) end end" },
		{ "a coroutine", "function look() coroutine.wrap(function() while true do end end)() end" },
		{ "a file", "function look() io.open('/etc/passwd') end" },
		{ "the system", "function look() os.execute('true') end" },
		{ "a module", "function look() require 'Game' end" },
		{ "the debug functions", "function look() debug.sethook() end" },
		{ "loading more text", "function look() load('while true do end')() end" },
		{ "the functions of a text", "function look() local f = ('x').dump end" },
		{ "Lua's own store", "function look() local r = _G.package.loaded end" },
		{ "compiled Lua", "\x1bLua" },
		{ "many orders", "function look() while true do order.ecm() end end" },
		{ "a text that is no program", "this is no program" },
		{ "deep brackets", "function look() return ((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((1 end" },
		{ "no function look", "local x = 1" },
	};
	// Ten times the steps that the game allows
	for (const Bad &bad : all) {
		CAPTURE(bad.name);
		const auto start = std::chrono::steady_clock::now();
		ProgramRoom room(Limits(20000, 1 << 20));
		Result result = room.Load(bad.text);
		if (result.problem.empty()) result = room.Look(SHIP, Tracks(3));
		const double ms = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - start).count();
		CHECK_FALSE(result.problem.empty());
		CHECK(result.orders.empty());
		CHECK(ms < 100);
		MESSAGE(std::string(bad.name) << ": line " << result.line << ", " << result.problem << " (" << ms << " ms, " << result.steps << " steps)");
	}
}

TEST_CASE("Ship computer: a program finds only the words that it may use")
{
	// Every name in the room, and in its tables. A new one has to be added here on purpose
	ProgramRoom room(Limits(2000, 1 << 20));
	REQUIRE(room.Load("function look() local names = '' for k in pairs(_ENV) do names = names .. k .. ' ' end "
					  "order.tell(names) names = '' for k in pairs(math) do names = names .. k .. ' ' end order.tell(names) end")
				.problem.empty());
	const Result result = room.Look(SHIP, Tracks(1));
	CHECK(result.problem == "");
	REQUIRE(result.orders.size() == 2);
	CHECK(result.orders[0].value == "ipairs look math memory order pairs port ship table tonumber tostring tracks type ");
	CHECK(result.orders[1].value == "abs atan2 ceil cos floor huge max min pi sin sqrt ");
}

TEST_CASE("Ship computer: moving values in a table costs steps")
{
	const auto steps = [](const char *body) {
		ProgramRoom room(Limits(20000, 1 << 20));
		REQUIRE(room.Load(std::string("local t = {} for i = 1, 100 do t[i] = i end function look() ") + body + " end").problem.empty());
		return room.Look(SHIP, Json::array()).steps;
	};
	CHECK(steps("table.insert(t, 1, 0)") - steps("table.insert(t, 101, 0)") == 100);
	CHECK(steps("table.remove(t, 1)") - steps("table.remove(t, 100)") == 99);
	CHECK(steps("pairs(t)") - steps("pairs({})") >= 99);

	CHECK(Told("local t = { 1, 2, 3 } table.insert(t, 2, 9) table.insert(t, 8) order.tell(t[1] .. t[2] .. t[3] .. t[4] .. t[5])") == std::vector<std::string>{ "19238" });
	CHECK(Told("local t = { 1, 2, 3 } local x = table.remove(t, 1) local y = table.remove(t) order.tell(x .. y .. #t .. t[1])") == std::vector<std::string>{ "1312" });
	CHECK(Told("table.insert({}, 5, 1)") == std::vector<std::string>{ "line 2: table.insert: there is no such place" });
}

TEST_CASE("Ship computer: functions that call each other have a limit")
{
	const std::string text = "local function f(n) if n == 0 then return 0 end return 1 + f(n - 1) end order.tell(tostring(f(";
	CHECK(Told(text + "40)))") == std::vector<std::string>{ "40" });
	CHECK(Told(text + "60)))") == std::vector<std::string>{ "line 2: functions call each other too deep" });
}

TEST_CASE("Ship computer: pairs always goes in the same order")
{
	const std::string body = "local t = {} for _, k in ipairs { 'pear', 'fig', 'apple', 'a much longer name than forty letters, which Lua keeps in another way' } do t[k] = 1 end "
							 "t[true], t[false], t[2.5], t[-1], t[10], t[1] = 1, 1, 1, 1, 1, 1 local s = '' for k in pairs(t) do s = s .. (type(k) == 'string' and k:sub(1, 5) or tostring(k)) .. ' ' end order.tell(s)";
	// A text has no functions in the room, so this has to stop
	CHECK(Told(body)[0].find("attempt to index") != std::string::npos);

	std::string plain = body;
	plain.replace(plain.find("(type(k) == 'string' and k:sub(1, 5) or tostring(k))"), 52, "tostring(k)");
	const std::vector<std::string> first = Told(plain);
	REQUIRE(first.size() == 1);
	CHECK(first[0].substr(0, 44) == "-1 1 2.5 10 a much longer name than forty le");
	for (int i = 0; i < 20; i++) CHECK(Told(plain) == first);

	// Changes on the way: what is gone does not come, and what is new does not either
	CHECK(Told("local t, s = { a = 1, b = 2, c = 3 }, '' for k, v in pairs(t) do s = s .. k .. v t.b = nil t.d = 4 end order.tell(s)") == std::vector<std::string>{ "a1c3" });
	CHECK(Told("for k in pairs({ [{}] = 1 }) do end") == std::vector<std::string>{ "line 2: pairs: only numbers, texts, true and false can be keys" });
}

TEST_CASE("Ship computer: memory lasts from look to look, a mistake ends only one look")
{
	ProgramRoom room(ProgramRoom::Limits{});
	REQUIRE(room.Load("port.tracks = 5 function look() memory.n = (memory.n or 0) + 1 order.ecm() if memory.n == 2 then local x = ship.nothing.there end order.tell(tostring(memory.n)) end").problem == "");
	Result one = room.Look(SHIP, Tracks(1)), two = room.Look(SHIP, Tracks(1)), three = room.Look(SHIP, Tracks(1));
	CHECK(one.orders.size() == 2);
	CHECK(one.tracks == 5);
	CHECK(two.problem == "attempt to index field 'nothing' (a nil value)");
	CHECK(two.line == 1);
	CHECK(two.orders.empty());
	REQUIRE(three.orders.size() == 2);
	CHECK(three.orders[1].value == "3");
}

TEST_CASE("Ship computer: a program that is too large does not load, and one that grows too large is stopped")
{
	CHECK(ProgramRoom(Limits(2000, 1000)).Load(CarefulFighter()).problem == "the program and what it keeps need more memory than the computer has");

	ProgramRoom room(ProgramRoom::Limits{});
	REQUIRE(room.Load("function look() memory[#memory + 1] = { 1, 2, 3, 4 } end").problem == "");
	int looks = 0;
	while (looks < 100 && room.Look(SHIP, Json::array()).problem.empty()) looks++;
	CHECK(looks > 5);
	CHECK(looks < 60);
}

TEST_CASE("Ship computer: Careful fighter fights, runs, and jams missiles")
{
	ProgramRoom room(ProgramRoom::Limits{});
	const Result loaded = room.Load(CarefulFighter());
	REQUIRE(loaded.problem == "");
	CHECK(loaded.memory < 4096);

	CHECK(room.Look(SHIP, Tracks(3, false)).orders.empty()); // nobody has attacked
	const Result fight = room.Look(Ship({ { "attacked", true } }), Tracks(3));
	REQUIRE(fight.orders.size() == 1);
	CHECK(fight.orders[0].name == "attack");
	CHECK(fight.orders[0].value == "ship:3"); // the nearest
	CHECK(room.Look(Ship({ { "attacked", true } }), Tracks(3)).orders.empty()); // it goes on

	Json worse = Tracks(3); // than we are, at first
	for (Json &track : worse) track["shields"] = 0;
	CHECK(room.Look(Ship({ { "attacked", true }, { "shields", 0 }, { "hull", 80 } }), Tracks(3)).orders.empty()); // the hull is still good
	CHECK(room.Look(Ship({ { "attacked", true }, { "shields", 28 }, { "hull", 65 } }), worse).orders.empty()); // it is not losing
	const Result run = room.Look(Ship({ { "attacked", true }, { "shields", 28 }, { "hull", 65 }, { "missile_near", true } }), Tracks(3));
	REQUIRE(run.orders.size() == 2);
	CHECK(run.orders[0].name == "ecm");
	CHECK(run.orders[1].name == "escape");
	CHECK(run.orders[1].why == "hull 65%, and the enemy is better off");
	CHECK(room.Look(Ship({ { "shields", 90 } }), Tracks(3)).orders.empty()); // it goes on running

	for (int ships : { 1, 3, 10 }) {
		int most = 0;
		size_t memory = 0;
		for (int shields : { 100, 20 }) {
			for (bool missile : { false, true }) {
				ProgramRoom fresh(ProgramRoom::Limits{});
				fresh.Load(CarefulFighter());
				const Result result = fresh.Look(Ship({ { "attacked", true }, { "shields", shields }, { "hull", shields }, { "missile_near", missile } }), Tracks(ships));
				most = std::max(most, result.steps);
				memory = std::max(memory, result.memory);
			}
		}
		MESSAGE("Careful fighter, " << ships << " ships: at most " << most << " steps, " << memory << " bytes");
		CHECK(most < 200);
	}
}

// ---------------------------------------------------------------------------------------------------------------------
// FORK: cs43 -- CustomCodeDoc/change-sets/cs43-ai-programs.md
// The manual that the AI reads before it writes a program

namespace {
	std::string Page(const std::string &name)
	{
		std::ifstream file("business-brain/computer/" + name + ".md");
		std::stringstream text;
		text << file.rdbuf();
		return text.str();
	}

	std::vector<std::string> Programs(const std::string &page)
	{
		std::vector<std::string> found;
		const std::string begin = "```lua\n", end = "```";
		for (size_t at = page.find(begin); at != std::string::npos; at = page.find(begin, at)) {
			at += begin.size();
			const size_t stop = page.find(end, at);
			found.push_back(page.substr(at, stop - at));
			at = stop + end.size();
		}
		return found;
	}
} // namespace

TEST_CASE("Ship computer: every program in the AI's manual works")
{
	int count = 0;
	for (const char *name : { "start", "words", "examples" }) {
		const std::string page = Page(name);
		REQUIRE_MESSAGE(!page.empty(), name);
		for (const std::string &program : Programs(page)) {
			ProgramRoom room(ProgramRoom::Limits{});
			CAPTURE(program);
			REQUIRE(room.Load(program).problem == "");
			for (int hull : { 100, 60, 20 }) {
				for (int ships : { 0, 1, 3 }) {
					const Result result = room.Look(Ship({ { "attacked", ships > 0 }, { "shields", hull / 2 }, { "hull", hull }, { "missile_near", ships == 3 }, { "fuel", 90 }, { "time", 100 - hull } }), Tracks(ships));
					CHECK(result.problem == "");
				}
			}
			count++;
		}
	}
	CHECK(count >= 4);
}

TEST_CASE("Ship computer: the AI's manual has every word of a program")
{
	const std::string page = Page("words");
	const std::string list = "local function add(name, t) for k, v in pairs(t) do memory[#memory + 1] = name .. k end end\n"
							 "add('order.', order) add('port.', port) add('math.', math) add('table.', table)\n"
							 "function look() local i = ship.time for n = i, i + 3 do if memory[n] then order.tell(memory[n]) end end end";
	ProgramRoom room(Limits(20000, 1 << 20));
	REQUIRE(room.Load(list).problem == "");
	int words = 0;
	for (int i = 1; i < 200; i += 4) {
		for (const ProgramRoom::Order &order : room.Look(Ship({ { "time", i } }), Tracks(0)).orders) {
			CHECK_MESSAGE(page.find(order.value) != std::string::npos, order.value);
			words++;
		}
	}
	CHECK(words >= 19);
	for (const char *word : { "ipairs", "pairs", "type", "tostring", "tonumber" }) CHECK_MESSAGE(page.find("`" + std::string(word) + "`") != std::string::npos, word);
}
