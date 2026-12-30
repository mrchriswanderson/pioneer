---
name: 2026-12-30-pioneer-open-issues
description: All 293 open issues of the original Pioneer that had no type on 2026-12-30, with one row each -- do we have the same problem, is it done or planned, is it worth taking. Read it before you log a bug from there or pick a wish.
metadata:
  status: draft -- for Chris to choose from
  owner: Chris
  written: 2026-12-30
---

# Pioneer's 293 open issues, seen from our game

**What this is.** A list of the open issues without a type in the original Pioneer on 2026-12-30, and what each one means for us. Chris asked for it. **What this is not:** a plan. Nothing here is decided, except where a row names
a number of the [backlog](backlog.md). Nothing was built or tried in the game.

**How it was made.** Each issue was judged by its title and text. For 47 of them our code was read too, at `5b7c8a282a`: the ones that look like a crash or a lost save, where reading could help, and most of the best picks. They have "yes" under "Code read".
For the others, "Same problem" means that we carry the same game and nothing of ours is known to change it. It is a guess until somebody looks.

The numbers are Pioneer's, written without a link on purpose, so that nothing is added to their pages.

## 1. Counts

| Group | Same problem | New and worth it | Planned | Done | Not for us | All |
| --- | --- | --- | --- | --- | --- | --- |
| Screens and controls | 18 | 14 | 5 | 0 | 14 | 51 |
| Flight and autopilot | 30 | 5 | 4 | 0 | 10 | 49 |
| Worlds and their look | 13 | 7 | 1 | 1 | 17 | 39 |
| Ships | 8 | 7 | 1 | 4 | 5 | 25 |
| Combat | 6 | 6 | 2 | 0 | 6 | 20 |
| Missions | 3 | 8 | 1 | 1 | 6 | 19 |
| Map | 7 | 6 | 1 | 0 | 2 | 16 |
| Trade | 3 | 2 | 0 | 0 | 0 | 5 |
| Crashes and lost saves | 7 | 0 | 0 | 3 | 2 | 12 |
| Sound | 2 | 1 | 0 | 0 | 0 | 3 |
| Building, porting and tools | 4 | 3 | 0 | 1 | 46 | 54 |
| **All** | **101** | **59** | **15** | **10** | **108** | **293** |

- **Same problem:** a fault that our game has too, or probably has.
- **New and worth it:** a wish that we do not have in the backlog yet.
- **Planned:** it fits an entry of the backlog, named in the row.
- **Done:** our game does it already, in whole or for the most part.
- **Not for us:** too old to judge, a matter of taste, a tool for other people, or too much work for what it gives.

## 2. The ten best to take

All (Proposed), the releases too. The wishes for the screens in B-257 are not repeated here: Chris put five of those into r5 on 2026-12-30.

| | Pioneer | What you get | Release |
| --- | --- | --- | --- |
| 1 | 5178 | A planned route to another star is still there after loading a game | r5 |
| 2 | 2548 | The game asks before you jump to a star system without people, where you may strand | r5 |
| 3 | 6441 | You may defend yourself near a station, and the police know who fired first | r5 |
| 4 | 3740, 1760, 4740 | Sliders for the speed of the mouse, the width of the view and the size of all windows. The game has the values already, only in a file | r5 |
| 5 | 6104 | A scanning job says how long it takes, before you accept it | r5 |
| 6 | 5976 | Enemies fire missiles too | r5 |
| 7 | 2097, 154 | Names in space have colors: friend, enemy, trader, or a station behind the planet | r5 |
| 8 | 4818, 811 | A free camera, for videos and pictures | r5 |
| 9 | 6208, 3664 | Follow a ship through a jump and find it on the other side, with the Hypercloud Analyzer (B-244) | r5 |
| 10 | 229 | The autopilot holds a height over the ground, for long flights and scanning jobs | r5 |

## 3. Real problems that we share

**Logged already:**

| Pioneer | Problem | Ours |
| --- | --- | --- |
| 5101 | The game stops when you jump soon after a rescue mission | B-263, [issue 191](https://github.com/mrchriswanderson/pioneer/issues/191) |
| 4693 | A save that fails, such as on a full disk, destroys the older save | B-264, [issue 192](https://github.com/mrchriswanderson/pioneer/issues/192) |
| 6100 | Setting the way back from a finished mission can crash the game | B-265, [issue 193](https://github.com/mrchriswanderson/pioneer/issues/193) |
| 6407 | Side thrusters burn as much fuel as the main engine | B-260, issue 185 |
| 6169 | At 10,000x time the autopilot can fly into a station | B-270, issue 186 |
| 6424 | Turning the ship can fire the guns | B-271, issue 187 |
| 6444 | Endless money by buying and selling | B-272, issue 188 |
| 6485, 6478, 6477, 6424, 5447 | Five small repairs that Pioneer has ready | B-275 in r4, [issue 201](https://github.com/mrchriswanderson/pioneer/issues/201) |
| 6459 | Saturn's moon Rhea is far too light | B-274 in r4, issue 200 |
| The rest of the 12 planned and started ones | Stations, terrain and more | B-261, issue 182 |

**Not logged, and worth a test or a small repair:**

- **5030 and 5678:** a very long route freezes the game for minutes, and perhaps again later. The planner looks at every star on the way at once.
- **5271:** the planned route does not notice that the ship got heavier. You may start a trip that you cannot finish.
- **6460:** the tilt of a planet is shown in radians. One line to change.
- **5688:** the undock button lets you leave with too few crew, and the lobby does not.
- **3072:** the game may hang when you fall into a star. The report is from 2014, so one test would settle it.
- **6426:** a saved game failed to load after an update of Pioneer. It shows that a save from another version can fail, not that ours do.

## 4. All of them

Newest first in each group.

### Screens and controls (51)

| Pioneer | Title, shortened | For us | Why | Code read |
| --- | --- | --- | --- | --- |
| 6473 | Speed of approach changes its sign between displays | Same problem | Small, but confusing for new players |  |
| 6442 | Radar disappears after some dockings | Same problem | The cause is not known there. Look again if we see it |  |
| 6429 | Ship keys fail with another keyboard language | Same problem | Hits players with Russian and similar keyboards |  |
| 6404 | Letters are missing on the tombstone in some languages | Same problem | Our escape pod (B-121) makes the tombstone rare |  |
| 6295 | More words that translators can reach | Not for us | We write in English first |  |
| 6214 | Mouse wheel changes the speed and zooms too | Same problem | Small and annoying |  |
| 6183 | Ship market does not show the slots of a ship | New and worth it | You buy a ship without knowing what fits into it |  |
| 6167 | Speed field is too narrow and hard to edit | Same problem | Small |  |
| 6162 | Icons lie on top of the side panels | Planned | Fits the pull-out panels (B-248) |  |
| 6161 | Equipment is sorted into odd groups | Same problem | Small. Fits the new parts of r4 (B-168) |  |
| 6109 | Trade window has too little room | Same problem | Mostly in other languages |  |
| 6068 | Color picker jumps at the left edge | Not for us | Only the paint shop, and very small |  |
| 6060 | Screen is squeezed to the left | Not for us | One Linux setup. Not seen on a Mac |  |
| 5951 | A text for each part in the shop | New and worth it | Fits the new parts of r4 (B-168) |  |
| 5751 | Target info lies over the overview window | Planned | Fits the pull-out panels (B-248) |  |
| 5739 | Cargo screen says full, trade screen says free | Same problem | Two ways of counting. Goes with 5478 |  |
| 5586 | Mouse pointer vanishes after a rough landing | Same problem | The mouse still works |  |
| 5572 | Numbers break at the point at the end of a line | Same problem | Very small |  |
| 5568 | Mouse button sticks after a screenshot | Same problem | Goes with B-271 |  |
| 5544 | Another mouse button turns the ship picture | Not for us | A matter of taste |  |
| 5478 | Free space of the ship is counted in two ways | Same problem | The board shows equipment space, not cargo space |  |
| 5398 | Some keys do nothing in some screens | Not for us | Mostly repaired there |  |
| 5369 | Cockpit turns with the head in a pause | Same problem | Only the look. The cockpit is off by default |  |
| 5365 | Cockpit shakes oddly | Same problem | Only the look |  |
| 5319 | List of wishes for the screens | Planned | B-257, issue 183 | yes |
| 5176 | Target info lies over the overview window | Planned | The same as 5751 |  |
| 5066 | Bulletin Board is gray after loading | Same problem | Until time runs once |  |
| 4977 | Russian letters are hard to read | Not for us | We write in English first |  |
| 4830 | White text on a bright planet | New and worth it | An outline would help everybody |  |
| 4818 | Camera that is free from the ship | New and worth it | Good for videos (B-068) and the AI's pictures (B-246) |  |
| 4740 | Screens are too crowded on a small display | New and worth it | The size of all windows can be set only in the settings file. A slider would do | yes |
| 4695 | Button is too small for its text | Not for us | Other languages only |  |
| 4533 | Button does not open the fly-by camera | Same problem | Only the keys do |  |
| 4532 | Two key bindings do nothing | Same problem | From 2019. Some may be repaired by now |  |
| 4497 | Larger text in the middle of the flight screen | New and worth it | Good for the eyes, like B-164 |  |
| 4304 | Same keys for speed and for low thrust | Not for us | A matter of taste |  |
| 4151 | White line behind the ship | Not for us | Rare, only the look |  |
| 3740 | Setting for the speed of the mouse | New and worth it | The value exists in the settings file. It only needs a slider | yes |
| 3703 | Harder and easier starts, and a tutorial | New and worth it | Our wiki has "Your first hour". A start inside the game is better |  |
| 3492 | Your own photo in the game | Not for us | A nice extra. Not now |  |
| 3393 | Grammar of other languages | Not for us | We write in English first |  |
| 2867 | Texts about home stars in other languages | Not for us | We write in English first |  |
| 2792 | More about a star when you point at its name | New and worth it | Helps in missions and news |  |
| 2749 | Saved game keeps texts of the old language | Not for us | Only when you change the language |  |
| 2097 | Colors for the names of ships | New and worth it | Friend, enemy and trader at a glance. Fits B-079 |  |
| 1760 | Setting for the width of the view | New and worth it | The value exists in the settings file. It only needs a slider | yes |
| 1340 | Small second picture, for landings | Planned | A second screen (B-247) |  |
| 824 | Setting for the brightness | New and worth it | Helps on dark displays |  |
| 811 | Free camera for pictures | New and worth it | The same wish as 4818 |  |
| 154 | Colors of names in space | New and worth it | Shows if a station is behind the planet |  |
| 58 | Camera that follows the ship | Not for us | There are several views from outside today |  |

### Flight and autopilot (49)

| Pioneer | Title, shortened | For us | Why | Code read |
| --- | --- | --- | --- | --- |
| 6485 | Autopilot rolls without end near a station | Same problem | A repair is ready there. B-275 in r4, issue 201 | yes |
| 6478 | Autopilot hangs above the landing pad | Same problem | A repair is ready there. B-275 in r4, issue 201 | yes |
| 6477 | Invisible wall when leaving a station | Same problem | A repair is ready there. B-275 in r4, issue 201 | yes |
| 6475 | Autopilot does not dock while a surface scan runs | Same problem | The same fault as 6478, see issue 182 | yes |
| 6216 | Fast time from a pause skips the launch | Same problem | A ship jumps from the pad into orbit |  |
| 6208 | Following a ship through a jump leads you away from it | New and worth it | Needed for the Hypercloud Analyzer (B-244) |  |
| 6172 | Ship gets stuck in the wall of a station | Same problem | See issue 182. Later, by hand | yes |
| 6169 | At 10,000x time the autopilot flies into a station | Same problem | Logged as B-270, issue 186 | yes |
| 6136 | Speed and thrust flicker on autopilot | Same problem | Only the look of it |  |
| 6134 | Ship is docked and inside a planet at once | Not for us | Not enough known there to look for it |  |
| 6099 | Ctrl and click locks the turning to a far target | Same problem | No way to switch it off until you are near |  |
| 5875 | Autopilot flies into walls inside a station | Same problem | See issue 182. Later, a large change | yes |
| 5874 | Low orbits are not low | Planned | Exact orbits (B-146) |  |
| 5703 | Sent to a landing pad that is taken | Same problem | Rare. You land beside a police ship |  |
| 5584 | Ship goes on turning when you let go of a key in the pause | Same problem | Goes with B-271, a stuck mouse button |  |
| 5563 | Autopilot flies into a planet that is in the way | Same problem | The way to the target can lead through the planet |  |
| 5552 | Autopilot starts a trip without enough fuel | New and worth it | Our copilot checks before launch (B-062), the plain autopilot does not |  |
| 5548 | Autopilot is very slow between small asteroids | Same problem | Our mining AI may meet it too |  |
| 5536 | Autopilot takes a long way around a planet | Same problem | It arrives, but late |  |
| 5507 | Autopilot hits the planet when it changes its height | Same problem | Goes with 5563 |  |
| 5451 | Autopilot falls into the star after it flew too far | Same problem | Confirmed there. B-232 changes the braking, so test it after that |  |
| 5248 | A ship leaves while you dock, and hits you | Same problem | The station does not guide traffic |  |
| 5243 | Landing on heavy planets is very slow | Same problem | Safe, but it takes long |  |
| 4988 | Orbit changes when the center of motion changes | Same problem | Hard to repair, much was written there |  |
| 4931 | Other ships crash into planets in fast time | Same problem | Traders are lost where nobody looks |  |
| 4847 | Ships in the air keep turning | Not for us | Air that slows the turning. Our turning is new (B-093) |  |
| 4716 | Autopilot often fails to dock at one station | Same problem | Probably the same as 6478 |  |
| 4657 | Better physics for air and heat | Not for us | Large, and few would see it |  |
| 4191 | Autopilot wastes fuel on long trips | Same problem | Confirmed there. You can arrive with an empty tank |  |
| 4164 | No center of motion after a jump to Sirius | Same problem | From 2017. The numbers around the crosshair mean nothing then |  |
| 4015 | Other ships cannot land in fast time | Same problem | Goes with 4931 |  |
| 3664 | Follow a ship through a jump | New and worth it | The same wish as 6208 |  |
| 3442 | Landed on top of another ship | Same problem | Rare. Goes with 5703 |  |
| 3331 | Other ships hang while docking | Not for us | Old. Not explained there |  |
| 3076 | Autopilot meets another ship on the way down | Same problem | Goes with 5248 |  |
| 3048 | Two ships on one pad | Same problem | Goes with 5703 |  |
| 2860 | Autopilot cannot land close to a brown dwarf | Same problem | Confirmed there. A rare place |  |
| 2251 | No jump in speed when you switch the mode | Not for us | From 2013, a matter of taste |  |
| 2155 | You fall through the pad after the permission | Not for us | From 2013, rare |  |
| 1990 | More orders for the autopilot | Planned | Exact orbits (B-146) and stay in place (B-253) |  |
| 1832 | Arrival time before you leave | Planned | B-256 shows it in flight. The calculator is in the list for B-257 |  |
| 1790 | Flew through a planet | Not for us | From 2012, seen once |  |
| 1644 | Keys that hold the direction | Not for us | From 2012, about the old controls |  |
| 1579 | Ship goes on turning while you look at another screen | Same problem | Goes with 5584 |  |
| 1419 | Show where to aim to meet a planet | Not for us | The autopilot does it |  |
| 1342 | Heat of the air is too weak | Not for us | Changes landing everywhere |  |
| 839 | Land like a plane, on a slope | New and worth it | Nicer to look at than straight down, but slow |  |
| 229 | Autopilot that holds the height | New and worth it | For long flights over the ground, and for scanning jobs |  |
| 203 | Choose the height of an orbit | Planned | Exact orbits (B-146) |  |

### Worlds and their look (39)

| Pioneer | Title, shortened | For us | Why | Code read |
| --- | --- | --- | --- | --- |
| 6459 | Saturn's moon Rhea is far too light | Same problem | B-274 in r4, issue 200 | yes |
| 6447 | Extreme mountains bury stations on small bodies | Same problem | See issue 182. The repair may break old saved games, so later | yes |
| 6294 | A kingdom of the back story is not in the game | Not for us | Our back story goes its own way (B-070) |  |
| 6270 | Sparkles and lit mountains on the night side | Not for us | Pioneer blames a graphics driver |  |
| 6229 | Tiny moons with 500 million people | Same problem | The number of people does not depend on the size of the moon. Changes many places, so with other world changes | yes |
| 5885 | A moon farther away than the planet's star | Same problem | Odd star systems. A change would alter the galaxy |  |
| 5854 | A moon with no density | Same problem | A display fault. Goes with 6447 |  |
| 5690 | Planets that turn too fast to hold together | Same problem | A change would alter the galaxy |  |
| 5689 | Sun rises at the wrong time on Earth | Same problem | Few will notice |  |
| 5581 | Too many planets with exactly 1.0 g | Done | Repaired in part. See issue 182 | yes |
| 5489 | Dark sky and odd eclipses | Not for us | Only the look |  |
| 5304 | Tranquility Base is on the far side of the Moon | Same problem | The numbers for the place in the file are the real ones, so the cause is somewhere else | yes |
| 4961 | Planet goes dark for no reason | Not for us | Only the look, rare |  |
| 4323 | A moon of Jupiter without weight | Same problem | One number, as with Rhea (6459) |  |
| 4222 | Air is much thinner than in reality | Not for us | Changes landing everywhere |  |
| 4172 | Some planets are too hot | Not for us | A change would alter the galaxy |  |
| 4149 | Changing the detail puts stations under the ground | Same problem | Only when you change it during a game |  |
| 3786 | Picture adapts to bright and dark | Not for us | Large change of the graphics |  |
| 3741 | Long station names overlap | Not for us | Only the look |  |
| 3500 | Pluto looks nothing like Pluto | New and worth it | Real pictures exist since 2015 |  |
| 3282 | Numbers and signs on landing pads | New and worth it | Helps to find your pad |  |
| 3142 | Hot planets without lava, seas without depth | New and worth it | Lava would make hot planets worth a visit |  |
| 3109 | Two cities inside each other | Not for us | Rare. A change would move stations |  |
| 2972 | Moon has lost its small craters | Not for us | Only the look |  |
| 2966 | Giant stars that are not round | Not for us | Only the look |  |
| 2504 | Ground looks wrong from some cockpits | Not for us | Only for one kind of model |  |
| 2375 | Air vanishes at some angles | Not for us | Old, only the look |  |
| 2127 | Free things in space: rocks, buoys, debris | Planned | Things that float in space (B-174) |  |
| 1906 | Thick air should be dark at the ground | Not for us | Large change of the graphics |  |
| 1753 | More places to live around yellow stars | Not for us | A change would alter the galaxy |  |
| 1692 | Planet at absolute zero | Same problem | Not checked if it is still so |  |
| 1624 | Night sides are too dark | Not for us | An old wish about the look |  |
| 1609 | One planet is drawn wrong | Not for us | From 2012 |  |
| 1336 | You can fly too close to stars and into gas planets | Same problem | Heat should stop you sooner. Goes with fuel scooping (B-060) |  |
| 1118 | Belts of asteroids | New and worth it | Places to mine for the AI (B-156) |  |
| 897 | More kinds of names for places | New and worth it | Fits our stories (B-070) |  |
| 523 | Cities that fit the air of their planet | New and worth it | Open windows on a planet without air look wrong |  |
| 451 | Clouds | New and worth it | A great sight, but a lot of work |  |
| 37 | Fly through steep cliffs | Same problem | Old, confirmed there. Rare |  |

### Ships (25)

| Pioneer | Title, shortened | For us | Why | Code read |
| --- | --- | --- | --- | --- |
| 6492 | Naval thrusters cannot be bought for a Sinonatrix | Done | The repair is in the version that we started from, by the word of a developer there | yes |
| 6482 | Some equipment in the shop gives an error | Done | The repair is in the version that we started from | yes |
| 6463 | Some ships have odd thrust numbers | Same problem | A list of ship files is there. Fits a look at the balance |  |
| 6407 | Side thrusters use as much fuel as the main engine | Same problem | Logged as B-260, issue 185 | yes |
| 6186 | Two hyperdrives of the same class weigh differently | Same problem | A question of balance |  |
| 6092 | Pilot damages the hull while repairing it | Not for us | Meant so: an untrained crew can fail |  |
| 6023 | Small faults of the new equipment shop | Same problem | One is worth a look: used thrusters are paid for and do nothing, by the report |  |
| 6018 | Small shields should do less on big ships | Not for us | A choice of balance for Pioneer |  |
| 6017 | Cabins as extra beds for the crew | New and worth it | More crew on small ships. Fits B-059 |  |
| 5688 | You can leave with too few crew | Same problem | The lobby checks it, the undock button does not | yes |
| 5530 | Thruster flame changes its color | Same problem | Only the look of one ship |  |
| 5447 | Fuel tank cannot be filled to 100% | Same problem | A repair is ready there. B-275 in r4, issue 201 | yes |
| 5359 | Better thrusters change almost nothing | Same problem | You pay for a part without use. A choice of balance |  |
| 3949 | Better flames of the engines | New and worth it | Fits our own look (B-054), but much work |  |
| 3071 | Two ships dock in space | New and worth it | For cargo, repair and rescue. Fits B-183 and B-160 |  |
| 2965 | Less thrust that saves fuel | New and worth it | Fits the types of engines (B-112) |  |
| 1984 | Wrong thrusters light up while turning | Done | Our turning uses the real thrusters (B-111). One ship was not checked |  |
| 1959 | Paint your ship | Done | The station has a paint shop | yes |
| 1920 | Moving parts that react to more events | Not for us | Needs new models |  |
| 1693 | A story for each type of ship | New and worth it | Fits our own ships and their species (B-209) |  |
| 1178 | Rockets that land on their tail | Not for us | Needs new models and a new autopilot |  |
| 1065 | Engines that swing | Not for us | Needs new models |  |
| 828 | Scanner that finds ore | Planned | The mineral scanner (B-225) |  |
| 232 | Heat that builds up in the ship | New and worth it | Fits hiding from sensors (B-170) and the power limit (B-173) |  |
| 21 | Crew with skills who live in cabins | New and worth it | Fits the crew (B-059) and people with an age (B-130) |  |

### Combat (20)

| Pioneer | Title, shortened | For us | Why | Code read |
| --- | --- | --- | --- | --- |
| 6441 | Defending yourself near a station brings the police | New and worth it | Any hit by the player counts as piracy, no matter who fired first. Fits the standing of r3 (B-079) | yes |
| 6424 | Guns fire while you only turn the ship | Same problem | Logged as B-271, issue 187 | yes |
| 6164 | Police scan is faster than any escape by a jump | New and worth it | A choice of balance. Fits the smugglers (B-102) |  |
| 5977 | A parked ship can shoot an enemy that does nothing | Same problem | Our repair of dodging (B-117) may have changed it. Not tried |  |
| 5976 | Enemies never fire missiles | New and worth it | Only one kind of mission does today. It would make fights richer | yes |
| 5952 | Pirates look at your cargo before they attack | New and worth it | Fits the types of pirates (B-078) and our scans (B-076) |  |
| 5566 | A pirate drives along the ground before it takes off | Not for us | One odd case |  |
| 5547 | Plan for new weapons and missiles | Not for us | A work list of Pioneer. We get it with our next update from them |  |
| 5519 | Crew cannot destroy a second ship on order | Not for us | Our copilot fights by itself (B-025) |  |
| 5355 | Guns go on firing while docking | Same problem | Goes with B-271 |  |
| 5202 | Police watch while pirates attack you | New and worth it | Goes with 6441 |  |
| 4706 | Target scanner shows the old target | Same problem | Our scan (B-076) is separate |  |
| 4336 | Police ships do not take off | Not for us | Rare, and from 2018 |  |
| 3535 | Mining laser goes on firing after mining | Same problem | Goes with B-271 |  |
| 3497 | Police crash into the planet while they hunt you | Not for us | From 2015. Goes with 4931 |  |
| 3070 | Talk to other ships in space | Planned | Hail other ships (B-231) |  |
| 2296 | Shots pass through ships that are very close | Same problem | Old. Worth a look in a test fight |  |
| 1257 | Better scanners, and ships that hide | Planned | Sensors (B-041, B-168) and cloaking (B-170) |  |
| 1192 | Wingmen who follow orders | New and worth it | Our allies come to help (B-079), but do not take orders |  |
| 782 | Nicer picture for the missile jammer | Not for us | Only the look |  |

### Missions (19)

| Pioneer | Title, shortened | For us | Why | Code read |
| --- | --- | --- | --- | --- |
| 6474 | Cargo recovery mission cannot fail and always ends at the star | New and worth it | A deadline that counts, more boxes and other places to deliver |  |
| 6249 | Improvements for the mission that finds a person | Not for us | A work list of Pioneer. We get it with our next update from them |  |
| 6104 | Tell how long an orbital scan takes | New and worth it | The advert gives the size of the area, not the time | yes |
| 5878 | Scanning goes on inside a station | Same problem | You can finish a scan while docked |  |
| 5868 | Rescue job is refused because a cabin is taken now | New and worth it | A warning would be enough. The board counts only cabins that are free now | yes |
| 5760 | Bulletin Board fills up with nearly equal jobs | Same problem | Scan jobs pile up when you wait long |  |
| 5681 | Combat jobs without enemies | Not for us | Meant so: low risk can mean no enemy |  |
| 5533 | Landing again at the same station loses a passenger | Same problem | By one player of an old version. Worth a test |  |
| 5518 | You may launch without permission | Not for us | A question of rules. Fits the fines (B-176) |  |
| 5509 | Move passengers between ships | Not for us | You own one ship until B-183 |  |
| 5499 | Reconnaissance job is done without doing it | Not for us | Seen once, not explained there |  |
| 5490 | Rescue job fails with a week left | Not for us | Seen once, not explained there |  |
| 5321 | No jobs to far places in the same star system | New and worth it | Longer trips for better pay |  |
| 5180 | A won fight counts as lost when you come late | New and worth it | Part of the pay would be fairer |  |
| 3006 | Button to give up a mission | New and worth it | B-273 in r5, issue 199 | yes |
| 2486 | Jobs that lead back home | New and worth it | Trips both ways pay better |  |
| 2363 | Talks with people outside the Bulletin Board | Planned | Our story missions and hails (B-098, B-231) |  |
| 2014 | Clock that counts down to the deadline | Done | The list of missions shows the days left | yes |
| 1054 | Pay of missions by one rule | New and worth it | Our own missions need it too |  |

### Map (16)

| Pioneer | Title, shortened | For us | Why | Code read |
| --- | --- | --- | --- | --- |
| 6460 | Axial tilt is shown in radians | Same problem | One line to change. Degrees are what players know | yes |
| 6437 | Orbit planner ignores the time that a burn takes | Planned | B-257 plans burns with their real time |  |
| 6349 | Text is cut off in the system view | Same problem | Fits the details panel of B-237 |  |
| 5939 | Sector map shows no stars | Not for us | Seen once, by one player |  |
| 5897 | Route planner uses the weight of now for later jumps | Same problem | The planned range can be wrong |  |
| 5452 | Odd edges around a star's picture | Not for us | Only the look |  |
| 5271 | Route does not notice that the ship got heavier | Same problem | Only a change of fuel updates it. You may believe that a jump is possible | yes |
| 5226 | Jumps beyond the range look free | Same problem | It shows 0 tons of fuel |  |
| 5178 | Planned route is lost when you load a game | New and worth it | The save keeps the target, not the steps | yes |
| 5030 | A very long route freezes the game for minutes | Same problem | The planner looks at every star on the way at once | yes |
| 5015 | Impossible jumps look possible | Same problem | The same as 5226 |  |
| 2548 | Ask before a jump to an empty star system | New and worth it | You can strand there. The distress call (B-160) helps only afterwards | yes |
| 1420 | Run time until the date on the map | New and worth it | Wait for a good moment to leave without watching |  |
| 1121 | Choose what the star map shows | New and worth it | Prices, factions, distance. Goes with the star colors of B-257 |  |
| 827 | Leave a marker on the ground | New and worth it | Find your mine or your wreck again |  |
| 826 | Lines and numbers on a planet | New and worth it | Goes with 827 |  |

### Trade (5)

| Pioneer | Title, shortened | For us | Why | Code read |
| --- | --- | --- | --- | --- |
| 6444 | Endless money by buying and selling | Same problem | Logged as B-272, issue 188 | yes |
| 5523 | Free fuel of the fuel club never runs out | Same problem | Small. Goes with 5282 |  |
| 5282 | Fuel club: buy cheap, sell at the station | Same problem | Fuel is 20% cheaper there for members. Goes with B-272 | yes |
| 5125 | Words about trade are hard to understand | New and worth it | Our price book (B-151) can say it better |  |
| 1338 | Traders with ships that cannot land | New and worth it | More kinds of ships around stations |  |

### Crashes and lost saves (12)

| Pioneer | Title, shortened | For us | Why | Code read |
| --- | --- | --- | --- | --- |
| 6495 | Game crashes when a ship is destroyed while its beam laser fires | Done | Repaired in r2 (B-081). The save bug beside it is B-262 | yes |
| 6426 | One saved game fails to load with an error in the delivery script | Same problem | The same code. Only seen in Pioneer with a save from another version, so not logged as a bug of its own | yes |
| 6100 | Setting the way back from a finished mission crashes | Same problem | Logged now as B-265, issue 193 | yes |
| 5678 | Game freezes some time after a very long route | Same problem | Waits for a test game | yes |
| 5353 | Bad letters in a save's name crash the game | Done | The game checks the name now | yes |
| 5158 | Flight log is empty after a restart | Not for us | The cause is not known. Our Log Book (B-035) keeps its own entries |  |
| 5101 | Game stops at a jump after a rescue mission | Same problem | Logged now as B-263, issue 191 | yes |
| 4693 | A full disk destroys older saves | Same problem | Logged now as B-264, issue 192 | yes |
| 4288 | Autopilot crashes at a black hole of a mod | Done | A black hole without a size gets one now | yes |
| 4119 | Thousands of mined pieces fill the memory | Same problem | Our AI mines too (B-156). A piece lives for 24 hours, if nothing else is set | yes |
| 3072 | Game hangs when you fall into a star | Same problem | From 2014, and the cause is not known. Reading does not settle it, so it needs one test |  |
| 2724 | Sound reads memory that is gone, at the end of the game | Not for us | From 2014, seen once while the game closed after another error |  |

### Sound (3)

| Pioneer | Title, shortened | For us | Why | Code read |
| --- | --- | --- | --- | --- |
| 4685 | Background sound starts again at 10,000x | Same problem | Small and annoying on long trips |  |
| 2674 | Radio talk near stations | New and worth it | Makes stations feel alive. Fits our stories (B-070) |  |
| 1040 | Station sounds are louder from outside | Same problem | Small |  |

### Building, porting and tools (54)

| Pioneer | Title, shortened | For us | Why | Code read |
| --- | --- | --- | --- | --- |
| 6453 | Useless checks around key bindings in the code | Not for us | Tidying of code without effect for players |  |
| 6410 | Two equal joysticks count as one on Linux | Same problem | Only for players with two of the same stick |  |
| 6231 | Collected faults of the system editor | Not for us | The editor is not in our download |  |
| 6212 | Move a function to another place in the code | Not for us | Tidying of code without effect for players |  |
| 6011 | A mod cannot replace a star system | Not for us | We change the files themselves |  |
| 5788 | Editor's save window does not open on Windows | Not for us | The editor is not in our download, and we have no Windows version yet (B-038) |  |
| 5771 | A joystick with a switch that is always on | Same problem | You cannot set a button with it |  |
| 5723 | Throttle that goes only forward | New and worth it | For owners of a throttle |  |
| 5696 | Small memory leak in the text table | Same problem | Very small. A test tool found it, not a player |  |
| 5555 | Fire with an analog trigger | New and worth it | Needed for the Steam Deck. Fits Steam (B-178) |  |
| 5150 | Installer breaks its folder | Not for us | Only Windows |  |
| 5134 | Ship spins with a drawing tablet | Not for us | Very few players |  |
| 4914 | Screenshot key does not work on Windows | Not for us | Only Windows |  |
| 4769 | Load a script again while the game runs | Not for us | A tool for developers |  |
| 4575 | Full screen covers only a part on Linux | Not for us | One kind of Linux |  |
| 4392 | Saves belong in the usual Linux folder | Done | New installs use it | yes |
| 4110 | Scripts cannot change Russian letters to capitals | Not for us | We write in English first |  |
| 4036 | Random numbers are not perfectly even | Not for us | Nobody will notice |  |
| 3979 | Ask a timer how long it still runs | Not for us | A tool for scripts |  |
| 3910 | Invisible size of ships is too large | Not for us | Without effect for players |  |
| 3787 | Script waits until an order is done | Not for us | Our copilot has its own way |  |
| 3690 | Crash reports on Linux | Not for us | Not on our systems |  |
| 3554 | Landed ships do not take off on order | Not for us | From 2015, about orders in scripts |  |
| 3386 | A mod cannot replace a ship model | Not for us | We change the files themselves |  |
| 3283 | Lights that blink in patterns | Not for us | A tool for makers of models |  |
| 3147 | Analog triggers to roll the ship | Same problem | Goes with 5555 |  |
| 2641 | Model viewer hides moving parts | Not for us | A tool for makers of models |  |
| 2300 | A mod can hide files of the game | Not for us | We change the files themselves |  |
| 2196 | Developer window remembers old commands | Not for us | A tool for developers | yes |
| 2191 | Scripts that run during a pause | Not for us | A tool for scripts |  |
| 2108 | Look at the random numbers | Not for us | Without effect for players |  |
| 2018 | Model viewer shows hidden points | Not for us | A tool for makers of models |  |
| 1992 | One format for maps of heights | Not for us | Tidying of code without effect for players |  |
| 1966 | Smaller files for paint patterns | Not for us | Without effect for players |  |
| 1963 | Color of the writing on models | Not for us | A tool for makers of models |  |
| 1825 | Tell scripts that a ship enters the air | Not for us | No use for us yet |  |
| 1780 | Scripts ask about factions | Not for us | We find our own way when B-195 needs it |  |
| 1717 | Game works out the heat of planets by itself | Not for us | For makers of star systems |  |
| 1508 | Stations of the makers may stand anywhere | Not for us | For makers of star systems |  |
| 1398 | Clean up ships in jumps | Not for us | Tidying of code. Our cs24 covers ships that are gone |  |
| 1378 | Put a ship on open ground | Not for us | A tool for scripts |  |
| 1247 | Build one part of the code in another way | Not for us | Without effect for players |  |
| 1215 | Sort files in one place | Not for us | Tidying of code without effect for players |  |
| 1084 | Faster drawing of text | Not for us | Not slow today |  |
| 1049 | Another way to mix pictures | Not for us | Without effect for players |  |
| 1028 | Scripts may forbid a launch | Not for us | A tool for scripts |  |
| 893 | Scripts free a parking place | Not for us | A tool for scripts |  |
| 790 | Star systems are easier to write | Not for us | The editor does this today |  |
| 773 | Start the scripts anew for each game | Not for us | Large. Our tests look for this kind of fault |  |
| 630 | Scripts hear only what they need | Not for us | Not slow today |  |
| 248 | Split one part of the script tools | Not for us | Tidying of code without effect for players |  |
| 57 | Player stays in the world after death | Not for us | The escape pod (B-121) changed this |  |
| 38 | Split ship and player in the code | Not for us | Large. Wait for ships with AI captains (B-036) |  |
| 23 | Build the next star system during the jump | New and worth it | A shorter wait at the end of a jump |  |

## History

| When | What |
| --- | --- |
| 2026-12-30 | First version (Chris: "And the all list of 293 is here"). |
