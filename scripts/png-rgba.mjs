// Minimal PNG decoder (8-bit RGBA / RGB, non-interlaced) -> { width, height, data: Buffer RGBA }.
import { readFileSync } from "node:fs";
import { inflateSync } from "node:zlib";

export function decodePng(path) {
	const file = readFileSync(path);
	let offset = 8;
	let width = 0, height = 0, colorType = 0;
	const idat = [];
	while (offset < file.length) {
		const length = file.readUInt32BE(offset);
		const type = file.toString("ascii", offset + 4, offset + 8);
		const body = file.subarray(offset + 8, offset + 8 + length);
		if (type === "IHDR") {
			width = body.readUInt32BE(0);
			height = body.readUInt32BE(4);
			if (body[8] !== 8 || body[12] !== 0) throw new Error("Only 8-bit non-interlaced PNG");
			colorType = body[9];
		} else if (type === "IDAT") idat.push(body);
		else if (type === "IEND") break;
		offset += 12 + length;
	}
	const channels = colorType === 6 ? 4 : colorType === 2 ? 3 : 0;
	if (!channels) throw new Error("Unsupported PNG color type " + colorType);
	const raw = inflateSync(Buffer.concat(idat));
	const stride = width * channels;
	const out = Buffer.alloc(width * height * 4);
	let prev = Buffer.alloc(stride);
	for (let y = 0; y < height; y++) {
		const filter = raw[y * (stride + 1)];
		const line = Buffer.from(raw.subarray(y * (stride + 1) + 1, (y + 1) * (stride + 1)));
		for (let x = 0; x < stride; x++) {
			const a = x >= channels ? line[x - channels] : 0;
			const b = prev[x];
			const c = x >= channels ? prev[x - channels] : 0;
			let v = line[x];
			if (filter === 1) v += a;
			else if (filter === 2) v += b;
			else if (filter === 3) v += (a + b) >> 1;
			else if (filter === 4) {
				const p = a + b - c, pa = Math.abs(p - a), pb = Math.abs(p - b), pc = Math.abs(p - c);
				v += pa <= pb && pa <= pc ? a : pb <= pc ? b : c;
			}
			line[x] = v & 255;
		}
		for (let x = 0; x < width; x++) {
			const o = (y * width + x) * 4;
			out[o] = line[x * channels];
			out[o + 1] = line[x * channels + 1];
			out[o + 2] = line[x * channels + 2];
			out[o + 3] = channels === 4 ? line[x * channels + 3] : 255;
		}
		prev = line;
	}
	return { width, height, data: out };
}
