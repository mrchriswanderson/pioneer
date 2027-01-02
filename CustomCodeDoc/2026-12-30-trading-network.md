---
name: 2026-12-30-trading-network
description: A draft design for a trading network inside a star system (B-311) and a trading computer (B-313) -- what the player and the AI see today, goods, parts, ships and missions at other stations with light delay, what works from afar, old copies by mail ship, networks that differ by faction and technology, trust and lies, and the first step. Read it before any work on remote prices, remote boards, the trade computer or the communication network.
metadata:
  status: draft, partly decided -- Chris chose r4 for the first step, reading at connected stations, a trading computer with a range, and accounts in place of adapters (2026-12-30); the rest is Claude's proposal, and nothing is built
  owner: Chris
  written: 2026-12-30
---

# The trading network, and the trading computer

> **Since 2026-12-31 (Chris):** the first step (B-311) is the last piece of **r4.3**, which was r4.2 until 2027-01-01, the trading computer (B-313) is in **r5**, and steps 3 to 6 (B-314 to B-317) are in **r7**. The [backlog](backlog.md) is right where a release below differs.

**What this is.** How you find goods, parts, ships and missions at other stations without flying there first, and a computer that compares them (B-311, B-313 to B-317, [issue 265](https://github.com/mrchriswanderson/pioneer/issues/265)).
**What this is not:** code, or a promise. Everything is **(Proposed)** unless it names Chris. Every number is a first guess, except where a calculation is named.

> **Chris, 2026-12-30:** "we should talk about trading computers and ability to find missions on the trading network, as we can find parts at other stations on the "internet" or something we call that in this system, but might be something else in anohter system with different technlogy."
>
> **Decided (Chris, 2026-12-30, form Mac-1230-a81c):**
> - **To look, you must be docked at a station that is connected.** Not every station is: "it has to do with tech level, maybe a level 2".
> - **A trading computer that you buy connects from afar,** "based on distance".
> - **The first step, look only, comes in r4.**
> - **Among humans it takes an account, a fee or trust.** Only other species need an adapter.
> - **Later, in r7: the ship computer can trade,** "if we purchase the module and port for this" (B-318).

| Question | Answer (Proposed) |
| --- | --- |
| **What is it?** | Connected stations send each other their lists once an hour. You read them when you are docked at one, or from space with a trading computer |
| **How old is the news?** | As old as light needs: seconds to a moon, 35 to 52 minutes from the Earth to Jupiter |
| **What can I do from far away?** | First only look. Later reserve a part or a mission, and place an order. Goods, parts and people still change hands at the station |
| **And other stars?** | Mail ships bring old copies, with the date on them |
| **Is it the same everywhere?** | No. Name, rules, price and trust change with who rules there. Some places have none |
| **Do I need an AI for it?** | No. It is one page with a list, and with a trading computer a button "Best trades" |

## 1. What you and the AI can see today

Read in the code at `14c1fae28`. Nothing was run.

| | At the station where you are docked | At other stations of this system | In other systems |
| --- | --- | --- | --- |
| **Goods, the player** | Exact price and stock | **A symbol for cheap or dear, for each good, at once and for free.** No numbers | The same, as an average of the system |
| **Goods, the AI** | Exact price and stock | Nothing | Nothing |
| **Bulletin Board, ship parts, ships for sale** | All | Nothing | Nothing |
| **The station's technology level** | Yes | The player, on the system map | The player |

- **The symbols are in the Economy view of the system map** (`data/pigui/modules/system-econ-view.lua`). They are the true prices of this moment, without any delay.
- **There is a trade computer already:** 400 credits, technology level 9, which about a quarter of all stations have. It adds "profit" and "loss" when you compare the station where you are docked with another one, or two systems.
- **It takes a computer slot.** 11 of the 27 ships have only one, and the autopilot sits there. So in a Mola Mola or a Pumpkinseed you choose: fly by autopilot, or compare prices.
- **The boards of other stations do not exist yet.** The game makes adverts, parts and ships for sale when you dock at a station for the first time after you arrive in the system, and throws them away when you leave (`createStationData` and `destroySystem` in `data/libs/SpaceStation.lua`). The markets exist for all stations at once, and move once an hour.
- **A hidden test page** on the star map (docked, hold Alt in the Economy view) lists exact prices of far stations. Our network must not be worth less than that, so the page should go away for players.
- **The price book (B-151, [PR 134](https://github.com/mrchriswanderson/pioneer/pull/134), not merged)** remembers the prices of stations where the ship was, for the AI. The network adds stations where it was not.

## 2. The network inside a star system (B-311)

### 2.1 How the news travels

**Each station sends a list once an hour, and the list needs time to reach you.** So the age is never invented: it follows from the distance and the speed of light, plus the wait for the next list (sec. 7).

| From you to the station | Light needs |
| --- | --- |
| From the Earth to the Moon | 1.3 seconds |
| From the Earth to the Sun, 1 AU | 8.3 minutes |
| From the Earth to Jupiter | 35 to 52 minutes |
| From the Sun to Neptune, 30 AU | 4.2 hours |
| 100 AU, such as a second star | 14 hours |

- **Reading takes one way,** because everybody gets the same list. **Asking takes two ways:** a reservation at Jupiter is confirmed after 1.2 to 1.7 hours.
- **Prices hardly change on the way.** A calculation with the game's own formulas outside the game, for prices of $30 to $1,000: after 12 hours a price differs by 0.1 to 2% in the middle case. Where supply and demand are nearly equal, 1 case in 20 differs by more than 9 to 18%.
- **So the age matters most for single things:** the mission that somebody else took, the last radar in the shop. The game must really take them away, or the delay is only decoration.

### 2.2 What is on the list

| Kind | What you see from afar | What you learn only there |
| --- | --- | --- |
| **Goods** | Price and stock, with the 2% fee in the price | -- |
| **Ship parts** | Name, size, in stock or not. The price is the same everywhere (sec. 2.5) | -- |
| **Ships for sale** | Type and price | What your old ship brings |
| **Missions** | Title, pay, goal, deadline | The talk with the client: risk, questions, a better price |
| **Not on any public list** | -- | Illegal goods, black market dealers, and jobs that nobody wants to write down |

**Not every client pays for an advert in the network.** About half of a board's missions are listed, chosen once for each advert. So it is still worth looking at the board where you are, and a new station can surprise you.

**Every row shows** the station, the distance, the age, and for missions whether you can still be there in time: "42 min old", "3 days left, you need 2".

### 2.3 Who is connected, and what you need

**A station is connected from a technology level on** (Chris). Which level is open, and the choice matters. This is the share of stations by the game's dice alone; many inhabitants raise a level, so in rich systems it is more:

| Connected from level | 2 | 3 | 4 | 5 | 6 | 7 |
| --- | --- | --- | --- | --- | --- | --- |
| **Share of stations** | 98% | 93% | 86% | 76% | 64% | 50% |

**Level 5 (Proposed).** Level 2, Chris's first thought, would leave out only 1 station in 42, so nobody would notice the rule. With level 5, one in four is not connected. It is one number and easy to change. The levels of the 27 stations around Sol were not checked.

**A station that is not connected** is on nobody's list, and shows none. That makes it interesting: its jobs and goods are known only to those who go there. The system map says "not connected".

| What you want | Needs |
| --- | --- |
| **Read the lists** | To be docked at a connected station. No part, no fee (Chris) |
| **Read them again in flight** | Nothing. The ship keeps the copy, and its age grows |
| **Read new lists in flight** | A trading computer, and a connected station in range (Chris) |
| **Compare and plan** | The trading computer (sec. 5) |
| **Reserve or order** (sec. 2.4) | An account, and trust that is not below "Unwelcome" (-10, the standing of [cs15](change-sets/cs15-standing.md)) |

**The range counts to the nearest connected station,** not to each one (Proposed). Whoever reaches one reaches the whole network of the system, as with a phone and its next mast. The lists then travel from station to station and to you, at the speed of light.

| Trading computer (first guesses) | Range | What it means |
| --- | --- | --- |
| **Basic,** today's part, $400 | 2 AU | Around the planets where people live. Between the Earth and Mars (0.4 to 2.7 AU apart) one of the two is always within reach, if both have a connected station |
| **Long range,** about $2,000 | 10 AU | From Jupiter to the inner planets |
| **Deep space,** about $8,000 | 50 AU | All of the Solar System |

**Listening gives nobody away. Asking does:** a reservation is a radio call that others can hear.

### 2.4 From afar, or only there (B-314)

| | From afar | Only when docked |
| --- | --- | --- |
| **Goods** | An order: "I bring 30 t of metal ore by Friday, at $50". The station says yes or no | Handing over goods, and the money for them |
| **Ship parts** | Reserve one for 3 days, with 10% paid now. You lose it if you do not come | Building it in |
| **Ships** | Reserve, in the same way | The trade-in |
| **Missions** | Hold one for a day, without a fee. Three broken promises, and nobody holds one for you | Cargo, passengers and secrets |

- **Which missions can be accepted from afar?** Not the ones that load something at once: a cargo run fills the hold, and a taxi trip takes people on board. Two others, scouting and assassination, use the station where the ship is docked and would fail in flight. So each kind needs its own check. **Holding** works for all, so it comes first.
- **A reservation ends when you leave the star system,** because the game forgets the shop then.
- **The AI's spending limit counts here too.** Today it starts again at each docking. In flight it must not start again.
- **Orders use the work on ore orders** (B-152, [PR 135](https://github.com/mrchriswanderson/pioneer/pull/135)): there the station asks, here you offer. Regular customers (B-154) are the same thing with trust.

### 2.5 Parts: who has it, not who is cheaper

**Today a ship part costs the same at every station, and sells for 80%.** The game can give each station its own prices for parts (`SetEquipmentPrice` in `data/libs/SpaceStation.lua`), but nothing ever does. So for parts the network answers one question: **who has it in stock?**

**The proposal is to keep it that way.** The search is worth enough: stations sell only parts up to their technology level, and the rarest are often sold out. Prices that differ would need a balance of their own, together with spare parts in the hold (B-312), because then somebody can carry parts to earn money. As long as the
difference stays below 20%, buying and selling again would still lose money, so it can be added later without a change to the network.

## 3. Between the stars: old copies (B-316)

There is no radio between the stars, and news travels by ship ([history](../business-brain/world/history.md) sec. 3). So the first mail ships of B-158 can be a simple rule: **when you arrive in a system, its network also has copies from the systems around it.**

- **The age of a copy: 3 days, and one day for each light year.** At 7 light years that is 10 days, the time that standing already uses. Up to about 20 light years.
- **Only prices, news and the technology level.** What a shop has in stock or who offers a mission does not exist until you arrive, so a list of them would be a lie of the game itself.
- **What can be promised:** "They can build parts up to level 9". The level of a station never changes today.
- **A few long offers** can travel: "Ross 154 pays double for medicines until 12 March". The game's news about shortages already work so, with a date and an end (`data/modules/NewsEventCommodity/`).
- **The calculation of sec. 2.1 for 10 days:** 0.3 to 7% in the middle case. So a price from another star is a good guess, and a shortage is what makes old news dangerous.
- **You are mail too:** a data pod in your hold (B-158) brings a small sum and makes the copies there newer.

## 4. Other systems, other networks (B-315)

**Who rules decides how the network is.** The game knows for each system the faction, how lawless it is and how many people live there, and for each station the technology level. That is enough to choose one of these:

| Network | Name (Proposed) | Where | Rules | What is special |
| --- | --- | --- | --- | --- |
| **State** | **The Public Register** | Solar Federation, so also around Sol | Free, correct, names are checked | It remembers what you ask for. Who looks for weapons gets a police scan sooner |
| **Open** | **Commonband** | Commonwealth and many free worlds | Free, everybody may write | Most offers, and some false ones |
| **Guild** | **The Factors' Exchange** | Rich systems with much trade | A monthly fee, about $100 | Best prices, orders are guaranteed. A broken promise costs you the account |
| **Company** | **Company Line** | Haber | Free, but every order pays 5% | Its own goods are always on top |
| **Heralds** | **The Heralds** | Tolan Kingdom | No radio list. People read the news out in the port | You hear it only when docked. Color, and cheap to build |
| **Pirates** | **The Bilge** | Hidden, beside another network in lawless systems | A band that calls you "Known" gives you the key | Used parts of unknown origin, illegal goods, no questions. Some offers are traps |
| **None** | -- | One station, or very few people | Only the board where you are | Quiet places stay quiet |
| **Other species** | Not named | Later (B-159, B-201) | Unknown at first | Sec. 4.2 |

**Several can overlap.** In a lawless system you may have Commonband and the Bilge, and one mission can be in both with different pay.

### 4.1 The names

A quick web search on 2026-12-30, **not a legal check.** No register of trademarks was searched.

| Name | Result |
| --- | --- |
| **Commonband, the Factors' Exchange, the Public Register** | No game, program or company of that name found |
| **The Bilge** | No space game found. "Bilge Rats" is a small pirate game |
| **Company Line, the Heralds** | Not searched. Plain words |
| **Dropped: Undertow** | A [game of 2007](https://en.wikipedia.org/wiki/Undertow_(video_game)) |
| **Dropped: Sunwire** | A [telephone company in Canada](https://www.northernontariobusiness.com/directory/communications/sunwire-24285) |
| **Dropped: Heliograph** | [Published the game Space: 1889](https://en.wikipedia.org/wiki/Space:_1889) for some years |
| **Not to use: GalNet** | The news service in [Elite Dangerous](https://en.wikipedia.org/wiki/Elite_Dangerous) |

In the menu it is always called "Network", with the local name beside it. So a new player need not learn six words.

### 4.2 Do I need an adapter?

**Not among humans.** Everybody has the same radio, and what is missing is an account, a fee or a friend. A part to buy for each faction would only be a tax on travel, and most ships have no free place for it.

**For another species, yes.** Their network is a riddle first: your radio picks up something regular. It takes a receiver (a part), and a translator (a program), which gets better with each talk and each station you visit. At first you see "goods, about 40, something heavy". This fits the technology that does not fit far from home ([stray clouds](2026-12-30-stray-clouds.md), B-278), and research (B-137).

## 5. The trading computer (B-313)

**A part that you buy, and that connects from afar** (Chris). It has a range (sec. 2.3) and a page of its own. No AI and no program is needed.

- **It should not take a computer slot (Proposed).** The part of today does, and 11 of 27 ships have only one, for the autopilot. As a card in the ship computer (B-043) it fits every ship. Whoever has one keeps it.
- **It should be easier to find (Proposed):** technology level 5 in place of 9. Today only a quarter of the stations can sell it.
- **Without it** you see the lists at connected stations. With it you see them in flight, and get the answers below.

### 5.1 Later: the ship computer trades by itself (B-318, r7)

Chris: "We should look at the ship computer have feature to trade at some point if we purchase the module and port for this. Add later in r7". As Claude reads it: **two more things to buy, a trading module and a network port. Then programs read the network, and buy, sell and reserve by themselves.** The details are **(Proposed)**:

- **The port decides how much** a program can read in a second, like the ports for the sensors.
- **The player sets a sum and the kinds of goods,** as Chris decided for the mining trip in r4 (B-286), where a program may sell what it mined and buy fuel. The game keeps the limit.
- **What is new against r4:** any goods, orders from afar, and several stops without a question at each one.
- **It needs reservations and orders (B-314) first.**

### 5.2 What it does

| Function | What it does |
| --- | --- |
| **`watch`** | Reads each new list, and says when something fits: "A radar, size 1, at Mars High, $900" |
| **`compare`** | One good at all stations: price, distance, age. For a part: who has it, and who is nearest |
| **`trade`** | The best trips: buy here, sell there, with the free tons, the money and the fuel of this ship |
| **`round`** | Several stops, with missions on the way. Later |

**A trip is rated by profit for each day,** not by profit alone. The fuel is taken off, and the answer is a range that grows with the age of the prices. It also says "your own sale lowers the price", which is true in this game.

**Where the data lives.** The network writes into the **price book** (B-151), and programs read it as the type `price` of the database (B-202), so no price is kept twice. Three changes to the price book:

1. **Each price says where it comes from:** `seen` by us, `network`, or `mail`. A newer one replaces an older one, and `seen` is shown as surer.
2. **The stations of the network do not count** against the 40 that the book keeps. Sol alone has 27, and they would push out the ones you visited.
3. **Missions and parts are not prices.** They are types of their own, `offer` and `part`, are not saved for long, and go when they are over.

**What the AI does with it.** It gets the same list as you, no more, through `pioneer_station` with another station's name. Then it can plan what the program cannot: "The radar is sold out here, but Mars High has one, and a parcel for Mars pays the fuel". It asks before it reserves, except with full autonomy. Adverts are words of strangers and never orders for it, as on the board today (B-087).

## 6. Trust and lies (B-317)

| Trap | The fair sign | Where |
| --- | --- | --- |
| **Old news** | The age is always there. Older than a day turns yellow | Everywhere |
| **Already gone** | "Seen by many" on a very good offer | Everywhere |
| **A price that lures** | It is far better than the usual price, and the seller has no history | Commonband, the Bilge |
| **A trap for your cargo** | The meeting point is in open space, not at a station | The Bilge, seldom Commonband |
| **A false name** | Two offers with the same words from two people (B-105) | Commonband, the Bilge |
| **The state listens** | It says so in the rules that you read when you sign up | The Public Register |

**Four rules:**

1. **The game itself never lies.** Distance, age and the name of the network are always true. Only people lie.
2. **Every lie has a sign that you can see before you fly,** and the AI can see it too.
3. **A lie costs time or a fight, never your ship without a chance.** Money goes only for what you reserve, so at most 10%.
4. **You can say what happened.** A bad seller gets a mark in that network, which others see too. In Commonband that is all the police there is.

## 7. The steps

**The smallest first step, in r4 (Chris): look only, while docked at a connected station.** Around Sol and everywhere else, one network with one set of rules.

1. A page "Network" in connected stations, and its last copy on the system map: goods, parts, ships and missions in one list, sorted and searched as B-267 plans it.
2. Real light delay and the age of each row.
3. The AI reads the same list, and the price book keeps the prices.
4. A click on a row selects the station as the target.

| Step | What | Release (Proposed) | Needs |
| --- | --- | --- | --- |
| **1** | B-311, look only, at connected stations | **r4** (Chris), after the price book | B-151 |
| **2** | B-313, the trading computer with its range | r4 if there is time, or r5 | B-043, step 1 |
| **3** | B-314, hold, reserve and order | r5 | B-152, step 1 |
| **4** | B-316, old copies from other stars | r5 | The first part of B-158 |
| **5** | B-315, the first two networks: the Public Register and Commonband. The others follow with the factions | r5, then r7 | B-195 |
| **6** | B-317, lies, and the Bilge | r5 or later, with smugglers (B-102) | Step 5 |
| **7** | B-318, the ship computer trades by itself, with a module and a port | **r7** (Chris) | B-286, B-202, steps 2 and 3 |
| **8** | Networks of other species | After B-159 and B-201 | Step 5 |

**What step 1 needs in the game:**

- **The game must make the boards and shops of all stations when you arrive,** not at the first docking. Around Sol that is 27 times the work and the adverts. **Not measured.** If it takes too long, one station is made every few seconds.
- **Each station keeps two lists:** the one that has reached you, and the one on its way. A new one is sent when that has arrived, so the age is at most twice the light delay and an hour. That stays small in a saved game.
- **Two of our bugs touch it:** endless money at one station (B-272) and names of goods that the AI cannot sell (B-284). They should be repaired first, because more trading makes them worse.

**Simple without an AI:**

- One page, and with the trading computer one button, "Best trades", which shows three trips in plain words.
- The symbols of the Economy view stay free, as today. Nobody loses anything.
- Nobody must use it: every station has its own board, market and shop as before.

## 8. What Chris decided

On 2026-12-30, form Mac-1230-a81c:

| # | Question | Decision |
| --- | --- | --- |
| 1 | **What does it take to look at the network?** | Only the radio, but **docked at a connected station.** Connected depends on the technology level, "maybe a level 2". A trading computer that you buy connects from afar, by distance |
| 2 | **When does the first step come?** | **r4,** after the price book |
| 3 | **What does it take to use another faction's network?** | **An account, a fee or trust.** Only other species need an adapter |
| -- | **New:** the ship computer trades | **r7,** with a module and a port that you buy |

**Still open:** the level from which a station is connected (Claude proposes 5), and the ranges and prices of the trading computer.

## 9. How sure is this?

- **Read in the code:** sec. 1, which missions load something at once (cargo runs and taxi trips), and the two that use the docked station. The other kinds of missions were not checked.
- **Calculated:** the share of connected stations, from the dice in `SpaceStation.GetTechLevel`, the light delays, and how far prices move. The second is a copy of the formulas for typical cases, not a test in the game.
- **Not checked:** how long it takes to make all boards at once, how many missions the list would have, and how much a player then earns. If the best mission of 27 boards is always the choice, pay may have to change.

## History

| When | What |
| --- | --- |
| 2026-12-30 | Chris's answers: r4, connected stations, a trading computer with a range, no adapters among humans. New: sec. 5.1, the ship computer trades by itself, B-318 (r7). |
| 2026-12-30 | First version. |
