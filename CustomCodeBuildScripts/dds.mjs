// Writes textures as DDS files, compressed as DXT1, with all their smaller sizes. For the mined rocks and the ships.
//
// A picture is { w, h, rgb }, with sides that can be divided by 4.

/** Half the size: four pixels become one. */
export function half({ w, h, rgb }) {
	const W = Math.max(1, w>>1), H = Math.max(1, h>>1), out = Buffer.alloc(W*H*3);
	for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) for (let c = 0; c < 3; c++) {
		let t = 0;
		for (const [i, j] of [[0, 0], [1, 0], [0, 1], [1, 1]]) t += rgb[3*(Math.min(h-1, 2*y+j)*w+Math.min(w-1, 2*x+i))+c];
		out[3*(y*W+x)+c] = Math.round(t/4);
	}
	return { w: W, h: H, rgb: out };
}

/** One size as DXT1: for each 4 x 4 pixels two colors, and for each pixel which mix of them. */
function dxt1({ w, h, rgb }) {
	const out = Buffer.alloc(Math.ceil(w/4)*Math.ceil(h/4)*8); let at = 0;
	const pack = c => { const q = (v, n) => Math.max(0, Math.min(n, Math.round(v*n/255))); return q(c[0], 31)<<11|q(c[1], 63)<<5|q(c[2], 31); };
	const open = v => [(v>>11)*255/31, (v>>5&63)*255/63, (v&31)*255/31];
	for (let by = 0; by < h; by += 4) for (let bx = 0; bx < w; bx += 4) {
		const px = [], mid = [0, 0, 0];
		for (let y = 0; y < 4; y++) for (let x = 0; x < 4; x++) { const i = 3*(Math.min(h-1, by+y)*w+Math.min(w-1, bx+x)), p = [rgb[i], rgb[i+1], rgb[i+2]]; px.push(p); for (let c = 0; c < 3; c++) mid[c] += p[c]/16; }
		let axis = [1, 1.1, .9];                                // the direction in which the colors differ most
		for (let n = 0; n < 6; n++) {
			const next = [0, 0, 0];
			for (const p of px) { const d = [p[0]-mid[0], p[1]-mid[1], p[2]-mid[2]], k = d[0]*axis[0]+d[1]*axis[1]+d[2]*axis[2]; for (let c = 0; c < 3; c++) next[c] += k*d[c]; }
			const l = Math.hypot(...next); if (l < 1e-6) break; axis = next.map(v => v/l);
		}
		const l = Math.hypot(...axis), along = px.map(p => ((p[0]-mid[0])*axis[0]+(p[1]-mid[1])*axis[1]+(p[2]-mid[2])*axis[2])/l);
		const lo = Math.min(...along)*.94, hi = Math.max(...along)*.94;
		let a = pack(mid.map((m, c) => m+axis[c]/l*hi)), b = pack(mid.map((m, c) => m+axis[c]/l*lo));
		if (a < b) [a, b] = [b, a];
		const A = open(a), B = open(b), mixes = [A, B, A.map((v, c) => (2*v+B[c])/3), A.map((v, c) => (v+2*B[c])/3)];
		let bits = 0;
		if (a !== b) px.forEach((p, i) => { let best = 0, far = 1e9; mixes.forEach((m, k) => { const d = (p[0]-m[0])**2+(p[1]-m[1])**2+(p[2]-m[2])**2; if (d < far) { far = d; best = k; } }); bits |= best<<2*i; });
		out.writeUInt16LE(a, at); out.writeUInt16LE(b, at+2); out.writeUInt32LE(bits>>>0, at+4); at += 8;
	}
	return out;
}

/** A picture with all its smaller sizes, as a DDS file. */
export function dds(picture) {
	const sizes = [dxt1(picture)]; let p = picture;
	while (p.w > 1 || p.h > 1) { p = half(p); sizes.push(dxt1(p)); }
	const head = Buffer.alloc(128); head.write('DDS ');
	[[4, 124], [8, 0xA1007], [12, picture.h], [16, picture.w], [20, sizes[0].length], [28, sizes.length], [76, 32], [80, 4], [108, 0x401008]].forEach(([i, v]) => head.writeUInt32LE(v, i));
	head.write('DXT1', 84);
	return Buffer.concat([head, ...sizes]);
}
