// Draws pictures of the mined rocks (rocks.mjs), so that a person can say what to change before they go into the game.
//
//    node pictures.mjs OUTPUT_FOLDER       PNG pictures (the lettering needs a Mac)
//
// The light is worked out as in the game's shader for models (data/shaders/opengl/multi.frag): one sun, no shadow
// of one part on another.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import zlib from 'node:zlib';
import { execFileSync } from 'node:child_process';
import { KINDS, SHAPES, cross, dot, mesh, random, shape, surface, unit } from './rocks.mjs';

function png(w, h, rgba) {
	const chunk = (k, d) => { const b = Buffer.alloc(12+d.length); b.writeUInt32BE(d.length); b.write(k, 4); d.copy(b, 8); b.writeUInt32BE(zlib.crc32(b.subarray(4, 8+d.length)), 8+d.length); return b; };
	const head = Buffer.alloc(13); head.writeUInt32BE(w); head.writeUInt32BE(h, 4); head[8] = 8; head[9] = 6;
	const raw = Buffer.alloc((4*w+1)*h); for (let y = 0; y < h; y++) rgba.copy(raw, y*(4*w+1)+1, 4*w*y, 4*w*(y+1));
	return Buffer.concat([Buffer.from('\x89PNG\r\n\x1a\n', 'latin1'), chunk('IHDR', head), chunk('IDAT', zlib.deflateSync(raw)), chunk('IEND', Buffer.alloc(0))]);
}

/** A rotation by chance, always the same for the same seed. */
function turned(seed) {
	const r = random(seed*7919+3), z = unit([r()-.5, r()-.5, r()-.5]), x = unit(cross([r()-.5, r()-.5, r()-.5], z)), y = cross(z, x);
	return v => [dot(x, v), dot(y, v), dot(z, v)];
}

const SUN = unit([-.55, .62, .56]), HALF = unit([SUN[0], SUN[1], SUN[2]+1]), AMBIENT = .06, SS = 3;

/** One rock as a picture of size x size, meters across. */
function draw(m, skin, turn, size, meters) {
	const W = size*SS, s = W/meters, depth = new Float32Array(W*W).fill(-1e9), px = new Float32Array(W*W*4);
	const at = m.at.map(turn), N = m.normal.map(turn), R = m.right.map(turn), U = N.map((n, i) => cross(n, R[i]));
	const tex = (map, u, v, j) => {
		const x = u*skin.w-.5, y = v*skin.h-.5, i = Math.floor(x), k = Math.floor(y), a = x-i, b = y-k, q = 3*(k*skin.w+i)+j, d = 3*skin.w;
		return ((map[q]*(1-a)+map[q+3]*a)*(1-b)+(map[q+d]*(1-a)+map[q+d+3]*a)*b)/255;
	};
	for (const [A, B, C] of m.tris) {
		const [ax, ay, az] = at[A], [bx, by, bz] = at[B], [cx, cy, cz] = at[C];
		const x0 = W/2+ax*s, y0 = W/2-ay*s, x1 = W/2+bx*s, y1 = W/2-by*s, x2 = W/2+cx*s, y2 = W/2-cy*s, area = (x1-x0)*(y2-y0)-(x2-x0)*(y1-y0);
		if (area >= 0) continue;                                  // the far side
		for (let y = Math.max(0, Math.floor(Math.min(y0, y1, y2))); y <= Math.min(W-1, Math.ceil(Math.max(y0, y1, y2))); y++)
			for (let x = Math.max(0, Math.floor(Math.min(x0, x1, x2))); x <= Math.min(W-1, Math.ceil(Math.max(x0, x1, x2))); x++) {
				const b = ((x-x0)*(y2-y0)-(x2-x0)*(y-y0))/area, c = ((x1-x0)*(y-y0)-(x-x0)*(y1-y0))/area, a = 1-b-c;
				if (a < -1e-6 || b < -1e-6 || c < -1e-6) continue;
				const z = a*az+b*bz+c*cz, i = y*W+x; if (z <= depth[i]) continue; depth[i] = z;
				const u = a*m.uv[A][0]+b*m.uv[B][0]+c*m.uv[C][0], v = a*m.uv[A][1]+b*m.uv[B][1]+c*m.uv[C][1], n = [0, 0, 0];
				const p = tex(skin.bumps, u, v, 0)*2-1, q = tex(skin.bumps, u, v, 1)*2-1, o = tex(skin.bumps, u, v, 2)*2-1;
				for (let j = 0; j < 3; j++) n[j] = p*(a*R[A][j]+b*R[B][j]+c*R[C][j])+q*(a*U[A][j]+b*U[B][j]+c*U[C][j])+o*(a*N[A][j]+b*N[B][j]+c*N[C][j]);
				const f = unit(n), light = AMBIENT+Math.max(0, dot(f, SUN)), glint = Math.max(0, dot(f, HALF))**skin.shininess;
				for (let j = 0; j < 3; j++) px[4*i+j] = Math.min(1, tex(skin.color, u, v, j)*light+tex(skin.shine, u, v, j)*glint);
				px[4*i+3] = 1;
			}
	}
	const out = Buffer.alloc(size*size*4);
	for (let y = 0; y < size; y++) for (let x = 0; x < size; x++) {
		const t = [0, 0, 0, 0];
		for (let j = 0; j < SS; j++) for (let i = 0; i < SS; i++) for (let c = 0; c < 4; c++) t[c] += px[4*((y*SS+j)*W+x*SS+i)+c];
		for (let c = 0; c < 3; c++) out[4*(y*size+x)+c] = t[3] ? 255*t[c]/t[3] : 0;
		out[4*(y*size+x)+3] = 255*t[3]/SS/SS;
	}
	return 'data:image/png;base64,'+png(size, size, out).toString('base64');
}

const image = (href, x, y, w) => `<image x="${x}" y="${y}" width="${w}" height="${w}" href="${href}"/>`;
const text = (x, y, s, size = 26, color = '#b9bec8', more = '') => `<text x="${x}" y="${y}" font-size="${size}" fill="${color}" ${more}>${s}</text>`;
const MID = 'text-anchor="middle"', BOLD = 'font-weight="700"', WHITE = '#fff';

/** Letters and pictures on a dark page, 1080 wide. Quick Look, which every Mac has, turns it into a PNG. */
function page(name, height, body, folder) {
	const r = random(5), side = Math.max(1080, height), work = fs.mkdtempSync(path.join(os.tmpdir(), 'rocks-'));
	const stars = Array.from({ length: 240 }, () => `<circle cx="${(r()*1080).toFixed(1)}" cy="${(r()*height).toFixed(1)}" r="${(.4+r()*.9).toFixed(1)}" fill="#fff" opacity="${(.15+.5*r()).toFixed(2)}"/>`).join('');
	const svg = path.join(work, name+'.svg');
	fs.writeFileSync(svg, `<svg xmlns="http://www.w3.org/2000/svg" width="${side}" height="${side}" viewBox="0 0 ${side} ${side}" font-family="Helvetica, Arial, sans-serif"><rect width="${side}" height="${side}" fill="#0b0d12"/>${stars}${body.join('')}</svg>`);
	const k = 1.5;
	execFileSync('qlmanage', ['-t', '-s', String(side*k), '-o', work, svg], { stdio: 'ignore' });
	execFileSync('sips', ['-c', String(height*k), String(1080*k), '--cropOffset', '0', '1', svg+'.png', '--out', path.join(folder, name+'.png')], { stdio: 'ignore' });
	fs.rmSync(work, { recursive: true });
	console.log(path.join(folder, name+'.png'));
}

const folder = process.argv[2];
if (!folder) { console.error('usage: node pictures.mjs OUTPUT_FOLDER'); process.exit(2); }
fs.mkdirSync(folder, { recursive: true });
const skins = Object.fromEntries(KINDS.map(k => [k.key, surface(k)]));
const fresh = SHAPES.map(s => mesh(shape(s), 48)), old = SHAPES.map(s => mesh(shape(s, 1), 48));
const FIT = 3.25;                                               // meters across one picture

let body = [text(40, 68, 'What the mining laser shoots loose', 44, WHITE, BOLD), text(40, 108, 'Each kind of ore has its own stone. Three pieces of each, about 2.5 m long.')];
KINDS.forEach((k, i) => {
	const y = 140+i*400;
	body.push(`<path d="M40 ${y}H1040" stroke="#333843" stroke-width="2"/>`, text(40, y+44, k.name, 34, WHITE, BOLD), text(40, y+78, k.look, 25));
	for (let j = 0; j < 3; j++) body.push(image(draw(fresh[(i*2+j*2)%5], skins[k.key], turned(i*10+j+1), 510, FIT), 30+j*345, y+68, 340));
});
page('1-kinds', 140+5*400+10, body, folder);

body = [text(40, 68, 'Freshly broken, or worn round?', 44, WHITE, BOLD), text(40, 108, 'The five shapes. The game turns each piece at random.')];
[['A. Freshly broken: flat faces and sharp edges', fresh], ['B. Worn round, as after ages of small hits', old]].forEach(([name, set], i) => {
	const y = 140+i*520;
	body.push(`<path d="M40 ${y}H1040" stroke="#333843" stroke-width="2"/>`, text(40, y+46, name, 32, WHITE, BOLD));
	set.forEach((m, j) => { const x = j < 3 ? 30+j*345 : 200+(j-3)*345; body.push(image(draw(m, skins.rubbish, turned(j+31), 360, FIT), x+50, y+50+(j < 3 ? 0 : 225), 240)); });
});
page('2-edges', 140+2*520+10, body, folder);

body = [text(40, 68, 'Can you tell them apart from far away?', 44, WHITE, BOLD), text(40, 108, 'The same pieces, closer and farther.')];
KINDS.forEach((k, i) => {
	body.push(text(136+i*202, 166, k.name, 24, WHITE, MID));
	[150, 80, 40, 20].forEach((w, j) => body.push(image(draw(fresh[(i*2)%5], skins[k.key], turned(i*10+1), Math.round(w*1.5), FIT), 136+i*202-w/2, [255, 385, 460, 510][j]-w/2, w)));
});
page('3-far-away', 550, body, folder);

// How large: everything on this page has the same scale, 130 to the meter
const M = 130, floor = 520, small = mesh(shape(SHAPES[0]), 48);
const person = (x, y) => `<g fill="#6d7584"><circle cx="${x}" cy="${y-1.66*M}" r="${.12*M}"/><rect x="${x-.23*M}" y="${y-1.5*M}" width="${.46*M}" height="${.72*M}" rx="16"/><rect x="${x-.19*M}" y="${y-.85*M}" width="${.17*M}" height="${.85*M}" rx="9"/><rect x="${x+.02*M}" y="${y-.85*M}" width="${.17*M}" height="${.85*M}" rx="9"/></g>`;
body = [text(40, 68, 'How large should a piece be?', 44, WHITE, BOLD), text(40, 108, 'One piece is 1 ton. All at the same scale, beside a person of 1.8 m.'), person(110, floor),
	`<rect x="190" y="${floor-2.5*M}" width="${2.5*M}" height="${2.5*M}" fill="none" stroke="#8a93a3" stroke-width="3" stroke-dasharray="10 8"/>`, text(190+1.25*M, floor-1.25*M, 'the box of today', 24, '#b9bec8', MID),
	image(draw(small, skins.rubbish, turned(31), Math.round(FIT*M*1.5), FIT), 700-FIT*M/2, floor-1.05*M-FIT*M/2, FIT*M),
	image(draw(small, skins.rubbish, turned(31), Math.round(FIT*M*.36*1.5), FIT), 960-FIT*M*.18, floor-.4*M-FIT*M*.18, FIT*M*.36)];
[[110, 'Person', '1.8 m'], [190+1.25*M, 'Box', '2.5 m'], [700, 'A. Like the box', '2.5 m, easy to see'], [955, 'B. Real size', '0.9 m, solid rock']].forEach(([x, a, b]) => body.push(text(x, floor+50, a, 27, WHITE, MID+' '+BOLD), text(x, floor+82, b, 22, '#b9bec8', MID)));
page('4-size', 640, body, folder);

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-30 - cs51: First version: pictures of the mined rocks.
//------------------------------------------------------------------------------------/
