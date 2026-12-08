extends Node2D

const Food = preload("res://food_art.gd")
const GameAudio = preload("res://game_audio.gd")
const StartPanel = preload("res://start_panel.gd")
const DISPLAY_FONT = preload("res://fonts/LilitaOne-Regular.ttf")
const UI_FONT = preload("res://fonts/Nunito.ttf")
const SHEET = Color("f8efda")
const INK = Color("352823")
const MUTED = Color("715849")
const TOMATO = Color("ab382c")
const CRUST = Color("d47f4e")
const PAPER = Color("f6dcae")
const CANVAS_SIZE = Vector2(1090, 856)
const BOX_WIDTH = 584.0 # Two fruit tarts fit on the floor with 20 pixels to spare.
const BOX_FRAME = 28.0
const MERGE_PANEL_WIDTH = 214.0
const MERGE_PANEL_GAP = 48.0
const CONTENT_WIDTH = BOX_WIDTH + BOX_FRAME * 2.0 + MERGE_PANEL_GAP + MERGE_PANEL_WIDTH
const UI_LEFT = (CANVAS_SIZE.x - CONTENT_WIDTH) * 0.5
const UI_RIGHT = UI_LEFT + CONTENT_WIDTH
const MERGE_PANEL_X = UI_RIGHT - MERGE_PANEL_WIDTH
const BOX_TOP = 141.0
const PIVOT = Vector2(UI_LEFT + BOX_FRAME + BOX_WIDTH * 0.5, BOX_TOP + 332.0)
const LEFT = PIVOT.x - BOX_WIDTH * 0.5
const RIGHT = PIVOT.x + BOX_WIDTH * 0.5
const FLOOR = BOX_TOP + 627.0
const BOX_INTERIOR = Rect2(LEFT, BOX_TOP, BOX_WIDTH, FLOOR - BOX_TOP)
const COLLISION_TOP = -1024.0
const WALL_THICKNESS = 96.0
const DROP_Y = BOX_TOP + 27.0
const DROP_HEAD_CLEARANCE = BOX_TOP - 41.0
const LIMIT = BOX_TOP + 79.0
const TILT_SECONDS = 0.88
const TILT_ANGLE = 0.14
const TILT_PUSH = 515.0
const STACK_CENTER_TOLERANCE = 1.25
const STACK_SLIP_SPEED = 18.0
const OVERFLOW_SECONDS = 1.2
const CLEAR_SHARE = 0.25
const CLEAR_SCAN_SECONDS = 3.0
const CLEAR_REVEAL_SECONDS = 0.28
const CLEAR_BURST_SECONDS = 0.52
const CLEAR_INK = Color("386c5a")
const CLEAR_LIGHT = Color("fff3bb")
const EASTER_EGG_TITLE = "Easter Egg · Black Hole"
const EASTER_EGG_INK = Color("302343")
const EASTER_EGG_BANNER_SECONDS = 3.5
const SPACE_INK = Color("212743")
const SPACE_LIGHT = Color("a8b8e7")
const SPACE_TIERS = [Food.Tier.MOON, Food.Tier.EARTH, Food.Tier.SUN]
const SPACE_DROP_BAG = [
	Food.Tier.MOON, Food.Tier.MOON, Food.Tier.MOON, Food.Tier.MOON, Food.Tier.MOON,
	Food.Tier.EARTH, Food.Tier.EARTH, Food.Tier.EARTH,
]
const NO_MERGE = -1
const GALAXY_RESULT = -2
const SPACE_MERGES = {
	Food.Tier.MOON: Food.Tier.EARTH,
	Food.Tier.EARTH: Food.Tier.SUN,
	Food.Tier.SUN: Food.Tier.BLACK_HOLE,
	Food.Tier.BLACK_HOLE: GALAXY_RESULT,
}
const SPACE_BLACK_HOLE_RANK = Food.Tier.SUN + 1
const GALAXY_REVEAL_SECONDS = 1.45
const LEVEL_GOALS = [Food.Tier.PIZZA, Food.Tier.PARTY_CAKE, Food.Tier.FRUIT_TART]
const POINTS_PER_TIER = 10
const BOMB_SCORE_STEP = 1000
const TRAINING_START_SCORE = BOMB_SCORE_STEP - POINTS_PER_TIER
const TRAINING_AIM_DISTANCE = 68.0
const TRAINING_TARGET_TOLERANCE = 25.0
const LEVEL_START_SECONDS = 1.8
const DROP_BAG = [
	Food.Tier.CANDY, Food.Tier.CANDY, Food.Tier.CANDY,
	Food.Tier.CANDY, Food.Tier.CANDY, Food.Tier.CANDY,
	Food.Tier.COOKIE, Food.Tier.COOKIE, Food.Tier.COOKIE,
]
const BONUS_DROP_CHANCES = {
	Food.Tier.SUSHI: 0.26,
	Food.Tier.DONUT: 0.18,
	Food.Tier.WAFFLE: 0.10,
	Food.Tier.BURGER: 0.0415,
}
const BONUS_RAMP_DROPS = 24.0
const BONUS_START_SCALE = 0.12
const DROP_ZONE = Rect2(LEFT - 13, BOX_TOP - 3.0, BOX_WIDTH + 26, FLOOR - BOX_TOP + 13.0)
const SCORE_BOARD = Rect2(UI_LEFT, 17, 342, 64)
const HELP_BUTTON = Rect2(24, CANVAS_SIZE.y - 54, 96, 34)
const RESTART_BUTTON = Rect2(UI_RIGHT - 103, 744, 103, 34)
const SOUND_BUTTON = Rect2(MERGE_PANEL_X, 744, 103, 34)
const BOMB_BUTTON = Rect2(RIGHT + BOX_FRAME - 64, 17, 64, 64)
const REPLAY_BUTTON = Rect2(PIVOT.x - 87, 315, 174, 41)
const TRAINING_PANEL = Rect2(PIVOT.x - 231, BOX_TOP + 124, 462, 138)
const TRAINING_INTRO_BUTTON = Rect2(PIVOT.x - 193, TRAINING_PANEL.position.y + 125, 186, 48)
const SKIP_TRAINING_BUTTON = Rect2(PIVOT.x + 7, TRAINING_INTRO_BUTTON.position.y, 186, 48)
const WIN_PANEL = Rect2(PIVOT.x - 230, 185, 460, 234)
const CONTINUE_BUTTON = Rect2(WIN_PANEL.position + Vector2(24, 151), Vector2(242, 57))
const END_RUN_BUTTON = Rect2(WIN_PANEL.position + Vector2(278, 151), Vector2(158, 57))
const GALAXY_MESSAGE = "You deserve the whole galaxy."
const GALAXY_RESULT_PANEL = Rect2(PIVOT.x - 274.0, PIVOT.y - 198.0, 548.0, 177.0)
const GALAXY_REPLAY_BUTTON = Rect2(GALAXY_RESULT_PANEL.position + Vector2(178, 119), Vector2(192, 43))
const CANCEL_RESTART_BUTTON = Rect2(PIVOT.x - 152, 371, 146, 43)
const CONFIRM_RESTART_BUTTON = Rect2(PIVOT.x + 6, 371, 146, 43)

enum Round { PLAYING, WON, LOST, GALAXY_WON }
enum ClearEffect { IDLE, QUEUED, SCANNING }
enum Training { NONE, INTRO, AIM_LEFT, AIM_RIGHT, TILT_LEFT, TILT_RIGHT, MERGE, BOMB, COMPLETE }

var bodies: Array[RigidBody2D] = []
var contacts: Array[Array] = []
var queue: Array[int] = []
var bag: Array[int] = []
var bonus_unlocked_on: Dictionary[int, int] = {}
var drops_made := 0
var food_shapes: Array[Shape2D] = []
var food_physics := PhysicsMaterial.new()
var text_font := FontVariation.new()
var bold_font := FontVariation.new()
var start_panel := StartPanel.new()
var aim_x := PIVOT.x
var round_state := Round.PLAYING
var endless_mode := false
var restart_prompt_open := false
var training := Training.NONE
var training_prompt_at := 0.0
var level_start_at := -INF
var training_target: RigidBody2D
var progress_path := "user://progress.cfg"
var score_path := "user://score.cfg"
var level := 0
var unlocked_level := 0
var bomb_count := 0
var bomb_earned_at := -10.0
var bombs_earned := 0
var clear_effect := ClearEffect.IDLE
var clear_started_at := -10.0
var clear_scan_step := 0
var clear_burst_at := -10.0
var clear_candidates: Array[RigidBody2D] = []
var clear_targets: Array[RigidBody2D] = []
var clear_motion: Dictionary[RigidBody2D, Vector3] = {}
var clear_bursts: Array[Vector3] = []
var tilt_direction := 0
var tilt_time := 0.0
var tilt_angle := 0.0
var tilt_ready := false
var drop_cooldown := 0.0
var overflow := 0.0
var game_time := 0.0
var elapsed_time := 0.0
var highest := -1
var score := 0
var best_score := 0
var chain_count := 0
var merge_time := -10.0
var merge_at := Vector2.ZERO
var easter_egg_found_at := -INF
var galaxy_formed_at := 0.0
var galaxy_origin := Vector2.ZERO
var space_mode: bool:
	get:
		return not is_inf(easter_egg_found_at)
var hint_time := 0.0
var mouse_aim := false
var game_audio := GameAudio.new()

func _ready() -> void:
	add_child(game_audio)
	var weight := TextServerManager.get_primary_interface().name_to_tag("wght")
	text_font.base_font = UI_FONT
	text_font.variation_opentype = {weight: 650}
	bold_font.base_font = UI_FONT
	bold_font.variation_opentype = {weight: 850}
	var background := Node2D.new()
	background.z_index = -1
	background.draw.connect(_draw_background.bind(background))
	add_child(background)
	food_physics.friction = 0.23
	food_physics.bounce = 0.11
	_create_food_shapes()
	var half_wall := WALL_THICKNESS * 0.5
	var side_height := FLOOR + WALL_THICKNESS - COLLISION_TOP
	var side_y := COLLISION_TOP + side_height * 0.5
	var side_size := Vector2(WALL_THICKNESS, side_height)
	_add_wall(Vector2(LEFT - half_wall, side_y), side_size)
	_add_wall(Vector2(RIGHT + half_wall, side_y), side_size)
	_add_wall(Vector2(PIVOT.x, FLOOR + half_wall), Vector2(BOX_WIDTH + WALL_THICKNESS * 2, WALL_THICKNESS))
	_load_progress()
	_start_level(0)
	start_panel.size = CANVAS_SIZE
	start_panel.display_font = DISPLAY_FONT
	start_panel.text_font = text_font
	start_panel.bold_font = bold_font
	start_panel.play_requested.connect(_begin_game)
	add_child(start_panel)

func _begin_game() -> void:
	if start_panel.visible and start_panel.help_mode:
		# Resume between physics ticks so the next step flushes pending contacts first.
		await get_tree().process_frame
		if not start_panel.visible or not start_panel.help_mode:
			return
		_set_modal_pause(false)
	else:
		_start_training()
	start_panel.hide()
	queue_redraw()

func _end_run() -> void:
	game_audio.stop_music()
	_start_level(0)
	start_panel.present(false)

func _start_training() -> void:
	_start_level(0)
	_set_training_step(Training.INTRO)
	score = TRAINING_START_SCORE
	_spawn_food(Food.Tier.SUSHI, Vector2(LEFT + 47, FLOOR - 36), Vector2.ZERO, 0.0)
	_spawn_food(Food.Tier.WAFFLE, Vector2(LEFT + 144, FLOOR - 52), Vector2.ZERO, 0.0)
	_spawn_food(Food.Tier.DONUT, Vector2(LEFT + 257, FLOOR - 44), Vector2.ZERO, 0.0)
	_spawn_food(Food.Tier.BURGER, Vector2(RIGHT - 205, FLOOR - 63), Vector2.ZERO, 0.0)
	_spawn_food(Food.Tier.HALF_PIZZA, Vector2(RIGHT - 78, FLOOR - 1), Vector2.ZERO, 0.0)

func _set_training_step(step: Training) -> void:
	training = step
	training_prompt_at = game_time
	if step == Training.AIM_LEFT:
		aim_x = PIVOT.x
	queue_redraw()

func _track_training_aim() -> void:
	if training == Training.AIM_LEFT and aim_x <= PIVOT.x - TRAINING_AIM_DISTANCE:
		_set_training_step(Training.AIM_RIGHT)
	elif training == Training.AIM_RIGHT and aim_x >= PIVOT.x + TRAINING_AIM_DISTANCE:
		_set_training_step(Training.TILT_LEFT)
		tilt_ready = true

func _advance_training() -> void:
	match training:
		Training.TILT_LEFT, Training.TILT_RIGHT:
			if tilt_ready or tilt_time > 0.0 or not is_zero_approx(tilt_angle):
				return
			if training == Training.TILT_LEFT:
				_set_training_step(Training.TILT_RIGHT)
				tilt_ready = true
			else:
				_set_training_step(Training.MERGE)
				var radius: float = Food.RADII[Food.Tier.CANDY]
				var point := _above_pile(Vector2(PIVOT.x, FLOOR - radius - 1.0), radius)
				training_target = _spawn_food(Food.Tier.CANDY, point, Vector2.ZERO, 0.0)
				training_target.freeze = true
		Training.MERGE:
			if bomb_count > 0:
				training_target = null
				_set_training_step(Training.BOMB)
		Training.COMPLETE:
			if game_time - clear_burst_at >= CLEAR_BURST_SECONDS + 1.0:
				_start_game_after_training()

func _start_game_after_training() -> void:
	game_audio.stop_music()
	_start_level(0)
	level_start_at = game_time

func _create_food_shapes() -> void:
	for tier in range(Food.RADII.size()):
		var radius: float = Food.RADII[tier]
		if tier == Food.Tier.HALF_PIZZA:
			var half := ConvexPolygonShape2D.new()
			half.points = Food.half_pizza_outline(Vector2.ZERO, radius, -PI, 24)
			food_shapes.append(half)
		else:
			var circle := CircleShape2D.new()
			circle.radius = radius
			food_shapes.append(circle)

func _add_wall(point: Vector2, size: Vector2) -> void:
	var wall := StaticBody2D.new()
	wall.position = point
	wall.physics_material_override = food_physics
	var collision := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = size
	collision.shape = rectangle
	wall.add_child(collision)
	add_child(wall)

func _load_progress() -> void:
	var progress := ConfigFile.new()
	if progress.load(progress_path) == OK:
		var saved_level: Variant = progress.get_value("levels", "unlocked", 0)
		if saved_level is int:
			unlocked_level = maxi(unlocked_level, clampi(saved_level, 0, LEVEL_GOALS.size() - 1))

func _read_best_score() -> int:
	var record := ConfigFile.new()
	if record.load(score_path) != OK:
		return 0
	var saved: Variant = record.get_value("score", "best", 0)
	return maxi(0, saved) if saved is int else 0

func _add_merge_points(tier: int) -> void:
	var previous_milestone := floori(float(score) / BOMB_SCORE_STEP)
	score += tier * POINTS_PER_TIER
	var earned := floori(float(score) / BOMB_SCORE_STEP) - previous_milestone
	if earned > 0:
		bomb_count += earned
		bombs_earned = earned
		bomb_earned_at = game_time
	if training != Training.NONE or score <= best_score:
		return
	var saved_best := _read_best_score()
	best_score = maxi(score, saved_best)
	if best_score == saved_best:
		return
	var record := ConfigFile.new()
	record.set_value("score", "best", best_score)
	var pending_path := "%s.%d.tmp" % [score_path, OS.get_process_id()]
	var error := record.save(pending_path)
	if error == OK:
		error = DirAccess.rename_absolute(pending_path, score_path)
	if error != OK:
		DirAccess.remove_absolute(pending_path)
		push_warning("Could not save the best score. " + error_string(error))

func _start_level(index: int) -> void:
	level = index
	_restart()

func _goal_tier() -> int:
	return LEVEL_GOALS[level]

func _restart() -> void:
	if round_state == Round.LOST or round_state == Round.GALAXY_WON:
		game_audio.stop_music()
	training = Training.NONE
	level_start_at = -INF
	training_target = null
	for body in bodies.duplicate():
		_remove_food(body)
	contacts.clear()
	queue.assign([Food.Tier.CANDY, Food.Tier.CANDY, Food.Tier.COOKIE, Food.Tier.CANDY])
	bag.clear()
	bonus_unlocked_on.clear()
	drops_made = 0
	aim_x = PIVOT.x
	mouse_aim = false
	round_state = Round.PLAYING
	endless_mode = false
	bomb_count = 0
	bomb_earned_at = -10.0
	bombs_earned = 0
	clear_effect = ClearEffect.IDLE
	clear_started_at = -10.0
	clear_scan_step = 0
	game_audio.stop_scan()
	clear_burst_at = -10.0
	clear_candidates.clear()
	clear_targets.clear()
	clear_motion.clear()
	clear_bursts.clear()
	tilt_direction = 0
	tilt_time = 0.0
	tilt_angle = 0.0
	tilt_ready = false
	drop_cooldown = 0.0
	overflow = 0.0
	game_time = 0.0
	elapsed_time = 0.0
	highest = -1
	score = 0
	best_score = maxi(best_score, _read_best_score())
	chain_count = 0
	merge_time = -10.0
	easter_egg_found_at = -INF
	galaxy_formed_at = 0.0
	hint_time = 0.0
	queue_redraw()

func _remove_food(body: RigidBody2D) -> void:
	bodies.erase(body)
	remove_child(body)
	body.queue_free()

func _spawn_food(tier: int, point: Vector2, velocity: Vector2, spin: float, merge_depth: int = 0) -> RigidBody2D:
	var body := RigidBody2D.new()
	var radius: float = Food.RADII[tier]
	body.position = point
	body.mass = radius * radius / 700.0
	body.gravity_scale = 0.0
	body.linear_damp = 0.35
	body.angular_damp = 0.58
	body.can_sleep = false
	body.physics_material_override = food_physics
	body.contact_monitor = true
	body.max_contacts_reported = 10
	body.continuous_cd = RigidBody2D.CCD_MODE_CAST_SHAPE
	if tier == Food.Tier.HALF_PIZZA:
		body.center_of_mass_mode = RigidBody2D.CENTER_OF_MASS_MODE_CUSTOM
		body.center_of_mass = Vector2(0, -4.0 * radius / (3.0 * PI))
	body.set_meta("tier", tier)
	body.set_meta("born", game_time)
	body.set_meta("merge_depth", merge_depth)
	var collision := CollisionShape2D.new()
	collision.shape = food_shapes[tier]
	body.add_child(collision)
	body.body_entered.connect(_on_contact.bind(body))
	add_child(body)
	body.linear_velocity = velocity
	body.angular_velocity = spin
	body.constant_force = _gravity() * body.mass
	bodies.append(body)
	return body

func _tier(body: RigidBody2D) -> int:
	return body.get_meta("tier")

func _gravity() -> Vector2:
	return Vector2(TILT_PUSH * tilt_angle / TILT_ANGLE, 1060.0)

func _on_contact(other: Node, body: RigidBody2D) -> void:
	if round_state != Round.PLAYING or clear_effect == ClearEffect.SCANNING:
		return
	if other is RigidBody2D and other.has_meta("tier") and (_tier(other) == _tier(body) or _is_centered_stack(body, other)):
		contacts.append([body, other])

func _is_centered_stack(upper: RigidBody2D, lower: RigidBody2D) -> bool:
	var upper_tier := _tier(upper)
	var lower_tier := _tier(lower)
	if upper_tier == Food.Tier.HALF_PIZZA or lower_tier == Food.Tier.HALF_PIZZA:
		return false
	var offset := lower.position - upper.position
	var reach: float = Food.RADII[upper_tier] + Food.RADII[lower_tier]
	return absf(offset.x) <= STACK_CENTER_TOLERANCE and offset.y >= reach * 0.9

func _release_centered_stack(upper: RigidBody2D, lower: RigidBody2D) -> void:
	if not _is_centered_stack(upper, lower):
		return
	var offset := upper.position.x - lower.position.x
	var direction := signf(offset)
	if absf(offset) < 0.05:
		direction = 1.0 if upper.position.x <= PIVOT.x else -1.0
	# A perfectly centered round piece has no lateral contact force to start rolling.
	upper.apply_central_impulse(Vector2(direction * STACK_SLIP_SPEED * upper.mass, 0))

func _physics_process(delta: float) -> void:
	if start_panel.visible or restart_prompt_open:
		return
	game_time += delta
	if training == Training.NONE and round_state == Round.PLAYING and drops_made > 0:
		elapsed_time += delta
	if clear_effect == ClearEffect.SCANNING:
		_advance_clear_scan()
		queue_redraw()
		return
	drop_cooldown = maxf(0.0, drop_cooldown - delta)
	hint_time = maxf(0.0, hint_time - delta)
	tilt_time = maxf(0.0, tilt_time - delta)
	var target_angle: float = TILT_ANGLE * tilt_direction if tilt_time > 0.0 else 0.0
	tilt_angle = move_toward(tilt_angle, target_angle, 0.60 * delta)
	var gravity := _gravity()
	for body in bodies:
		body.constant_force = gravity * body.mass
	if round_state == Round.PLAYING:
		_resolve_contacts()
	if clear_effect == ClearEffect.QUEUED:
		_begin_clear()
	if training != Training.NONE:
		_advance_training()
	elif round_state == Round.PLAYING:
		if clear_effect != ClearEffect.SCANNING:
			_check_overflow(delta)
	else:
		contacts.clear()
	queue_redraw()

func _resolve_contacts() -> void:
	var pending := contacts.duplicate()
	contacts.clear()
	for pair in pending:
		var first: RigidBody2D = pair[0]
		var second: RigidBody2D = pair[1]
		if not bodies.has(first) or not bodies.has(second):
			continue
		var first_tier := _tier(first)
		var tier := _merge_result(first_tier) if first_tier == _tier(second) else NO_MERGE
		if tier == NO_MERGE:
			_release_centered_stack(first, second)
			continue
		var center := (first.position + second.position) * 0.5
		if tier == GALAXY_RESULT:
			_finish_galaxy(center)
			break
		var radius: float = Food.RADII[tier]
		center.x = clampf(center.x, LEFT + radius + 0.5, RIGHT - radius - 0.5)
		var depth_below_center := 0.0 if tier == Food.Tier.HALF_PIZZA else radius
		center.y = minf(center.y, FLOOR - depth_below_center - 0.5)
		var velocity := ((first.linear_velocity + second.linear_velocity) * 0.28).limit_length(210.0)
		var spin := (first.angular_velocity + second.angular_velocity) * 0.30
		chain_count = 1 + maxi(_recent_merge_depth(first), _recent_merge_depth(second))
		if tier == Food.Tier.BLACK_HOLE and not space_mode:
			_enter_space(center, velocity, spin)
			break
		_remove_food(first)
		_remove_food(second)
		_spawn_food(tier, center, velocity, spin, chain_count)
		highest = maxi(highest, tier)
		_add_merge_points(SPACE_BLACK_HOLE_RANK if tier == Food.Tier.BLACK_HOLE else tier)
		game_audio.play_merge()
		merge_at = center
		merge_time = game_time
		if not endless_mode and tier == _goal_tier():
			_complete_level()
			if round_state != Round.PLAYING:
				break
		if BONUS_DROP_CHANCES.has(tier) and not bonus_unlocked_on.has(tier):
			bonus_unlocked_on[tier] = drops_made

func _merge_result(tier: int) -> int:
	if space_mode:
		return SPACE_MERGES.get(tier, NO_MERGE)
	return tier + 1 if tier <= Food.Tier.FRUIT_TART else NO_MERGE

func _enter_space(center: Vector2, velocity: Vector2, spin: float) -> void:
	# Include the two tarts in the burst, then place the surviving black hole.
	_burst_bodies(bodies.duplicate())
	_spawn_food(Food.Tier.BLACK_HOLE, center, velocity, spin, chain_count)
	easter_egg_found_at = game_time
	highest = Food.Tier.BLACK_HOLE
	_add_merge_points(Food.Tier.BLACK_HOLE)
	queue.assign([Food.Tier.MOON, Food.Tier.MOON, Food.Tier.EARTH])
	bag.clear()
	bonus_unlocked_on.clear()
	clear_effect = ClearEffect.IDLE
	tilt_time = 0.0
	tilt_ready = false
	merge_time = -10.0
	hint_time = 0.0
	overflow = 0.0

func _finish_galaxy(center: Vector2) -> void:
	_burst_bodies(bodies.duplicate())
	round_state = Round.GALAXY_WON
	game_audio.play_ending(GameAudio.GALAXY_MUSIC)
	galaxy_formed_at = game_time
	galaxy_origin = center.clamp(BOX_INTERIOR.position, BOX_INTERIOR.end)
	queue.clear()
	clear_effect = ClearEffect.IDLE
	tilt_time = 0.0
	overflow = 0.0
	merge_time = -10.0
	_add_merge_points(SPACE_BLACK_HOLE_RANK + 1)

func _galaxy_revealing() -> bool:
	return round_state == Round.GALAXY_WON and game_time - galaxy_formed_at < GALAXY_REVEAL_SECONDS

func _complete_level() -> void:
	if level == LEVEL_GOALS.size() - 1:
		round_state = Round.WON
		tilt_time = 0.0
		return
	level += 1
	overflow = 0.0
	_load_progress()
	if unlocked_level < level:
		unlocked_level = level
		var progress := ConfigFile.new()
		progress.set_value("levels", "unlocked", unlocked_level)
		var error := progress.save(progress_path)
		if error != OK:
			push_warning("Could not save level progress. " + error_string(error))

func _continue_after_win() -> void:
	endless_mode = true
	round_state = Round.PLAYING
	overflow = 0.0
	# The board can settle while the result is shown, so recover contacts that are still touching.
	for body in bodies:
		for other in body.get_colliding_bodies():
			_on_contact(other, body)

func _can_clear() -> bool:
	if round_state != Round.PLAYING or bomb_count == 0 or _clear_animating():
		return false
	for body in bodies:
		if _can_bomb_tier(_tier(body)):
			return true
	return false

func _can_bomb_tier(tier: int) -> bool:
	return tier < Food.Tier.PIZZA or tier == Food.Tier.MOON or tier == Food.Tier.EARTH

func _queue_clear() -> void:
	if _can_clear():
		clear_effect = ClearEffect.QUEUED

func _clear_animating() -> bool:
	return clear_effect != ClearEffect.IDLE or game_time - easter_egg_found_at < CLEAR_BURST_SECONDS

func _begin_clear() -> void:
	clear_effect = ClearEffect.IDLE
	if round_state != Round.PLAYING:
		return
	for body in bodies:
		if _can_bomb_tier(_tier(body)):
			clear_candidates.append(body)
	if clear_candidates.is_empty():
		return
	bomb_count -= 1
	clear_candidates.shuffle()
	var count := maxi(1, roundi(clear_candidates.size() * CLEAR_SHARE))
	clear_targets = clear_candidates.slice(0, count)
	for body in bodies:
		clear_motion[body] = Vector3(body.linear_velocity.x, body.linear_velocity.y, body.angular_velocity)
		body.freeze = true
	clear_started_at = game_time
	clear_scan_step = 0
	clear_effect = ClearEffect.SCANNING
	game_audio.play_scan_step(0.0)

func _clear_scan_hops() -> int:
	return clampi(clear_candidates.size() * 3, 13, 22)

func _advance_clear_scan() -> void:
	var age := game_time - clear_started_at
	var hops := _clear_scan_hops()
	var progress := minf(age / CLEAR_SCAN_SECONDS, 1.0)
	var step := hops
	if age < CLEAR_SCAN_SECONDS:
		step = mini(hops - 1, floori((1.0 - pow(1.0 - progress, 1.7)) * hops))
	if step != clear_scan_step:
		clear_scan_step = step
		game_audio.play_scan_step(progress, step == hops)
	if age >= CLEAR_SCAN_SECONDS + CLEAR_REVEAL_SECONDS:
		_fire_clear()

func _burst_bodies(targets: Array[RigidBody2D]) -> void:
	clear_bursts.clear()
	for body in targets:
		clear_bursts.append(Vector3(body.position.x, body.position.y, Food.RADII[_tier(body)]))
		_remove_food(body)
	clear_burst_at = game_time
	game_audio.play_burst()

func _fire_clear() -> void:
	_burst_bodies(clear_targets)
	for body in bodies:
		var motion: Vector3 = clear_motion[body]
		body.freeze = false
		body.linear_velocity = Vector2(motion.x, motion.y)
		body.angular_velocity = motion.z
	clear_candidates.clear()
	clear_targets.clear()
	clear_motion.clear()
	clear_effect = ClearEffect.IDLE
	overflow = 0.0
	if training == Training.BOMB:
		_set_training_step(Training.COMPLETE)

func _recent_merge_depth(body: RigidBody2D) -> int:
	return int(body.get_meta("merge_depth")) if game_time - float(body.get_meta("born")) < 0.65 else 0

func _check_overflow(delta: float) -> void:
	var above_line := false
	for body in bodies:
		if game_time - float(body.get_meta("born")) < 0.8:
			continue
		if _food_top(body) < LIMIT:
			above_line = true
			break
	overflow = minf(OVERFLOW_SECONDS, overflow + delta) if above_line else maxf(0.0, overflow - delta * 3.0)
	if overflow >= OVERFLOW_SECONDS:
		round_state = Round.LOST
		tilt_time = 0.0
		game_audio.play_ending(GameAudio.BOX_FULL_MUSIC)

func _food_top(body: RigidBody2D) -> float:
	var tier := _tier(body)
	if tier != Food.Tier.HALF_PIZZA:
		return body.position.y - Food.RADII[tier]
	var shape := food_shapes[tier] as ConvexPolygonShape2D
	var pose := body.transform
	var top := INF
	for point in shape.points:
		top = minf(top, (pose * point).y)
	return top

func _drop() -> void:
	if round_state != Round.PLAYING or _clear_animating() or drop_cooldown > 0.0:
		return
	if training != Training.NONE and not _training_can_drop():
		return
	var point := _drop_point()
	if _spawn_blocked(point):
		hint_time = 1.3
		return
	var tier: int = queue.pop_front()
	_spawn_food(tier, point, Vector2(0, 86), 0.0)
	game_audio.start_music()
	if queue.is_empty():
		queue.append(_draw_next_tier())
	drops_made += 1
	highest = maxi(highest, tier)
	drop_cooldown = 0.34
	tilt_ready = true
	hint_time = 0.0

func _draw_next_tier() -> int:
	if not bonus_unlocked_on.is_empty():
		var roll := randf()
		for tier in bonus_unlocked_on:
			var drops_since_unlock := drops_made - bonus_unlocked_on[tier]
			var progress := minf(drops_since_unlock / BONUS_RAMP_DROPS, 1.0)
			var multiplier := lerpf(BONUS_START_SCALE, 1.0, progress)
			roll -= BONUS_DROP_CHANCES[tier] * multiplier
			if roll < 0.0:
				return tier
	if bag.is_empty():
		bag.assign(SPACE_DROP_BAG if space_mode else DROP_BAG)
		bag.shuffle()
	return bag.pop_back()

func _drop_head_clearance() -> float:
	return BOX_TOP + 7.0 if space_mode else DROP_HEAD_CLEARANCE

func _drop_point() -> Vector2:
	var tier := queue[0]
	var radius: float = Food.RADII[tier]
	var point := Vector2(_clamped_aim(), maxf(DROP_Y, _drop_head_clearance() + radius))
	if _training_can_drop():
		point.x = training_target.position.x
		return _above_pile(point, radius)
	if tier < Food.Tier.SUSHI:
		return point
	# Large pieces enter above the pile so a crowded box cannot trap the queue.
	return _above_pile(point, radius)

func _above_pile(point: Vector2, radius: float) -> Vector2:
	for body in bodies:
		var reach: float = radius + Food.RADII[_tier(body)] + 3.0
		var horizontal := absf(point.x - body.position.x)
		if horizontal < reach:
			point.y = minf(point.y, body.position.y - sqrt(reach * reach - horizontal * horizontal))
	return point

func _training_can_drop() -> bool:
	return training == Training.MERGE and drops_made == 0 and is_instance_valid(training_target) and absf(aim_x - PIVOT.x) <= TRAINING_TARGET_TOLERANCE

func _spawn_blocked(point: Vector2) -> bool:
	var tier := queue[0]
	for body in bodies:
		var other := _tier(body)
		var safe_distance: float = Food.RADII[tier] + Food.RADII[other] + 2.0
		if body.position.distance_squared_to(point) >= safe_distance * safe_distance:
			continue
		if tier != Food.Tier.HALF_PIZZA and other != Food.Tier.HALF_PIZZA:
			return true
		if food_shapes[tier].collide(Transform2D(0, point), food_shapes[other], body.transform):
			return true
	return false

func _clamped_aim() -> float:
	var margin: float = Food.RADII[queue[0]] + 3.0
	return clampf(aim_x, LEFT + margin, RIGHT - margin)

func _tilt(direction: int) -> void:
	if round_state != Round.PLAYING or _clear_animating() or not tilt_ready or tilt_time > 0.0:
		return
	if training != Training.NONE and not ((training == Training.TILT_LEFT and direction == -1) or (training == Training.TILT_RIGHT and direction == 1)):
		return
	tilt_direction = direction
	tilt_time = TILT_SECONDS
	tilt_ready = false

func _box_point(point: Vector2) -> Vector2:
	return PIVOT + (point - PIVOT).rotated(-tilt_angle)

func _level_tab(index: int) -> Rect2:
	var gap := 8.0
	var width := (MERGE_PANEL_WIDTH - (LEVEL_GOALS.size() - 1) * gap) / LEVEL_GOALS.size()
	return Rect2(MERGE_PANEL_X + index * (width + gap), 47, width, 34)

func _request_restart() -> void:
	restart_prompt_open = true
	_set_modal_pause(true)

func _dismiss_restart_prompt(confirmed: bool) -> void:
	restart_prompt_open = false
	_set_modal_pause(false)
	if confirmed:
		if training == Training.NONE:
			_start_level(0)
		else:
			_start_training()

func _open_help() -> void:
	_set_modal_pause(true)
	start_panel.present(true)

func _set_modal_pause(paused: bool) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS if paused else Node.PROCESS_MODE_INHERIT
	get_tree().paused = paused
	queue_redraw()

func _exit_tree() -> void:
	if restart_prompt_open or (start_panel.visible and start_panel.help_mode):
		get_tree().paused = false

func _restart_prompt_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE:
				_dismiss_restart_prompt(false)
			KEY_ENTER, KEY_KP_ENTER:
				_dismiss_restart_prompt(true)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if CANCEL_RESTART_BUTTON.has_point(event.position):
			_dismiss_restart_prompt(false)
		elif CONFIRM_RESTART_BUTTON.has_point(event.position):
			_dismiss_restart_prompt(true)
	elif event is InputEventMouseMotion:
		queue_redraw()

func _input(event: InputEvent) -> void:
	if start_panel.visible:
		if start_panel.help_mode and event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_H, KEY_ESCAPE]:
			get_viewport().set_input_as_handled()
			_begin_game()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		game_audio.toggle_mute()
		queue_redraw()
		return
	if restart_prompt_open:
		_restart_prompt_input(event)
		return
	if event is InputEventMouseMotion:
		var point := _box_point(event.position)
		mouse_aim = DROP_ZONE.has_point(point)
		if mouse_aim:
			aim_x = point.x
			_track_training_aim()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var mouse: Vector2 = event.position
		if round_state == Round.WON and CONTINUE_BUTTON.has_point(mouse):
			_continue_after_win()
		elif round_state == Round.WON and END_RUN_BUTTON.has_point(mouse):
			_end_run()
		elif round_state == Round.LOST and REPLAY_BUTTON.has_point(mouse):
			_start_level(0)
		elif round_state == Round.GALAXY_WON and not _galaxy_revealing() and GALAXY_REPLAY_BUTTON.has_point(mouse):
			_start_level(0)
		elif training == Training.INTRO and TRAINING_INTRO_BUTTON.has_point(mouse - _training_popup_offset()):
			_set_training_step(Training.AIM_LEFT)
		elif training == Training.INTRO and SKIP_TRAINING_BUTTON.has_point(mouse - _training_popup_offset()):
			_start_game_after_training()
		elif HELP_BUTTON.has_point(mouse):
			_open_help()
		elif RESTART_BUTTON.has_point(mouse):
			_request_restart()
		elif SOUND_BUTTON.has_point(mouse):
			game_audio.toggle_mute()
		elif BOMB_BUTTON.has_point(mouse):
			_queue_clear()
		elif DROP_ZONE.has_point(_box_point(mouse)):
			aim_x = _box_point(mouse).x
			_track_training_aim()
			_drop()
	elif event is InputEventKey and event.pressed:
		if event.keycode in [KEY_LEFT, KEY_RIGHT]:
			mouse_aim = false
			var step := 8.0 if event.echo else 17.0
			aim_x = clampf(aim_x + (step if event.keycode == KEY_RIGHT else -step), LEFT, RIGHT)
			_track_training_aim()
		elif not event.echo:
			if training == Training.INTRO:
				match event.keycode:
					KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
						_set_training_step(Training.AIM_LEFT)
						return
					KEY_ESCAPE:
						_start_game_after_training()
						return
			match event.keycode:
				KEY_SPACE:
					match round_state:
						Round.WON:
							_continue_after_win()
						Round.LOST, Round.GALAXY_WON:
							if not _galaxy_revealing():
								_start_level(0)
						Round.PLAYING:
							_drop()
				KEY_Q, KEY_A:
					_tilt(-1)
				KEY_E, KEY_D:
					_tilt(1)
				KEY_F:
					_queue_clear()
				KEY_H:
					_open_help()
				KEY_P:
					_request_restart()

func _draw() -> void:
	if start_panel.visible and not start_panel.help_mode:
		return
	_draw_right_panel()
	draw_set_transform(PIVOT - PIVOT.rotated(tilt_angle), tilt_angle)
	_draw_box()
	if round_state == Round.GALAXY_WON:
		_draw_galaxy()
	_draw_aim()
	for body in bodies:
		_draw_food(body)
	_draw_training_target()
	_draw_merge()
	_draw_clear_effect()
	draw_set_transform(Vector2.ZERO)
	_draw_scoreboard()
	_draw_bomb_button()
	_draw_easter_egg_banner()
	_draw_training_popup()
	_button(HELP_BUTTON, "H   Help", true)
	_button(SOUND_BUTTON, "Sound off" if game_audio.muted else "Sound on", true)
	_button(RESTART_BUTTON, "Restart", true)
	if training == Training.NONE:
		_label(Vector2(MERGE_PANEL_X, 35), "LEVEL PROGRESS", 12, MUTED, bold_font)
		for index in range(LEVEL_GOALS.size()):
			_draw_level_marker(index, index == level)
	if round_state != Round.PLAYING and not _galaxy_revealing():
		_draw_result()
	if restart_prompt_open:
		_draw_restart_prompt()

func _draw_background(canvas: Node2D) -> void:
	canvas.draw_rect(Rect2(Vector2.ZERO, CANVAS_SIZE), SHEET)
	for y in range(22, int(CANVAS_SIZE.y), 14):
		for x in range(20 + (y % 28), int(CANVAS_SIZE.x), 28):
			canvas.draw_circle(Vector2(x, y), 0.72, Color("e9d7b7"), true, -1, true)

func _draw_bomb_button() -> void:
	var enabled := _can_clear()
	var hover := enabled and BOMB_BUTTON.has_point(get_global_mouse_position())
	var fill := Color("f4ebd8")
	var border := Color("d9c5a6")
	var ink := Color("6d725d")
	if enabled:
		fill = Color("295243") if hover else CLEAR_INK
		border = fill
		ink = SHEET
		var age := game_time - bomb_earned_at
		if age < 1.5:
			var pulse := (1.0 - age / 1.5) * (0.55 + 0.45 * sin(age * 16.0))
			draw_rect(BOMB_BUTTON.grow(4), Color(CLEAR_INK, pulse), false, 2.0)
	elif _clear_animating():
		fill = Color("f3e0b5")
		ink = CLEAR_INK
	draw_rect(BOMB_BUTTON, fill)
	draw_rect(BOMB_BUTTON, border, false, 1.0)
	draw_set_transform(BOMB_BUTTON.get_center(), 0.0, Vector2.ONE * 1.5)
	var center := Vector2(-3, 4)
	draw_circle(center, 9.5, ink, true, -1, true)
	draw_arc(center, 6.1, 3.38, 4.52, 10, Color(fill, 0.62), 1.35, true)
	var cap := center + Vector2(4, -8)
	draw_line(cap - Vector2(2, 2), cap + Vector2(3, 1), ink, 4.0, true)
	var spark := center + Vector2(12, -14)
	draw_polyline(PackedVector2Array([cap, cap + Vector2(2, -5), spark]), ink, 1.8, true)
	draw_line(spark + Vector2(-2, 1), spark + Vector2(3, -2), ink, 1.35, true)
	draw_line(spark + Vector2(0, 3), spark + Vector2(1, -4), ink, 1.35, true)
	draw_set_transform(Vector2.ZERO)
	var count_text := str(bomb_count)
	var badge_width := maxf(22.0, bold_font.get_string_size(count_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 10.0)
	var badge_center := BOMB_BUTTON.position + Vector2(BOMB_BUTTON.size.x, 2)
	var badge := Rect2(badge_center - Vector2(badge_width * 0.5, 11), Vector2(badge_width, 22))
	draw_rect(badge, CLEAR_INK if bomb_count > 0 else Color("e9d9be"))
	_center_label(badge_center.x, badge_center.y + 5.0, count_text, 14, SHEET if bomb_count > 0 else MUTED, bold_font)
	var reward_age := game_time - bomb_earned_at
	if reward_age < 2.4:
		var reward := "+%d bomb" % bombs_earned if bombs_earned == 1 else "+%d bombs" % bombs_earned
		var reward_width := bold_font.get_string_size(reward, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 24.0
		var note := Rect2(BOMB_BUTTON.position.x - reward_width - 12.0, BOMB_BUTTON.position.y + 17.0, reward_width, 30.0)
		var opacity := clampf((2.4 - reward_age) / 0.4, 0.0, 1.0)
		draw_rect(note, Color(CLEAR_INK, opacity))
		_center_label(note.get_center().x, note.position.y + 21.0, reward, 16, Color(SHEET, opacity), bold_font)

func _draw_scoreboard() -> void:
	draw_rect(SCORE_BOARD, Color("f1e1c3"))
	draw_rect(SCORE_BOARD, Color("d8bd96"), false, 1.0)
	for offset in [122.0, 232.0]:
		var x: float = SCORE_BOARD.position.x + offset
		draw_line(Vector2(x, SCORE_BOARD.position.y + 12), Vector2(x, SCORE_BOARD.end.y - 12), Color("d8bd96"), 1.0)
	var minutes := floori(elapsed_time / 60.0)
	var seconds := floori(elapsed_time) % 60
	_draw_stat(16.0, "SCORE", str(score), 32, INK)
	_draw_stat(138.0, "BEST", str(best_score), 26, TOMATO)
	_draw_stat(248.0, "TIME", "%02d:%02d" % [minutes, seconds], 26, INK)

func _draw_stat(offset: float, caption: String, value: String, font_size: int, color: Color) -> void:
	var origin := SCORE_BOARD.position + Vector2(offset, 19)
	_label(origin, caption, 12, MUTED, bold_font)
	_label(origin + Vector2(0, 34), value, font_size, color, DISPLAY_FONT)

func _draw_right_panel() -> void:
	var panel_x := MERGE_PANEL_X
	if training != Training.NONE:
		return
	if space_mode:
		_label(Vector2(panel_x, 135), "SPACE MERGES", 13, EASTER_EGG_INK, bold_font)
		for index in range(SPACE_TIERS.size()):
			var tier: int = SPACE_TIERS[index]
			_draw_tier_row(panel_x, 153.0 + index * 55.0, tier, 15.0 + index * 3.0, tier == highest)
		_label(Vector2(panel_x, 371), "EASTER EGG", 13, EASTER_EGG_INK, bold_font)
		_draw_tier_row(panel_x, 389.0, Food.Tier.BLACK_HOLE, 23.0, true)
		_label(Vector2(panel_x, 467), "Two Suns make a Black Hole.", 14, MUTED, bold_font)
		_label(Vector2(panel_x, 491), "Two Black Holes form a Galaxy.", 14, MUTED, bold_font)
		return
	_label(Vector2(panel_x, 135), "MERGE ORDER", 13, TOMATO, bold_font)
	var goal := _goal_tier()
	for tier in range(goal + 1):
		var row_y := 153.0 + tier * 55.0
		_draw_tier_row(panel_x, row_y, tier, 12.0 + tier * 1.3, tier == highest)
		if tier < goal:
			draw_line(Vector2(panel_x, row_y + 53), Vector2(UI_RIGHT, row_y + 53), Color("dec8a5"), 1.0)

func _training_popup_offset() -> Vector2:
	var age := game_time - (level_start_at if training == Training.NONE else training_prompt_at)
	var progress := clampf(age / 0.23, 0.0, 1.0)
	return Vector2(0, -22.0 * pow(1.0 - progress, 3.0))

func _draw_training_popup() -> void:
	if training == Training.NONE and game_time - level_start_at >= LEVEL_START_SECONDS:
		return
	var heading := ""
	var title := ""
	var lines: Array[String] = []
	match training:
		Training.NONE:
			heading = "LEVEL 1"
			title = "Game starts now!"
			lines.assign(["Merge matching foods to make a pizza."])
		Training.INTRO:
			title = "Training level"
			lines.assign(["Practise aiming, tilting the box, and using a bomb."])
		Training.AIM_LEFT:
			title = "Aim left"
			lines.assign(["Move the mouse left inside the box,", "or press Left Arrow."])
		Training.AIM_RIGHT:
			title = "Aim right"
			lines.assign(["Move the mouse right inside the box,", "or press Right Arrow."])
		Training.TILT_LEFT:
			title = "Tilt left"
			lines.assign(["Press Q and watch the food roll left."])
		Training.TILT_RIGHT:
			title = "Tilt right"
			lines.assign(["Press E and watch the food roll right."])
		Training.MERGE:
			title = "Reach 1,000 points"
			lines.assign([StartPanel.BOMB_REWARD_RULE, "Aim at the marked candy, then click or press Space."])
		Training.BOMB:
			title = "Use a bomb"
			lines.assign(["1,000 points earned you a bomb!", "Press F or click the bomb icon."])
			if _clear_animating():
				lines.assign(["The bomb is choosing what to clear."])
		Training.COMPLETE:
			title = "Training complete!"
			lines.assign(["Get ready for level 1."])
	if training >= Training.AIM_LEFT and training <= Training.BOMB:
		heading = "STEP %d / 6" % (training - Training.AIM_LEFT + 1)
	var lift := _training_popup_offset()
	var panel := TRAINING_PANEL
	if training == Training.INTRO:
		panel.size.y = 195.0
	panel.position += lift
	draw_rect(Rect2(panel.position + Vector2(5, 7), panel.size), Color(0.25, 0.12, 0.06, 0.22))
	draw_rect(panel, SHEET)
	draw_rect(panel, TOMATO, false, 2.0)
	if not heading.is_empty():
		_center_label(PIVOT.x, panel.position.y + 28, heading, 13, TOMATO, bold_font)
	_center_label(PIVOT.x, panel.position.y + 70, title, 34, INK, DISPLAY_FONT)
	for index in range(lines.size()):
		_center_label(PIVOT.x, panel.position.y + 97 + index * 22, lines[index], 16, MUTED, bold_font)
	if training == Training.INTRO:
		_button(Rect2(TRAINING_INTRO_BUTTON.position + lift, TRAINING_INTRO_BUTTON.size), "Start training", true, true, 20)
		_button(Rect2(SKIP_TRAINING_BUTTON.position + lift, SKIP_TRAINING_BUTTON.size), "Esc   Skip training", true, false, 17)

func _draw_training_target() -> void:
	if training == Training.AIM_LEFT or training == Training.AIM_RIGHT:
		var side := -1.0 if training == Training.AIM_LEFT else 1.0
		var point := Vector2(PIVOT.x + side * (TRAINING_AIM_DISTANCE + 22.0), DROP_Y)
		draw_arc(point, 25, 0.0, TAU, 32, CLEAR_INK, 2, true)
	elif training == Training.MERGE and is_instance_valid(training_target):
		draw_arc(training_target.position, 25, 0.0, TAU, 32, CLEAR_INK, 3, true)

func _draw_tier_row(panel_x: float, row_y: float, tier: int, radius: float, highlighted: bool) -> void:
	if highlighted:
		draw_rect(Rect2(panel_x, row_y, UI_RIGHT - panel_x, 51), Color("e9ddec") if space_mode else Color("efddbb"))
		draw_rect(Rect2(panel_x, row_y, 3, 51), EASTER_EGG_INK if space_mode else TOMATO)
	var icon_y := row_y + (30.0 if tier == Food.Tier.HALF_PIZZA else 25.0)
	Food.piece(self, Vector2(panel_x + 34, icon_y), radius, tier, -0.45)
	_label(Vector2(panel_x + 69, row_y + 32), Food.NAMES[tier], 19, INK if highlighted else MUTED, bold_font)

func _draw_box() -> void:
	var outline := Rect2(LEFT - BOX_FRAME, BOX_TOP - 15, BOX_WIDTH + BOX_FRAME * 2.0, BOX_INTERIOR.size.y + 40)
	draw_rect(Rect2(outline.position + Vector2(5, 10), outline.size + Vector2(2, -4)), Color(0.31, 0.15, 0.08, 0.12))
	draw_rect(outline, CRUST)
	draw_rect(outline, Color("8d432f"), false, 2.0)
	draw_rect(Rect2(LEFT - 15, BOX_TOP - 3, BOX_WIDTH + 30, BOX_INTERIOR.size.y + 16), Color("ac5537"))
	draw_rect(BOX_INTERIOR, SPACE_INK if space_mode else PAPER)
	for x in range(int(LEFT) + 6, int(RIGHT) + 1, 13):
		draw_line(Vector2(x, FLOOR + 2), Vector2(x, FLOOR + 11), Color("8f442e"), 1.0)
	for y in range(int(BOX_TOP) + 10, int(FLOOR) + 1, 14):
		draw_line(Vector2(LEFT - 13, y), Vector2(LEFT - 3, y), Color("c16c46"), 1.0)
		draw_line(Vector2(RIGHT + 3, y), Vector2(RIGHT + 13, y), Color("c16c46"), 1.0)
	if round_state != Round.GALAXY_WON:
		draw_rect(Rect2(LEFT + 1, BOX_TOP, BOX_WIDTH - 2, LIMIT - BOX_TOP), Color("30385a") if space_mode else Color("fae9c7"))
	if space_mode:
		_draw_star_field()
	if round_state != Round.GALAXY_WON:
		_draw_fill_line()
	for i in range(6):
		draw_rect(Rect2(PIVOT.x - 36 + i * 11, FLOOR + 18 + (i % 2) * 3, 6, 3), Color("f3b684"))

func _draw_fill_line() -> void:
	var line_base := SPACE_LIGHT if space_mode else Color("c58d68")
	var line_color := line_base.lerp(TOMATO, clampf(overflow * 2.0, 0.0, 1.0))
	draw_dashed_line(Vector2(LEFT + 5, LIMIT), Vector2(RIGHT - 5, LIMIT), line_color, 1.6, 7.0, true, true)
	if overflow > 0.0:
		draw_rect(Rect2(LEFT + 3, LIMIT - 4, (BOX_WIDTH - 6) * overflow / OVERFLOW_SECONDS, 4), TOMATO)
	else:
		_label(Vector2(LEFT + 10, LIMIT + 18), "FILL LINE", 10, SPACE_LIGHT if space_mode else Color("915b43"), bold_font)

func _draw_galaxy() -> void:
	var age := game_time - galaxy_formed_at
	var growth := smoothstep(0.0, GALAXY_REVEAL_SECONDS, age)
	var radius := lerpf(20.0, BOX_WIDTH * 0.45, growth)
	var margin := Vector2(radius, radius * 0.70) + Vector2(8, 8)
	var center := galaxy_origin.lerp(PIVOT + Vector2(0, 52), growth)
	center = center.clamp(BOX_INTERIOR.position + margin, BOX_INTERIOR.end - margin)
	Food.galaxy(self, center, radius, -0.5 + growth * 1.24 + age * 0.06, lerpf(0.45, 1.0, growth))

func _draw_star_field() -> void:
	for index in range(80):
		var x := LEFT + 12.0 + fposmod(index * 91.73 + index * index * 0.61, BOX_WIDTH - 24.0)
		var y := BOX_TOP + 12.0 + fposmod(index * 153.13 + index * index * 0.47, FLOOR - BOX_TOP - 24.0)
		var shade := Color(SPACE_LIGHT, 0.25 + (index % 5) * 0.083)
		var point := Vector2(x, y)
		draw_circle(point, 0.8 + (index % 3) * 0.34, shade, true, -1, true)
		if index % 13 == 0:
			draw_line(point - Vector2(3, 0), point + Vector2(3, 0), shade, 1.0, true)
			draw_line(point - Vector2(0, 3), point + Vector2(0, 3), shade, 1.0, true)

func _draw_aim() -> void:
	if round_state != Round.PLAYING or _clear_animating():
		return
	if training != Training.NONE and training not in [Training.AIM_LEFT, Training.AIM_RIGHT, Training.MERGE]:
		return
	if training == Training.MERGE and drops_made > 0:
		return
	var point := _drop_point()
	var blocked := _spawn_blocked(point)
	var radius: float = Food.RADII[queue[0]]
	point.y = maxf(point.y, _drop_head_clearance() + radius)
	var guide := Color("997453") if mouse_aim else Color("bc9570")
	if space_mode:
		guide = SPACE_LIGHT
	if blocked:
		guide = Color("ff9a94") if space_mode else TOMATO
	var depth_below_center := 0.0 if queue[0] == Food.Tier.HALF_PIZZA else radius
	draw_dashed_line(point + Vector2(0, depth_below_center + 4), Vector2(point.x, FLOOR - 3), Color(guide, 0.65), 1, 5, true, true)
	var opacity := 0.58 if space_mode else 0.91
	Food.piece(self, point, radius, queue[0], 0, 0.34 if blocked or drop_cooldown > 0.0 else opacity)
	if hint_time > 0.0:
		_label(Vector2(RIGHT - 152, LIMIT - 10), "Try another spot", 13, Color("ff9a94") if space_mode else TOMATO, bold_font)

func _draw_food(body: RigidBody2D) -> void:
	var tier := _tier(body)
	var radius: float = Food.RADII[tier]
	var age := game_time - float(body.get_meta("born"))
	if int(body.get_meta("merge_depth")) > 0 and age < 0.23:
		radius *= 1.0 + sin(age / 0.23 * PI) * 0.14
	var angle := body.rotation
	if tier == Food.Tier.BLACK_HOLE:
		angle += game_time * 0.16
	Food.piece(self, body.position, radius, tier, angle)

func _draw_merge() -> void:
	var age := game_time - merge_time
	if age >= 0.62:
		return
	var progress := age / 0.62
	for i in range(11):
		var direction := Vector2.from_angle(i * TAU / 11.0 + 0.12)
		var position := merge_at + direction * lerpf(16.0, 71.0, progress)
		var color := Color(TOMATO if i % 2 else Color("fff2c6"), 1.0 - progress)
		draw_line(position, position + direction * (9.0 - progress * 5.0), color, 2.0, true)
	if chain_count > 1:
		_label(merge_at + Vector2(-33, -46 - progress * 19.0), "x%d chain" % chain_count, 18, Color(TOMATO, 1.0 - progress), bold_font)

func _draw_clear_effect() -> void:
	if clear_effect == ClearEffect.SCANNING:
		var age := game_time - clear_started_at
		if age < CLEAR_SCAN_SECONDS:
			var index := posmod(clear_scan_step - _clear_scan_hops(), clear_candidates.size())
			_draw_clear_marker(clear_candidates[index], false)
		else:
			for body in clear_targets:
				_draw_clear_marker(body, true)
	var blast_progress := (game_time - clear_burst_at) / CLEAR_BURST_SECONDS
	if blast_progress >= 1.0:
		return
	var opacity := 1.0 - blast_progress
	var sparks := [CLEAR_LIGHT, Color("e397a9"), Color("a998ff")] if space_mode else [CLEAR_LIGHT, CRUST, CLEAR_INK]
	for burst in clear_bursts:
		var center := Vector2(burst.x, minf(burst.y, FLOOR - 10))
		var reach := lerpf(burst.z * 0.35, burst.z * 1.25 + 12.0, 1.0 - pow(opacity, 2.0))
		if blast_progress < 0.28:
			draw_circle(center, 9.0 * opacity, Color(CLEAR_LIGHT, 1.0 - blast_progress / 0.28), true, -1, true)
		for i in range(17):
			var direction := Vector2.from_angle(i * TAU / 17.0 + burst.z * 0.017)
			var tip := center + direction * reach * (0.64 + i % 4 * 0.12)
			var tail := tip - direction * (6.0 + i % 3 * 3.0) * opacity
			if BOX_INTERIOR.has_point(tip) and BOX_INTERIOR.has_point(tail):
				var color := sparks[i % 3] as Color
				draw_line(tail, tip, Color(color, opacity), 2.0 + opacity, true)
				draw_circle(tip, 2.0 * opacity, Color(color, opacity), true, -1, true)

func _draw_clear_marker(body: RigidBody2D, locked: bool) -> void:
	var tier := _tier(body)
	var radius: float = Food.RADII[tier] + 5.0
	var color := CLEAR_LIGHT if locked else Color("f9dd8a")
	if tier == Food.Tier.HALF_PIZZA:
		var outline := Food.half_pizza_outline(body.position, radius, body.rotation - PI, 32)
		outline.append(outline[0])
		draw_polyline(outline, CLEAR_INK, 6.0, true)
		draw_polyline(outline, color, 3.0, true)
	else:
		draw_arc(body.position, radius, 0, TAU, 48, CLEAR_INK, 6.0, true)
		draw_arc(body.position, radius, 0, TAU, 48, color, 3.0, true)
	if locked:
		var mark := body.position + Vector2(radius * 0.65, -radius * 0.72)
		draw_circle(mark, 8.5, CLEAR_INK, true, -1, true)
		draw_polyline(PackedVector2Array([mark + Vector2(-3, 0), mark + Vector2(-1, 2), mark + Vector2(4, -3)]), CLEAR_LIGHT, 2.0, true)

func _draw_easter_egg_banner() -> void:
	var age := game_time - easter_egg_found_at
	if age >= EASTER_EGG_BANNER_SECONDS:
		return
	var banner := Rect2(PIVOT.x - 147, BOX_TOP - 49, 294, 28)
	var opacity := clampf((EASTER_EGG_BANNER_SECONDS - age) / 0.45, 0.0, 1.0)
	draw_rect(banner, Color(EASTER_EGG_INK, opacity))
	draw_rect(banner, Color(Color("be8b6e"), opacity), false, 1.0)
	_center_label(PIVOT.x, banner.position.y + 21, EASTER_EGG_TITLE, 20, Color(SHEET, opacity), DISPLAY_FONT)

func _draw_result() -> void:
	if round_state == Round.GALAXY_WON:
		var panel := GALAXY_RESULT_PANEL
		draw_rect(Rect2(panel.position + Vector2(4, 5), panel.size), Color(Color("171b30"), 0.18))
		draw_rect(panel, Color(EASTER_EGG_INK, 0.72))
		draw_rect(panel, Color(Color("d0a181"), 0.62), false, 2.0)
		_draw_galaxy_message(panel)
		_button(GALAXY_REPLAY_BUTTON, "Congratulation", true, true, 17)
		return
	var won := round_state == Round.WON
	var panel := WIN_PANEL if won else Rect2(PIVOT.x - 153, 185, 306, 188)
	draw_rect(Rect2(panel.position + Vector2(5, 7), panel.size), Color(0.25, 0.12, 0.06, 0.18))
	draw_rect(panel, SHEET)
	draw_rect(panel, TOMATO, false, 2.0)
	if won:
		_center_label(PIVOT.x, panel.position.y + 70, "All levels clear!", 46, TOMATO, DISPLAY_FONT)
		_center_label(PIVOT.x, panel.position.y + 115, "The box still has a secret.", 24, INK, text_font)
		_button(CONTINUE_BUTTON, "Continue challenge", true, true, 21)
		_button(END_RUN_BUTTON, "End run", true, false, 21)
	else:
		_center_label(PIVOT.x, 241, "Box is full", 32, TOMATO, DISPLAY_FONT)
		_center_label(PIVOT.x, 279, "Food stayed above the fill line.", 17, INK, text_font)
		_button(REPLAY_BUTTON, "Try again", true, true)

func _draw_galaxy_message(panel: Rect2) -> void:
	var font_size := 42
	var preferred_width := DISPLAY_FONT.get_string_size(GALAXY_MESSAGE, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var available_width := panel.size.x - 48.0
	font_size = floori(font_size * minf(1.0, available_width / preferred_width))
	var half_width := DISPLAY_FONT.get_string_size(GALAXY_MESSAGE, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x * 0.5
	var center_x := panel.get_center().x
	var baseline := panel.position.y + 65.0
	var arch_height := 23.0
	for index in range(GALAXY_MESSAGE.length()):
		var character := GALAXY_MESSAGE.substr(index, 1)
		if character == " ":
			continue
		var width := DISPLAY_FONT.get_string_size(character, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var prefix := GALAXY_MESSAGE.substr(0, index + 1)
		var prefix_width := DISPLAY_FONT.get_string_size(prefix, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var x := prefix_width - width * 0.5 - half_width
		var along_arch := x / half_width
		var y := baseline + arch_height * along_arch * along_arch
		var rotation := atan(2.0 * arch_height * along_arch / half_width)
		draw_set_transform(Vector2(center_x + x, y), rotation)
		_label(Vector2(-width * 0.5, 0), character, font_size, Color(SHEET, 0.94), DISPLAY_FONT)
	draw_set_transform(Vector2.ZERO)

func _draw_restart_prompt() -> void:
	var panel := Rect2(PIVOT.x - 168, 253, 336, 184)
	draw_rect(get_viewport_rect(), Color(0.19, 0.12, 0.08, 0.42))
	draw_rect(Rect2(panel.position + Vector2(5, 7), panel.size), Color(0.25, 0.12, 0.06, 0.18))
	draw_rect(panel, SHEET)
	draw_rect(panel, TOMATO, false, 2.0)
	var title := "Restart from level 1?" if training == Training.NONE else "Restart training?"
	_center_label(PIVOT.x, 309, title, 30, TOMATO, DISPLAY_FONT)
	_center_label(PIVOT.x, 344, "Your current run will be lost.", 17, INK, text_font)
	_button(CANCEL_RESTART_BUTTON, "Esc   Cancel", true)
	_button(CONFIRM_RESTART_BUTTON, "Enter   Restart", true, true)

func _draw_level_marker(index: int, current: bool) -> void:
	var box := _level_tab(index)
	var reached := index <= level
	var fill := TOMATO if current else (Color("f2e3c7") if reached else Color("f6ecd8"))
	var border := fill if current else (Color("bc9a73") if reached else Color("decbac"))
	var ink := SHEET if current else (INK if reached else Color("90765e"))
	draw_rect(box, fill)
	draw_rect(box, border, false, 1.0)
	_center_label(box.get_center().x, box.get_center().y + 5, str(index + 1), 15, ink, bold_font)

func _button(box: Rect2, content: String, enabled: bool, primary: bool = false, font_size: int = 15) -> void:
	var hover := enabled and box.has_point(get_global_mouse_position())
	var fill := Color("f2e3c7") if enabled else Color("f6ecd8")
	var border := Color("bc9a73") if enabled else Color("decbac")
	var color := INK if enabled else Color("90765e")
	if primary or hover:
		fill = Color("923024") if hover else TOMATO
		border = fill
		color = SHEET
	draw_rect(box, fill)
	draw_rect(box, border, false, 1.0)
	_center_label(box.get_center().x, box.get_center().y + font_size / 3.0, content, font_size, color, bold_font)

func _label(point: Vector2, content: String, size: int, color: Color, font: Font = null) -> void:
	draw_string(text_font if font == null else font, point, content, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func _center_label(x: float, y: float, content: String, size: int, color: Color, font: Font) -> void:
	var width := font.get_string_size(content, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	_label(Vector2(x - width / 2.0, y), content, size, color, font)
