// Cartoon currency icon art as SVG: thick dark outlines, bright gradients, white gloss.
// Each entry: name -> { size, svg }. Rendered by scripts/icons/build.mjs.
const INK = "#1b0f2e";

const wrap = (body, defs = "") =>
	`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" width="256" height="256"><defs>${defs}</defs>${body}</svg>`;

const linear = (id, stops, x2 = 0, y2 = 1) =>
	`<linearGradient id="${id}" x1="0" y1="0" x2="${x2}" y2="${y2}">${stops
		.map((c, i) => `<stop offset="${i / (stops.length - 1)}" stop-color="${c}"/>`)
		.join("")}</linearGradient>`;

const radial = (id, stops, cx = 0.38, cy = 0.32, r = 0.75) =>
	`<radialGradient id="${id}" cx="${cx}" cy="${cy}" r="${r}">${stops
		.map((c, i) => `<stop offset="${i / (stops.length - 1)}" stop-color="${c}"/>`)
		.join("")}</radialGradient>`;

// A bar drawn as a dark outline with a coloured core.
const bar = (d, color, core = 12, outline = 26) =>
	`<path d="${d}" fill="none" stroke="${INK}" stroke-width="${outline}" stroke-linecap="round" stroke-linejoin="round"/>` +
	`<path d="${d}" fill="none" stroke="${color}" stroke-width="${core}" stroke-linecap="round" stroke-linejoin="round"/>`;

const shape = (tag, attrs, fill, width = 12) =>
	`<${tag} ${attrs} fill="${fill}" stroke="${INK}" stroke-width="${width}" stroke-linejoin="round" stroke-linecap="round"/>`;

const sparkle = (x, y, r, color = "#ffffff") =>
	`<path d="M${x} ${y - r} Q${x + r * 0.18} ${y - r * 0.18} ${x + r} ${y} Q${x + r * 0.18} ${y + r * 0.18} ${x} ${y + r} Q${x - r * 0.18} ${y + r * 0.18} ${x - r} ${y} Q${x - r * 0.18} ${y - r * 0.18} ${x} ${y - r} Z" fill="${color}" stroke="${INK}" stroke-width="5" stroke-linejoin="round"/>`;

const starPath = (cx, cy, outer, inner, points = 5, rotation = -90) => {
	const parts = [];
	for (let i = 0; i < points * 2; i++) {
		const r = i % 2 === 0 ? outer : inner;
		const a = ((rotation + (i * 180) / points) * Math.PI) / 180;
		parts.push(`${(cx + r * Math.cos(a)).toFixed(1)} ${(cy + r * Math.sin(a)).toFixed(1)}`);
	}
	return `M${parts.join(" L")} Z`;
};

const gearPath = (cx, cy, outer, inner, teeth) => {
	const parts = [];
	const step = (Math.PI * 2) / teeth;
	for (let i = 0; i < teeth; i++) {
		const a = i * step - Math.PI / 2;
		const pts = [
			[inner, a - step * 0.5],
			[inner, a - step * 0.3],
			[outer, a - step * 0.2],
			[outer, a + step * 0.2],
			[inner, a + step * 0.3],
		];
		for (const [r, t] of pts) parts.push(`${(cx + r * Math.cos(t)).toFixed(1)} ${(cy + r * Math.sin(t)).toFixed(1)}`);
	}
	return `M${parts.join(" L")} Z`;
};

const gloss = (cx, cy, rx, ry, rot = -20, opacity = 0.45) =>
	`<ellipse cx="${cx}" cy="${cy}" rx="${rx}" ry="${ry}" transform="rotate(${rot} ${cx} ${cy})" fill="#ffffff" opacity="${opacity}"/>`;

// Small currency icons: shape template + palette per currency.
const gem = (c) =>
	wrap(
		`<path d="M128 18 L222 98 L128 238 L34 98 Z" fill="url(#g)" stroke="${INK}" stroke-width="16" stroke-linejoin="round"/>` +
			`<path d="M128 30 L204 98 L128 98 L52 98 Z" fill="#ffffff" opacity="0.35"/>` +
			`<path d="M128 98 L128 226 L46 104 Z" fill="${c[2]}" opacity="0.35"/>` +
			gloss(104, 70, 18, 9, -40, 0.7),
		linear("g", c),
	);
const orb = (c, inner = "") =>
	wrap(
		shape("circle", 'cx="128" cy="128" r="104"', "url(#g)", 16) + inner + gloss(96, 84, 34, 16, -30, 0.55),
		radial("g", c),
	);
const star = (c, points = 5, innerRatio = 0.48) =>
	wrap(
		`<path d="${starPath(128, 134, 116, 116 * innerRatio, points)}" fill="url(#g)" stroke="${INK}" stroke-width="16" stroke-linejoin="round"/>` +
			gloss(104, 92, 24, 11, -30, 0.6),
		linear("g", c),
	);

export const currencies = {
	essence: wrap(
		`<path d="M128 14 C150 64 212 104 212 160 A84 84 0 0 1 44 160 C44 104 106 64 128 14 Z" fill="url(#g)" stroke="${INK}" stroke-width="16" stroke-linejoin="round"/>` +
			gloss(96, 150, 18, 34, 10, 0.55) +
			sparkle(178, 178, 18),
		radial("g", ["#ffffff", "#d7b8ff", "#9b4dff", "#5d1fc4"], 0.4, 0.55, 0.8),
	),
	shards: gem(["#d8f3ff", "#6ec8ff", "#2f6fe0"]),
	runeDust: wrap(
		sparkle(108, 120, 86, "url(#g)").replace('stroke-width="5"', 'stroke-width="14"') +
			sparkle(196, 70, 40, "#b8fff0").replace('stroke-width="5"', 'stroke-width="12"') +
			sparkle(198, 196, 30, "#b8fff0").replace('stroke-width="5"', 'stroke-width="10"'),
		linear("g", ["#ffffff", "#5ef0c8", "#14a888"]),
	),
	energy: wrap(
		`<path d="M150 14 L54 140 H120 L100 242 L204 108 H138 Z" fill="url(#g)" stroke="${INK}" stroke-width="16" stroke-linejoin="round"/>` +
			`<path d="M144 34 L76 128 H104 Z" fill="#ffffff" opacity="0.5"/>`,
		linear("g", ["#fff7b0", "#ffd53a", "#ff9800"]),
	),
	aether: orb(["#ffe0ff", "#f05aff", "#8a1fc4"], sparkle(128, 128, 44, "#ffffff").replace('stroke-width="5"', 'stroke-width="8"')),
	stardust: star(["#fffbe0", "#ffe27a", "#ffb020"]),
	moonstone: wrap(
		`<path d="M168 22 A108 108 0 1 0 234 166 A86 86 0 1 1 168 22 Z" fill="url(#g)" stroke="${INK}" stroke-width="16" stroke-linejoin="round"/>` +
			`<circle cx="80" cy="150" r="12" fill="#8f9fd6"/><circle cx="118" cy="200" r="9" fill="#8f9fd6"/>` +
			gloss(76, 96, 16, 26, 20, 0.55),
		linear("g", ["#ffffff", "#c4d6ff", "#7f8fd8"]),
	),
	nebulaGas: wrap(
		`<path d="M64 196 A48 48 0 0 1 58 102 A62 62 0 0 1 172 82 A50 50 0 0 1 206 190 Z" fill="url(#g)" stroke="${INK}" stroke-width="16" stroke-linejoin="round"/>` +
			gloss(104, 110, 30, 14, -15, 0.5) +
			sparkle(186, 150, 16),
		linear("g", ["#ffd6f6", "#ff6edc", "#b82aa8"]),
	),
	cometShards: wrap(
		`<path d="M22 30 Q90 60 196 116 L118 196 Q60 92 22 30 Z" fill="url(#tail)" stroke="${INK}" stroke-width="12" stroke-linejoin="round"/>` +
			shape("circle", 'cx="166" cy="166" r="64"', "url(#g)", 16) +
			gloss(146, 140, 20, 10, -35, 0.6),
		radial("g", ["#ffffff", "#7eecff", "#1e9adb"]) + linear("tail", ["#ffffff", "#7eecff"], 1, 1),
	),
	solarFlux: wrap(
		`<path d="${starPath(128, 128, 120, 86, 12, -90)}" fill="#ff9a1a" stroke="${INK}" stroke-width="12" stroke-linejoin="round"/>` +
			shape("circle", 'cx="128" cy="128" r="70"', "url(#g)", 12) +
			gloss(106, 104, 22, 11, -30, 0.6),
		radial("g", ["#fffbd0", "#ffd23a", "#ff8a00"]),
	),
	voidMatter: orb(
		["#c69cff", "#7a2fe6", "#26083f"],
		`<path d="M128 70 A58 58 0 1 1 70 128 A40 40 0 1 0 128 70 Z" fill="#14051f" opacity="0.75"/>`,
	),
	starlight: star(["#ffffff", "#e6f6ff", "#9fc8ff"], 4, 0.36),
	quasarCores: orb(
		["#ffe0e6", "#ff5078", "#a3123c"],
		shape("circle", 'cx="128" cy="128" r="36"', "#fff3c4", 10),
	),
};

// Sunburst used behind the pass ad (rotated in game). White so it can be tinted.
const rays = (() => {
	let body = "";
	const count = 12;
	for (let i = 0; i < count; i++) {
		const a = ((i * 360) / count) * (Math.PI / 180);
		const half = 7.5 * (Math.PI / 180);
		const p = (t) => `${(128 + 128 * Math.cos(t)).toFixed(1)} ${(128 + 128 * Math.sin(t)).toFixed(1)}`;
		body += `<path d="M128 128 L${p(a - half)} L${p(a + half)} Z" fill="url(#ray)"/>`;
	}
	return wrap(
		body + `<circle cx="128" cy="128" r="70" fill="url(#core)"/>`,
		`<radialGradient id="ray" cx="128" cy="128" r="128" gradientUnits="userSpaceOnUse"><stop offset="0.1" stop-color="#ffffff" stop-opacity="1"/><stop offset="0.7" stop-color="#ffffff" stop-opacity="0.55"/><stop offset="1" stop-color="#ffffff" stop-opacity="0"/></radialGradient>` +
			`<radialGradient id="core" cx="0.5" cy="0.5" r="0.5"><stop offset="0" stop-color="#ffffff" stop-opacity="0.9"/><stop offset="1" stop-color="#ffffff" stop-opacity="0"/></radialGradient>`,
	);
})();

export const effects = { rays };
