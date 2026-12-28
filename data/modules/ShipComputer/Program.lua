-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs13 -- CustomCodeDoc/change-sets/cs13-rule-language.md
--
-- The language of the ship computer: it reads a program, names every mistake, counts what the program costs, and says which rule fits.
-- A program is text from a player, a stranger or an AI. Nothing here runs it as Lua, and it can only ask for the orders in the lists below.
-- This file uses nothing of the game, so that the unit tests can run it (src/test/TestShipComputer.cpp).

local M = {}

M.MAX_TEXT = 16000 -- characters. The largest computer holds 2,048 words
M.MAX_HOLD = 3600  -- seconds in 'for 10 s'
M.READ_STEPS = 10  -- for each thing that a pass reads
M.ORDER_STEPS = 20 -- for the one order that a pass gives

local INF = math.huge
local percent = { lo = 0, hi = 100, units = { [''] = 1, ['%'] = 1 }, say = 'a percentage from 0 to 100, such as 30' }

-- What a program can read. A number has limits and units, a flag is true or false
local readings = {
	['hull'] = percent, ['shields'] = percent, ['fuel'] = percent, ['gun heat'] = percent, ['target hull'] = percent, ['target shields'] = percent,
	['cargo'] = { lo = 0, hi = INF, units = { t = 1 }, say = 'tons, such as 5 t' },
	['enemies'] = { lo = 0, hi = INF, whole = true, units = { [''] = 1 }, say = 'a whole number, such as 2' },
	['distance'] = { lo = 0, hi = INF, units = { km = 1000, m = 1 }, say = 'a distance with its unit, such as 4 km or 800 m' },
	['closing'] = { lo = -INF, hi = INF, units = { ['m/s'] = 1, ['km/s'] = 1000 }, say = 'a speed with its unit, such as 50 m/s' },
	['age'] = { lo = 0, hi = INF, units = { s = 1, min = 60 }, say = 'a time with its unit, such as 5 s' },
	['kind'] = { kind = true },
	['attacked'] = { flag = true }, ['missile near'] = { flag = true },
}
local lasting = { ['attack nearest'] = true, ['attack weakest'] = true, ['escape to station'] = true, ['hold'] = true, ['wait'] = true }
local once = { ['use ecm'] = true, ['jump away'] = true }
local meant = { shield = 'shields', health = 'hull', damage = 'hull', enemy = 'enemies', missile = 'missile near', missiles = 'missile near', range = 'distance',
	['no missiles'] = 'no missile near', ecm = 'use ecm', attack = 'attack nearest', escape = 'escape to station', run = 'escape to station', jump = 'jump away',
	['if'] = 'when', ['goto'] = 'go to', temperature = 'gun heat', ['no attacked'] = 'not attacked' }

local function trim(s) return (s:gsub('^%s+', ''):gsub('%s+$', '')) end
local function plain(s) return (trim(s):gsub('%s+', ' '):lower()) end

local function sorted(t)
	local out = {}
	for k in pairs(t) do out[#out + 1] = k end
	table.sort(out)
	return out
end
local function list(t) return "'" .. table.concat(sorted(t), "', '") .. "'" end

-- How many letters differ
local function apart(a, b)
	local row = {}
	for j = 0, #b do row[j] = j end
	for i = 1, #a do
		local corner = row[0]
		row[0] = i
		for j = 1, #b do
			local above = row[j]
			row[j] = math.min(above + 1, row[j - 1] + 1, corner + (a:byte(i) == b:byte(j) and 0 or 1))
			corner = above
		end
	end
	return row[#b]
end

-- "Did you mean 'shields'?", or all the words that there are
local function hint(word, ...)
	local best, bestApart
	local all = {}
	for _, words in ipairs { ... } do
		for w in pairs(words) do
			all[w] = true
		end
	end
	if meant[word] and all[meant[word]] then best = meant[word] end
	if not best and #word <= 40 then
		for _, w in ipairs(sorted(all)) do
			local d = apart(word, w)
			if d <= math.max(1, math.floor(#w / 3)) and (not bestApart or d < bestApart) then best, bestApart = w, d end
		end
	end
	return best and string.format("Did you mean '%s'?", best) or 'There is ' .. list(all)
end

-- One condition, such as 'hull < 25'. Returns a term, or nil and what is wrong
local function readTerm(text)
	local s = plain(text)
	if s == '' then return nil, "a condition is missing" end
	if s == 'no enemies' then return { read = 'enemies', op = '<=', value = 0 } end

	local name = s:match('^(.-) unknown$')
	if name then
		if not readings[name] then return nil, string.format("nothing is called '%s'. %s", name, hint(name, readings)) end
		return { read = name, op = 'unknown' }
	end

	local other = s:match('^kind is not ([%w_%-]+)$')
	if other then return { read = 'kind', op = 'is not', value = other } end
	local kind = s:match('^kind is ([%w_%-]+)$')
	if kind and kind ~= 'not' then return { read = 'kind', op = 'is', value = kind } end

	local left, op, number, unit = s:match('^(.-)%s*([<>=!~]+)%s*(%S-)%s*([%a%%/]*)$')
	if left then
		local r = readings[left]
		if not r then return nil, string.format("nothing is called '%s'. %s", left, hint(left, readings)) end
		if r.flag then return nil, string.format("'%s' is true or false. Write '%s' or '%s'", left, left, left == 'attacked' and 'not attacked' or 'no ' .. left) end
		if r.kind then return nil, "write 'kind is coronatrix' or 'kind is not coronatrix'" end
		if op ~= '<' and op ~= '>' and op ~= '<=' and op ~= '>=' and op ~= '=' then return nil, string.format("'%s' is not a comparison. There is <, >, <= and >=", op) end
		local value = number:match('^%-?%d+%.?%d*$') and tonumber(number)
		local factor = r.units[unit]
		if not value or not factor or r.whole and value % 1 ~= 0 then return nil, string.format("'%s' is compared with %s", left, r.say) end
		if op == '=' and not r.whole then return nil, string.format("'%s' is almost never exactly %s. Use < or >", left, number) end
		return { read = left, op = op, value = value * factor }
	end

	local flag, value = s, true
	if not readings[s] then
		local no, rest = s:match('^(no) (.+)$')
		if not no then no, rest = s:match('^(not) (.+)$') end
		if no and readings[rest] and readings[rest].flag then flag, value = rest, false end
	end
	local r = readings[flag]
	if r and r.flag then return { read = flag, op = 'flag', value = value } end
	if r and r.kind then return nil, "write 'kind is coronatrix' or 'kind unknown'" end
	if r then return nil, string.format("'%s' is a number. Compare it with %s", flag, r.say) end
	return nil, string.format("'%s' is not a condition. %s", s, hint(s, readings))
end

-- The part between 'when' and ':'. Returns { terms, any, hold }, or nil and what is wrong
local function readCondition(text)
	local s = plain(text)
	local out = { terms = {}, any = false, hold = 0 }
	local rest, number, unit = s:match('^(.-) for (%S-)%s*(%a*)$')
	if rest then
		local value = number:match('^%d+%.?%d*$') and tonumber(number)
		if not value or unit ~= 's' and unit ~= 'min' then return nil, "after 'for' comes a time with its unit, such as 'for 10 s'" end
		out.hold = value * (unit == 'min' and 60 or 1)
		if out.hold <= 0 or out.hold > M.MAX_HOLD then return nil, string.format("a time after 'for' is more than 0 and at most %d s", M.MAX_HOLD) end
		s = rest
	end
	if s:find('[()]') then return nil, 'there are no brackets. Write two rules' end
	local padded = ' ' .. s .. ' '
	local both, either = padded:find(' and ', 1, true), padded:find(' or ', 1, true)
	if both and either then return nil, "'and' and 'or' in one rule can be read in two ways. Write two rules" end
	out.any = either ~= nil
	local word, from = both and ' and ' or ' or ', 1
	while true do
		local a, b = padded:find(word, from, true)
		local term, wrong = readTerm(padded:sub(from, a and a - 1 or -1))
		if not term then return nil, wrong end
		out.terms[#out.terms + 1] = term
		if not a then return out end
		from = b -- the blank at the end belongs to the next word too
	end
end

-- What a rule does. Returns { order }, { order = 'go to', mode } or { order = 'tell', text }, or nil and what is wrong
local function readAct(text)
	local s = plain(text)
	if s == '' then return nil, "after ':' comes what to do" end
	local words = trim(text):match('^[Tt][Ee][Ll][Ll]%s*"([^"]*)"$')
	if words then
		if not words:find('%S') or #words > 100 then return nil, "'tell' needs 1 to 100 characters between the quotes" end
		return { order = 'tell', text = words }
	end
	if s:match('^tell%f[%W]') then return nil, 'write tell "..." with the words between quotes' end
	local mode = s:match('^go to ([%w_%-]+)$')
	if mode then return { order = 'go to', mode = mode } end
	if s:match('^go to') then return nil, "write 'go to' and the name of one mode" end
	if once[s] then return { order = s } end
	if lasting[s] then return nil, string.format("'%s' takes time, so it belongs after 'do' in a mode. Here write 'go to' and that mode", s) end
	return nil, string.format("'%s' is not an order. %s", s, hint(s, once, { ['go to <mode>'] = true, ['tell "..."'] = true }))
end

-- The rest of the line after a '#' is a note, but not between quotes
local function withoutNote(line)
	local quoted = false
	for i = 1, #line do
		local c = line:sub(i, i)
		if c == '"' then quoted = not quoted elseif c == '#' and not quoted then return line:sub(1, i - 1) end
	end
	return line
end

-- Each word and each number takes one place in the memory, with or without blanks around it
local function countWords(line)
	line = line:gsub('m/s', 'mps'):gsub('%f[%w_](%d[%d%.]*)(%a)', '%1 %2')
	local n = 0
	for _ in line:gmatch('[%w_][%w_%.%-]*') do n = n + 1 end
	return n
end

--
-- What can never happen. A condition is a list of cases, and each case says for each reading which values fit.
--

local function limit(r, t)
	local lo, hi, loOpen, hiOpen = r.lo, r.hi, false, false
	local v = t.value
	if t.op == '<' then hi, hiOpen = v, true elseif t.op == '<=' then hi = v elseif t.op == '>' then lo, loOpen = v, true elseif t.op == '>=' then lo = v else lo, hi = v, v end
	if r.whole then
		if hiOpen then hi, hiOpen = hi - 1, false end
		if loOpen then lo, loOpen = lo + 1, false end
	end
	return { lo = math.max(lo, r.lo), hi = math.min(hi, r.hi), loOpen = loOpen and lo >= r.lo, hiOpen = hiOpen and hi <= r.hi }
end

local function meet(a, b)
	local out = { lo = math.max(a.lo, b.lo), hi = math.min(a.hi, b.hi) }
	out.loOpen = a.loOpen and a.lo == out.lo or b.loOpen and b.lo == out.lo or false
	out.hiOpen = a.hiOpen and a.hi == out.hi or b.hiOpen and b.hi == out.hi or false
	return out
end
local function empty(a) return a.lo > a.hi or a.lo == a.hi and (a.loOpen or a.hiOpen) end
local function within(a, b)
	return (a.lo > b.lo or a.lo == b.lo and (a.loOpen or not b.loOpen)) and (a.hi < b.hi or a.hi == b.hi and (a.hiOpen or not b.hiOpen))
end

-- One case from terms that must all be true. nil: it can never be true
local function case(terms)
	local c = {}
	for _, t in ipairs(terms) do
		local r, old = readings[t.read], c[t.read]
		if old and (old.unknown ~= nil) ~= (t.op == 'unknown') then return nil end
		if t.op == 'unknown' then c[t.read] = { unknown = true }
		elseif r.flag then
			if old and old.flag ~= t.value then return nil end
			c[t.read] = { flag = t.value }
		elseif r.kind then
			old = old or { isNot = {} }
			if t.op == 'is' then
				if old.is and old.is ~= t.value then return nil end
				old.is = t.value
			else old.isNot[t.value] = true end
			if old.is and old.isNot[old.is] then return nil end
			c[t.read] = old
		else
			local new = limit(r, t)
			if old then new = meet(old, new) end
			if empty(new) then return nil end
			c[t.read] = new
		end
	end
	return c
end

local function cases(rule)
	local out = {}
	if rule.any then
		for _, t in ipairs(rule.terms) do out[#out + 1] = case { t } end
	else out[1] = case(rule.terms) end
	return out
end

-- Is b true whenever a is?
local function implies(a, b)
	for name, want in pairs(b) do
		local have = a[name]
		if not have or (have.unknown ~= nil) ~= (want.unknown ~= nil) then return false end
		if want.flag ~= nil and have.flag ~= want.flag then return false end
		if want.lo and not within(have, want) then return false end
		if want.isNot then
			if want.is and have.is ~= want.is then return false end
			for kind in pairs(want.isNot) do if not (have.isNot[kind] or have.is and have.is ~= kind) then return false end end
		end
	end
	return true
end

-- An earlier 'go to' that fits whenever this rule does ends the pass, so this rule never gets its turn. Other orders can fail and let it through.
-- Returns that rule. mode is the one that the ship is in: a 'go to' to the same mode does nothing.
local function hidden(rule, earlier, mode)
	for _, e in ipairs(earlier) do
		if e.act.order == 'go to' and e.act.mode ~= mode and e.hold <= rule.hold then
			local all = #rule.cases > 0
			for _, a in ipairs(rule.cases) do
				local some = false
				for _, b in ipairs(e.cases) do some = some or implies(a, b) end
				all = all and some
			end
			if all then return e end
		end
	end
	return nil
end

--
-- Reading and checking
--

-- Reads a program. ship says what is on board: { ecm = true or false, hyperdrive = true or false, memory = words, speed = steps in a second }. Each may be left out.
-- Returns { ok, problems, warnings, words, steps, seconds, program }. problems and warnings are lists of { line, text }.
-- A program with problems has no 'program', so nobody can load it.
function M.check(text, ship)
	ship = ship or {}
	local out = { problems = {}, warnings = {}, words = 0, steps = 0 }
	local function bad(line, ...) out.problems[#out.problems + 1] = { line = line, text = string.format(...) } end
	local function warn(line, ...) out.warnings[#out.warnings + 1] = { line = line, text = string.format(...) } end
	local function finish()
		table.sort(out.problems, function(a, b) if a.line ~= b.line then return a.line < b.line end; return a.text < b.text end)
		table.sort(out.warnings, function(a, b) if a.line ~= b.line then return a.line < b.line end; return a.text < b.text end)
		out.ok = #out.problems == 0
		return out
	end
	if type(text) ~= 'string' or not text:find('%S') then bad(1, 'the program is empty'); return finish() end
	if #text > M.MAX_TEXT then bad(1, 'the text has %d characters. At most %d are read', #text, M.MAX_TEXT); return finish() end

	local p = { always = {}, modes = {} }
	local byName, here, inAlways, seenAlways, lines, rules = {}, nil, false, false, 0, 0

	for raw in (text:gsub('\r\n?', '\n') .. '\n'):gmatch('(.-)\n') do
		lines = lines + 1
		local at = lines
		local line = trim(withoutNote(raw))
		out.words = out.words + countWords(line)
		local first, rest = line:match('^(%S+)%s*(.*)$')
		first = first and first:lower()
		if line == '' then -- nothing
		elseif line:gsub('\t', ' '):find('[^ -~]') then bad(at, 'only plain letters, numbers and signs can be used outside notes')
		elseif first == 'program' then
			if p.name then bad(at, "there is a second 'program'. One text is one program")
			elseif #p.modes > 0 or seenAlways then bad(at, "'program' and its name come first") end
			if rest == '' or #rest > 40 then bad(at, "after 'program' comes a name of 1 to 40 characters") end
			p.name = p.name or rest
		elseif first == 'always' or first == 'always:' then
			if rest ~= '' then bad(at, "the rules of 'always' stand on the lines below it") end
			if seenAlways then bad(at, "there is a second 'always'. Put all its rules in one place") end
			seenAlways, inAlways, here = true, true, nil
		elseif first == 'mode' then
			local name = plain(rest):gsub(':$', '')
			inAlways = false
			here = { name = name, line = at, order = 'wait', rules = {} }
			if not name:match('^%a[%w_%-]*$') then bad(at, "after 'mode' comes one word as its name, such as 'mode run'")
			elseif byName[name] then bad(at, "the mode '%s' is there already, in line %d", name, byName[name].line)
			else
				byName[name] = here
				p.modes[#p.modes + 1] = here
			end
		elseif first == 'do' then
			local s = plain(rest)
			if not here then bad(at, "'do' belongs in a mode")
			elseif here.given then bad(at, "the mode '%s' has a second 'do'. A mode does one thing", here.name)
			elseif lasting[s] then here.order = s
			elseif once[s] or s:match('^go to') or s:match('^tell') then bad(at, "'%s' is done once, so it belongs in a rule: when ...: %s", s, s)
			else bad(at, "'%s' is not an order. %s", s, hint(s, lasting)) end
			if here then here.given = true end
		elseif first == 'when' then
			local condition, act = rest:match('^(.-):(.*)$')
			if not here and not inAlways then bad(at, "a rule belongs below 'always' or a mode")
			elseif not condition then bad(at, "a rule needs a ':' between the condition and what to do: when hull < 25: jump away")
			else
				local rule, wrong = readCondition(condition)
				local what, wrongAct = readAct(act)
				if not rule then bad(at, '%s', wrong) end
				if not what then bad(at, '%s', wrongAct) end
				if rule and what then
					rules = rules + 1
					rule.act, rule.line, rule.text, rule.id = what, at, trim(line:gsub('%s+', ' ')), 'r' .. rules
					local place = here and here.rules or p.always
					place[#place + 1] = rule
				end
			end
		else bad(at, "a line cannot begin with '%s'. %s", first, hint(first, { program = true, always = true, mode = true, ['do'] = true, when = true })) end
	end

	if not p.name then bad(1, "the first line is 'program' and a name") end
	if #p.modes == 0 then bad(lines, "there is no mode. A program needs at least one, such as 'mode watch'") end
	local function eachRule(f)
		for _, r in ipairs(p.always) do f(r) end
		for _, m in ipairs(p.modes) do for _, r in ipairs(m.rules) do f(r, m) end end
	end
	eachRule(function(r, m)
		if r.act.order == 'go to' and not byName[r.act.mode] then bad(r.line, "there is no mode '%s'. %s", r.act.mode, hint(r.act.mode, byName))
		elseif m and r.act.mode == m.name then bad(r.line, "the ship is in the mode '%s' already", m.name) end
	end)
	if ship.memory and out.words > ship.memory then
		bad(1, 'the program has %d words, and this computer has room for %d. It is %d too long. Notes after # are free', out.words, ship.memory, out.words - ship.memory)
	end
	if #out.problems > 0 then return finish() end -- what follows would only repeat the same mistakes

	-- Rules that can never fit
	eachRule(function(r) r.cases = cases(r); if #r.cases == 0 then bad(r.line, 'this can never be true') end end)
	for i, r in ipairs(p.always) do
		-- A 'go to' counts in all modes but its own. So one is enough only if this rule leads there too, or else two that lead to different modes
		local by, target
		for k = 1, i - 1 do
			local e = p.always[k]
			if hidden(r, { e }) then
				if e.act.mode == r.act.mode or target and target ~= e.act.mode then by = by or e end
				target = target or e.act.mode
			end
		end
		if by then bad(r.line, 'this rule never gets its turn, because line %d always fits first', by.line) end
	end
	for _, m in ipairs(p.modes) do
		local earlier = { table.unpack(p.always) }
		for _, r in ipairs(m.rules) do
			local by = hidden(r, earlier, m.name)
			if by then bad(r.line, 'this rule never gets its turn, because line %d always fits first', by.line) end
			earlier[#earlier + 1] = r
		end
	end

	-- Modes that nothing leads to
	local reached, todo = { [p.modes[1].name] = true }, { p.modes[1] }
	while #todo > 0 do
		local m = table.remove(todo)
		for _, from in ipairs { p.always, m.rules } do
			for _, r in ipairs(from) do
				if r.act.order == 'go to' and not reached[r.act.mode] then
					reached[r.act.mode] = true
					todo[#todo + 1] = byName[r.act.mode]
				end
			end
		end
	end
	for _, m in ipairs(p.modes) do if not reached[m.name] then bad(m.line, "nothing leads to the mode '%s'. The ship begins in '%s'", m.name, p.modes[1].name) end end

	-- What it costs. Every pass looks at all rules of 'always' and of the mode, so the time is known before
	local common = 0
	for _, r in ipairs(p.always) do common = common + #r.terms end
	for _, m in ipairs(p.modes) do
		local reads = common
		for _, r in ipairs(m.rules) do reads = reads + #r.terms end
		m.steps = reads * M.READ_STEPS + M.ORDER_STEPS
		out.steps = math.max(out.steps, m.steps)
	end
	if ship.speed then out.seconds = out.steps / ship.speed end

	-- What works, but is probably not wanted
	local reacts = false
	eachRule(function(r)
		for _, t in ipairs(r.terms) do reacts = reacts or t.read == 'attacked' or t.read == 'enemies' end
		if r.act.order == 'use ecm' and ship.ecm == false then warn(r.line, 'there is no ECM on board') end
		if r.act.order == 'jump away' and ship.hyperdrive == false then warn(r.line, 'there is no hyperdrive on board') end
	end)
	if not reacts then warn(1, "no rule looks at 'attacked' or 'enemies', so the program does not notice an attack") end
	for _, m in ipairs(p.modes) do
		if m.order:match('^attack') then
			local out_ = false
			for _, from in ipairs { p.always, m.rules } do
				for _, r in ipairs(from) do out_ = out_ or r.act.order == 'jump away' or r.act.order == 'go to' and r.act.mode ~= m.name end
			end
			if not out_ then warn(m.line, "there is no way out of the mode '%s': the ship fights to the end", m.name) end
		end
	end

	eachRule(function(r) r.cases = nil end)
	if #out.problems == 0 then out.program = p end
	return finish()
end

--
-- Following a program
--

-- see[name] is a number, true or false, a kind of ship as text, or nil when no sensor knows it. What is not known is never true.
local function fits(t, see)
	local v = see[t.read]
	if t.op == 'unknown' then return v == nil end
	if v == nil then return false end
	if t.op == 'flag' then return v == t.value end
	if t.op == 'is' then return v == t.value end
	if t.op == 'is not' then return v ~= t.value end
	if t.op == '<' then return v < t.value end
	if t.op == '<=' then return v <= t.value end
	if t.op == '>' then return v > t.value end
	if t.op == '>=' then return v >= t.value end
	return v == t.value
end

local function allFits(rule, see)
	for _, t in ipairs(rule.terms) do
		if fits(t, see) == rule.any then return rule.any end
	end
	return not rule.any
end

local function modeOf(program, name)
	for _, m in ipairs(program.modes) do if m.name == name then return m end end
	return program.modes[1]
end

-- Where a program is. Plain values only, so that it can be saved with the game
function M.start(program) return { mode = program.modes[1].name, since = {}, told = {} } end

-- One pass. now is the time in seconds. try(act) carries out 'use ecm', 'jump away' or 'tell', and returns false when that is not possible now: then the
-- next rule gets its turn. Returns the lasting order of the mode, and the rule that was used, or nil.
function M.pass(program, state, see, try, now)
	local mode = modeOf(program, state.mode)
	local ready = {}
	-- All of them first, because the time after 'for' runs also while another rule is used
	for _, from in ipairs { program.always, mode.rules } do
		for _, r in ipairs(from) do
			if allFits(r, see) then
				state.since[r.id] = state.since[r.id] or now
				if now - state.since[r.id] >= r.hold then ready[#ready + 1] = r end
			else state.since[r.id], state.told[r.id] = nil, nil end
		end
	end
	for _, r in ipairs(ready) do
		if r.act.order == 'go to' then
			if r.act.mode ~= mode.name then
				for _, old in ipairs(mode.rules) do state.since[old.id], state.told[old.id] = nil, nil end
				state.mode = r.act.mode
				return modeOf(program, state.mode).order, r
			end
		elseif r.act.order == 'tell' then
			if not state.told[r.id] then -- once, until the condition has been false again
				state.told[r.id] = true
				if try(r.act) then return mode.order, r end
			end
		elseif try(r.act) then return mode.order, r end
	end
	return mode.order, nil
end

return M
