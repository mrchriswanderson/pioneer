// Writes PNG files.
import zlib from 'node:zlib';

/** pixels: `channels` bytes for each pixel, 3 (red, green, blue) or 4 (and how solid). */
export function png(w, h, pixels, channels) {
	const chunk = (k, d) => { const b = Buffer.alloc(12+d.length); b.writeUInt32BE(d.length); b.write(k, 4, 'latin1'); d.copy(b, 8); b.writeUInt32BE(zlib.crc32(b.subarray(4, 8+d.length)), 8+d.length); return b; };
	const head = Buffer.alloc(13), row = channels*w, raw = Buffer.alloc((row+1)*h), from = Buffer.from(pixels.buffer, pixels.byteOffset, pixels.length);
	head.writeUInt32BE(w); head.writeUInt32BE(h, 4); head[8] = 8; head[9] = channels === 4 ? 6 : 2;
	for (let y = 0; y < h; y++) {                               // each byte as the difference to the one before it: smaller files
		raw[y*(row+1)] = 1;
		for (let x = 0; x < row; x++) raw[y*(row+1)+1+x] = from[y*row+x]-(x < channels ? 0 : from[y*row+x-channels]);
	}
	return Buffer.concat([Buffer.from('\x89PNG\r\n\x1a\n', 'latin1'), chunk('IHDR', head), chunk('IDAT', zlib.deflateSync(raw, { level: 9 })), chunk('IEND', Buffer.alloc(0))]);
}
