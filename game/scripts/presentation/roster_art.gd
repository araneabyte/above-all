extends RefCounted

const Art = preload("res://scripts/presentation/fantasy_art.gd")
const Elements = preload("res://scripts/data/elements.gd")
const Attack = preload("res://scripts/combat/roster_attack.gd")
const INK := Color("#302942")
const CREAM := Color("#FFEBCA")

static func boss(canvas: CanvasItem, bank: RefCounted, spec: Dictionary, state: String, age: int, at: Vector2, motion: bool, alpha: float = 1.0) -> void:
	var id: String = spec["pattern"]
	var radius: float = spec["size"]
	var color := Elements.color(spec["element"])
	var dimensions := Vector2.ONE * radius * 2.75
	if bank.paint_exact(canvas, "boss_" + id, state, age, at, dimensions, Color(1,1,1,alpha)):
		return
	if state != "idle" and bank.paint_exact(canvas, "boss_" + id, "idle", age, at, dimensions, Color(1,1,1,alpha)):
		return
	var wave := sin(age * 0.17) if motion else 0.0
	var pulse := 1.12 if state == "tell" else (0.91 if state == "recovery" else 1.0)
	var scale := Vector2(1.0 + wave * 0.014, 1.0 - wave * 0.021) if state == "idle" else Vector2.ONE
	var angle := 0.0
	if state == "death" and motion:
		var progress := clampf(age / 66.0, 0.0, 1.0)
		match id:
			"tortoise", "steel_porcupine":
				scale = Vector2.ONE.lerp(Vector2(0.36,0.36),progress)
			"jellyfish", "radiant_axolotl":
				scale = Vector2.ONE.lerp(Vector2(0.65,1.19),progress)
			"fat_dragon", "toxic_toad", "banana_capybara":
				scale = Vector2.ONE.lerp(Vector2(1.07,0.43),progress)
			"thunder_butterfly", "astral_manta", "sonic_bat":
				scale = Vector2.ONE.lerp(Vector2(0.44,0.91),progress)
				angle = progress * 0.38
			_:
				scale = Vector2.ONE.lerp(Vector2(0.78,0.60),progress)
				angle = progress * -0.54
	var hue := Color(color, alpha)
	var dark := Color(INK.lerp(color, 0.21), alpha)
	var shine := Color(color.lightened(0.35 if state != "hit" else 0.61), alpha)
	var face := Color(CREAM, alpha)
	canvas.draw_set_transform(at, angle, scale * (radius / 64.0) * pulse)
	var blink := 1.0
	if state == "idle" and motion:
		var cycle := posmod(age + posmod(id.hash(), 106), 156)
		blink = 1.0 - 0.86 * maxf(0.0, 1.0 - absf(cycle - 49.0) / 4.0)
	match id:
		"octopus":
			for i in range(7):
				var x := (i - 3) * 16.0
				var tip := Vector2(x * 1.32, 59 + absf(x) * 0.14 + wave * 6 * (1 if i % 2 == 0 else -1))
				_curve(canvas, [Vector2(x * 0.75, 18), Vector2(x * 1.24, 38), tip], dark, 17)
				_curve(canvas, [Vector2(x * 0.75, 18), Vector2(x * 1.24, 38), tip], shine, 9)
				canvas.draw_circle(tip, 4, face, true, -1, true)
			_oval(canvas, Vector2(0,-11), Vector2(53, 43), dark, hue)
			_eyes(canvas, Vector2(0, -3), face, dark, true, 1.0, blink)
		"tortoise":
			for side in [-1,1]:
				_oval(canvas, Vector2(side*42,25), Vector2(25,17), dark, hue)
			_oval(canvas, Vector2(0,-6), Vector2(63,42), dark, Color("#677F62", alpha))
			for x in [-34,0,34]:
				Art.diamond(canvas, Vector2(x,-11), 21, shine, 0.74)
			_oval(canvas, Vector2(13,41), Vector2(27,20), dark, hue)
			_eyes(canvas, Vector2(13,37), face, dark, true, 0.63, blink)
		"jellyfish":
			for i in range(6):
				var x := (i-2.5)*21.0
				_curve(canvas, [Vector2(x,1), Vector2(x+wave*9,39), Vector2(x-wave*8,66)], Color(hue, alpha*0.69), 5)
			_oval(canvas, Vector2(0,-12), Vector2(64,36), dark, Color("#A693EC", alpha))
			Art.oval(canvas, Vector2(-13,-26), Vector2(38,12), shine)
			_eyes(canvas, Vector2(0,-4), face, dark, false, 1.0, blink)
		"fat_dragon":
			for side in [-1,1]:
				_poly(canvas, [Vector2(side*33,0),Vector2(side*78,-52+wave*8),Vector2(side*71,-3),Vector2(side*59,21)], dark)
				_poly(canvas, [Vector2(side*39,-1),Vector2(side*74,-43+wave*8),Vector2(side*60,11)], shine)
			_oval(canvas, Vector2(0,14), Vector2(58,50), dark, hue)
			Art.oval(canvas, Vector2(0,30), Vector2(33,25), Color("#FFD294", alpha))
			_oval(canvas, Vector2(0,-25), Vector2(37,32), dark, hue)
			for side in [-1,1]:
				Art.diamond(canvas, Vector2(side*24,-50), 15, face)
			_eyes(canvas, Vector2(0,-25), face, dark, true, 1.0, blink)
			Art.oval(canvas, Vector2(0,-4), Vector2(12,7 if state == "attack" else 3), dark)
		"scorpio":
			for side in [-1,1]:
				for i in range(4):
					_curve(canvas, [Vector2(side*26,2+i*9),Vector2(side*47,6+i*8),Vector2(side*(64-i*3),17+i*9)], dark, 6)
				_oval(canvas, Vector2(side*49,-18), Vector2(22,16), dark, hue)
				Art.diamond(canvas, Vector2(side*64,-25), 14, shine)
			_curve(canvas, [Vector2(0,12),Vector2(11,-37),Vector2(36,-56),Vector2(47,-42)], dark, 15)
			Art.diamond(canvas, Vector2(48,-38), 17, shine)
			_oval(canvas, Vector2(0,7), Vector2(37,41), dark, hue)
			_eyes(canvas, Vector2(0,-5), face, dark, true, 1.0, blink)
		"black_cat":
			_curve(canvas, [Vector2(20,43),Vector2(54,37),Vector2(67,12),Vector2(56,-3+wave*6)], dark, 12)
			for side in [-1,1]:
				_poly(canvas, [Vector2(side*17,-26),Vector2(side*43,-62),Vector2(side*54,-12)], dark)
				_poly(canvas, [Vector2(side*26,-26),Vector2(side*42,-48),Vector2(side*45,-16)], shine)
			_oval(canvas, Vector2(0,12), Vector2(49,45), Color("#18162D", alpha), dark)
			_eyes(canvas, Vector2(0,2), Color("#E6E88E", alpha), Color("#190F27", alpha), true, 1.0, blink)
			Art.diamond(canvas, Vector2(0,19), 7, shine, 1.25)
			if state == "attack":
				for side in [-1, 1]:
					for claw in range(3):
						var root := Vector2(side * (26 + claw * 7), 35 - claw * 2)
						canvas.draw_line(root, root + Vector2(side * 8, 19), face, 3.0, true)
		"banana_capybara":
			_oval(canvas, Vector2(0,19), Vector2(58,40), dark, Color("#B98666", alpha))
			for side in [-1,1]:
				canvas.draw_circle(Vector2(side*29,-30), 14, dark, true, -1, true)
			_oval(canvas, Vector2(0,-4), Vector2(47,34), dark, Color("#D4A37C", alpha))
			canvas.draw_arc(Vector2(0,-54), 24, 0.03, 2.92, 22, Color("#FAD155", alpha), 13, true)
			canvas.draw_arc(Vector2(0,-55), 25, 0.23, 2.70, 22, face, 2, true)
			_eyes(canvas, Vector2(0,-3), face, dark, true, 0.8, blink)
			Art.oval(canvas, Vector2(3,14), Vector2(21 if state == "tell" else 15, 12), dark)
			Art.diamond(canvas, Vector2(15,32+wave*4), 12, shine, 0.42)
		"frost_bear":
			for side in [-1,1]:
				canvas.draw_circle(Vector2(side*35,-40), 16, dark, true, -1, true)
				_oval(canvas, Vector2(side*42,31), Vector2(30,28), dark, face)
				Art.diamond(canvas, Vector2(side*42,30), 21, shine, 0.82)
			_oval(canvas, Vector2(0,-5), Vector2(55,48), dark, Color("#EDF5F4", alpha))
			Art.diamond(canvas, Vector2(0,-44), 19, hue, 1.12)
			_eyes(canvas, Vector2(0,-6), shine, dark, true, 1.0, blink)
			Art.oval(canvas, Vector2(0,15), Vector2(14,8), dark)
		"thornback_gorilla":
			for side in [-1,1]:
				_oval(canvas, Vector2(side*46,20), Vector2(32,37), dark, Color("#6E544E", alpha))
				for i in range(3):
					Art.diamond(canvas, Vector2(side*(35+i*8),-20+i*7), 12, hue)
			_oval(canvas, Vector2(0,5), Vector2(48,47), dark, Color("#7D7459", alpha))
			_oval(canvas, Vector2(0,-14), Vector2(34,31), dark, Color("#BCA485", alpha))
			_eyes(canvas, Vector2(0,-15), face, dark, true, 1.0, blink)
			canvas.draw_arc(Vector2(0,5), 16, 0.32, 2.82, 16, dark, 4, true)
		"thunder_butterfly":
			for side in [-1,1]:
				var lift := wave * 11
				_poly(canvas, [Vector2(0,13),Vector2(side*20,-47),Vector2(side*81,-39+lift),Vector2(side*73,16),Vector2(side*45,45)], dark)
				_poly(canvas, [Vector2(side*7,8),Vector2(side*29,-36),Vector2(side*72,-34+lift),Vector2(side*64,11),Vector2(side*41,34)], hue)
				_curve(canvas, [Vector2(side*14,1),Vector2(side*48,-25+lift),Vector2(side*39,2),Vector2(side*63,-2+lift)], face, 3)
				canvas.draw_circle(Vector2(side*46,15), 8, dark, true, -1, true)
			_oval(canvas, Vector2(0,2), Vector2(13,48), dark, hue)
			_eyes(canvas, Vector2(0,-22), face, dark, false, 0.5, blink)
		"toxic_toad":
			for side in [-1,1]:
				_oval(canvas, Vector2(side*43,26), Vector2(24,31 if state == "tell" else 20), dark, hue)
				_oval(canvas, Vector2(side*28,-27), Vector2(23,23), dark, hue)
			_oval(canvas, Vector2(0,15), Vector2(56,37), dark, Color("#7EB173", alpha))
			_eyes(canvas, Vector2(0,-25), face, dark, true, 1.15, blink)
			canvas.draw_arc(Vector2(0,2), 25, 0.22, 2.92, 20, dark, 5, true)
			for i in range(4):
				canvas.draw_circle(Vector2(-38+i*22, 30+i%2*8), 5, shine, true, -1, true)
		"radiant_axolotl":
			for side in [-1,1]:
				for i in range(3):
					var base := Vector2(side*31, i*16-23)
					var tip := base + Vector2(side*(30+i%2*8),i*10-22+wave*3)
					_curve(canvas, [base, tip], Color("#CA8E55", alpha), 13)
					_curve(canvas, [base, tip], hue, 8)
			_oval(canvas, Vector2(0,20), Vector2(35,41), dark, Color("#F3BACF", alpha))
			_oval(canvas, Vector2(0,-12), Vector2(48,34), dark, Color("#FFF0E3", alpha))
			_eyes(canvas, Vector2(0,-13), face, dark, false, 1.0, blink)
			Art.glint(canvas, Vector2(0,-36), 9, Color("#DEAA55", alpha))
		"steel_porcupine":
			for i in range(11):
				var ray := Vector2.from_angle(i * TAU/11.0 + (age*0.08 if state == "attack" and motion else 0.0))
				Art.diamond(canvas, ray*50, 15, shine, 1.08)
			_oval(canvas, Vector2.ZERO, Vector2(52,50), dark, hue)
			canvas.draw_arc(Vector2.ZERO, 39, 0, TAU, 32, shine, 5, true)
			if state != "attack":
				_eyes(canvas, Vector2(0,4), face, dark, true, 1.0, blink)
		"astral_manta":
			for side in [-1,1]:
				var lift := wave*10
				_poly(canvas, [Vector2(0,-30),Vector2(side*51,-20),Vector2(side*82,-1+lift),Vector2(side*41,21),Vector2(side*13,45)], dark)
				_poly(canvas, [Vector2(side*6,-21),Vector2(side*66,1+lift),Vector2(side*38,13),Vector2(side*11,36)], hue)
				for i in range(4):
					Art.glint(canvas, Vector2(side*(22+i*12),-8+i*5), 3+i%2, face)
			_curve(canvas, [Vector2(0,24),Vector2(8,47),Vector2(0,69+wave*4)], dark, 6)
			_eyes(canvas, Vector2(0,-12), face, dark, true, 0.75, blink)
		"sonic_bat":
			for side in [-1,1]:
				var lift := wave*14
				_poly(canvas, [Vector2(side*12,-10),Vector2(side*44,-39),Vector2(side*85,-32+lift),
					Vector2(side*61,12),Vector2(side*48,4),Vector2(side*37,26),Vector2(side*27,12),Vector2(side*10,36)], dark)
				_curve(canvas, [Vector2(side*23,-6),Vector2(side*51,-25),Vector2(side*73,-23+lift)], hue, 4)
				Art.diamond(canvas, Vector2(side*17,-29), 22, hue, 0.54)
			_oval(canvas, Vector2.ZERO, Vector2(32,35), dark, hue)
			_eyes(canvas, Vector2(0,-4), face, dark, true, 0.64, blink)
			Art.oval(canvas, Vector2(0,13), Vector2(11,13), dark)
	canvas.draw_set_transform(Vector2.ZERO)

static func telegraph(canvas: CanvasItem, bank: RefCounted, unit: Dictionary, bounds: Rect2, motion: bool, extra: bool) -> void:
	var special: Dictionary = unit.get("special", {})
	var state: String = special.get("state", "")
	if not state in ["track","lock","active","recover"]:
		return
	var age: int = special["age"]
	var id: String = unit["pattern"]
	var tint := Elements.color(unit["spec"]["element"])
	if id == "radiant_axolotl":
		if state == "active":
			var fade := sin(clampf(age / 60.0, 0.0, 1.0) * PI)
			if extra and motion:
				Art.wash(canvas, bounds, Color("#F1C278", fade * 0.12), Color("#F8DAB2", fade * 0.03))
			else:
				var edge := Color("#B7864D", fade * 0.32)
				canvas.draw_rect(bounds.grow(-2), edge, false, 3)
		return
	if state == "recover":
		return
	var active := state == "active"
	var regions: Array = Attack.active_regions(unit) if active else special["regions"]
	for region in regions:
		var local_age := Attack.region_age(region, age)
		if active and id == "octopus" and special.has("encore") and local_age >= 22:
			continue
		var damaging := active and Attack.harmful(id, local_age)
		var point: Vector2 = region["point"]
		var radius: float = region["radius"]
		var tracking := state == "track"
		var edge := Color("#FFAE9D") if tracking else Color("#FFF1DD")
		var red := Color("#F2384B")
		var fill := Color(red, 0.42 if damaging else (0.14 if tracking else 0.27))
		_danger_outline(canvas, region, fill, edge, tracking, 4.0 if damaging else 2.5)
		if id == "toxic_toad" and active and age < 20:
			var from: Vector2 = region.get("from", special["from"])
			var prog := clampf(age / 20.0,0.0,1.0)
			var blob := from.lerp(point,prog) - Vector2(0,sin(prog * PI) * 74.0)
			Art.oval(canvas,blob,Vector2(13,10),edge)
			canvas.draw_arc(point,radius,0,TAU,32,edge,2,true)
			continue
		match region["shape"]:
			"disc":
				if id == "octopus" and active and local_age >= 0 and region.has("from"):
					var from: Vector2 = region["from"]
					var tip := from.lerp(point, smoothstep(0.0, 3.0, local_age))
					var arc := from.lerp(tip, 0.53) + Vector2(-32 if point.x < from.x else 32, -34)
					var spine := PackedVector2Array()
					for i in range(11):
						var t := i / 10.0
						spine.append(from.lerp(arc, t).lerp(arc.lerp(tip, t), t))
					canvas.draw_polyline(spine, edge, 19, true)
					canvas.draw_polyline(spine, tint.lightened(0.25), 11, true)
					if damaging:
							Art.oval(canvas, tip, Vector2(18, 10), edge)
				elif damaging or (active and id in ["astral_manta","toxic_toad","frost_bear"]):
					if id != "octopus" or not bank.paint_exact(canvas,"boss_octopus_tentacle","attack",local_age,
							point-Vector2(0,23),Vector2(93,104)):
						_danger(canvas, id, point, radius, tint, damaging)
				else:
					Art.diamond(canvas, point, 7, edge, 0.88)
			"path":
				var from: Vector2 = region["from"]
				var tip: Vector2 = point
				if damaging:
					if id == "tortoise" and not bank.paint_exact(canvas, "boss_tortoise_neck", "attack", age,
							(from+tip)*0.5, Vector2(52,tip.distance_to(from)), Color.WHITE,
							from.direction_to(tip).angle()-PI*0.5):
						canvas.draw_line(from, tip, edge, radius*1.5, true)
						canvas.draw_circle(tip, radius, edge, true, -1, true)
					elif id == "thunder_butterfly":
						canvas.draw_line(from, tip, edge, 6, true)
				else:
					canvas.draw_dashed_line(from, tip, edge, 3, 12, true)
					Art.diamond(canvas, point, 9, edge)
			"lane":
				if damaging:
					for i in range(5):
						var y := point.y + 42 + fposmod(i*108.0+(age*10 if motion else 0.0),maxf(1.0,812-point.y))
						var x := point.x + sin(i*1.8+(age*0.11 if motion else 0.0))*26
						var tip := Vector2(x,y)
						_poly(canvas, [tip+Vector2(-19,-31),tip+Vector2(8,-19),tip+Vector2(19,-42),
							tip+Vector2(16,-2),tip+Vector2(1,21),tip+Vector2(-12,6)], Color(tint,0.80))
						_poly(canvas, [tip+Vector2(-7,-17),tip+Vector2(9,-11),tip+Vector2(8,1),
							tip+Vector2(1,13)], Color("#F5B76C"))

static func _danger_outline(canvas: CanvasItem, region: Dictionary, fill: Color, edge: Color, tracking: bool, width: float) -> void:
	var point: Vector2 = region["point"]
	var radius: float = region["radius"]
	var ink := Color("#421523", 0.93)
	var outline := PackedVector2Array()
	match region["shape"]:
		"disc":
			canvas.draw_circle(point, radius, fill, true, -1, true)
			for i in range(49):
				outline.append(point + Vector2.from_angle(i * TAU / 48.0) * radius)
		"path":
			var origin: Vector2 = region["from"]
			var axis := origin.direction_to(point).angle()
			for i in range(13):
				outline.append(point + Vector2.from_angle(axis - PI * 0.5 + i * PI / 12.0) * radius)
			for i in range(13):
				outline.append(origin + Vector2.from_angle(axis + PI * 0.5 + i * PI / 12.0) * radius)
		"lane":
			outline = PackedVector2Array([point + Vector2(-radius,0), point + Vector2(radius,0),
				Vector2(point.x + radius,854), Vector2(point.x - radius,854)])
		"cone":
			var origin: Vector2 = region["from"]
			var side := origin.direction_to(point).orthogonal() * origin.distance_to(point) * tan(radius)
			outline = PackedVector2Array([origin, point + side, point - side])
	if outline.size() < 3:
		return
	if region["shape"] != "disc":
		canvas.draw_colored_polygon(outline, fill)
		outline.append(outline[0])
	canvas.draw_polyline(outline, ink, width + 3.0, true)
	if tracking:
		for i in range(outline.size() - 1):
			if region["shape"] == "disc" and i % 4 >= 2:
				continue
			if region["shape"] == "disc":
				canvas.draw_line(outline[i], outline[i + 1], edge, width, true)
			else:
				canvas.draw_dashed_line(outline[i], outline[i + 1], edge, width, 10, true)
	else:
		canvas.draw_polyline(outline, edge, width, true)

static func foreground_attack(canvas: CanvasItem, unit: Dictionary) -> void:
	var special: Dictionary = unit["special"]
	if unit["pattern"] != "fat_dragon" or special.get("state") != "active" or special["regions"].size() < 2 or not Attack.harmful("fat_dragon", special["age"]):
		return
	# Draw the mouth and its short flame jet above the body. The lane stays behind it.
	var jet: Dictionary = special["regions"][1]
	var from: Vector2 = jet["from"]
	var tip: Vector2 = jet["point"]
	canvas.draw_line(from, tip, Color("#B9623F", 0.9), float(jet["radius"]) * 1.7, true)
	canvas.draw_line(from, tip, Color("#F8BD65", 0.9), float(jet["radius"]) * 0.86, true)

static func _danger(canvas: CanvasItem, id: String, point: Vector2, radius: float, tint: Color, damaging: bool) -> void:
	var shade := tint.darkened(0.42)
	match id:
		"octopus":
			_curve(canvas, [point-Vector2(0,66),point-Vector2(28,25),point+Vector2(14,13)], shade, 21)
			_curve(canvas, [point-Vector2(0,62),point-Vector2(26,25),point+Vector2(14,13)], tint, 12)
		"scorpio", "thornback_gorilla":
			for i in range(4):
				var origin := point + Vector2((i-1.5)*18, i%2*12)
				_poly(canvas,[origin+Vector2(-8,14),origin+Vector2(i%2*10-5,-45),origin+Vector2(11,13)],shade)
		"frost_bear":
			for i in range(5):
				var dir := Vector2.from_angle(i*TAU/5.0)
				var tip := point+dir*radius
				canvas.draw_polyline(PackedVector2Array([point,point+dir.rotated(0.26)*radius*0.52,tip]),shade,2,true)
				if damaging:
					Art.diamond(canvas, tip, 14, tint, 0.53)
		"thunder_butterfly":
			_curve(canvas, [point-Vector2(20,58),point-Vector2(0,37),point-Vector2(11,21),point+Vector2(10,5)],shade,5)
		"astral_manta","toxic_toad":
			canvas.draw_arc(point, radius*0.68, 0.4, TAU-0.4, 34, shade, 2.5, true)
		"black_cat","steel_porcupine":
			for step in [-1,0,1]:
				canvas.draw_line(point+Vector2(step*9-14,-14),point+Vector2(step*9+15,13),shade,2.5,true)
		_:
			canvas.draw_arc(point,radius*0.75,0,TAU,32,Color(shade,0.6),2,true)

static func projectile(canvas: CanvasItem, kind: String, at: Vector2, velocity: Vector2, radius: float) -> bool:
	var tags := {"ink":"water","air":"wind","jelly":"water","flame":"fire","stinger":"earth","claw":"shadow",
		"saliva":"water","stun_saliva":"water","ice_crystal":"ice","thorn_seed":"plant","spark":"lightning",
		"toxic_drop":"poison","light_orb":"light","quill":"metal","gravity_orb":"gravity","echo_wave":"sound","sonic_wave":"sound"}
	if not tags.has(kind):
		return false
	var color := Elements.color(tags[kind])
	var shade := color.darkened(0.64)
	canvas.draw_set_transform(at, velocity.angle()+PI*0.5)
	match kind:
		"ink":
			canvas.draw_circle(Vector2.ZERO,radius,INK,true,-1,true)
			canvas.draw_circle(Vector2(-3,-2),radius*0.34,color,true,-1,true)
		"air":
			canvas.draw_arc(Vector2.ZERO,radius*1.12,0.2,TAU-0.65,20,shade,2.5,true)
			canvas.draw_arc(Vector2(1,-1),radius*0.55,1.0,TAU-0.23,17,color,2.5,true)
		"echo_wave","sonic_wave":
			canvas.draw_arc(Vector2.ZERO,radius*1.20,PI+0.25,TAU-0.25,16,shade,4,true)
			canvas.draw_arc(Vector2.ZERO,radius*0.78,PI+0.25,TAU-0.25,16,color,2,true)
		"ice_crystal":
			Art.diamond(canvas,Vector2.ZERO,radius*1.22,shade,0.64)
			Art.diamond(canvas,Vector2(0,-1),radius*0.87,color,0.51)
		"stinger":
			_poly(canvas,[Vector2(-radius*.67,-radius),Vector2(radius*.72,-radius*.52),
				Vector2(radius*.10,radius*.78),Vector2(-radius*.15,radius*.20)],shade)
			canvas.draw_line(Vector2(0,-radius*.7),Vector2(0,radius*.44),color,2,true)
		"quill":
			_poly(canvas,[Vector2(-radius*.57,-radius*.63),Vector2(0,-radius),
				Vector2(radius*.58,-radius*.63),Vector2(0,radius*.91)],shade)
			canvas.draw_line(Vector2.UP*radius*.7,Vector2.DOWN*radius*.44,color,2.5,true)
		"thorn_seed":
			_oval(canvas,Vector2.ZERO,Vector2(radius*.63,radius*.73),shade,color)
			for side in [-1,1]:
				canvas.draw_line(Vector2(side*radius*.24,radius*.14),Vector2(side*radius*.84,-radius*.28),shade,2,true)
		"spark":
			_curve(canvas,[Vector2(radius*.22,-radius),Vector2(-radius*.53,0),
				Vector2(radius*.39,radius*.10),Vector2(-radius*.26,radius)],shade,4)
			_curve(canvas,[Vector2(radius*.22,-radius),Vector2(-radius*.53,0),
				Vector2(radius*.39,radius*.10),Vector2(-radius*.26,radius)],color,1.5)
		"stun_saliva":
			canvas.draw_circle(Vector2.ZERO,radius,color.darkened(0.42),true,-1,true)
			canvas.draw_arc(Vector2.ZERO,radius*0.63,0,TAU,24,CREAM,2,true)
			Art.glint(canvas, Vector2.ZERO, radius*0.54, CREAM)
		"jelly":
			canvas.draw_circle(Vector2.ZERO,radius,Color(color,0.44),true,-1,true)
			canvas.draw_arc(Vector2.ZERO,radius,0,TAU,22,shade,2,true)
			canvas.draw_circle(Vector2(-2,-3),2.5,CREAM,true,-1,true)
		"gravity_orb":
			canvas.draw_circle(Vector2.ZERO,radius,shade,true,-1,true)
			canvas.draw_arc(Vector2.ZERO,radius*0.75,0.3,5.6,22,color,2,true)
			Art.glint(canvas,Vector2(2,-1),3.2,CREAM)
		"claw":
			for i in [-1,0,1]:
				canvas.draw_line(Vector2(i*4-3,-radius),Vector2(i*5+2,radius),shade,3,true)
				canvas.draw_line(Vector2(i*4-2,-radius+1),Vector2(i*5+2,radius-1),color,1,true)
		_:
			_oval(canvas,Vector2.ZERO,Vector2(radius,radius*(1.3 if kind in ["flame","saliva","toxic_drop"] else 1.0)),shade,color)
			canvas.draw_circle(Vector2(-radius*0.29,-radius*0.29),radius*0.28,CREAM,true,-1,true)
	canvas.draw_set_transform(Vector2.ZERO)
	return true

static func meteor(canvas: CanvasItem, at: Vector2, radius: float) -> void:
	canvas.draw_set_transform(at)
	_poly(canvas, [Vector2(-radius,-4),Vector2(-17,-38),Vector2(-17,-27),Vector2(-8,-87),Vector2(8,-42),
		Vector2(16,-52),Vector2(radius,-2)], Color("#E86B43",0.72))
	_poly(canvas, [Vector2(-14,1),Vector2(-10,-26),Vector2(-4,-54),Vector2(7,-24),Vector2(15,-31),Vector2(18,-1)], Color("#FFC065"))
	_oval(canvas, Vector2.ZERO, Vector2(radius,radius*0.9), Color("#692D3E"), Color("#CF5B41"))
	canvas.draw_circle(Vector2(12,6),4.2,Color("#A6463C"),true,-1,true)
	_eyes(canvas, Vector2(0,-3), CREAM, Color("#512B36"), true, 0.58)
	canvas.draw_arc(Vector2(0,14),7,3.55,5.86,14,Color("#512B36"),2.6,true)
	canvas.draw_set_transform(Vector2.ZERO)

static func _eyes(canvas: CanvasItem, at: Vector2, white: Color, iris: Color, angry: bool, scale: float = 1.0, blink: float = 1.0) -> void:
	for side in [-1,1]:
		var eye := at+Vector2(side*15,0)*scale
		Art.oval(canvas,eye,Vector2(10,7 * blink)*scale,white)
		canvas.draw_circle(eye+Vector2(-side*2,1)*scale,3.4*scale*blink,iris,true,-1,true)
		if angry:
			canvas.draw_line(eye+Vector2(side*10,-9)*scale,eye+Vector2(-side*9,-2)*scale,iris,3*scale,true)

static func _oval(canvas: CanvasItem, point: Vector2, radius: Vector2, rim: Color, fill: Color) -> void:
	Art.oval(canvas, point, radius, rim)
	Art.oval(canvas, point, radius*0.91, fill)

static func _poly(canvas: CanvasItem, points: Array, color: Color) -> void:
	canvas.draw_colored_polygon(PackedVector2Array(points), color)

static func _curve(canvas: CanvasItem, points: Array, color: Color, width: float) -> void:
	canvas.draw_polyline(PackedVector2Array(points), color, width, true)
