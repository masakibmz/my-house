extends RefCounted

const CATEGORIES = ["基座", "屋顶", "门窗", "街铺", "草木", "动态"]
const DEPTHS = ["远景", "后排", "后墙", "主体", "门面", "街边", "前景"]
const WEATHER = ["晴朗午后", "橘子黄昏", "蓝调雨夜", "樱吹雪"]
const UNIT = 0.04
# Dimensions in 4 cm design units, retained for format 1 saves.
const BRUSH = {"fence": 2.4, "bush": 1.05, "stone": 2.24, "pot": .78, "ivy": 1.17}
const COLORS = {
	"plaster": ["f3dfbd", "bbd5ca", "e0a87b", "d3c9b8"],
	"tile": ["b6d4cb", "efe1c9", "809dae", "dcc9ad"],
	"wood": ["a0613d", "794834", "ca9156", "534338"],
	"concrete": ["b6b5ad", "e9dfc4", "c7cdba", "98aeb3"],
	"shop": ["916042", "706151", "4a716d", "793e34"],
	"gable": ["434553", "57636b", "894a39", "32495b"],
	"blue": ["29647b", "775145", "a34c39", "597b74"],
	"red": ["b64338", "35556e", "80917d", "93472d"],
	"awning": ["b63928", "285762", "b78238", "56856a"],
	"lamp": ["dd4229", "ffe4af", "b82922", "efa044"],
	"noren": ["203d58", "923023", "4d7060", "804655"],
	"cloth": ["a72d20", "2b445e", "496850", "ba7934"],
	"vend": ["c03924", "d6dcca", "255686", "338a83"],
	"sign": ["943225", "28646b", "752e44", "1e3956"],
	"neon": ["a32330", "23506e", "85354a", "2d5c57"],
	"bush": ["b29dde", "899fc9", "f0acb6", "eee5bc"],
	"pot": ["ba6540", "507887", "e1ba84", "7c5642"],
	"sakura": ["ffb6bd", "fad0c3", "ef8c94", "fff1e4"],
	"tree": ["759448", "819143", "96ac53", "557d47"],
	"ivy": ["598638", "899844", "718849", "41753d"]
}
const FAMILY = {
	"hip": "gable",
	"dormer": "gable",
	"peak": "gable",
	"lane_roof": "gable",
	"wave": "blue",
	"porch": "wood",
	"swing": "lamp",
	"narrow": "plaster",
	"arch": "plaster",
	"lattice": "wood",
	"cafe": "wood",
	"window": "wood",
	"door": "wood",
	"balcony": "wood",
	"terrace": "concrete",
	"stairs": "blue",
	"mart": "blue",
	"cycle": "blue"
}


static func shades(id):
	return COLORS.get(FAMILY.get(id, id), [])


static func swatch(id, index):
	var colors = shades(id)
	return colors[posmod(index, colors.size())] if not colors.is_empty() else "756252"


const GROUPS = [
	[
		["plaster", "白灰泥墙", 80, 42, 3, 1],
		["tile", "薄荷方砖", 80, 42, 3, 1],
		["wood", "杉木板墙", 80, 42, 3, 0],
		["concrete", "清水混凝土", 80, 42, 3, 1],
		["shop", "店铺玻璃墙", 80, 42, 3, 2],
		["step", "青石台阶", 36, 8, 4, 1],
		["stone", "石砌矮墙", 56, 16, 5, 1],
		["fence", "临河护栏", 60, 18, 6, 2],
		["narrow", "窄巷小楼", 40, 42, 3, 0],
		["arch", "转角拱廊", 80, 42, 3, 1],
		["lattice", "木格栅立面", 80, 42, 3, 0],
		["stairs", "外置铁楼梯", 56, 46, 4, 2]
	],
	[
		["gable", "切妻黑瓦", 92, 25, 4, 1],
		["red", "朱红铁顶", 92, 18, 4, 2],
		["blue", "青蓝铁顶", 92, 18, 4, 2],
		["terrace", "屋顶护栏", 84, 16, 4, 2],
		["awning", "条纹雨篷", 52, 12, 5, 0],
		["porch", "木质檐廊", 78, 13, 5, 0],
		["hip", "歇山青瓦", 92, 26, 4, 1],
		["peak", "人字山墙", 91, 29, 4, 1],
		["dormer", "天窗斜顶", 92, 28, 4, 1],
		["wave", "波纹雨棚", 56, 11, 5, 2],
		["lane_roof", "窄巷瓦顶", 49, 22, 4, 1]
	],
	[
		["window", "木格推窗", 28, 24, 4, 2],
		["glass", "落地长窗", 30, 35, 4, 2],
		["port", "圆窗", 21, 21, 4, 2],
		["door", "木质拉门", 23, 36, 4, 0],
		["auto", "自动玻璃门", 31, 36, 4, 2],
		["balcony", "小阳台", 49, 16, 5, 2],
		["ac", "空调外机", 20, 14, 5, 2]
	],
	[
		["mart", "便利店灯箱", 68, 10, 5, 2],
		["noren", "喫茶暖帘", 31, 17, 5, 0],
		["sign", "温泉立牌", 14, 37, 5, 2],
		["lamp", "红白提灯", 12, 19, 5, 0],
		["post", "昭和邮筒", 13, 24, 5, 2],
		["vend", "自动贩卖机", 21, 37, 5, 2],
		["bench", "公园长椅", 32, 17, 5, 0],
		["street", "街灯", 15, 58, 5, 2],
		["cafe", "海风茶屋", 48, 13, 5, 0],
		["cycle", "海边单车", 37, 22, 6, 2]
	],
	[
		["sakura", "八重樱", 103, 103, 5, 3],
		["tree", "青枫", 76, 89, 2, 3],
		["bush", "绣球花丛", 32, 17, 5, 3],
		["ivy", "垂藤", 36, 23, 5, 3],
		["pot", "盆栽花箱", 19, 18, 5, 3],
		["pole", "电线杆", 23, 121, 5, 2],
		["wire", "悬垂电线", 144, 20, 5, 2]
	],
	[
		["steam", "炊烟烟囱", 15, 19, 3, 2],
		["swing", "摇曳灯笼", 15, 23, 5, 0],
		["cloth", "风中暖帘", 35, 17, 5, 0],
		["neon", "夜光拉面", 15, 46, 5, 2],
		["wash", "海风晾衣绳", 61, 26, 5, 3],
		["rail", "海滨电车", 116, 10, 0, 2],
		["cat", "困倦的橘猫", 18, 11, 6, 3],
		["guest", "汽水路人", 13, 32, 6, 3],
		["owner", "乘凉店主", 15, 32, 6, 3],
		["girl", "望海女孩", 14, 15, 5, 3],
		["birds", "枝头小鸟", 34, 11, 6, 3],
		["reader", "读书旅人", 18, 26, 6, 3]
	]
]
const RULES = [
	[["ac"], ["ac"], "cat", 1.15],
	[["vend"], ["vend"], "guest", 1.45],
	[["step"], ["door", "auto", "shop"], "owner", 1.6],
	[["window", "glass", "port"], ["window", "glass", "port"], "girl", 1.7],
	[["pole"], ["pole"], "birds", 5.95],
	[["sakura"], ["bench"], "reader", 2.8]
]
var items = {}
var unlocked = []
var groups = []


func _init():
	for group in GROUPS:
		var ids = []
		for e in group:
			items[e[0]] = {
				"title": e[1],
				"w": e[2],
				"h": e[3],
				"layer": e[4],
				"sound": e[5],
				"group": groups.size()
			}
			ids.append(e[0])
		groups.append(ids)


func available(group):
	var ids = groups[group].duplicate()
	if group == 5:
		ids.resize(6)
		ids.append_array(unlocked)
	return ids


func discover(piece, others):
	var found = []
	for rule in RULES:
		if rule[2] in unlocked:
			continue
		var partners = []
		if piece.id in rule[0]:
			partners = rule[1]
		elif piece.id in rule[1]:
			partners = rule[0]
		else:
			continue
		for other in others:
			if piece.uid == other.uid or not other.id in partners:
				continue
			var gap = Vector3(
				piece.x - other.x, piece.y - other.y, (piece.layer - other.layer) * 0.34
			)
			if gap.length() <= rule[3]:
				unlocked.append(rule[2])
				found.append(rule[2])
				break
	return found
