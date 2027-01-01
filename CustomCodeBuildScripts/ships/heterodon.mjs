// The Heterodon, a mining ship with a real scoop mouth: its shape, moving parts, nozzles and points.
//
// The name is that of the hognose snake, which digs with its turned-up snout. Our own shape.
import { apply, both, box, loft, looking, mirrored, move, nozzle, oct, placed, plate, round, times, triangles, tube, turnX, turnZ } from './kit.mjs';
import { BUYER, cloud, hash, lettering, mix, noise, plates, step } from './paint.mjs';

export const NAME = 'heterodon';

/** The colors, as in the .model file. glow: light that the material gives off. */
export const MATERIALS = {
	paint: { color: [.78, .77, .72], shine: .25, shininess: 30 },
	ochre: { color: [.86, .52, .09], shine: .25, shininess: 30 },
	steel: { color: [.33, .35, .38], shine: .45, shininess: 50 },
	dark: { color: [.10, .105, .12], shine: .3, shininess: 40 },
	glass: { color: [.03, .05, .08], shine: 1, shininess: 120 },
	lamp: { color: [1, .95, .8], shine: 0, shininess: 1, glow: [1, .92, .7] },
	ember: { color: [.9, .35, .08], shine: 0, shininess: 1, glow: [.95, .38, .1] },
};

export const MOVES = { gear_down: [0, 96], scoop_door: [120, 192] };   // frames, 24 a second

// The mouth of the scoop: the opening inside, and where its door hangs
export const MOUTH = { wide: 3.8, high: 2.5, middle: [0, -.8, -10.8], hinge: [0, -2.28, -10.55] };

// The height of the ground under the ship, and its feet: x (also mirrored), z, y while they are up, and how long the legs are
const GROUND = -3.65;
const GEAR = [['front', 2.15, -5.1, -2.5, 1.9], ['rear', 4.2, 8.6, -1.78, 2.6]];

// A flame is as long and half as wide as the scale of its nozzle point. The same factor for all, because the game
// works out the turning from how large the nozzles are next to each other.
const FLAME = 3.45;

// Nozzles: x (also mirrored), y, z, where the flame goes, its size, and whether it only pushes and never turns
const NOZZLES = [
	['main', 4.2, .1, 12.0, [0, 0, 1], 1.45, true],
	['front_up', 3.35, .62, -8.9, [0, 1, 0], .42], ['front_down', 3.35, -1.22, -8.9, [0, -1, 0], .42],
	['front_side', 3.92, -.3, -8.9, [1, 0, 0], .36], ['front_brake', 3.35, -.3, -9.85, [0, 0, -1], .5, true],
	['rear_up', 5.35, 1.72, 7.1, [0, 1, 0], .42], ['rear_down', 5.35, -1.52, 7.1, [0, -1, 0], .42], ['rear_side', 6.08, .1, 7.6, [1, 0, 0], .36],
];

/** detail: 0 the finest, 1 the middle, 2 the coarsest. */
export function ship(detail = 0) {
	const n = [24, 12, 6][detail], few = [12, 8, 6][detail], fine = detail === 0, some = detail < 2, body = [], add = (...f) => { for (const x of f) body.push(...x); };

	// Hull
	add(loft([oct(-6.9, 2.9, 2, -2.3, .7), oct(-6, 3.1, 2.3, -2.4, .8), oct(5, 3.1, 2.3, -2.4, .8), oct(8.6, 2.4, 1.9, -1.7, .8), oct(9.8, 1.8, 1.4, -1.1, .6)], 'paint'));
	add(both(box(3.1, .95, -.5, .12, .42, 10.6, 'ochre', .05)));

	// The snout: turned up, over the mouth
	add(loft([oct(-12.5, 1.25, 1.85, 1.15, .25), oct(-11.9, 2.1, 1.85, .7, .35), oct(-10.6, 2.75, 1.7, .5, .45), oct(-9, 2.85, 1.7, .5, .5), oct(-6.4, 2.9, 2.05, .5, .6)], 'paint'));
	add(plate([[-11.3, .62], [-10.55, -2.3], [-6.5, -2.4], [-6.5, .62]], 1.9, 2.8, 'paint'), plate([[-11.3, .62], [-10.55, -2.3], [-6.5, -2.4], [-6.5, .62]], -2.8, -1.9, 'paint'));
	add(plate([[-10.55, -2.3], [-10.45, -2.05], [-6.5, -2.05], [-6.5, -2.4]], -1.9, 1.9, 'steel'));
	add(box(0, -.8, -7.05, 3.8, 2.6, .3, 'dark'));
	if (some) {
		add(both(plate([[-11.42, .62], [-10.67, -2.34], [-10.4, -2.34], [-11.15, .62]], 1.86, 2.86, 'ochre')));   // the lips
		add(both(plate([[-10.9, .2], [-10.8, -.1], [-7.6, -.1], [-7.6, .2]], 1.78, 1.92, 'ember')));            // light inside
		for (const y of [-1.35, -.35]) {                                                                      // two rollers that break the ore
			const roller = tube(0, 0, -1.85, 1.85, .4, few, 'steel');
			if (fine) for (let k = 0; k < 6; k++) for (let a = 0; a < 5; a++) roller.push(...placed(box(.42, 0, -1.5+k*.6, .24, .16, .24, 'ochre', .06), turnZ(a*72+k*24)));
			add(placed(roller, times(move(0, y, -7.8+(y > -1 ? .3 : 0)), [0, 0, 1, 0, 0, 1, 0, 0, -1, 0, 0, 0, 0, 0, 0, 1])));
		}
	}

	// The place of the mining cannon: a ring at the tip
	add(tube(0, 1.5, -12.95, -12.3, .5, n, 'steel', .06));
	if (some) add(placed(nozzle(.3, .42, .1, few, 'dark', 'dark'), times(move(0, 1.5, -12.92), [-1, 0, 0, 0, 0, 1, 0, 0, 0, 0, -1, 0, 0, 0, 0, 1])));
	if (some) add(both(box(1.35, 1.22, -12.1, .5, .3, .5, 'dark', .1)), both(box(1.38, 1.22, -12.36, .36, .2, .1, 'lamp', .03)));

	// Cabin with two seats side by side
	add(loft([oct(-10, .7, 1.75, 1.5, .1), oct(-8.5, 1.4, 2.95, 1.5, .5), oct(-6.9, 1.55, 3.3, 1.5, .55), oct(-6, 1.55, 3.3, 1.5, .55)], 'glass'));
	add(loft([oct(-6.1, 1.65, 3.4, 1.6, .55), oct(-4.4, 1.65, 3.4, 1.6, .55), oct(-1.6, 1.3, 2.4, 1.6, .3)], 'paint'));
	if (some) {
		for (const [z, w, y] of [[-8.5, 1.4, 2.95], [-7.1, 1.54, 3.26]]) add(loft([oct(z-.08, w+.03, y+.03, 1.5, .5), oct(z+.08, w+.07, y+.07, 1.5, .5)], 'paint'));
		add(plate([[-10.05, 1.7], [-8.5, 3.03], [-6, 3.38], [-6, 3.2], [-8.5, 2.85], [-9.9, 1.6]], -.06, .06, 'paint'));
	}

	// Ore tanks, two on each side
	const tanks = [];
	for (const [z0, z1] of [[-4.9, .1], [.5, 5.5]]) {
		tanks.push(...loft([round(z0, .9, 4.75, -.2, n), round(z0+.35, 1.45, 4.75, -.2, n), round(z0+.8, 1.72, 4.75, -.2, n), round(z1-.8, 1.72, 4.75, -.2, n), round(z1-.35, 1.45, 4.75, -.2, n), round(z1, .9, 4.75, -.2, n)], 'ochre'));
		if (some) for (const z of [z0+1.05, z1-1.05]) tanks.push(...tube(4.75, -.2, z-.14, z+.14, 1.8, n, 'dark', .04), ...box(3.1, -.2, z, 1, 1.3, .5, 'steel'));
		if (fine) tanks.push(...placed(tube(0, 0, 0, .14, .45, 12, 'steel', .04), times(move(4.75, 1.5, (z0+z1)/2), turnX(-90))));
	}
	if (some) tanks.push(...box(4.75, -.2, .3, .9, .9, .9, 'steel'));
	add(both(tanks));

	// Engines
	const engine = [...loft([round(6, 1.1, 4.2, .1, n), round(6.5, 1.6, 4.2, .1, n), round(9.6, 1.7, 4.2, .1, n), round(11, 1.35, 4.2, .1, n)], 'paint'), ...box(2.8, .1, 7.7, 2, 1.5, 2.6, 'steel', .2)];
	if (some) engine.push(...tube(4.2, .1, 9.3, 9.6, 1.76, n, 'ochre', .04), ...tube(4.2, .1, 6.9, 7.0, 1.7, n, 'dark', .02));
	if (some) engine.push(...box(5.3, .1, 7.1, .7, 2.9, .9, 'steel', .15));   // carries the small nozzles, far out, so that the engine does not hide their flames
	// Dark inside: a material that glows does so with the engines off too. The game draws the flame.
	engine.push(...placed(nozzle(1.05, 1.42, 1.05, n, 'dark', 'dark'), move(4.2, .1, 11)));
	add(both(engine));

	// Cooling fins at the tail
	const fin = placed(plate([[4.4, 0], [5.6, 2.1], [8.2, 2.4], [8.4, 0]], -.08, .08, 'dark'), times(move(2, 1.8, 0), turnZ(-28)));
	const edge = placed(plate([[5.55, 2.05], [5.6, 2.25], [8.3, 2.55], [8.25, 2.35]], -.12, .12, 'ochre'), times(move(2, 1.8, 0), turnZ(-28)));
	add(both(fin)); if (some) add(both(edge));

	// Small nozzles, and the blocks that carry the front ones
	add(both(box(3.25, -.3, -8.9, 1.1, 1.6, 1.7, 'steel', .18)));
	if (some) for (const [key, x, y, z, to, size] of NOZZLES) if (key !== 'main') {
		const m = looking([x, y, z], to), back = apply(times(m, move(0, 0, -.16)), [0, 0, 0]), bell = placed(nozzle(size*.45, size*.72, .2, few, 'dark', 'dark'), looking(back, to));
		add(both(bell));
	}

	// Small things
	if (some) {
		add(tube(0, 0, 0, 0, 0, 3, 'steel'));
		add(both(tube(2.05, 2.42, -1.4, 4.2, .13, few, 'steel')), both(tube(1.72, 2.4, -1.4, 4.2, .09, few, 'dark')));
		add(placed(tube(0, 0, 0, .3, .85, n, 'steel', .06), times(move(0, 2.25, 1.2), turnX(-90))), placed(tube(0, 0, .28, .34, .6, n, 'dark', .02), times(move(0, 2.25, 1.2), turnX(-90))));   // hatch on the back
		add(both(box(1.2, 2.32, 3.9, .7, .16, .7, 'steel')));                                                     // places for other parts
		add(both(box(2.95, 1.25, -9.9, .5, .34, .9, 'steel')));                                                   // place of the small gun, and a sensor
		add(loft([oct(-2.4, .9, -2.35, -2.85, .15), oct(.2, 1, -2.3, -2.75, .15)], 'steel'), box(0, -2.6, -2.42, 1.4, .34, .08, 'dark', .03));   // fuel scoop
	}
	if (fine) {
		for (const [x, z, w, l] of [[0, -.4, 1.5, 1.0], [0, 3.6, 1.1, 1.3], [0, 5.6, 1.6, .9]]) add(placed(box(0, 0, 0, w, .18, l, 'paint', .04), times(move(x, z > 5 ? 2.3-(z-5)/9 : 2.3, z), turnX(z > 5 ? 6.34 : 0))));   // the last one lies on the slope
		for (const z of [-4.6, -1.5, 1.6]) add(both(box(1.5, -2.42, z, 1.0, .08, 1.9, 'steel', .03)));
		for (const z of [-5.2, 5.9]) add(both(box(3.05, -.6, z, .16, 1.5, .8, 'steel', .05)));
		add(both(tube(1.55, 1.9, -11.2, -9.9, .07, 8, 'steel')));
		add(loft([round(9.75, 1.0, 0, .15, n), round(10.05, .85, 0, .15, n)], 'steel'), box(0, .95, 9.6, 1.2, .16, .3, 'ember', .04));
		add(both(tube(2.6, -1.1, -7.2, -6.7, .1, 8, 'dark')));
		add(both(box(6.5, .1, 0.3, .1, .3, 1.2, 'steel', .03)), both(box(5.62, -.2, .3, 1.7, .25, .25, 'steel')));
		add(placed(tube(0, 0, 0, 1.5, .035, 6, 'steel'), times(move(-.9, 2.3, 5.2), turnX(-90))), placed(tube(0, 0, 0, 1.0, .035, 6, 'steel'), times(move(-.6, 2.3, 5.5), turnX(-90))));
	}

	// Landing gear: straight up into the hull. The first pose is "up". A ship lands and docks but never rolls, so it has
	// feet and no wheels. When a foot is down, the clamps at both its ends fold out and hold on to the pad.
	const claw = x => [...plate([[-.08, .1], [.3, .13], [.42, .02], [.3, -.04], [-.08, -.08]], x-.13, x+.13, 'steel'), ...plate([[.27, .11], [.42, .05], [.6, -.2], [.47, -.2]], x-.1, x+.1, 'ochre')];
	const claws = some ? [...claw(-.36), ...claw(.36)] : [], DOWN = 72;
	const leg = long => { const out = [...placed(tube(0, 0, 0, long, .2, few, 'steel'), times(move(0, .2, 0), turnX(-90))), ...box(0, .13, 0, 1.25, .26, 1.7, 'dark', .1)]; if (some) out.push(...placed(tube(0, 0, long*.45, long, .29, few, 'paint'), times(move(0, .2, 0), turnX(-90)))); return out; };
	const parts = [{ name: 'body', faces: body.filter(f => f.at.length > 2) }];
	for (const [key, x, z, up, long] of GEAR) for (const [side, s] of [['right', 1], ['left', -1]]) {
		parts.push({ name: `gear_${key}_${side}`, faces: leg(long), keys: [[0, move(s*x, up, z)], [DOWN, move(s*x, GROUND, z)], [96, move(s*x, GROUND, z)]] });
		if (some) for (const [end, e] of [['ahead', -1], ['behind', 1]]) {
			const fold = (y, turn) => times(move(s*x, y+.2, z+e*.8), turnX(-e*turn));   // the hinge, .2 above the ground
			const faces = e > 0 ? claws : placed(claws, [-1, 0, 0, 0, 0, 1, 0, 0, 0, 0, -1, 0, 0, 0, 0, 1]);
			parts.push({ name: `gear_${key}_${side}_clamp_${end}`, faces, keys: [[0, fold(up, 80)], [DOWN, fold(GROUND, 80)], [84, fold(GROUND, 40)], [96, fold(GROUND, 0)]] });
		}
	}

	// The door of the mouth hangs on its lower edge and opens like a jaw
	const lid = [...plate([[-.76, 2.84], [-.02, .02], [.14, .06], [-.6, 2.88]], -1.84, 1.84, 'steel')];
	if (some) for (const x of [-1.2, 0, 1.2]) lid.push(...plate([[-.84, 2.7], [-.14, .16], [-.02, .1], [-.7, 2.74]], x-.14, x+.14, 'ochre'));
	parts.push({ name: 'scoop_door', faces: lid, keys: [[120, move(...MOUTH.hinge)], [156, times(move(...MOUTH.hinge), turnX(-42))], [192, times(move(...MOUTH.hinge), turnX(-84))]] });
	return parts;
}

/** Nozzles, lights, cameras and the places of parts. All have a +z that points away from the ship. */
export function points() {
	const out = [], AHEAD = [0, 0, -1], put = (name, at, to, size) => out.push({ name, matrix: looking(at, to, size) });
	for (const [key, x, y, z, to, size, only] of NOZZLES) for (const [side, s] of [['right', 1], ['left', -1]]) put(`thruster_${only ? 'linear_' : ''}${key}_${side}`, [s*x, y, z], [s*to[0], to[1], to[2]], size*FLAME);
	put('navlight_red_1', [-6.6, .1, .3], [-1, 0, 0]); put('navlight_green_1', [6.6, .1, .3], [1, 0, 0]);
	put('tag_landing', [0, GROUND, 0], [0, -1, 0]);
	put('tag_camera_front', [0, 2.7, -9.4], AHEAD); put('tag_camera_rear', [0, .6, 10.4], [0, 0, 1]); put('tag_camera_left', [-6.9, .4, 0], [-1, 0, 0]);
	put('tag_camera_right', [6.9, .4, 0], [1, 0, 0]); put('tag_camera_top', [0, 3.8, -4], [0, 1, 0]); put('tag_camera_bottom', [0, -3.1, 0], [0, -1, 0]);
	put('tag_weapon_mining', [0, 1.5, -12.95], AHEAD); put('tag_weapon_s1', [2.95, 1.45, -10.35], AHEAD);
	put('tag_utility_s2_1', [-2.95, 1.45, -10.35], AHEAD); put('tag_utility_s1_2', [1.2, 2.4, 3.9], [0, 1, 0]); put('tag_utility_s1_3', [-1.2, 2.4, 3.9], [0, 1, 0]);
	put('tag_fuel_scoop', [0, -2.6, -2.46], AHEAD);
	put('tag_cargo_scoop', MOUTH.middle, [0, -.25, -1]);          // the rule for it is being designed (B-335)
	return out;
}

/** A simple closed body for bumps and shots. Its feet reach the ground: a port on the ground docks a ship only when this body touches the pad. */
export const collision = () => [{ name: 'collision', faces: [
	...loft([oct(-12.9, .5, 1.95, 1, .2), oct(-11.4, 2.5, 1.85, .4, .4), oct(-10.5, 2.85, 1.8, -2.35, .4), oct(-6, 3.1, 2.3, -2.4, .8), oct(5, 3.1, 2.3, -2.4, .8), oct(9.9, 1.9, 1.5, -1.2, .6)], 'paint'),
	...loft([oct(-9.6, .8, 1.9, 1.6, .1), oct(-8.5, 1.4, 2.95, 1.6, .4), oct(-6.8, 1.65, 3.4, 1.6, .5), oct(-4.4, 1.65, 3.4, 1.6, .5), oct(-1.6, 1.3, 2.4, 1.6, .3)], 'paint'),
	...both([...loft([round(-4.9, 1, 4.75, -.2, 8), round(-4.1, 1.8, 4.75, -.2, 8), round(4.7, 1.8, 4.75, -.2, 8), round(5.5, 1, 4.75, -.2, 8)], 'paint'), ...loft([round(6, 1.2, 4.2, .1, 8), round(6.5, 1.75, 4.2, .1, 8), round(9.6, 1.75, 4.2, .1, 8), round(12, 1.4, 4.2, .1, 8)], 'paint')]),
	...GEAR.flatMap(([, x, z, up]) => both(box(x, (GROUND+up+.7)/2, z, 1.25, up+.7-GROUND, 1.7, 'paint'))),
] }];

/** The shield: an egg around the whole ship. */
export const shield = () => [{ name: 'shield', faces: loft(Array.from({ length: 15 }, (_, i) => { const a = Math.PI*(i+.12)/14.24, z = -.4-15.2*Math.cos(a), s = Math.sin(a)**.75; return Array.from({ length: 24 }, (_, k) => { const b = 2*Math.PI*k/24; return [8.6*s*Math.cos(b), .1+5*s*Math.sin(b), z]; }); }), 'paint') }];
export { triangles, mirrored };

// ---- the paint ----

const ORE = [.42, .25, .15], SOOT = [.07, .065, .06], METAL = [.42, .43, .45];
const isTank = (p, material) => material === 'ochre' && Math.abs(p[0]) > 2.9 && p[2] > -5 && p[2] < 5.6;
const isEngine = (p, material) => p[2] > 5.9 && Math.hypot(Math.abs(p[0])-4.2, p[1]-.1) > 1 && Math.abs(p[0]) > 2.5 && material === 'paint';

/** The plate at a place: how far to its edge in meters, and its number by chance. */
function plate_at([x, y, z], n, material) {
	const p = [x, y, z], around = (cx, cy, r) => Math.atan2(y-cy, Math.abs(x)-cx)*r;
	if (Math.abs(n[2]) > .95 && (isTank([x, y, z*.99], material) || isEngine(p, material))) return { gap: 1, id: .5 };   // their flat ends are one plate
	if (isTank(p, material)) return plates(z+20, around(4.75, -.2, 1.72)+20, 2.5, 2.7);
	if (isEngine(p, material)) return plates(z+20, around(4.2, .1, 1.65)+20, 1.9, 1.73);
	if (material === 'dark' || (Math.abs(x) < .85 && y > 2.1 && z > -1 && z < 6.1 && Math.abs(n[1]) < .9)) return { gap: 1, id: .5 };   // the low sides of the hatches
	const [a, b] = Math.abs(n[2]) > .8 ? [x, y] : Math.abs(n[1]) > .72 ? [z, x] : [z, y];
	return material === 'steel' ? plates(a+40, b+40.3, 1.7, .95) : plates(a+40, Math.abs(b)+40.1, 2.4, 1.25);
}

/** How far something stands out, in meters: joints between plates, dents, and the ribs of the cooling fins. */
export function height(p, n, material, part) {
	const { gap, id } = plate_at(p, n, material), fin = material === 'dark' && p[1] > 2 && p[2] > 4;
	let h = -.012*(1-step(.008, .035, gap))+.004*id*step(.0, .04, gap)+.012*noise(p[0]*1.3, p[1]*1.3, p[2]*1.3);
	if (fin) h += .02*Math.abs((p[2]*5)%1-.5);
	if (material === 'steel' || part.startsWith('scoop')) h += .006*noise(p[0]*9, p[1]*9, p[2]*9);
	return h;
}

/** The color of a place, how much it shines, its own light, and where the buyer's colors go. */
export function look(p, n, material, part, light) {
	const [x, y, z] = p, side = Math.abs(x), M = MATERIALS[material], { gap, id } = plate_at(p, n, material), joint = 1-step(.006, .035, gap);
	const spots = cloud(x*1.1+3, y*1.1, z*1.1), streaks = cloud(x*2.4, y*2.4+7, z*.35), fineness = noise(x*14, y*14, z*14);
	let color = [...M.color], shine = M.shine, glow = [0, 0, 0], tint = 0, tint2 = [BUYER[0], 0];
	if (material === 'lamp') return { color: [1, .96, .85], shine: 0, glow: [1, .95, .8], tint: [BUYER[0], 0], tint2: [BUYER[0], 0] };
	if (material === 'ember') return { color: [1, .5, .18], shine: 0, glow: [1, .6, .3], tint: [BUYER[0], 0], tint2: [BUYER[0], 0] };

	if (material === 'paint') {
		color = [.86, .85, .81].map(v => v*(.93+.1*id)); tint = 1; tint2 = [BUYER[0], 1];
		// The second paint job: blotches along the back, as on a hognose snake
		if (Math.abs(n[2]) < .95 && y > -1.2) { const beat = Math.sin(z*1.45+1.2*noise(z*.7, 3, x*.4)), wide = beat > 0 ? 2.55*beat-.05+(.7*noise(x*1.5, z*1.5, 2)-.2)*step(0, .4, beat) : -1;
			tint2[0] = BUYER[0]+(BUYER[1]-BUYER[0])*step(-.07, .07, Math.min(wide-side, y-.95)); }
		if (isEngine(p, material)) { const burnt = step(9.8, 11, z+.5*spots); color = mix(color, [.36, .31, .29], .75*burnt); shine += .15*burnt; tint -= .8*burnt; tint2 = [tint2[0], 1-.8*burnt]; }
		// Name on the back, readable from behind
		if (n[1] > .8 && lettering('HETERODON', x+1.62, 6.75-z, .42)) { color = [.16, .16, .17]; }   // takes the buyer's color too: dark stays dark, and no light edge shows
		// A row of small windows in the hump behind the cabin
		if (side > 1.2 && Math.abs(n[0]) > .8 && y > 2.32 && y < 2.62 && z > -5.75 && z < -4.55 && (z+5.75)%.42 < .27) { color = [.9, .85, .7]; glow = [.85, .75, .5]; tint = 0; tint2 = [tint2[0], 0]; }
	} else if (material === 'ochre') {
		color = M.color.map(v => v*(.93+.1*id)); tint2 = [BUYER[0], 0];
		// Black stripes on the edges of the mouth and of its door
		if ((z < -9.9 && y < .7 && n[2] < -.5) || part.startsWith('scoop')) { const s = ((part.startsWith('scoop') ? y*1.1 : y*1.1+side*.9)+20)%.62; if (s < .31) { color = [.09, .09, .1]; shine = .15; } }
		// Numbers on the tanks
		if (isTank(p, material) && side > 5.3) { const right = x > 0, front = z < .3, middle = front ? -2.4 : 3, across = right ? middle-z : z-middle; if (lettering(front ? (right ? '1' : '2') : (right ? '3' : '4'), across+.38, y+.72, 1.06)) color = [.12, .11, .1]; }
		// Paint comes off to the metal, mostly at the front
		const worn = step(.63, .7, spots*.75+.25*fineness+(z < -9.9 || part.startsWith('scoop') ? .08 : 0)-(isTank(p, material) && side > 5.3 && Math.abs(y+.2) < .9 ? .16 : 0)); color = mix(color, METAL, worn); shine += .25*worn;
	} else if (material === 'steel') {
		color = M.color.map(v => v*(.85+.25*id+.2*(fineness-.5))); shine *= .7+.5*spots;
		if (part.startsWith('scoop')) color = mix(color, [.5, .5, .5], .4*step(.5, .7, streaks));
	} else if (material === 'dark') {
		if (z > 10.9 && side > 2) { const hot = step(11.5, 12.05, z+.15*spots); color = mix(color, [.27, .19, .16], hot); color = mix(color, [.17, .2, .3], .6*step(11.1, 11.35, z)*(1-step(11.45, 11.7, z))); shine += .2; }
		else if (y > 2 && z > 4) color = color.map(v => v*(.8+.6*Math.abs((z*5)%1-.5)));
	}

	// Joints, dirt in the corners, streaks to the back, and dust of the ore around the mouth
	color = color.map(v => v*(1-.55*joint)); shine *= 1-.6*joint;
	const dirt = Math.min(.75, .55*(1-Math.min(1, light*1.35))*(.6+.8*spots)+.42*step(.56, .8, streaks)*(material === 'dark' ? .3 : 1)); color = mix(color, SOOT.map(v => v*2.1), dirt*.62); shine *= 1-.7*dirt;
	const mouth = Math.hypot(side*.8, (y+.9)*1.1, Math.max(0, z+10.2)*.8, Math.min(0, z+11)), dust = Math.min(.8, (1-step(1.2, 4.6, mouth))*(.25+.85*spots)); if (material !== 'dark' || z < -6) { color = mix(color, ORE, dust*.7); shine *= 1-.7*dust; }
	// Ore runs down below the lids of the tanks
	if (isTank(p, material)) { const lid = Math.min(Math.abs(z+2.4), Math.abs(z-3)), run = (1-step(.15, .5, lid+.25*noise(z*6, y*.8, x)))*step(-1.4, 1.2, y); color = mix(color, ORE, .55*run*(.4+spots)); }
	return { color: color.map(v => v*(.97+.06*fineness)), shine: Math.max(0, shine), glow, tint: [BUYER[0], Math.max(0, tint)], tint2 };
}
