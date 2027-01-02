extends RefCounted
## One painted mood per panel. Colours are hex: sky top / middle / horizon, disc,
## far and near silhouettes, rim light, mist and accent.

const P := {
	"dusk": ["2b2a5e", "b5557a", "f6a65a", "fff1c1", "8a5678", "2a1636", "ffc27a", "f3b58a", "ffb347", "city", "petal", Vector2(0.70, 0.52), 26.0, 0.15],
	"snow": ["1f3a5f", "6f9cc0", "dbeaf2", "f4fbff", "8fb0c8", "1d3148", "d8f1ff", "e6f2fa", "bfe8ff", "peaks", "snow", Vector2(0.22, 0.22), 18.0, 0.2],
	"grove": ["061d24", "12535a", "7fbf9c", "d8ffd9", "2c6a66", "051618", "9ff0c8", "8fd6b8", "c8ff8a", "forest", "firefly", Vector2(0.52, 0.30), 30.0, 0.1],
	"ice": ["0d0f33", "2c3e86", "8fb6e8", "e8f0ff", "425a9e", "0b0e28", "a8d0ff", "9fc0ee", "8fd8ff", "peaks", "snow", Vector2(0.80, 0.20), 22.0, 0.8],
	"temple": ["140a2a", "46245c", "c0637a", "ffe8d0", "5a3a70", "110720", "ffb46a", "a05a86", "ff9a3c", "temple", "ember", Vector2(0.18, 0.24), 24.0, 0.7],
	"blood": ["10030a", "5a0f1c", "d04a2c", "ff9a6a", "6a1a24", "0e0308", "ff6a4a", "9a2a2a", "ff5a3c", "forest", "ember", Vector2(0.50, 0.34), 62.0, 0.35],
	"dawn": ["33406e", "d98c9a", "ffe0b0", "fff6d8", "9a7a9a", "2a1f3e", "ffd7a0", "ffd9c0", "ffcf6a", "peaks", "petal", Vector2(0.30, 0.55), 30.0, 0.0],
	"deep": ["030812", "0b2036", "1d5a6a", "6fd0d0", "12354a", "020609", "6fe0e0", "2f7a84", "6ff5ff", "cave", "drip", Vector2(0.5, -0.3), 40.0, 0.0],
	"banyan": ["10210f", "35592e", "c8c46a", "fff3a0", "4c6a3a", "091409", "e8e680", "a8c070", "f0ff80", "forest", "firefly", Vector2(0.76, 0.36), 34.0, 0.0],
	"fungus": ["0a0418", "24103c", "5a2a7a", "d08cff", "30184c", "07030e", "d08cff", "6a3a9a", "e09cff", "cave", "firefly", Vector2(0.5, -0.3), 40.0, 0.0],
	"ruins": ["24140f", "8a4a28", "f0b866", "ffe6b0", "8a5a40", "1c0e09", "ffcf80", "d89a60", "ffb040", "temple", "ember", Vector2(0.62, 0.44), 32.0, 0.0],
	"storm": ["07050e", "2a1a3a", "8a3a4a", "f0e0ff", "3a2448", "06040b", "ffab6a", "6a3a5a", "ff7a3c", "temple", "ember", Vector2(0.50, 0.24), 48.0, 0.6],
}


static func get_pal(key: String) -> Dictionary:
	var a: Array = P[key]
	return {
		"top": Color(a[0]), "mid": Color(a[1]), "low": Color(a[2]), "disc": Color(a[3]),
		"far": Color(a[4]), "near": Color(a[5]), "rim": Color(a[6]), "mist": Color(a[7]),
		"accent": Color(a[8]), "theme": a[9], "particle": a[10],
		"disc_pos": a[11], "disc_r": a[12], "stars": a[13],
	}
