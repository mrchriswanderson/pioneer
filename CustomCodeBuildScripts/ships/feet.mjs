// Takes the wheels off a ship of the original game and puts landing feet on the same legs (B-367).
//
//    node feet.mjs            all ships in SHIPS below. Run it again after a change here, and commit the files. A few seconds
//    node feet.mjs --check    changes nothing, and fails when a file is not what this script makes
//
// Ships land and dock but never roll. Each foot stays inside the space that the wheels had, with its sole at the same height,
// so the ship stands as before and the gear still folds into the hull. Leg, doors, animation, collision shape and textures stay.
//
// It always starts from the original files, which it reads out of git, so it can run any number of times.
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { loft, plate, triangles } from './kit.mjs';

const ROOT = path.join(path.dirname(fileURLToPath(import.meta.url)), '../..');
const ORIGINAL = fs.readFileSync(path.join(ROOT, 'CustomCodeBuildScripts/fork-settings.sh'), 'utf8').match(/^UPSTREAM_NOW=["']?([0-9a-f]{40})/m)[1];   // the upstream commit that our fork stands on

/**
 * files: the finest detail level first, and the meshes that hold wheels with the number of faces of the wheels, so that a changed original is noticed.
 * foot: see foot() below. plain: the mesh of a middle or far detail level.
 * skin: parts of the ship's own texture, as x0, y0, x1, y1 in pixels from the top left, on a texture of `size`.
 */
const SHIPS = [{
	name: 'coronatrix',
	size: [2048, 1024],
	skin: { steel: [7, 400, 41, 438], dark: [416, 804, 524, 809] },
	files: {
		'coronatrix_hi.dae': [['Landing_gear_010-mesh', 720, 'rear'], ['Landing_gear_005-mesh', 720, 'rear'], ['Landing_gear_006-mesh', 624, 'front']],
		'coronatrix_mid.dae': [['Landing_gear_003-mesh', 198, 'rear', 'plain'], ['Landing_gear_001-mesh', 153, 'front', 'plain']],
		'coronatrix_low.dae': [['Landing_gear_007-mesh', 198, 'rear', 'plain'], ['Landing_gear_004-mesh', 153, 'front', 'plain']],
	},
	feet: {
		rear: { x: -.205, z: 0, wide: .29, long: .86, reach: .13, slant: .13, leg: [0, 0, -.2, .083] },
		front: { x: 0, z: .1, wide: .58, long: .3, reach: .07, leg: [0, 0, -.3, .1] },
	},
}];

/**
 * A foot, in meters around the origin of the wheels: x right, y up, z to the stern.
 * x, z: its middle. wide, long: the pad. reach: how far the clamps stand out ahead and behind. ground: the height of the sole.
 * slant: how far the edge of the pad on the side of the leg draws back at the ground. A leg that folds in at an angle needs it.
 * leg: x and z of the leg, the height where the foot takes hold of it, and how thick it is there.
 */
function foot({ x, z, wide, long, reach, slant = 0, leg: [lx, lz, ly, lr] }, ground, plain) {
	const ring = (y, w, l, c, at = [x, z]) => [[w-c, l], [w, l-c], [w, c-l], [w-c, -l], [c-w, -l], [-w, c-l], [-w, l-c], [c-w, l]].map(([a, b]) => [at[0]+a, y, at[1]+b]);
	const w = wide/2, l = long/2, c = .07, top = ground+.1, out = [], pad = (y, less) => { const back = slant*(top-y)/.1; return ring(y, w-less-back/2, l-less, Math.min(c, w-less-back/2-.01), [x-back/2, z]); };
	out.push(...loft([pad(ground, .015), pad(ground+.035, 0)], 'dark'));                                         // the sole
	out.push(...loft([pad(ground+.035, 0), pad(ground+.075, 0), pad(top, .03)], 'steel'));              // the pad
	const bend = top+(ly-top)*.45, half = (a, b) => a*.45+b*.55, n = lr*.42;                                                         // from the pad to the leg
	out.push(...loft([ring(top-.01, lr*1.35, Math.min(lr*2.2, l*.8), n), ring(bend, lr*1.15, lr*1.25, n, [half(lx, x), half(lz, z)]), ring(ly+.03, lr, lr, n, [lx, lz])], 'steel'));
	const clampAt = [-.62, .62].map(k => k*(w-slant/2)-slant/2), thick = Math.min(.035, (w-slant/2)*.3);
	for (const e of [-1, 1]) for (const dx of clampAt) {
		const side = s => s.map(([a, b]) => [z+e*(l+a), ground+b]);                                                                  // a: out from the pad, b: up from the ground
		if (plain) { out.push(...plate(side([[-.05, .1], [reach*.65, .11], [reach, 0], [reach-.05, 0], [-.05, .04]]), x+dx-thick, x+dx+thick, 'steel')); continue; }
		out.push(...plate(side([[-.09, .125], [reach*.5, .125], [reach*.8, .085], [reach*.55, .05], [-.09, .05]]), x+dx-thick, x+dx+thick, 'steel'));
		out.push(...plate(side([[reach*.45, .1], [reach*.85, .09], [reach, 0], [reach-.035, 0]]), x+dx-thick*.8, x+dx+thick*.8, 'dark'));
	}
	return out;
}

const list = (text, tag) => { const m = text.match(new RegExp(`(<${tag}(?: [^>]*)?>)([^<]*)(</)`)); if (!m) throw Error(`no ${tag}`); return { at: m.index+m[1].length, end: m.index+m[1].length+m[2].length, words: m[2].trim().split(/\s+/) }; };
const num = v => +v.toFixed(6)+0;

/** One mesh with its wheels replaced. text: the <geometry> element. */
function refit(text, id, wheels, leg, ship, plain) {
	const kinds = [...text.matchAll(/<input semantic="(\w+)" source="#([^"]+)" offset="(\d)"/g)].map(m => ({ kind: m[1], source: m[2], at: +m[3] })), wide = kinds.length;
	const source = kind => kinds.find(k => k.kind === kind).source, from = { VERTEX: `${id}-positions`, NORMAL: source('NORMAL'), TEXCOORD: source('TEXCOORD'), COLOR: source('COLOR') }, stride = { VERTEX: 3, NORMAL: 3, TEXCOORD: 2, COLOR: 4 };
	const data = {}; for (const k in from) { const { words } = list(text, `float_array id="${from[k]}-array"`); data[k] = Array.from({ length: words.length/stride[k] }, (_, i) => words.slice(i*stride[k], (i+1)*stride[k])); }
	const counts = list(text, 'vcount').words.map(Number), p = list(text, 'p').words.map(Number), order = kinds.sort((a, b) => a.at-b.at).map(k => k.kind);
	let k = 0; const faces = counts.map(n => { const f = Array.from({ length: n }, (_, i) => p.slice((k+i)*wide, (k+i+1)*wide)); k += n; return f; });

	// The wheels are the piece that reaches lowest. Pieces: faces that share corners
	const key = f => data.VERTEX[f[0]].map(v => (+v).toFixed(4)).join(), up = new Map(), root = a => { while (up.get(a) !== a) a = up.get(a); return a; };
	for (const f of faces) { const ks = f.map(key); for (const a of ks) if (!up.has(a)) up.set(a, a); for (const a of ks) up.set(root(a), root(ks[0])); }
	const height = f => Math.min(...f.map(c => +data.VERTEX[c[0]][2])), low = faces.reduce((a, b) => height(a) < height(b) ? a : b), piece = root(key(low[0]));
	const gone = faces.filter(f => root(key(f[0])) === piece), kept = faces.filter(f => root(key(f[0])) !== piece), shape = ship.feet[leg];
	if (gone.length !== wheels) throw Error(`${ship.name} ${id}: the lowest piece has ${gone.length} faces, not ${wheels}. The original has changed: look at it first`);
	const box = fs => [0, 1, 2].map(i => { const v = fs.flatMap(f => f.map(c => +data.VERTEX[c[0]][i])); return [Math.min(...v), Math.max(...v)]; });
	// The finest level comes first. Its wheels say how high the sole is and how much space there is: the others have rounder numbers
	shape.space ??= box(gone); const space = shape.space, ground = space[2][0];

	// Keep the numbers of the other faces as they are written, without those that only the wheels used
	const now = {}, lists = {}; for (const kind of order) { now[kind] = new Map(); lists[kind] = []; }
	const put = (kind, words) => { const s = words.join(' '); if (!now[kind].has(s)) { now[kind].set(s, lists[kind].length); lists[kind].push(s); } return now[kind].get(s); };
	const moved = new Map(), outFaces = kept.map(f => f.map(c => order.map((kind, i) => { const a = `${i} ${c[i]}`; if (!moved.has(a)) { moved.set(a, lists[kind].length); lists[kind].push(data[kind][c[i]].join(' ')); } return moved.get(a); })));

	const parts = foot(shape, ground, plain), color = data.COLOR[0], all = parts.flatMap(f => f.at), lo = [0, 1, 2].map(i => Math.min(...all.map(q => q[i]))), hi = [0, 1, 2].map(i => Math.max(...all.map(q => q[i])));
	const over = [[-lo[0]+space[0][0], hi[0]-space[0][1]], [-hi[2] < space[1][0] ? space[1][0]+hi[2] : 0, -lo[2]-space[1][1]], [space[2][0]-lo[1], hi[1]-space[2][1]]].flat().map(num);
	if (over.slice(0, 5).some(v => v > .001)) throw Error(`${ship.name} ${id}: the foot is larger than the wheels were: ${over}`);
	const [W, H] = ship.size;
	const mapped = triangles(parts.map(f => {                       // each face is laid flat on a part of the texture
		const [a, b, c] = f.at, e = b.map((v, i) => v-a[i]), g = c.map((v, i) => v-a[i]), n = [e[1]*g[2]-e[2]*g[1], e[2]*g[0]-e[0]*g[2], e[0]*g[1]-e[1]*g[0]].map(Math.abs), axis = n.indexOf(Math.max(...n)), [i, j] = [[2, 1], [0, 2], [0, 1]][axis], [x0, y0, x1, y1] = ship.skin[f.material];
		const share = (q, m) => (q[m]-lo[m])/(hi[m]-lo[m]);
		return { ...f, uv: f.at.map(q => [(x0+(x1-x0)*share(q, i))/W, 1-(y0+(y1-y0)*(1-share(q, j)))/H]) };
	}));
	for (const t of mapped) outFaces.push(t.at.map((q, i) => { const words = { VERTEX: [q[0], -q[2], q[1]].map(num), NORMAL: [t.normal[i][0], -t.normal[i][2], t.normal[i][1]].map(num), TEXCOORD: t.uv[i].map(num), COLOR: color }; return order.map(kind => put(kind, words[kind])+0); }));

	// Write it back
	const swap = (tag, body) => { const { at, end } = list(text, tag); text = text.slice(0, at)+body+text.slice(end); };
	for (const kind of order) {
		const s = from[kind], n = lists[kind].length;
		swap(`float_array id="${s}-array"`, lists[kind].join(' '));
		text = text.replace(new RegExp(`(<float_array id="${s}-array" count=")\\d+`), `$1${n*stride[kind]}`).replace(new RegExp(`(<accessor source="#${s}-array" count=")\\d+`), `$1${n}`);
	}
	swap('vcount', outFaces.map(f => f.length).join(' ')+' '); swap('p', outFaces.flat(2).join(' '));
	text = text.replace(/(<polylist [^>]*count=")\d+/, `$1${outFaces.length}`);
	const tri = fs => fs.reduce((t, f) => t+f.length-2, 0);
	console.log(`  ${id}: ${tri(faces)} triangles before, ${tri(outFaces)} now, sole at ${ground}`);
	return text;
}

const check = process.argv.includes('--check');
for (const ship of SHIPS) for (const [file, meshes] of Object.entries(ship.files)) {
	const at = `data/models/ships/${ship.name}/${file}`;
	let text = execFileSync('git', ['-C', ROOT, 'show', `${ORIGINAL}:${at}`], { encoding: 'utf8', maxBuffer: 1 << 28 });
	console.log(at);
	for (const [id, wheels, key, plain] of meshes) {
		const a = text.indexOf(`<geometry id="${id}"`), b = text.indexOf('</geometry>', a); if (a < 0) throw Error(`${file} has no ${id}`);
		text = text.slice(0, a)+refit(text.slice(a, b), id, wheels, key, ship, plain)+text.slice(b);
	}
	if (!check) fs.writeFileSync(path.join(ROOT, at), text);
	else if (fs.readFileSync(path.join(ROOT, at), 'utf8') !== text) { console.log('  FAIL: this file is not what feet.mjs makes'); process.exitCode = 1; }
}
