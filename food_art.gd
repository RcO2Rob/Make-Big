extends RefCounted

enum Tier { CANDY, COOKIE, SUSHI, DONUT, WAFFLE, BURGER, HALF_PIZZA, PIZZA, PARTY_CAKE, FRUIT_TART, BLACK_HOLE, MOON, EARTH, SUN }

const NAMES = [
	"Candy", "Cookie", "Sushi", "Donut", "Waffle", "Burger", "Half Pizza", "Pizza", "Party Cake", "Fruit Tart", "Black Hole",
	"Moon", "Earth", "Sun",
]
const RADII = [18.0, 27.0, 33.0, 40.0, 49.0, 59.0, 76.0, 91.0, 119.0, 141.0, 166.0, 46.0, 74.0, 110.0]
const COLORS = [
	Color("b83d51"), Color("bb6a35"), Color("394c3b"), Color("cd4479"), Color("d69349"),
	Color("d3904b"), Color("e68d41"), Color("ca562e"), Color("efbab2"), Color("c17b40"), Color("302343"),
	Color("a9b1ce"), Color("3874a8"), Color("dd8045"),
]
const OUTLINES = [
	Color("7b263d"), Color("815136"), Color("253329"), Color("84313e"), Color("8b522c"),
	Color("72442d"), Color("8f382a"), Color("8f382a"), Color("8b4659"), Color("794631"), Color("191420"),
	Color("586583"), Color("24436c"), Color("94502f"),
]

static func piece(canvas: CanvasItem, center: Vector2, radius: float, tier: int, angle: float, alpha: float = 1.0) -> void:
	var shadow := Color(0.24, 0.10, 0.08, 0.18 * alpha)
	if tier == Tier.HALF_PIZZA:
		_pizza_layer(canvas, center + Vector2(0, radius * 0.07), radius, angle - PI, true, shadow)
		_pizza(canvas, center, radius, angle, true, alpha)
		return
	canvas.draw_circle(center + Vector2(0, radius * 0.14), radius * 0.99, shadow, true, -1, true)
	canvas.draw_circle(center, radius, _ink(OUTLINES[tier], alpha), true, -1, true)
	canvas.draw_circle(center, radius * 0.93, _ink(COLORS[tier], alpha), true, -1, true)
	match tier:
		Tier.CANDY:
			_candy(canvas, center, radius, angle, alpha)
		Tier.COOKIE:
			_cookie(canvas, center, radius, angle, alpha)
		Tier.SUSHI:
			_sushi(canvas, center, radius, angle, alpha)
		Tier.DONUT:
			_donut(canvas, center, radius, angle, alpha)
		Tier.WAFFLE:
			_waffle(canvas, center, radius, angle, alpha)
		Tier.BURGER:
			_burger(canvas, center, radius, angle, alpha)
		Tier.PIZZA:
			_pizza(canvas, center, radius, angle, false, alpha)
		Tier.PARTY_CAKE:
			_cake(canvas, center, radius, angle, alpha)
		Tier.FRUIT_TART:
			_tart(canvas, center, radius, angle, alpha)
		Tier.BLACK_HOLE:
			_black_hole(canvas, center, radius, angle, alpha)
		Tier.MOON:
			_moon(canvas, center, radius, angle, alpha)
		Tier.EARTH:
			_earth(canvas, center, radius, angle, alpha)
		Tier.SUN:
			_sun(canvas, center, radius, angle, alpha)

static func _ink(color: Color, alpha: float) -> Color:
	return Color(color, alpha)

static func _candy(canvas: CanvasItem, center: Vector2, radius: float, angle: float, alpha: float) -> void:
	canvas.draw_circle(center, radius * 0.82, _ink(Color("f5c7a9"), alpha), true, -1, true)
	for stripe in range(5):
		var start: float = angle + stripe * TAU / 5.0
		var points := PackedVector2Array([center])
		for i in range(1, 7):
			var t := float(i) / 6.0
			points.append(center + Vector2.from_angle(start + t * 1.3) * radius * 0.82 * t)
		for i in range(6, 0, -1):
			var t := float(i) / 6.0
			points.append(center + Vector2.from_angle(start + t * 1.3 + 0.6) * radius * 0.82 * t)
		canvas.draw_colored_polygon(points, _ink(Color("bf4256"), alpha))
	canvas.draw_arc(center, radius * 0.89, angle + 3.35, angle + 4.85, 12, _ink(Color("ffdec6"), alpha), 1.1, true)

static func _cookie(canvas: CanvasItem, center: Vector2, radius: float, angle: float, alpha: float) -> void:
	canvas.draw_circle(center, radius * 0.83, _ink(Color("e5a563"), alpha), true, -1, true)
	for i in range(6):
		var direction: float = angle + i * TAU / 6.0
		var location := center + Vector2.from_angle(direction) * radius * (0.36 + (i % 3) * 0.18)
		canvas.draw_circle(location, radius * (0.07 + (i % 3) * 0.019), _ink(Color("694039"), alpha), true, -1, true)
	canvas.draw_circle(center + Vector2(0.11, 0.14).rotated(angle) * radius, radius * 0.106, _ink(Color("744335"), alpha), true, -1, true)
	canvas.draw_arc(center, radius * 0.77, angle + 3.15, angle + 5.1, 16, _ink(Color("f6c88a"), alpha), maxf(1.0, radius * 0.04), true)

static func _sushi(canvas: CanvasItem, center: Vector2, radius: float, angle: float, alpha: float) -> void:
	canvas.draw_circle(center, radius * 0.78, _ink(Color("fff0d4"), alpha), true, -1, true)
	canvas.draw_arc(center, radius * 0.88, angle + 2.85, angle + 5.25, 22, _ink(Color("627262"), alpha), maxf(1.0, radius * 0.037), true)
	for i in range(13):
		var direction := angle + i * TAU / 13.0
		var grain := center + Vector2.from_angle(direction) * radius * (0.45 + (i % 3) * 0.092)
		var grain_tip := Vector2.from_angle(direction + 0.65) * radius * 0.057
		canvas.draw_line(grain - grain_tip, grain + grain_tip, _ink(Color("dfcead"), alpha), maxf(0.8, radius * 0.045), true)
	var salmon := center + Vector2(-0.13, -0.06).rotated(angle) * radius
	canvas.draw_circle(salmon, radius * 0.29, _ink(Color("e7876a"), alpha), true, -1, true)
	var ribbon := Vector2(0.14, 0.065).rotated(angle) * radius
	canvas.draw_line(salmon - ribbon, salmon + ribbon, _ink(Color("f9bf9c"), alpha), maxf(0.8, radius * 0.058), true)
	var cucumber := center + Vector2(0.22, 0.13).rotated(angle) * radius
	canvas.draw_circle(cucumber, radius * 0.20, _ink(Color("6b915a"), alpha), true, -1, true)
	canvas.draw_circle(cucumber, radius * 0.12, _ink(Color("b7cb80"), alpha), true, -1, true)

static func _donut(canvas: CanvasItem, center: Vector2, radius: float, angle: float, alpha: float) -> void:
	var icing := PackedVector2Array()
	for i in range(64):
		var direction: float = i * TAU / 64.0
		icing.append(center + Vector2.from_angle(angle + direction) * radius * (0.84 + sin(direction * 8.0) * 0.045))
	canvas.draw_colored_polygon(icing, _ink(Color("ef87a1"), alpha))
	var sprinkles := [Color("fff0b9"), Color("fff5df"), Color("725fb0"), Color("9b344b")]
	for i in range(12):
		var direction: float = angle + i * TAU / 12.0
		var location := center + Vector2.from_angle(direction) * radius * (0.50 + i % 3 * 0.11)
		var line := Vector2.from_angle(direction + (1.0 if i % 2 else -0.7)) * radius * 0.07
		canvas.draw_line(location - line, location + line, _ink(sprinkles[i % sprinkles.size()], alpha), maxf(1.0, radius * 0.038), true)
	canvas.draw_circle(center, radius * 0.295, _ink(Color("aa5267"), alpha), true, -1, true)
	canvas.draw_circle(center + Vector2.from_angle(angle) * radius * 0.022, radius * 0.212, _ink(Color("512e3d"), alpha), true, -1, true)

static func _waffle(canvas: CanvasItem, center: Vector2, radius: float, angle: float, alpha: float) -> void:
	canvas.draw_circle(center, radius * 0.84, _ink(Color("efb872"), alpha), true, -1, true)
	var corners := PackedVector2Array([Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)])
	for row in range(4):
		for column in range(4):
			if (row == 0 or row == 3) and (column == 0 or column == 3):
				continue
			var cell := Vector2(column - 1.5, row - 1.5) * 0.36
			var pocket := PackedVector2Array()
			for corner in corners:
				pocket.append(center + (cell + corner * 0.125).rotated(angle) * radius)
			canvas.draw_colored_polygon(pocket, _ink(Color("a66635"), alpha))
			canvas.draw_line(pocket[2], pocket[3], _ink(Color("f6cd91"), alpha), maxf(0.7, radius * 0.038), true)
	canvas.draw_arc(center, radius * 0.89, angle + 3.15, angle + 5.15, 24, _ink(Color("f6cd91"), alpha), maxf(1.0, radius * 0.046), true)

static func _burger(canvas: CanvasItem, center: Vector2, radius: float, angle: float, alpha: float) -> void:
	var filling_center := center + Vector2(0, radius * 0.10).rotated(angle)
	canvas.draw_circle(filling_center, radius * 0.82, _ink(Color("744234"), alpha), true, -1, true)
	var lettuce := PackedVector2Array()
	for i in range(48):
		var direction := i * TAU / 48.0
		lettuce.append(filling_center + Vector2.from_angle(angle + direction) * radius * (0.77 + sin(direction * 9.0) * 0.06))
	canvas.draw_colored_polygon(lettuce, _ink(Color("6e853e"), alpha))
	var cheese := PackedVector2Array()
	for corner in [Vector2(-0.58, 0.40), Vector2(0.02, 0.79), Vector2(0.73, 0.37), Vector2(0.09, 0.15)]:
		cheese.append(center + corner.rotated(angle) * radius)
	canvas.draw_colored_polygon(cheese, _ink(Color("f5c25b"), alpha))
	var bun_center := center - Vector2(0, radius * 0.15).rotated(angle)
	canvas.draw_circle(bun_center, radius * 0.75, _ink(Color("9e562e"), alpha), true, -1, true)
	canvas.draw_circle(bun_center, radius * 0.70, _ink(Color("e3a062"), alpha), true, -1, true)
	canvas.draw_arc(bun_center, radius * 0.61, angle + 3.15, angle + 4.92, 20, _ink(Color("f3bd79"), alpha), maxf(1.0, radius * 0.055), true)
	for i in range(8):
		var direction := angle + i * TAU / 8.0
		var seed_center := bun_center + Vector2.from_angle(direction) * radius * (0.19 + i % 3 * 0.10)
		var seed_tip := Vector2.from_angle(direction + 0.72) * radius * 0.058
		canvas.draw_line(seed_center - seed_tip, seed_center + seed_tip, _ink(Color("ffe5aa"), alpha), maxf(1.0, radius * 0.033), true)

static func _pizza(canvas: CanvasItem, center: Vector2, radius: float, angle: float, half: bool, alpha: float) -> void:
	var start: float = angle - PI
	if half:
		_pizza_layer(canvas, center, radius, start, half, _ink(OUTLINES[Tier.HALF_PIZZA], alpha))
	_pizza_layer(canvas, center, radius * 0.94, start, half, _ink(COLORS[Tier.HALF_PIZZA], alpha))
	_pizza_layer(canvas, center, radius * 0.81, start, half, _ink(Color("c95036"), alpha))
	_pizza_layer(canvas, center, radius * 0.75, start, half, _ink(Color("f1c467"), alpha))
	var topping_count := 4 if half else 8
	for i in range(topping_count):
		var direction: float = start + (i + 0.5) * PI / 4.0
		var topping_distance: float = 0.37 + i % 3 * 0.125
		if half and (i == 0 or i == topping_count - 1):
			topping_distance = 0.54
		var location := center + Vector2.from_angle(direction) * radius * topping_distance
		canvas.draw_circle(location, radius * 0.126, _ink(Color("ab3d32"), alpha), true, -1, true)
		canvas.draw_circle(location - Vector2(0.017, 0.02) * radius, radius * 0.086, _ink(Color("cf5b43"), alpha), true, -1, true)
		var leaf := center + Vector2.from_angle(direction - 0.20) * radius * (0.27 + (i % 2) * 0.33)
		var tip := Vector2.from_angle(direction + 0.8) * radius * 0.07
		var edge := tip.orthogonal() * 0.47
		canvas.draw_colored_polygon(PackedVector2Array([leaf + tip, leaf + edge, leaf - tip, leaf - edge]), _ink(Color("647647"), alpha))
	if half:
		var cut := Vector2.from_angle(angle) * radius * 0.93
		canvas.draw_line(center - cut, center + cut, _ink(Color("ac6039"), alpha), maxf(1.0, radius * 0.033), true)
	canvas.draw_arc(center, radius * 0.876, start + 0.15, start + 2.2, 30, _ink(Color("ffca71"), alpha), maxf(1.0, radius * 0.045), true)

static func _pizza_layer(canvas: CanvasItem, center: Vector2, radius: float, start: float, half: bool, color: Color) -> void:
	if not half:
		canvas.draw_circle(center, radius, color, true, -1, true)
		return
	canvas.draw_colored_polygon(half_pizza_outline(center, radius, start, 40), color)

static func half_pizza_outline(center: Vector2, radius: float, start: float, segments: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(segments + 1):
		points.append(center + Vector2.from_angle(start + PI * i / segments) * radius)
	return points

static func _cake(canvas: CanvasItem, center: Vector2, radius: float, angle: float, alpha: float) -> void:
	canvas.draw_circle(center, radius * 0.86, _ink(Color("fff0d5"), alpha), true, -1, true)
	canvas.draw_circle(center, radius * 0.62, _ink(Color("cf7886"), alpha), true, -1, true)
	canvas.draw_circle(center, radius * 0.56, _ink(Color("ffd9c4"), alpha), true, -1, true)
	for i in range(12):
		var direction := angle + i * TAU / 12.0
		var berry := center + Vector2.from_angle(direction) * radius * 0.75
		canvas.draw_circle(berry, radius * 0.083, _ink(Color("ae3b57"), alpha), true, -1, true)
		canvas.draw_circle(berry - Vector2(0.018, 0.019) * radius, radius * 0.036, _ink(Color("ee8791"), alpha), true, -1, true)
	for i in range(5):
		var direction := angle + i * TAU / 5.0
		var candle := center + Vector2.from_angle(direction) * radius * 0.30
		var flame_dir := Vector2.from_angle(direction + 0.34) * radius
		canvas.draw_circle(candle, radius * 0.069, _ink(Color("925388"), alpha), true, -1, true)
		canvas.draw_line(candle, candle + flame_dir * 0.105, _ink(Color("e78251"), alpha), maxf(1.0, radius * 0.074), true)
		canvas.draw_circle(candle + flame_dir * 0.094, radius * 0.035, _ink(Color("ffec9a"), alpha), true, -1, true)
	canvas.draw_circle(center, radius * 0.11, _ink(Color("cf7886"), alpha), true, -1, true)
	canvas.draw_circle(center, radius * 0.056, _ink(Color("fff0d5"), alpha), true, -1, true)

static func _tart(canvas: CanvasItem, center: Vector2, radius: float, angle: float, alpha: float) -> void:
	canvas.draw_circle(center, radius * 0.88, _ink(Color("e2a656"), alpha), true, -1, true)
	canvas.draw_circle(center, radius * 0.81, _ink(Color("fff0be"), alpha), true, -1, true)
	for i in range(28):
		var rim := Vector2.from_angle(angle + i * TAU / 28.0) * radius
		canvas.draw_line(center + rim * 0.83, center + rim * 0.92, _ink(Color("9e5b38"), alpha), maxf(1.0, radius * 0.013), true)
	for i in range(12):
		var direction := Vector2.from_angle(angle + i * TAU / 12.0)
		var berry := center + direction * radius * 0.60
		var side := direction.orthogonal() * radius * 0.097
		var tip := direction * radius * 0.15
		canvas.draw_colored_polygon(PackedVector2Array([berry - tip, berry - side, berry + tip, berry + side]), _ink(Color("b2394b"), alpha))
		canvas.draw_circle(berry - tip * 0.21, radius * 0.070, _ink(Color("e46a66"), alpha), true, -1, true)
		canvas.draw_circle(berry + tip * 0.32, radius * 0.016, _ink(Color("ffe5a2"), alpha), true, -1, true)
	for i in range(7):
		var kiwi := center + Vector2.from_angle(angle + i * TAU / 7.0) * radius * 0.31
		canvas.draw_circle(kiwi, radius * 0.102, _ink(Color("547748"), alpha), true, -1, true)
		canvas.draw_circle(kiwi, radius * 0.080, _ink(Color("a3b965"), alpha), true, -1, true)
		canvas.draw_circle(kiwi, radius * 0.036, _ink(Color("f3dda0"), alpha), true, -1, true)
	for i in range(3):
		var blueberry := center + Vector2.from_angle(angle + i * TAU / 3.0) * radius * 0.075
		canvas.draw_circle(blueberry, radius * 0.060, _ink(Color("594b79"), alpha), true, -1, true)
		canvas.draw_circle(blueberry - Vector2(0.014, 0.019) * radius, radius * 0.022, _ink(Color("a291bc"), alpha), true, -1, true)

static func _black_hole(canvas: CanvasItem, center: Vector2, radius: float, angle: float, alpha: float) -> void:
	var disk_angle := angle - 0.35
	for index in range(18):
		var direction := angle + index * 2.39996
		var distance := radius * (0.52 + float(index % 5) * 0.083)
		var star := center + Vector2.from_angle(direction) * distance
		var color := Color("fbd59d") if index % 3 == 0 else Color("b391d8")
		var size := radius * (0.012 + float(index % 3) * 0.006)
		canvas.draw_circle(star, size, _ink(color, 0.76 * alpha), true, -1, true)

	var disk_colors := [Color("644685"), Color("a75d9a"), Color("e0809c"), Color("ffb178")]
	for index in range(disk_colors.size()):
		var distance := radius * (0.855 - index * 0.077)
		var thickness := maxf(0.7, radius * (0.045 - index * 0.006))
		_accretion_arc(canvas, center, distance, disk_angle, 0.0, TAU, thickness, _ink(disk_colors[index], alpha))

	canvas.draw_circle(center, radius * 0.43, _ink(Color("a75c8c"), alpha), true, -1, true)
	canvas.draw_circle(center, radius * 0.39, _ink(Color("100c19"), alpha), true, -1, true)
	canvas.draw_arc(center, radius * 0.419, disk_angle + PI, disk_angle + PI * 1.77, 28, _ink(Color("ffd394"), alpha), maxf(0.8, radius * 0.028), true)
	_accretion_arc(canvas, center, radius * 0.625, disk_angle, 0.0, PI, maxf(0.8, radius * 0.048), _ink(Color("ed8d9d"), alpha))
	_accretion_arc(canvas, center, radius * 0.709, disk_angle, 0.13, 2.57, maxf(0.8, radius * 0.027), _ink(Color("fac69b"), alpha))

static func _accretion_arc(canvas: CanvasItem, center: Vector2, radius: float, angle: float, start: float, end: float, width: float, color: Color) -> void:
	var points := PackedVector2Array()
	for index in range(49):
		var direction := Vector2.from_angle(lerpf(start, end, float(index) / 48.0))
		direction.y *= 0.56
		points.append(center + direction.rotated(angle) * radius)
	canvas.draw_polyline(points, color, width, true)

static func _moon(canvas: CanvasItem, center: Vector2, radius: float, angle: float, alpha: float) -> void:
	canvas.draw_circle(center + Vector2(-0.09, -0.08).rotated(angle) * radius, radius * 0.79, _ink(Color("d6dbec"), alpha), true, -1, true)
	var craters := [Vector3(-0.34, -0.28, 0.22), Vector3(0.35, 0.14, 0.24), Vector3(0.20, -0.45, 0.12), Vector3(-0.23, 0.41, 0.14), Vector3(-0.61, 0.10, 0.10)]
	for crater in craters:
		var point := center + Vector2(crater.x, crater.y).rotated(angle) * radius
		canvas.draw_circle(point, radius * crater.z, _ink(Color("9fa8c5"), alpha), true, -1, true)
		canvas.draw_circle(point + Vector2(0.022, 0.03).rotated(angle) * radius, radius * crater.z * 0.65, _ink(Color("b9c2da"), alpha), true, -1, true)

static func _earth(canvas: CanvasItem, center: Vector2, radius: float, angle: float, alpha: float) -> void:
	canvas.draw_circle(center + Vector2(-0.07, -0.06).rotated(angle) * radius, radius * 0.82, _ink(Color("6eb9d4"), alpha), true, -1, true)
	var continents := [
		[Vector2(-0.72, -0.25), Vector2(-0.53, -0.53), Vector2(-0.25, -0.66), Vector2(-0.09, -0.51), Vector2(0.08, -0.50), Vector2(-0.03, -0.28), Vector2(-0.31, -0.20), Vector2(-0.17, 0.01), Vector2(-0.43, -0.05)],
		[Vector2(-0.34, 0.03), Vector2(-0.10, 0.16), Vector2(0.02, 0.29), Vector2(-0.07, 0.48), Vector2(-0.30, 0.71), Vector2(-0.31, 0.40), Vector2(-0.45, 0.25)],
		[Vector2(0.26, -0.35), Vector2(0.48, -0.49), Vector2(0.69, -0.29), Vector2(0.72, -0.04), Vector2(0.57, 0.06), Vector2(0.48, 0.39), Vector2(0.30, 0.45), Vector2(0.23, 0.22), Vector2(0.09, 0.11), Vector2(0.13, -0.09), Vector2(0.36, -0.14)],
		[Vector2(0.52, 0.31), Vector2(0.69, 0.26), Vector2(0.71, 0.40), Vector2(0.56, 0.53), Vector2(0.40, 0.48)],
	]
	for coast in continents:
		var land := PackedVector2Array()
		for point: Vector2 in coast:
			land.append(center + point.rotated(angle) * radius)
		canvas.draw_colored_polygon(land, _ink(Color("73a86c"), alpha))
	canvas.draw_arc(center, radius * 0.87, angle + 3.55, angle + 4.9, 20, _ink(Color("b6e3ea"), 0.84 * alpha), maxf(1.0, radius * 0.032), true)
	canvas.draw_arc(center + Vector2(-0.05, 0.21).rotated(angle) * radius, radius * 0.47, angle + 3.72, angle + 5.18, 20, _ink(Color("edf3d8"), 0.62 * alpha), maxf(0.8, radius * 0.038), true)

static func _sun(canvas: CanvasItem, center: Vector2, radius: float, angle: float, alpha: float) -> void:
	var corona := PackedVector2Array()
	for index in range(48):
		var direction := angle + index * TAU / 48.0
		var reach := 0.83 + 0.10 * pow(sin(index * PI / 4.0), 2.0)
		corona.append(center + Vector2.from_angle(direction) * radius * reach)
	canvas.draw_colored_polygon(corona, _ink(Color("f6b95e"), alpha))
	canvas.draw_circle(center, radius * 0.76, _ink(Color("f4a34d"), alpha), true, -1, true)
	canvas.draw_circle(center + Vector2(-0.08, -0.08).rotated(angle) * radius, radius * 0.64, _ink(Color("ffcd68"), alpha), true, -1, true)
	canvas.draw_arc(center, radius * 0.67, angle + 3.25, angle + 5.0, 26, _ink(Color("ffedaa"), alpha), maxf(0.9, radius * 0.038), true)
	canvas.draw_arc(center + Vector2(0.06, -0.04).rotated(angle) * radius, radius * 0.39, angle + 0.35, angle + 2.1, 20, _ink(Color("f29a44"), alpha), maxf(0.9, radius * 0.055), true)

static func galaxy(canvas: CanvasItem, center: Vector2, radius: float, angle: float, alpha: float) -> void:
	var colors := [Color("e5a6c9"), Color("9dbaef"), Color("eaa57d")]
	for arm in range(colors.size()):
		var color: Color = colors[arm]
		var phase := angle + arm * TAU / colors.size()
		var trail := PackedVector2Array([center])
		for index in range(1, 53):
			var distance := float(index) / 52.0
			trail.append(center + _galaxy_offset(phase, distance) * radius)
		canvas.draw_polyline(trail, _ink(color, 0.11 * alpha), radius * 0.072, true)
		canvas.draw_polyline(trail, _ink(color, 0.18 * alpha), radius * 0.025, true)
		for index in range(138):
			var sample := float(index + arm * 138)
			var distance := fposmod(sin(sample * 127.1 + 6.3) * 43758.5453, 1.0) * 0.92 + 0.04
			var scatter := fposmod(sin(sample * 269.5 + 1.2) * 24634.6345, 1.0) - 0.5
			var spread := scatter * (0.94 - distance * 0.40)
			var point := center + _galaxy_offset(phase + spread, distance) * radius
			var size := radius * (0.0035 + (index % 5) * 0.0015)
			var tint := Color("fff3cb") if index % 7 == 0 else color
			if index % 6 == 0:
				canvas.draw_circle(point, size * 3.0, _ink(color, 0.09 * alpha), true, -1, true)
			canvas.draw_circle(point, size, _ink(tint, (0.43 + (index % 6) * 0.083) * alpha), true, -1, true)

	for layer in range(6, 0, -1):
		canvas.draw_circle(center, radius * (0.025 + layer * 0.017), _ink(Color("ffbd94"), 0.10 * alpha), true, -1, true)
	canvas.draw_circle(center, radius * 0.049, _ink(Color("ffe3aa"), 0.85 * alpha), true, -1, true)
	canvas.draw_circle(center, radius * 0.022, _ink(Color("fff6da"), alpha), true, -1, true)

static func _galaxy_offset(phase: float, distance: float) -> Vector2:
	var direction := Vector2.from_angle(phase + 4.8 * distance)
	direction.y *= 0.61
	return direction.rotated(-0.27) * distance
