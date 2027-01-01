class_name GameData
extends RefCounted

const WIDTH = 960
const HEIGHT = 500
const GROUND = 420.0
const STAGE_LENGTH = 2400.0
const FLOOR_TOP = 358.0
const FLOOR_BOTTOM = 486.0
const GRAVITY = 2400.0
const JUMP_FORCE = -820.0
const MOVE_SPEED = 230.0
const MOVE_ACCEL = 1500.0
const DEPTH_SPEED = 210.0
const LANE_REACH = 40.0

const CAMPAIGNS = [
	"I · THE RED SANDS",
	"II · THE NORTHERN ROAD",
	"III · THE FROZEN KINGDOMS",
]

const ENEMY_DEF = {
	"bandit": {"hp": 18, "dmg": 5, "speed": 135.0, "range": 62.0, "windup": 0.5, "recover": 0.62, "color": "#8a5a3a"},
	"guard": {"hp": 30, "dmg": 8, "speed": 92.0, "range": 70.0, "windup": 0.65, "recover": 0.8, "color": "#7a4a9a", "shield": true},
	"brute": {"hp": 48, "dmg": 13, "speed": 62.0, "range": 84.0, "windup": 0.95, "recover": 1.05, "color": "#5a5a7a"},
	"boss": {"hp": 230, "dmg": 11, "speed": 108.0, "range": 92.0, "windup": 0.72, "recover": 0.85, "color": "#b03a3a"},
	"archer": {"hp": 16, "dmg": 6, "speed": 130.0, "range": 66.0, "windup": 0.55, "recover": 0.7, "color": "#6a5a8a"},
	"spearman": {"hp": 26, "dmg": 9, "speed": 95.0, "range": 96.0, "windup": 0.62, "recover": 0.75, "color": "#7a4a3a", "shield": true},
	"germanic": {"hp": 30, "dmg": 10, "speed": 105.0, "range": 80.0, "windup": 0.7, "recover": 0.8, "color": "#6a4a2a"},
	"celtic": {"hp": 22, "dmg": 7, "speed": 125.0, "range": 70.0, "windup": 0.55, "recover": 0.65, "color": "#3a5a3a", "shield": true},
	"dacian": {"hp": 28, "dmg": 9, "speed": 100.0, "range": 88.0, "windup": 0.65, "recover": 0.75, "color": "#5a4a6a", "shield": true},
	"pict": {"hp": 20, "dmg": 7, "speed": 135.0, "range": 68.0, "windup": 0.5, "recover": 0.6, "color": "#2a4a5a"},
	"sarmatian": {"hp": 34, "dmg": 11, "speed": 110.0, "range": 92.0, "windup": 0.7, "recover": 0.8, "color": "#7a5a2a"},
	"numidian": {"hp": 16, "dmg": 5, "speed": 150.0, "range": 66.0, "windup": 0.45, "recover": 0.55, "color": "#8a6a3a"},
	"centurion": {"hp": 44, "dmg": 12, "speed": 90.0, "range": 78.0, "windup": 0.6, "recover": 0.7, "color": "#8a2a22", "shield": true},
}

const ENEMY_SCORE = {
	"bandit": 100, "guard": 200, "brute": 400, "boss": 1000,
	"archer": 150, "spearman": 250, "germanic": 200, "celtic": 150,
	"dacian": 200, "pict": 150, "sarmatian": 300, "numidian": 150,
	"centurion": 350,
}

const CHARS = {
	"player": {
		"name": "FELIX", "latin": "The Ninth's Ghost", "hp": 100, "spd": 1.0, "dmg": 1.0,
		"desc": "The Ninth Legion was sold to an ambush by the men who commanded it. Felix crawled out of the mass grave wearing his dead men's armor. He does not want his honor back. He wants the butchers' heads.",
	},
	"gladiator": {
		"name": "KAESO", "latin": "The Gravedigger", "hp": 120, "spd": 0.85, "dmg": 1.45,
		"desc": "Twenty years he buried the arena's dead, and learned where every man keeps his fear. Then he buried a magistrate's son alive, and found he liked the work. The spade is still sharp.",
	},
	"auxilia": {
		"name": "VALERIA", "latin": "The Wolf of Campania", "hp": 85, "spd": 1.25, "dmg": 0.8,
		"desc": "They sold her family to the games for a debt her father could not pay. She came back with two knives and a wolf's patience. The debt is still open.",
	},
}

const DIFFICULTIES = {
	"story": {"label": "STORY", "desc": "Foes hit softly, fall fast, and attack one at a time. 3 lives.", "enemy_hp": 0.75, "enemy_dmg": 0.55, "enemy_spd": 0.85, "atk_cd": 1.5, "max_attackers": 1, "lives": 3},
	"warrior": {"label": "WARRIOR", "desc": "The intended balance of steel and blood. 2 lives.", "enemy_hp": 1.0, "enemy_dmg": 1.0, "enemy_spd": 1.0, "atk_cd": 1.0, "max_attackers": 2, "lives": 2},
	"barbarian": {"label": "BARBARIAN", "desc": "Tougher, faster, deadlier foes who gang up on you. 1 life.", "enemy_hp": 1.3, "enemy_dmg": 1.6, "enemy_spd": 1.15, "atk_cd": 0.72, "max_attackers": 3, "lives": 1},
}

const INVENTORY_ITEMS = [
	{"id": "armor", "name": "Lorica Segmentata", "desc": "Segmented plate armor of the Ninth, dents and all.", "effect": "Damage taken -15%"},
	{"id": "vest", "name": "Chainmail Vest", "desc": "Riveted mail over a linen shirt.", "effect": "+15 max health"},
	{"id": "helmet", "name": "Crested Helmet", "desc": "Bronze helm with a horsehair crest.", "effect": "Parry window +0.05s"},
	{"id": "helmet2", "name": "Officer Helmet", "desc": "A centurion's polished helm.", "effect": "Start stages with 25 fury"},
	{"id": "greaves", "name": "Greaves", "desc": "Bronze shin guards, strapped tight.", "effect": "Move speed +8%"},
	{"id": "belt", "name": "War Belt", "desc": "Studded leather battle belt.", "effect": "Dash cooldown -25%"},
]

const INTRO_SLIDES = [
	{
		"img": "res://assets/story/escape.jpg",
		"title": "I · THE FLIGHT FROM ROME",
		"text": "Falsely accused of losing his legion's Eagle, a soldier was stripped of his rank and thrown to the arena sands. The crowd's roar was not his ending. When the gates opened to drag away the dead, he walked out among them — battered, branded, and done with asking Rome for anything.",
	},
	{
		"img": "res://assets/story/road.jpg",
		"title": "II · A DISGRACED MAN ON THE ROAD",
		"text": "Hunted with silver on his head, he follows the old roads north, trading sword-work for bread and sleeping where the wolves do not. Every mile from Rome is a mile further from the noose. Behind him, the hunt learns his smell.",
	},
	{
		"img": "res://assets/story/frontier.jpg",
		"title": "III · THE NORTHERN ROAD",
		"text": "They say a disgraced soldier can only wash his name clean at the frontier. Beyond the Alps a warlord gathers the tribes against Rome, wearing the eagles of dead legions. If honor cannot be had back — it will be taken out of his hide.",
	},
]

const CAMP_INTROS = [
	[{
		"img": "res://assets/story/escape.jpg",
		"title": "CAMPAIGN I · THE RED SANDS",
		"text": "Rome has already judged you once. From the arena sands to the magistrate's burning villa, every step of this campaign is an argument won with a blade. The Red Sands remember every man who fell on them. Add to the count.",
	}],
	[{
		"img": "res://assets/story/road.jpg",
		"title": "CAMPAIGN II · THE NORTHERN ROAD",
		"text": "Beyond the Alps there are no magistrates left to bribe and no crowds left to please. Only the forest, the pass, and the fort where your legion's eagle hangs in enemy hands. The north does not care whether you are sorry.",
	}],
	[{
		"img": "res://assets/story/frontier.jpg",
		"title": "CAMPAIGN III · THE FROZEN KINGDOMS",
		"text": "The snow keeps what it kills. Cross the ashen villages and the frozen field, and at the end of the white road the Carrion King waits, wearing the eagles of the legions he has eaten.",
	}],
]

const STAGES = [
	{
		"id": "arena", "name": "I · THE RED SANDS", "sub": "Ludus Magnus, Rome", "camp": 0,
		"story": "Condemned for striking a magistrate, you are thrown to the sands with a wooden sword and no armor. The crowd wants a show. Give them one they will scream about.",
		"sky": ["#3a1c14", "#7a3020"], "ground": "#b4885a", "deco": "arena",
		"waves": [[{"kind": "bandit", "count": 2}], [{"kind": "bandit", "count": 3}], [{"kind": "bandit", "count": 2}, {"kind": "guard", "count": 1}]],
		"props": [{"x": 520, "d": 0.25, "kind": "crate"}, {"x": 640, "d": 0.75, "kind": "barrel"}, {"x": 1500, "d": 0.4, "kind": "urn"}, {"x": 1620, "d": 0.8, "kind": "crate"}, {"x": 2200, "d": 0.3, "kind": "barrel"}],
	},
	{
		"id": "subura", "name": "II · THE SUBURRA", "sub": "Streets of Rome", "camp": 0,
		"story": "The magistrate's hunters tracked you to the worst alleys of the Suburra, where the poor sell their children and the rich sell their silence. No one will hear you die here. Make sure they hear them.",
		"sky": ["#1a1420", "#4a2a3a"], "ground": "#5a4a44", "deco": "city",
		"waves": [[{"kind": "bandit", "count": 3}], [{"kind": "guard", "count": 1}, {"kind": "archer", "count": 2}], [{"kind": "bandit", "count": 2}, {"kind": "brute", "count": 1}, {"kind": "numidian", "count": 1}]],
		"props": [{"x": 560, "d": 0.7, "kind": "urn"}, {"x": 680, "d": 0.2, "kind": "crate"}, {"x": 1440, "d": 0.5, "kind": "barrel"}, {"x": 1560, "d": 0.85, "kind": "urn"}, {"x": 2240, "d": 0.35, "kind": "crate"}],
	},
	{
		"id": "villa", "name": "III · THE VILLA OF ASH", "sub": "A magistrate's estate", "camp": 0,
		"story": "The magistrate who sold your legion feasts behind marble walls while his guards drink your dead men's wine. Tonight the villa burns, and every scream in it is one you paid for.",
		"sky": ["#241018", "#5a2430"], "ground": "#6a4a3e", "deco": "city",
		"waves": [[{"kind": "guard", "count": 2}], [{"kind": "bandit", "count": 1}, {"kind": "archer", "count": 1}, {"kind": "spearman", "count": 1}], [{"kind": "brute", "count": 1}, {"kind": "spearman", "count": 2}, {"kind": "numidian", "count": 2}]],
		"props": [{"x": 540, "d": 0.3, "kind": "urn"}, {"x": 660, "d": 0.7, "kind": "urn"}, {"x": 1480, "d": 0.25, "kind": "crate"}, {"x": 2180, "d": 0.6, "kind": "barrel"}, {"x": 2280, "d": 0.2, "kind": "crate"}],
	},
	{
		"id": "forest", "name": "IV · THE GALLIC FOREST", "sub": "Transalpina", "camp": 1,
		"story": "Bounty men followed you over the Alps, paid in Roman silver to die trying. Among the oaks the road itself turns against you. The crows have learned to follow you.",
		"sky": ["#16241a", "#2a4a34"], "ground": "#3a4a2e", "deco": "forest",
		"waves": [[{"kind": "celtic", "count": 2}, {"kind": "bandit", "count": 2}], [{"kind": "germanic", "count": 2}, {"kind": "bandit", "count": 2}], [{"kind": "celtic", "count": 2}, {"kind": "archer", "count": 1}, {"kind": "germanic", "count": 1}]],
		"props": [{"x": 580, "d": 0.4, "kind": "barrel"}, {"x": 700, "d": 0.8, "kind": "crate"}, {"x": 1520, "d": 0.3, "kind": "barrel"}, {"x": 2260, "d": 0.7, "kind": "crate"}],
	},
	{
		"id": "pass", "name": "V · THE ALPINE PASS", "sub": "The mountain road", "camp": 1,
		"story": "The pass is narrow and the night has no bottom. Things move on the rocks above the road. There is no room to be surrounded here — only room to hold, and to kill.",
		"sky": ["#101a24", "#2a3a4a"], "ground": "#4a4a44", "deco": "forest",
		"waves": [[{"kind": "germanic", "count": 2}, {"kind": "guard", "count": 1}, {"kind": "bandit", "count": 1}], [{"kind": "dacian", "count": 2}, {"kind": "spearman", "count": 1}, {"kind": "brute", "count": 1}, {"kind": "centurion", "count": 1}], [{"kind": "dacian", "count": 2}, {"kind": "germanic", "count": 2}, {"kind": "archer", "count": 1}]],
		"props": [{"x": 600, "d": 0.6, "kind": "crate"}, {"x": 1500, "d": 0.2, "kind": "barrel"}, {"x": 2200, "d": 0.8, "kind": "crate"}, {"x": 2300, "d": 0.4, "kind": "barrel"}],
	},
	{
		"id": "fort", "name": "VI · THE RHINE FORT", "sub": "Frontier of the Empire", "camp": 1,
		"story": "Your old fort flies a foreign flag over your old legion's grave. The deserters inside sold their oath for tribal silver. You never abandoned the Eagle. Tonight you collect what they owe.",
		"sky": ["#20182a", "#3a3450"], "ground": "#4a444a", "deco": "fort",
		"waves": [[{"kind": "dacian", "count": 2}, {"kind": "spearman", "count": 2}, {"kind": "guard", "count": 1}], [{"kind": "sarmatian", "count": 2}, {"kind": "brute", "count": 1}, {"kind": "centurion", "count": 1}], [{"kind": "sarmatian", "count": 1}, {"kind": "dacian", "count": 2}, {"kind": "archer", "count": 1}]],
		"props": [{"x": 560, "d": 0.25, "kind": "crate"}, {"x": 680, "d": 0.75, "kind": "barrel"}, {"x": 1460, "d": 0.5, "kind": "crate"}, {"x": 1580, "d": 0.2, "kind": "barrel"}, {"x": 2240, "d": 0.65, "kind": "crate"}],
	},
	{
		"id": "village", "name": "VII · THE ASHEN VILLAGE", "sub": "The frozen north", "camp": 2,
		"story": "The northern villages are empty. No smoke, no dogs, no children — only doors left open and the warlord's mark carved into every wall. Whatever took them is still close.",
		"sky": ["#141c28", "#2e3e52"], "ground": "#c8d4e0", "deco": "snow",
		"waves": [[{"kind": "pict", "count": 3}, {"kind": "bandit", "count": 1}], [{"kind": "pict", "count": 2}, {"kind": "archer", "count": 1}, {"kind": "sarmatian", "count": 1}], [{"kind": "sarmatian", "count": 2}, {"kind": "pict", "count": 2}, {"kind": "brute", "count": 1}, {"kind": "centurion", "count": 1}]],
		"props": [{"x": 540, "d": 0.7, "kind": "barrel"}, {"x": 660, "d": 0.3, "kind": "crate"}, {"x": 1500, "d": 0.6, "kind": "urn"}, {"x": 2220, "d": 0.25, "kind": "barrel"}, {"x": 2320, "d": 0.75, "kind": "crate"}],
	},
	{
		"id": "snowfield", "name": "VIII · THE FROZEN FIELD", "sub": "Armies beneath the snow", "camp": 2,
		"story": "Two armies broke on this field and neither was allowed to leave. Their survivors still walk the snow in their rotted colors, and they will not let you pass unblooded.",
		"sky": ["#0e1622", "#28384e"], "ground": "#d4deea", "deco": "snow",
		"waves": [[{"kind": "pict", "count": 2}, {"kind": "sarmatian", "count": 1}, {"kind": "archer", "count": 1}], [{"kind": "sarmatian", "count": 1}, {"kind": "centurion", "count": 1}, {"kind": "guard", "count": 1}, {"kind": "pict", "count": 1}], [{"kind": "sarmatian", "count": 2}, {"kind": "pict", "count": 2}, {"kind": "germanic", "count": 1}]],
		"props": [{"x": 580, "d": 0.35, "kind": "crate"}, {"x": 1480, "d": 0.75, "kind": "barrel"}, {"x": 2260, "d": 0.45, "kind": "crate"}],
	},
	{
		"id": "boss", "name": "IX · THE WARLORD", "sub": "Vulturix, the Carrion King", "camp": 2,
		"story": "Vulturix waits before the gate with an axe two men could barely lift, wearing the eagles of the legions he has eaten. No wall behind you. No legion before you. Only steel.",
		"sky": ["#101826", "#2a3448"], "ground": "#c8d4e0", "deco": "snow",
		"waves": [[{"kind": "boss", "count": 1}]],
		"props": [{"x": 520, "d": 0.3, "kind": "barrel"}, {"x": 640, "d": 0.7, "kind": "crate"}],
	},
]

const LEVEL_EDGES = {
	"arena": ["subura", "forest"],
	"subura": ["villa"],
	"villa": ["pass"],
	"forest": ["pass"],
	"pass": ["fort"],
	"fort": ["village", "snowfield"],
	"village": ["boss"],
	"snowfield": ["boss"],
	"boss": [],
}

const NODE_POS = {
	"arena": Vector2(70, 250), "subura": Vector2(230, 120),
	"villa": Vector2(230, 390), "forest": Vector2(400, 120),
	"pass": Vector2(560, 250), "fort": Vector2(710, 250),
	"village": Vector2(830, 120), "snowfield": Vector2(830, 390),
	"boss": Vector2(930, 250),
}

static func depth_y(depth: float) -> float:
	return FLOOR_TOP + depth * (FLOOR_BOTTOM - FLOOR_TOP)

static func stage_index(id: String) -> int:
	for i in range(STAGES.size()):
		if STAGES[i]["id"] == id:
			return i
	return 0

static func barrier_x(wave: int) -> float:
	return 700.0 + wave * 800.0

static func is_unlocked(id: String, cleared: Array) -> bool:
	if id == "arena":
		return true
	for from_id in LEVEL_EDGES:
		if cleared.has(from_id) and LEVEL_EDGES[from_id].has(id):
			return true
	return false

static func max_hp(character: String, equipped: Dictionary) -> float:
	return float(CHARS.get(character, CHARS["player"])["hp"]) + (15.0 if equipped.get("vest", false) else 0.0)

static func sprite_height(kind: String) -> float:
	match kind:
		"boss": return 255.0
		"brute": return 225.0
		"sarmatian": return 215.0
		"numidian", "germanic", "centurion": return 200.0
		"guard", "spearman": return 195.0
		"archer": return 180.0
		_: return 185.0
