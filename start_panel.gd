extends Control

const Food = preload("res://food_art.gd")
const CREAM = Color("fff4da")
const INK = Color("39251f")
const TOMATO = Color("a83529")
const MOSS = Color("214e42")
const BORDER = Color("d6ae7e")
const CARD = Rect2(78, 84, 1014, 656)
const ILLUSTRATION = Rect2(576, 138, 456, 496)
const PLAY_BUTTON = Rect2(136, 596, 360, 61)
const DESIGN_SIZE = Vector2(1170, 824)
const BOMB_REWARD_RULE = "Earn 1 bomb every 1,000 points."

signal play_requested

var display_font: Font
var text_font: Font
var bold_font: Font
var play_button: Button
var layout_offset: Vector2
var help_mode := false
var game_title: String
var game_title_size: int

func _ready() -> void:
	game_title = str(ProjectSettings.get_setting("application/config/name"))
	var title_width := display_font.get_string_size(game_title, HORIZONTAL_ALIGNMENT_LEFT, -1, 96).x
	game_title_size = floori(96.0 * minf(1.0, 408.0 / title_width))
	layout_offset = (size - DESIGN_SIZE) * 0.5
	play_button = Button.new()
	play_button.text = "Start Game"
	play_button.position = PLAY_BUTTON.position + layout_offset
	play_button.size = PLAY_BUTTON.size
	play_button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	play_button.add_theme_font_override("font", display_font)
	play_button.add_theme_font_size_override("font_size", 30)
	for style in ["hover", "pressed", "focus"]:
		play_button.add_theme_color_override("font_%s_color" % style, CREAM)
	var button_style := _surface(TOMATO, 14, Color("68271e"), 2)
	button_style.shadow_color = Color("68271e")
	button_style.shadow_size = 2
	button_style.shadow_offset = Vector2(0, 4)
	var hover_style := button_style.duplicate() as StyleBoxFlat
	hover_style.bg_color = Color("bc4032")
	var pressed_style := button_style.duplicate() as StyleBoxFlat
	pressed_style.bg_color = Color("882b21")
	pressed_style.shadow_size = 0
	var focus_style := _surface(Color.TRANSPARENT, 11, Color("ffcb72"), 2)
	focus_style.draw_center = false
	play_button.add_theme_color_override("font_color", CREAM)
	play_button.add_theme_stylebox_override("normal", button_style)
	play_button.add_theme_stylebox_override("hover", hover_style)
	play_button.add_theme_stylebox_override("pressed", pressed_style)
	play_button.add_theme_stylebox_override("focus", focus_style)
	add_child(play_button)
	play_button.pressed.connect(play_requested.emit)
	play_button.grab_focus()

func present(as_help: bool) -> void:
	help_mode = as_help
	play_button.text = "Resume Game" if help_mode else "Start Game"
	show()
	play_button.grab_focus()
	queue_redraw()

func _draw() -> void:
	if help_mode:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.10, 0.14, 0.12, 0.63))
	else:
		draw_rect(Rect2(Vector2.ZERO, size), MOSS)
		for y in range(24, int(size.y), 28):
			for x in range(24 + (y % 56), int(size.x), 56):
				draw_circle(Vector2(x, y), 1.4, Color("426c5a"), true, -1, true)
	draw_set_transform(layout_offset)
	draw_style_box(_surface(Color("14392f"), 30), Rect2(CARD.position + Vector2(0, 10), CARD.size))
	draw_style_box(_surface(CREAM, 30, Color("593b2b"), 2), CARD)
	_text(Vector2(134, 236), "How to play" if help_mode else game_title, 68 if help_mode else game_title_size, TOMATO, display_font)
	_text(Vector2(138, 279), "Drop and merge matching pieces." if help_mode else "Merge matching foods into a pizza.", 23, INK, bold_font)
	draw_line(Vector2(138, 301), Vector2(496, 301), BORDER, 2.0, true)

	_text(Vector2(138, 344), "Drop food", 29, INK, display_font)
	_text(Vector2(138, 374), "Aim with the mouse and click the box.", 19, INK, text_font)
	_keycap(Rect2(138, 391, 39, 34), "←")
	_keycap(Rect2(184, 391, 39, 34), "→")
	_text(Vector2(234, 415), "Aim", 17, MOSS, bold_font)
	_keycap(Rect2(291, 391, 75, 34), "Space")
	_text(Vector2(377, 415), "Drop", 17, MOSS, bold_font)

	_text(Vector2(138, 475), "Tilt the box", 29, INK, display_font)
	_keycap(Rect2(138, 493, 39, 34), "Q")
	_text(Vector2(188, 517), "Tilt left", 18, MOSS, bold_font)
	_keycap(Rect2(291, 493, 39, 34), "E")
	_text(Vector2(341, 517), "Tilt right", 18, MOSS, bold_font)
	_text(Vector2(138, 560), "Each drop gives you one tilt.", 19, INK, text_font)
	_centered(PLAY_BUTTON.get_center().x, 690, "H or Esc to resume" if help_mode else "Enter or Space to start", 16, MOSS, bold_font)

	_draw_box_illustration()
	_centered(ILLUSTRATION.get_center().x, 659, BOMB_REWARD_RULE, 17, MOSS, bold_font)
	var shortcuts := "F  Bomb     P  Restart     M  Sound"
	if not help_mode:
		shortcuts += "     H  Help"
	_centered(ILLUSTRATION.get_center().x, 683, shortcuts, 16, MOSS, bold_font)
	draw_set_transform(Vector2.ZERO)

func _draw_box_illustration() -> void:
	draw_style_box(_surface(Color("efcc92"), 21, BORDER, 2), ILLUSTRATION)
	var center := Vector2(804, 376)
	draw_set_transform(center + layout_offset, -0.15)
	draw_rect(Rect2(-143, -159, 301, 313), Color("d1a067"))
	draw_rect(Rect2(-151, -168, 302, 314), Color("a95637"))
	draw_rect(Rect2(-146, -163, 292, 304), Color("d5844c"))
	draw_rect(Rect2(-136, -153, 272, 284), Color("ae5937"))
	draw_rect(Rect2(-127, -144, 254, 266), Color("f9dfaa"))
	draw_rect(Rect2(-127, -144, 254, 60), Color("fff0cf"))
	draw_dashed_line(Vector2(-119, -84), Vector2(119, -84), TOMATO, 2.0, 7.0, true, true)
	for x in range(-122, 128, 13):
		draw_line(Vector2(x, 124), Vector2(x, 130), Color("843e2d"), 1.0, true)
	Food.piece(self, Vector2(44, 47), 68, Food.Tier.PIZZA, 0.15)
	Food.piece(self, Vector2(-72, 74), 34, Food.Tier.DONUT, -0.4)
	Food.piece(self, Vector2(-81, 4), 23, Food.Tier.COOKIE, 0.35)
	Food.piece(self, Vector2(-36, -39), 15, Food.Tier.CANDY, 0.15)
	draw_polyline(PackedVector2Array([Vector2(-42, -13), Vector2(-49, -3), Vector2(-60, 3)]), MOSS, 2.4, true)
	draw_polyline(PackedVector2Array([Vector2(-50, 5), Vector2(-60, 3), Vector2(-56, -7)]), MOSS, 2.4, true)
	draw_set_transform(layout_offset)
	_centered(center.x, 595, "Keep food below the dashed line.", 20, INK, bold_font)

func _keycap(box: Rect2, key: String) -> void:
	draw_style_box(_surface(BORDER, 8), Rect2(box.position + Vector2(0, 3), box.size))
	draw_style_box(_surface(Color("f8e6c4"), 8, BORDER, 1), box)
	if key == "←" or key == "→":
		var direction := -1.0 if key == "←" else 1.0
		var center := box.get_center()
		var tip := center + Vector2(7 * direction, 0)
		var head := tip - Vector2(5 * direction, 0)
		draw_line(center - Vector2(7 * direction, 0), tip, INK, 2, true)
		draw_polyline(PackedVector2Array([head + Vector2(0, -4), tip, head + Vector2(0, 4)]), INK, 2, true)
		return
	_centered(box.get_center().x, box.position.y + 23, key, 18, INK, bold_font)

func _surface(fill: Color, radius: int, outline: Color = Color.TRANSPARENT, width: int = 0) -> StyleBoxFlat:
	var surface := StyleBoxFlat.new()
	surface.bg_color = fill
	surface.border_color = outline
	surface.set_corner_radius_all(radius)
	surface.set_border_width_all(width)
	return surface

func _centered(x: float, y: float, content: String, font_size: int, color: Color, font: Font) -> void:
	var width := font.get_string_size(content, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	_text(Vector2(x - width / 2.0, y), content, font_size, color, font)

func _text(point: Vector2, content: String, font_size: int, color: Color, font: Font) -> void:
	draw_string(font, point, content, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
