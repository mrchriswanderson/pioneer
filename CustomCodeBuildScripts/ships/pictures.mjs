// Draws pictures of the ships made by script, so that a person can say what to change before a ship goes into the game.
//
//    node pictures.mjs OUTPUT_FOLDER       PNG pictures
//
// One sun with shadows, and light from all sides that gets darker in corners. The game itself draws no shadows from the sun
// on a ship, so it looks a little plainer there. Takes about a minute.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawn } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { cross, dot, unit } from './kit.mjs';
import { camera, raster, scene, shadow, skylight } from './light.mjs';
import { paint } from './paint.mjs';
import { png } from './png.mjs';
import * as heterodon from './heterodon.mjs';

const SUN = unit([-.55, .75, -.6]), SS = 2, SKIES = 72;

/** One view. skin: the textures. own: the buyer's three colors, with the paint job 'tint' or 'tint2'. */
export function draw(s, skin, parts, { dir, center = [0, 0, 0], w, h, meters, far = 0, gear = 0, scoop = 0, up, own, job = 'tint', back = [.075, .085, .11] }) {
	const W = w*SS, H = h*SS, list = scene(parts, gear, scoop), view = camera(dir, center, W, H, meters, far, up), hit = new Int32Array(W*H).fill(-1), P = new Float32Array(W*H), Q = new Float32Array(W*H);
	raster(list, view, W, H, (i, n, p, q) => { hit[i] = n; P[i] = p; Q[i] = q; });
	const sun = shadow(list, SUN, 4096), sky = skylight(list, SKIES, 512), eye = unit(dir.map(v => -v)), half = unit([SUN[0]+eye[0], SUN[1]+eye[1], SUN[2]+eye[2]]), light = new Float32Array(W*H*3), size = skin.size;
	const read = (map, u, v, wide = 3) => { const x = Math.max(0, Math.min(size-1.001, u*size-.5)), y = Math.max(0, Math.min(size-1.001, (1-v)*size-.5)), i = Math.floor(x), j = Math.floor(y), a = x-i, b = y-j, at = wide*(j*size+i), row = wide*size; return Array.from({ length: wide }, (_, k) => ((map[at+k]*(1-a)+map[at+wide+k]*a)*(1-b)+(map[at+row+k]*(1-a)+map[at+row+wide+k]*a)*b)/255); };
	for (let i = 0; i < W*H; i++) {
		if (hit[i] < 0) { const v = 1.15-.5*Math.hypot((i%W)/W-.5, Math.floor(i/W)/H-.5); for (let k = 0; k < 3; k++) light[3*i+k] = back[k]*v; continue; }
		const t = list[hit[i]], glass = t.material === 'glass', M = s.MATERIALS.glass, b = [P[i], Q[i], 1-P[i]-Q[i]], join = v => v[0].map((_, k) => b[0]*v[0][k]+b[1]*v[1][k]+b[2]*v[2][k]), p = join(t.at);
		let n = unit(join(t.normal)), color = M.color, shine = M.shine, glow = [0, 0, 0], shininess = M.shininess;
		if (!glass) {
			const [u, v] = join(t.uv); color = read(skin.color, u, v); shine = read(skin.shine, u, v)[0]; glow = read(skin.glow, u, v); shininess = 35;
			if (own) { const q = read(skin[job], u, v, 4), table = [[1, 1, 1], ...own].flatMap(c => [c, c, c, c]), at = Math.max(0, Math.min(14.999, q[0]*16-.5)), i = Math.floor(at); color = color.map((c, k) => c*(1-q[3]+q[3]*(table[i][k]*(i+1-at)+table[i+1][k]*(at-i)))); }
			// The bumps: right is where u grows, up is square to it
			const e1 = t.at[1].map((c, k) => c-t.at[0][k]), e2 = t.at[2].map((c, k) => c-t.at[0][k]), [u1, v1, u2, v2] = [t.uv[1][0]-t.uv[0][0], t.uv[1][1]-t.uv[0][1], t.uv[2][0]-t.uv[0][0], t.uv[2][1]-t.uv[0][1]], q = u1*v2-u2*v1;
			if (Math.abs(q) > 1e-14) { const T = unit(e1.map((c, k) => (c*v2-e2[k]*v1)/q)), B = cross(n, T), m = read(skin.bumps, u, v).map(c => 2*c-1); n = unit(n.map((c, k) => c*m[2]+T[k]*m[0]+B[k]*m[1])); }
		}
		if (dot(n, eye) < -.35) n = n.map(v => -v);
		const face = Math.max(0, dot(n, SUN)), lit = face > 0 ? sun(p[0]+n[0]*.06, p[1]+n[1]*.06, p[2]+n[2]*.06) : 0, high = sky(p, n);
		const glint = lit*shine*Math.max(0, dot(n, half))**shininess, sheen = shine*.25*high*(1-Math.max(0, dot(n, eye)))**3;
		for (let k = 0; k < 3; k++) light[3*i+k] = color[k]**1.6*(1.25*face*lit*[1, .96, .9][k]+.72*high*[.86, .94, 1.1][k])+glint*.7+sheen+(color[k]*.6+.4)*glow[k];
	}
	const out = Buffer.alloc(w*h*3);
	for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) for (let k = 0; k < 3; k++) { let t = 0; for (let j = 0; j < SS; j++) for (let i = 0; i < SS; i++) t += Math.min(1, light[3*((y*SS+j)*W+x*SS+i)+k]); out[3*(y*w+x)+k] = Math.round(255*(t/SS/SS)**(1/1.8)); }
	return { w, h, rgb: out };
}
/** Pictures side by side and below each other, with a thin line between them. */
function sheet(rows) {
	const w = Math.max(...rows.map(r => r.reduce((t, p) => t+p.w, 4*(r.length-1)))), h = rows.reduce((t, r) => t+r[0].h, 4*(rows.length-1)), rgb = Buffer.alloc(w*h*3, 60); let y = 0;
	for (const r of rows) { let x = 0; for (const p of r) { for (let j = 0; j < p.h; j++) p.rgb.copy(rgb, 3*((y+j)*w+x), 3*j*p.w, 3*(j+1)*p.w); x += p.w+4; } y += r[0].h+4; }
	return { w, h, rgb };
}

const [folder, only, cache] = process.argv.slice(2), s = heterodon;
if (!folder) { console.error('usage: node pictures.mjs OUTPUT_FOLDER'); process.exit(2); }
fs.mkdirSync(folder, { recursive: true });
const MAPS = { color: 3, shine: 3, glow: 3, bumps: 3, tint: 4, tint2: 4 };
if (!only) {
	// The paint is worked out once. Then this program starts itself once for each picture, three at the same time
	const work = fs.mkdtempSync(path.join(os.tmpdir(), 'ships-')), parts = s.ship(0), skin = paint([parts], s);
	for (const m in MAPS) fs.writeFileSync(path.join(work, m), skin[m]);
	fs.writeFileSync(path.join(work, 'parts'), JSON.stringify({ size: skin.size, parts }));
	const names = ['1-front', '2-back', '3-landed-mouth-open', '4-sides', '5-mouth', '6-paint-jobs', '7-feet'], next = () => new Promise(done => { const name = names.shift(); if (!name) return done(); spawn(process.execPath, [fileURLToPath(import.meta.url), folder, name, work], { stdio: 'inherit' }).on('exit', code => { if (code) process.exitCode = 1; done(next()); }); });
	await Promise.all([next(), next(), next()]);
	fs.rmSync(work, { recursive: true });
} else {
	const { size, parts } = JSON.parse(fs.readFileSync(path.join(cache, 'parts'), 'utf8')), skin = { size, ...Object.fromEntries(Object.keys(MAPS).map(m => [m, fs.readFileSync(path.join(cache, m))])) };
	const one = o => draw(s, skin, parts, { w: 1600, h: 1000, ...o }), flat = { w: 798, h: 520, meters: 29, center: [0, 0, -.5] }, front = { dir: [.75, -.42, .95], center: [0, -.3, -.8], meters: 25.5, far: 48 };
	const small = (own, job) => one({ ...front, w: 798, h: 498, own, job });
	const PICTURES = {
		'1-front': () => one(front),
		'2-back': () => one({ dir: [-.8, -.45, -.95], center: [-1.2, -.3, 1.2], meters: 29, far: 48 }),
		'3-landed-mouth-open': () => one({ dir: [.62, -.1, .95], center: [0, -.4, -3], meters: 23, far: 40, gear: 1, scoop: 1 }),
		'4-sides': () => sheet([[one({ ...flat, dir: [1, 0, 0] }), one({ ...flat, dir: [0, -1, 0], up: [1, 0, 0] })], [one({ ...flat, dir: [0, 0, 1], meters: 20, scoop: 1, gear: 1 }), one({ ...flat, dir: [0, 0, -1], meters: 20 })]]),
		'5-mouth': () => one({ dir: [.3, .1, 1], center: [0, -.6, -10], meters: 10.5, far: 22, scoop: 1 }),
		'7-feet': () => sheet([[0, .75, 1].map(gear => one({ dir: [-.75, -.22, .62], center: [2.15, -2.9, -5.1], meters: 4.6, far: 14, w: 532, h: 420, gear }))]),
		'6-paint-jobs': () => sheet([[small([[1, 1, 1], [.45, .33, .2], [1, 1, 1]], 'tint2'), small([[.35, .5, .42], [.1, .1, .1], [1, 1, 1]], 'tint')], [small([[.7, .16, .12], [1, 1, 1], [1, 1, 1]], 'tint'), small([[.75, .68, .5], [.12, .13, .15], [1, 1, 1]], 'tint2')]]),
	};
	const { w, h, rgb } = PICTURES[only](), file = path.join(folder, `${s.NAME}-${only}.png`); fs.writeFileSync(file, png(w, h, rgb, 3)); console.log(file);
}
