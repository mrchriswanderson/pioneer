// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs13 -- CustomCodeDoc/change-sets/cs13-rule-language.md
// The language of the ship computer (Program.lua): every mistake is named with its line, the cost is right, and a program does what its text says.

#include "doctest/doctest.h"
#include "lua/LuaJson.h"

#include <random>
#include <string>
#include <vector>

namespace {
	const char *Example = R"(program Careful fighter

always
    when missile near: use ecm
    when hull < 25: jump away

mode watch                          # it begins in the first mode
    when attacked and enemies > 2: go to run
    when attacked: go to fight

mode fight
    do attack nearest
    when shields < 30 or hull < 50: go to run
    when no enemies for 10 s: go to watch

mode run
    do escape to station
    when no enemies for 60 s: go to watch
)";

	// A program without mistakes. The added lines begin with line 4, in the mode 'watch'
	std::string With(const std::string &lines) { return "program Test\nmode watch\nwhen attacked: go to run\n" + lines + "\nmode run\nwhen no enemies: go to watch\n"; }

	struct Computer {
		lua_State *l = luaL_newstate();
		Computer()
		{
			luaL_openlibs(l);
			if (luaL_dofile(l, "data/modules/ShipComputer/Program.lua")) FAIL(lua_tostring(l, -1));
			lua_setglobal(l, "Program");
			// say(result) makes one line of text for each problem or warning
			Run(R"(function say(list) local out = {} for _, p in ipairs(list) do out[#out + 1] = p.line .. ': ' .. p.text end return table.concat(out, '\n') end)");
		}
		~Computer() { lua_close(l); }

		void Run(const char *code)
		{
			if (luaL_dostring(l, code)) FAIL(lua_tostring(l, -1));
		}

		std::string Ask(const std::string &program, const char *code)
		{
			lua_pushlstring(l, program.data(), program.size());
			lua_setglobal(l, "text");
			if (luaL_dostring(l, code)) return std::string("stopped: ") + lua_tostring(l, -1);
			const char *s = lua_tostring(l, -1);
			const std::string out = s ? s : "nil";
			lua_settop(l, 0);
			return out;
		}

		std::string Problems(const std::string &program) { return Ask(program, "local r = Program.check(text) assert(r.ok == (r.program ~= nil) and r.ok == (#r.problems == 0)) return say(r.problems)"); }
		std::string Warnings(const std::string &program) { return Ask(program, "return say(Program.check(text, { ecm = false, hyperdrive = false }).warnings)"); }
	};
} // namespace

TEST_CASE("Ship computer: the example of the design is read and counted")
{
	Computer c;
	CHECK(c.Problems(Example) == "");
	CHECK(c.Ask(Example, "return say(Program.check(text, { ecm = true, hyperdrive = true }).warnings)") == "");
	// 5 readings of 10 steps and one order of 20, in the mode 'fight'. A flight computer does 100 steps in a second
	CHECK(c.Ask(Example, "local r = Program.check(text, { speed = 100 }) return r.steps .. ' ' .. r.seconds") == "70 0.7");
	CHECK(c.Ask(Example, "local r = Program.check(text) return r.words") == "67");
	CHECK(c.Ask(Example, "return tostring(Program.check(text, { memory = 67 }).ok)") == "true");
	CHECK(c.Ask(Example, "return say(Program.check(text, { memory = 60 }).problems)").find("7 too long") != std::string::npos);
	CHECK(c.Ask(With("when distance<4km and closing>50m/s:use ecm"), "return Program.check(text).words") == c.Ask(With("when distance < 4 km and closing > 50 m/s: use ecm"), "return Program.check(text).words"));
	CHECK(c.Ask(Example, "local a = Program.check(text) local b = Program.check((text:gsub('\\n', ' # a long note, for free\\r\\n'):upper():gsub('CAREFUL FIGHTER', 'x'))) return tostring(b.ok and b.words == a.words - 1)") == "true");
}

TEST_CASE("Ship computer: every mistake is named with its line and what would be right")
{
	Computer c;
	const auto refused = [&](const std::string &program, const char *line, const char *words) {
		CAPTURE(program);
		const std::string problems = c.Problems(program);
		CAPTURE(problems);
		CHECK(problems.find("stopped") == std::string::npos);
		CHECK(problems.find(line) == 0);
		CHECK(problems.find(words) != std::string::npos);
	};
	refused("", "1:", "empty");
	refused("  \n \n", "1:", "empty");
	refused(std::string(20000, 'x'), "1:", "At most");
	refused("mode watch\nwhen attacked: jump away\n", "1:", "first line");
	refused("program A\n", "2:", "no mode");
	refused(With("program B"), "4:", "second 'program'");
	// Conditions
	refused(With("when shield < 30: go to run"), "4:", "'shields'");
	refused(With("when hul < 30: go to run"), "4:", "'hull'");
	refused(With("when enemy > 2: go to run"), "4:", "'enemies'");
	refused(With("when banana < 30: go to run"), "4:", "'distance'"); // all that there is
	refused(With("when hull: go to run"), "4:", "is a number");
	refused(With("when missile near > 1: go to run"), "4:", "no missile near");
	refused(With("when hull < 30 km: go to run"), "4:", "percentage");
	refused(With("when distance < 4: go to run"), "4:", "4 km or 800 m");
	refused(With("when hull < : go to run"), "4:", "percentage");
	refused(With("when hull < 3.4.5: go to run"), "4:", "percentage");
	refused(With("when hull < 0x10: go to run"), "4:", "percentage");
	refused(With("when enemies > 1.5: go to run"), "4:", "whole number");
	refused(With("when hull = 30: go to run"), "4:", "Use < or >");
	refused(With("when hull != 30: go to run"), "4:", "not a comparison");
	refused(With("when kind = natrix: go to run"), "4:", "kind is");
	refused(With("when hull < 30 and shields < 30 or fuel < 5: go to run"), "4:", "two rules");
	refused(With("when (hull < 30): go to run"), "4:", "no brackets");
	refused(With("when hull < 30 and: go to run"), "4:", "missing");
	refused(With("when hull < 30 for 10: go to run"), "4:", "for 10 s");
	refused(With("when hull < 30 for 5000 s: go to run"), "4:", "at most 3600");
	refused(With("when speed unknown: go to run"), "4:", "nothing is called 'speed'");
	// Orders
	refused(With("when hull < 30 go to run"), "4:", "needs a ':'");
	refused(With("when hull < 30:"), "4:", "what to do");
	refused(With("when hull < 30: escape to station"), "4:", "after 'do'");
	refused(With("when hull < 30: use emc"), "4:", "'use ecm'");
	refused(With("when hull < 30: tell run"), "4:", "between quotes");
	refused(With("when hull < 30: tell \"\""), "4:", "1 to 100");
	refused(With("when hull < 30: go to ruin"), "4:", "'run'");
	refused(With("when hull < 30: go to watch"), "4:", "already");
	refused(With("do jump away"), "4:", "in a rule");
	refused(With("do attack nearst"), "4:", "'attack nearest'");
	refused(With("do wait\ndo hold"), "5:", "second 'do'");
	// Shape
	refused(With("if hull < 30: go to run"), "4:", "'when'");
	refused(With("mode run now"), "4:", "one word");
	refused(With("mode watch"), "4:", "already, in line 2");
	refused(With("always now\nwhen hull < 20: jump away"), "4:", "lines below");
	refused(With("always\nalways"), "5:", "second 'always'");
	refused("program A\nwhen attacked: jump away\nmode watch\n", "2:", "below 'always' or a mode");
	refused("program A\nalways\ndo hold\nmode watch\n", "3:", "belongs in a mode");
	refused(With("when h\xc3\xbcll < 30: go to run"), "4:", "plain letters");
	refused(With(std::string("when hull < 30\0: go to run", 26)), "4:", "plain letters");
	refused(With("mode lonely"), "4:", "nothing leads to the mode 'lonely'");

	// All of them, not only the first
	CHECK(c.Problems(With("when hul < 30: go to run\nwhen hull < 30: use emc\ndo nothing")) .find("\n5:") != std::string::npos);
	CHECK(c.Problems(With("when hul < 30: use emc")).find("'use ecm'") != std::string::npos);
}

TEST_CASE("Ship computer: rules that can never fit")
{
	Computer c;
	const auto never = [&](const char *rules, const char *line) {
		CAPTURE(rules);
		const std::string problems = c.Problems(With(rules));
		CAPTURE(problems);
		CHECK(problems.find(line) == 0);
		CHECK((problems.find("never") != std::string::npos));
	};
	const auto fine = [&](const char *rules) {
		CAPTURE(rules);
		CHECK(c.Problems(With(rules)) == "");
	};
	never("when hull < 50: go to run\nwhen hull < 20: jump away", "5:");
	never("when hull < 50: go to run\nwhen hull < 50: go to run", "5:");
	never("when hull < 20 and hull > 50: go to run", "4:");
	never("when hull > 100: go to run", "4:");
	never("when shields < 0: go to run", "4:");
	never("when no enemies and enemies > 2: go to run", "4:");
	never("when enemies > 1 and enemies < 2: go to run", "4:");
	never("when missile near and no missile near: go to run", "4:");
	never("when distance unknown and distance < 4 km: go to run", "4:");
	never("when kind is wave and kind is natrix: go to run", "4:");
	never("when attacked and hull < 30: go to run", "4:"); // line 3 is 'when attacked'
	never("when hull < 50 or shields < 50: go to run\nwhen shields < 20 and fuel < 5: jump away", "5:");
	never("when distance < 4 km: go to run\nwhen distance < 4000 m: jump away", "5:");
	fine("when hull < 20: go to run\nwhen hull < 50: jump away");
	fine("when hull < 50: use ecm\nwhen hull < 20: jump away"); // the ECM can fail, and then the next rule gets its turn
	fine("when hull < 50 for 10 s: go to run\nwhen hull < 20: jump away");
	fine("when hull < 50: go to run\nwhen hull <= 50: jump away");
	fine("when hull < 50 and shields < 50: go to run\nwhen hull < 20: jump away");
	fine("when distance < 4 km: go to run\nwhen distance unknown: jump away");
	fine("when kind is natrix: go to run\nwhen kind is not natrix: jump away");
	fine("when closing < -50 m/s: jump away");
	// In 'run' the first rule does nothing, so the second gets its turn there
	CHECK(c.Problems("program A\nalways\nwhen hull < 50: go to run\nwhen hull < 20: jump away\nmode watch\nmode run\nwhen no enemies: go to watch\n") == "");
	CHECK(c.Problems("program A\nalways\nwhen hull < 50: go to run\nwhen hull < 20: go to run\nmode watch\nmode run\nwhen no enemies: go to watch\n").find("4:") == 0);
}

TEST_CASE("Ship computer: warnings")
{
	Computer c;
	CHECK(c.Warnings(Example).find("4: there is no ECM on board") == 0);
	CHECK(c.Warnings(Example).find("5: there is no hyperdrive") != std::string::npos);
	CHECK(c.Warnings("program A\nmode a\nwhen hull < 20: tell \"Oh\"\n").find("does not notice an attack") != std::string::npos);
	CHECK(c.Warnings("program A\nmode a\ndo attack nearest\nwhen attacked: tell \"Oh\"\n").find("2: there is no way out") == 0);
}

TEST_CASE("Ship computer: a program does what its text says")
{
	Computer c;
	c.Run(R"lua(
		function load(t) local r = Program.check(t); assert(r.ok, say(r.problems)); return r.program, Program.start(r.program) end
		did = {}
		cannot = {}
		function try(act) if cannot[act.order] then return false end; did[#did + 1] = act.order; return true end
		function expect(have, want, what) if have ~= want then error(string.format('%s: %s, not %s', what, tostring(have), tostring(want)), 2) end end
	)lua");
	CHECK(c.Ask(Example, R"lua(
		local p, s = load(text)
		local see = { hull = 100, shields = 100, enemies = 0, attacked = false, ['missile near'] = false }
		local function pass(now) return Program.pass(p, s, see, try, now) end
		local order, rule = pass(0)
		expect(order, 'wait', 'at peace'); expect(rule, nil, 'at peace')
		see.attacked, see.enemies = true, 1
		order, rule = pass(1)
		expect(order, 'attack nearest', 'one enemy'); expect(rule.line, 9, 'the rule'); expect(s.mode, 'fight', 'the mode')
		see.shields = 29.9
		expect(pass(2), 'escape to station', 'weak shields')
		see.shields = 90
		expect(pass(3), 'escape to station', 'no dithering')
		-- 60 seconds without enemies, all at once
		see.enemies = 0
		expect(pass(10), 'escape to station', 'just gone'); see.enemies = 1; pass(60); see.enemies = 0
		pass(65); expect(pass(124), 'escape to station', 'not long enough'); expect(pass(125), 'wait', 'long enough')
		-- three of them
		see.enemies, see.attacked = 3, true
		expect(pass(130), 'escape to station', 'three enemies')
		-- the first rule that fits wins, and an order that fails gives the turn to the next
		see.hull, see['missile near'] = 10, true
		pass(131); expect(table.concat(did, ','), 'use ecm', 'missile first')
		cannot['use ecm'] = true
		pass(132); expect(table.concat(did, ','), 'use ecm,jump away', 'the ECM is not ready')
		-- the state can be saved: plain values only
		for k, v in pairs(s.since) do assert(type(k) == 'string' and type(v) == 'number') end
		return 'good'
	)lua") == "good");
	// What is not known is never true, and neither is its opposite
	CHECK(c.Ask(With("when distance < 4 km: tell \"near\"\nwhen distance > 4 km: tell \"far\"\nwhen kind is not wave: tell \"other\"\nwhen distance unknown: tell \"unknown\""), R"lua(
		local p, s = load(text)
		local out = {}
		local function hear(act) out[#out + 1] = act.text; return true end
		for now = 1, 5 do Program.pass(p, s, {}, hear, now) end
		Program.pass(p, s, { distance = 3000 }, hear, 6)
		Program.pass(p, s, { distance = 5000, kind = 'wave' }, hear, 7)
		Program.pass(p, s, {}, hear, 8)
		return table.concat(out, ' ')
	)lua") == "unknown near far unknown");
	CHECK(c.Ask(With("when hull < 90 and shields < 90: use ecm\nwhen fuel < 10 or cargo > 5 t: jump away"), R"lua(
		local p, s = load(text)
		did, cannot = {}, {}
		local function pass(see) Program.pass(p, s, see, try, 1) end
		pass { hull = 50, shields = 95 }; pass { hull = 50 }; expect(#did, 0, 'both are needed')
		pass { hull = 50, shields = 50 }; expect(did[1], 'use ecm', 'both')
		pass { cargo = 6 }; expect(did[2], 'jump away', 'one is enough')
		return 'good'
	)lua") == "good");
}

TEST_CASE("Ship computer: any text gets an answer")
{
	Computer c;
	const std::vector<std::string> parts = { "program", "mode", "always", "when", "do", "go to", "run", "watch", "hull", "shields", "enemies", "no", "not", "and", "or", "for", "10",
		"30", "-1", "%", "s", "km", "<", ">", "=", ":", "\n", "\n", "\n", "\"", "#", "tell", "kind is", "unknown", "attacked", "attack nearest", "jump away", "(", "\t", "%d", "%s", "[", "\\" };
	std::mt19937 dice(20261228);
	for (int i = 0; i < 3000; i++) {
		std::string text = i % 2 ? "program A\nmode watch\n" : "";
		for (int k = int(dice() % 40); k >= 0; k--)
			text += parts[dice() % parts.size()] + (dice() % 5 ? " " : "");
		const std::string answer = c.Problems(text);
		CAPTURE(text);
		REQUIRE(answer.find("stopped") == std::string::npos);
	}
	// The largest programs, also bad ones, are read quickly
	std::string large = "program A\nalways\n";
	for (int i = 0; i < 350; i++)
		large += "when hull < 9 or fuel < " + std::to_string(i % 99 + 1) + ": go to run\n";
	large += "mode watch\nmode run\nwhen no enemies: go to watch\n";
	REQUIRE(large.size() < 16000);
	CHECK(c.Ask(large, "local t = os.clock() Program.check(text) return tostring(os.clock() - t < 0.5)") == "true");
}
