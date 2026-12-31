// Draws pictures of the ships made by script, so that a person can say what to change before a ship goes into the game.
//
//    node pictures.mjs OUTPUT_FOLDER       PNG pictures
//
// One sun with shadows, and light from all sides that gets darker in corners. The game itself draws no such shadows, so a ship
// looks a little plainer there.
import fs from 'node:fs';
import path from 'node:path';
import zlib from 'node:zlib';
import { spawn } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { apply, cross, dot, sub, triangles, unit } from './kit.mjs';
import * as heterodon from './heterodon.mjs';

const SUN = unit([-.55, .75, -.6]), SS = 2, SKIES = 72;

function png(w, h, rgb) {
	const chunk = (k, d) => { const b = Buffer.alloc(12+d.length); b.writeUInt32BE(d.length); b.write(k, 4, 'latin1'); d.copy(b, 8); b.writeUInt32BE(zlib.crc32(b.subarray(4, 8+d.length)), 8+d.length); return b; };
	const head = Buffer.alloc(13); head.writeUInt32BE(w); head.writeUInt32BE(h, 4); head[8] = 8; head[9] = 2;
	const raw = Buffer.alloc((3*w+1)*h); for (let y = 0; y < h; y++) rgb.copy(raw, y*(3*w+1)+1, 3*w*y, 3*w*(y+1));
	return Buffer.concat([Buffer.from('\x89PNG\r\n\x1a\n', 'latin1'), chunk('IHDR', head), chunk('IDAT', zlib.deflateSync(raw)), chunk('IEND', Buffer.alloc(0))]);
}

/** The pose of a part at a frame of its animation. Moves in a straight line between two keys, which is close enough here. */
function pose(keys, frame) {
	if (frame <= keys[0][0]) return keys[0][1];
	for (let i = 1; i < keys.length; i++) if (frame <= keys[i][0]) { const t = (frame-keys[i-1][0])/(keys[i][0]-keys[i-1][0]); return keys[i][1].map((v, k) => keys[i-1][1][k]*(1-t)+v*t); }
	return keys.at(-1)[1];
}

function scene(s, gear, scoop) {
	const out = [];
	for (const p of s.ship(0)) {
		const m = p.keys ? pose(p.keys, p.name.startsWith('gear') ? gear*96 : 120+scoop*72) : null;
		for (const t of triangles(p.faces)) out.push(m ? { material: t.material, at: t.at.map(v => apply(m, v)), normal: t.normal.map(v => unit(sub(apply(m, v), apply(m, [0, 0, 0])))) } : t);
	}
	return out;
}

/** A view along `dir` (from the eye to the ship). far > 0: the eye is that many meters away, 0: no perspective. */
function camera(dir, center, w, h, meters, far = 0, up = [0, 1, 0]) {
	const f = unit(dir), r = unit(cross(f, Math.abs(dot(f, up)) > .99 ? [0, 0, -1] : up)), u = cross(r, f), k = w/meters;
	return p => { const d = sub(p, center), z = dot(d, f), q = far ? far/(far+z) : 1; return [w/2+dot(d, r)*k*q, h/2-dot(d, u)*k*q, far ? -q : z]; };
}

function raster(list, view, w, h, put) {
	const depth = new Float32Array(w*h).fill(1e9);
	list.forEach((t, n) => {
		const [a, b, c] = t.at.map(view), area = (b[0]-a[0])*(c[1]-a[1])-(c[0]-a[0])*(b[1]-a[1]); if (Math.abs(area) < 1e-9) return;
		const y1 = Math.min(h-1, Math.ceil(Math.max(a[1], b[1], c[1]))), x1 = Math.min(w-1, Math.ceil(Math.max(a[0], b[0], c[0]))), x0 = Math.max(0, Math.floor(Math.min(a[0], b[0], c[0])));
		for (let y = Math.max(0, Math.floor(Math.min(a[1], b[1], c[1]))); y <= y1; y++) for (let x = x0; x <= x1; x++) {
			const q = ((x-a[0])*(c[1]-a[1])-(c[0]-a[0])*(y-a[1]))/area, r = ((b[0]-a[0])*(y-a[1])-(x-a[0])*(b[1]-a[1]))/area, p = 1-q-r;
			if (p < -1e-6 || q < -1e-6 || r < -1e-6) continue;
			const z = p*a[2]+q*b[2]+r*c[2], i = y*w+x; if (z >= depth[i]) continue;
			depth[i] = z; if (put) put(i, n, p, q, r);
		}
	});
	return depth;
}

/** How dark a place is, seen from a direction: a picture of depths from there. */
function shadow(list, from, size) {
	const view = camera(from.map(v => -v), [0, 0, 0], size, size, 34), depth = raster(list, view, size, size);
	return (p, n) => { const [x, y, z] = view([p[0]+n[0]*.06, p[1]+n[1]*.06, p[2]+n[2]*.06]), i = Math.round(y)*size+Math.round(x); return depth[i] < z-.05 ? 0 : 1; };
}

export function draw(s, { dir, center = [0, 0, 0], w, h, meters, far = 0, gear = 0, scoop = 0, up, back = [.075, .085, .11] }) {
	const W = w*SS, H = h*SS, list = scene(s, gear, scoop), view = camera(dir, center, W, H, meters, far, up), hit = new Int32Array(W*H).fill(-1), P = new Float32Array(W*H), Q = new Float32Array(W*H);
	raster(list, view, W, H, (i, n, p, q) => { hit[i] = n; P[i] = p; Q[i] = q; });
	const sun = shadow(list, SUN, 4096), skies = Array.from({ length: SKIES }, (_, i) => { const y = 1-2*(i+.5)/SKIES, a = i*2.399963, r = Math.sqrt(1-y*y), d = [r*Math.cos(a), y, r*Math.sin(a)]; return { d, seen: shadow(list, d, 384), bright: .55+.45*(d[1]+1)/2 }; });
	const eye = unit(dir.map(v => -v)), half = unit([SUN[0]+eye[0], SUN[1]+eye[1], SUN[2]+eye[2]]), light = new Float32Array(W*H*3);
	for (let i = 0; i < W*H; i++) {
		if (hit[i] < 0) { const v = 1.15-.5*Math.hypot((i%W)/W-.5, Math.floor(i/W)/H-.5); for (let k = 0; k < 3; k++) light[3*i+k] = back[k]*v; continue; }
		const t = list[hit[i]], m = s.MATERIALS[t.material], b = [P[i], Q[i], 1-P[i]-Q[i]], mix = v => [0, 1, 2].map(k => b[0]*v[0][k]+b[1]*v[1][k]+b[2]*v[2][k]);
		const p = mix(t.at); let n = unit(mix(t.normal)); if (dot(n, eye) < -.35) n = n.map(v => -v);
		const face = Math.max(0, dot(n, SUN)), lit = face > 0 ? sun(p, n) : 0; let sky = 0, all = 0;
		for (const q of skies) { const c = dot(q.d, n); if (c > 0) { all += c; if (q.seen(p, n)) sky += c*q.bright; } }
		sky /= all; const glint = lit*m.shine*Math.max(0, dot(n, half))**m.shininess, sheen = m.shine*.25*sky*(1-Math.max(0, dot(n, eye)))**3;
		for (let k = 0; k < 3; k++) light[3*i+k] = m.glow ? m.glow[k] : m.color[k]**1.6*(1.15*face*lit*[1, .96, .9][k]+.62*sky*[.86, .94, 1.1][k])+glint*.8+sheen;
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

const folder = process.argv[2], only = process.argv[3], s = heterodon;
if (!folder) { console.error('usage: node pictures.mjs OUTPUT_FOLDER'); process.exit(2); }
fs.mkdirSync(folder, { recursive: true });
const flat = { w: 798, h: 520, meters: 29, center: [0, 0, -.5] };
const PICTURES = {
	'1-front': () => draw(s, { dir: [.75, -.42, .95], center: [0, -.3, -.8], w: 1600, h: 1000, meters: 25.5, far: 48 }),
	'2-back': () => draw(s, { dir: [-.8, -.45, -.95], center: [-1.2, -.3, 1.2], w: 1600, h: 1000, meters: 29, far: 48 }),
	'3-landed-mouth-open': () => draw(s, { dir: [.62, -.1, .95], center: [0, -.4, -3], w: 1600, h: 1000, meters: 23, far: 40, gear: 1, scoop: 1 }),
	'4-sides': () => sheet([[draw(s, { ...flat, dir: [1, 0, 0], center: [0, 0, -.5] }), draw(s, { ...flat, dir: [0, -1, 0], up: [1, 0, 0] })], [draw(s, { ...flat, dir: [0, 0, 1], meters: 20, scoop: 1, gear: 1 }), draw(s, { ...flat, dir: [0, 0, -1], meters: 20 })]]),
	'5-mouth': () => draw(s, { dir: [.3, .1, 1], center: [0, -.6, -10], w: 1600, h: 1000, meters: 10.5, far: 22, scoop: 1 }),
};
// this program starts itself once for each picture, all at the same time
if (!only) for (const name of Object.keys(PICTURES)) spawn(process.execPath, [fileURLToPath(import.meta.url), folder, name], { stdio: 'inherit' }).on('exit', code => { if (code) process.exitCode = 1; });
else { const { w, h, rgb } = PICTURES[only](), file = path.join(folder, `${s.NAME}-${only}.png`); fs.writeFileSync(file, png(w, h, rgb)); console.log(file); }
