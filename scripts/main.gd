extends Control


const BG := Color("111111")
const CARD := Color("460B16")
const GOLD := Color("FFE36E")
const TEXT := Color("f5f1e8")
const MUTED := Color("D7BCC1")
const SHOP_API_URL := "https://thespotlounge.com/wp-json/wc/store/v1/products?per_page=100"
const EVENTS_URL := "https://thespotlounge.com/wp-json/wp/v2/event?per_page=100&_embed=1"
const MEMBERSHIP_API_URL := "https://thespotlounge.com/wp-json/wp/v2/search?search=Monthly&subtype=product&per_page=100"
const MEETINGS_API_URL := "https://thespotlounge.com/wp-json/wp/v2/pages?slug=meetings"
const ANDROID_VERSION_CODE := 9
const ANDROID_VERSION_NAME := "7.1.0"
const PHOENIX_UTC_OFFSET := -7 * 3600
const EVENT_REFRESH_SECONDS := 300.0
const MUSIC_PREFERENCE_VERSION := 2
const ANDROID_UPDATE_URL := "https://isaacweigner51-arch.github.io/the-spot-sober-lounge-app/docs/android-update.json"
const ANDROID_STORE_URL := "https://play.google.com/store/apps/details?id=com.thespot.soberlounge"
const IOS_VERSION_CODE := 7
const IOS_VERSION_NAME := "1.2"
const IOS_STORE_URL := "https://apps.apple.com/app/id6812567344"


var shop_request: HTTPRequest
var shop_products: Array = []
var shop_load_error := ""
var shop_active_category := "All"
var shop_product_page := 0
const SHOP_PAGE_SIZE := 8
var product_image_queue: Array[Dictionary] = []
var product_image_active: Dictionary = {}
var product_image_timer: Timer
var content: VBoxContainer
var title_label: Label
var nav: HBoxContainer
var nav_button_group := ButtonGroup.new()
var overscroll_offset := 0.0
var main_scroll: ScrollContainer
var events_request: HTTPRequest
var events_data: Array = []
var event_schedule_cache: Dictionary = {}
var event_metadata: Dictionary = {}
var event_detail_queue: Array = []
var event_detail_active: Dictionary = {}
var events_feed_pending: Array = []
var events_feed_page := 1
var events_refreshing := false
var events_last_refresh_ticks := -1
var events_last_error := ""
var events_visible_signature := ""
var meetings_last_updated := ""
var shell_safe_root: MarginContainer
var shell_bottom_fill: Panel
var shell_margin: MarginContainer
var membership_request: HTTPRequest
var meetings_request: HTTPRequest
var meetings_html: String = ""
var meetings_data: Array = []
var selected_meeting_day: String = "Sunday"
var bg: TextureRect
var background_music_player: AudioStreamPlayer
var background_music_enabled := true
var background_music_started := false
var touch_scroll_tracking := false
var touch_scroll_dragging := false
var touch_scroll_index := -1
var touch_scroll_start_y := 0.0
var touch_scroll_start_value := 0.0
var touch_scroll_velocity := 0.0
var touch_scroll_pressed_button: BaseButton
var touch_scroll_button_disabled_by_drag := false
var update_request: HTTPRequest
var update_check_is_manual := false


func _ready() -> void:
	shop_request = HTTPRequest.new()
	add_child(shop_request)
	shop_request.request_completed.connect(_on_shop_request_completed)

	events_request = HTTPRequest.new()
	events_request.timeout = 15.0
	add_child(events_request)
	events_request.request_completed.connect(_on_events_request_completed)

	membership_request = HTTPRequest.new()
	add_child(membership_request)
	membership_request.request_completed.connect(_on_membership_request_completed)

	meetings_request = HTTPRequest.new()
	add_child(meetings_request)
	meetings_request.request_completed.connect(_on_meetings_request_completed)

	update_request = HTTPRequest.new()
	update_request.timeout = 8.0
	add_child(update_request)
	update_request.request_completed.connect(_on_update_request_completed)

	_load_cached_live_data()
	_build_shell()
	_setup_background_music()
	show_home()
	_show_opening_screen()
	meetings_request.request(MEETINGS_API_URL)

	_load_event_metadata()
	_refresh_events(true)
	var refresh_timer := Timer.new()
	refresh_timer.wait_time = EVENT_REFRESH_SECONDS
	refresh_timer.timeout.connect(_refresh_events.bind(true))
	add_child(refresh_timer)
	refresh_timer.start()
	var expiry_timer := Timer.new()
	expiry_timer.wait_time = 30.0
	expiry_timer.timeout.connect(_check_event_expiry)
	add_child(expiry_timer)
	expiry_timer.start()

	if OS.get_name() == "Android" or OS.get_name() == "iOS":
		_check_for_app_update.call_deferred(false)

func _show_opening_screen() -> void:
	var splash := Control.new()
	splash.name = "OpeningSplash"
	splash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	splash.mouse_filter = Control.MOUSE_FILTER_STOP
	splash.z_index = 1000
	add_child(splash)

	var black_background := ColorRect.new()
	black_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	black_background.color = Color.BLACK
	black_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	splash.add_child(black_background)

	var photo := TextureRect.new()
	photo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	photo.texture = load("res://assets/spot_opening.png")
	photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	photo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	photo.modulate.a = 0.0
	splash.add_child(photo)

	# One restrained shade keeps the photo visible while improving contrast.
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.0, 0.0, 0.0, 0.26)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.modulate.a = 0.0
	splash.add_child(shade)

	# Logo and tagline occupy only the upper third.
	var logo_holder := VBoxContainer.new()
	logo_holder.set_anchors_preset(Control.PRESET_TOP_WIDE)
	logo_holder.anchor_top = 0.06
	logo_holder.anchor_bottom = 0.39
	logo_holder.offset_left = 18.0
	logo_holder.offset_right = -18.0
	logo_holder.alignment = BoxContainer.ALIGNMENT_CENTER
	logo_holder.add_theme_constant_override("separation", -2)
	logo_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo_holder.modulate.a = 0.0
	splash.add_child(logo_holder)

	var logo := TextureRect.new()
	logo.texture = load("res://assets/Spotlogo.png")
	logo.custom_minimum_size = Vector2(330.0, 210.0)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo_holder.add_child(logo)

	# Lighter tagline treatment: no large heavy box.
	var tagline_panel := PanelContainer.new()
	tagline_panel.custom_minimum_size = Vector2(306.0, 40.0)
	tagline_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	tagline_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var tagline_style := StyleBoxFlat.new()
	tagline_style.bg_color = Color(0.08, 0.01, 0.02, 0.62)
	tagline_style.border_color = Color(0.96, 0.77, 0.25, 0.78)
	tagline_style.border_width_bottom = 1
	tagline_style.set_corner_radius_all(9)
	tagline_style.content_margin_left = 10
	tagline_style.content_margin_right = 10
	tagline_style.content_margin_top = 6
	tagline_style.content_margin_bottom = 6
	tagline_panel.add_theme_stylebox_override("panel", tagline_style)
	logo_holder.add_child(tagline_panel)

	var tagline_label := Label.new()
	tagline_label.text = "SOBER LOUNGE  •  SOBER STATE OF MIND"
	tagline_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tagline_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tagline_label.add_theme_font_size_override("font_size", 14)
	tagline_label.add_theme_color_override("font_color", Color("#F5C542"))
	tagline_label.add_theme_color_override("font_outline_color", Color("#3A080E"))
	tagline_label.add_theme_constant_override("outline_size", 2)
	tagline_panel.add_child(tagline_label)

	# The entrance button now has its own space near the bottom.
	var button_holder := CenterContainer.new()
	button_holder.set_anchors_preset(Control.PRESET_TOP_WIDE)
	button_holder.anchor_top = 0.78
	button_holder.anchor_bottom = 0.90
	button_holder.offset_left = 20.0
	button_holder.offset_right = -20.0
	button_holder.modulate.a = 0.0
	splash.add_child(button_holder)

	var enter_button := Button.new()
	enter_button.text = "COME ON IN   ›"
	enter_button.custom_minimum_size = Vector2(270.0, 68.0)
	enter_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	enter_button.add_theme_font_size_override("font_size", 23)
	enter_button.add_theme_color_override(
		"font_color",
		Color("#FFF0B5")
	)
	enter_button.add_theme_color_override(
		"font_hover_color",
		Color.WHITE
	)
	enter_button.add_theme_color_override(
		"font_pressed_color",
		Color.WHITE
	)
	enter_button.add_theme_color_override(
		"font_outline_color",
		Color("#8B1010")
	)
	enter_button.add_theme_constant_override("outline_size", 3)

	var normal_style := StyleBoxFlat.new()
	normal_style.bg_color = Color("#26050B")
	normal_style.border_color = Color("#FFE36E")
	normal_style.set_border_width_all(3)
	normal_style.set_corner_radius_all(14)
	normal_style.shadow_color = Color(0.90, 0.02, 0.12, 0.72)
	normal_style.shadow_size = 14
	normal_style.shadow_offset = Vector2.ZERO
	enter_button.add_theme_stylebox_override(
		"normal",
		normal_style
	)

	var hover_style := normal_style.duplicate() as StyleBoxFlat
	hover_style.bg_color = Color("#7A0B1D")
	hover_style.border_color = Color("#FFF0B5")
	hover_style.shadow_color = Color(1.0, 0.05, 0.15, 0.90)
	hover_style.shadow_size = 18
	enter_button.add_theme_stylebox_override(
		"hover",
		hover_style
	)
	enter_button.add_theme_stylebox_override(
		"focus",
		hover_style
	)

	var pressed_style := normal_style.duplicate() as StyleBoxFlat
	pressed_style.bg_color = Color("#E30620")
	pressed_style.border_color = Color.WHITE
	pressed_style.shadow_size = 5
	enter_button.add_theme_stylebox_override(
		"pressed",
		pressed_style
	)

	button_holder.add_child(enter_button)
	await get_tree().process_frame

	photo.pivot_offset = photo.size / 2.0
	logo_holder.pivot_offset = logo_holder.size / 2.0
	button_holder.pivot_offset = button_holder.size / 2.0

	photo.scale = Vector2(1.08, 1.08)
	logo_holder.scale = Vector2(0.84, 0.84)
	button_holder.scale = Vector2(0.92, 0.92)
	logo_holder.modulate = Color(1.18, 0.88, 0.70, 0.0)

	var opening := create_tween()
	opening.set_parallel(true)
	opening.set_trans(Tween.TRANS_QUAD)
	opening.set_ease(Tween.EASE_OUT)
	opening.tween_property(photo, "modulate:a", 1.0, 0.9)
	opening.tween_property(shade, "modulate:a", 1.0, 0.9)
	opening.tween_property(photo, "scale", Vector2.ONE, 4.0)

	await get_tree().create_timer(0.40).timeout

	var logo_entrance := create_tween()
	logo_entrance.set_parallel(true)
	logo_entrance.set_trans(Tween.TRANS_BACK)
	logo_entrance.set_ease(Tween.EASE_OUT)
	logo_entrance.tween_property(
		logo_holder,
		"modulate",
		Color.WHITE,
		0.68
	)
	logo_entrance.tween_property(
		logo_holder,
		"scale",
		Vector2.ONE,
		0.68
	)
	logo_entrance.tween_property(
		logo_holder,
		"position:y",
		logo_holder.position.y,
		0.68
	).from(logo_holder.position.y + 24.0)

	await get_tree().create_timer(0.24).timeout

	var button_entrance := create_tween()
	button_entrance.set_parallel(true)
	button_entrance.set_trans(Tween.TRANS_BACK)
	button_entrance.set_ease(Tween.EASE_OUT)
	button_entrance.tween_property(
		button_holder,
		"modulate:a",
		1.0,
		0.55
	)
	button_entrance.tween_property(
		button_holder,
		"scale",
		Vector2.ONE,
		0.55
	)
	button_entrance.tween_property(
		button_holder,
		"position:y",
		button_holder.position.y,
		0.55
	).from(button_holder.position.y + 28.0)

	await button_entrance.finished

	var button_pulse := create_tween()
	button_pulse.set_loops()
	button_pulse.set_trans(Tween.TRANS_SINE)
	button_pulse.set_ease(Tween.EASE_IN_OUT)
	button_pulse.tween_property(
		normal_style,
		"shadow_size",
		19,
		0.85
	)
	button_pulse.tween_property(
		normal_style,
		"shadow_size",
		11,
		0.85
	)

	await enter_button.pressed
	_start_background_music()
	button_pulse.kill()
	enter_button.disabled = true
	Input.vibrate_handheld(60)
	var entrance_sound := AudioStreamPlayer.new()
	entrance_sound.stream = load(
		"res://assets/audio/come_on_in.mp3"
	)
	entrance_sound.volume_db = -8.0
	add_child(entrance_sound)
	entrance_sound.finished.connect(
		entrance_sound.queue_free
	)
	entrance_sound.play()
	var flash := ColorRect.new()
	flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash.color = GOLD
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.modulate.a = 0.0
	flash.z_index = 100
	splash.add_child(flash)

	enter_button.pivot_offset = enter_button.size / 2.0
	logo_holder.pivot_offset = logo_holder.size / 2.0
	button_holder.pivot_offset = button_holder.size / 2.0

	var press_tween := create_tween()
	press_tween.set_trans(Tween.TRANS_BACK)
	press_tween.set_ease(Tween.EASE_IN)
	press_tween.tween_property(enter_button, "scale", Vector2(0.88, 0.88), 0.10)
	press_tween.tween_property(enter_button, "scale", Vector2(1.08, 1.08), 0.16)
	await press_tween.finished

	enter_button.text = "WELCOME HOME"

		# Two lounge-style doors cover the splash, then open onto Home.
	var left_door := PanelContainer.new()
	left_door.anchor_left = 0.0
	left_door.anchor_top = 0.0
	left_door.anchor_right = 0.5
	left_door.anchor_bottom = 1.0
	left_door.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left_door.modulate.a = 0.0
	left_door.z_index = 200

	var left_door_style := StyleBoxFlat.new()
	left_door_style.bg_color = CARD
	left_door_style.border_color = Color("#A8783F")
	left_door_style.border_width_right = 3
	left_door_style.shadow_color = Color(0, 0, 0, 0.85)
	left_door_style.shadow_size = 12
	left_door_style.shadow_offset = Vector2(5, 0)
	left_door.add_theme_stylebox_override(
		"panel",
		left_door_style
	)
	splash.add_child(left_door)

	var right_door := PanelContainer.new()
	right_door.anchor_left = 0.5
	right_door.anchor_top = 0.0
	right_door.anchor_right = 1.0
	right_door.anchor_bottom = 1.0
	right_door.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right_door.modulate.a = 0.0
	right_door.z_index = 200

	var right_door_style := StyleBoxFlat.new()
	right_door_style.bg_color = CARD
	right_door_style.border_color = Color("#A8783F")
	right_door_style.border_width_left = 3
	right_door_style.shadow_color = Color(0, 0, 0, 0.85)
	right_door_style.shadow_size = 12
	right_door_style.shadow_offset = Vector2(-5, 0)
	right_door.add_theme_stylebox_override(
		"panel",
		right_door_style
	)
	splash.add_child(right_door)

	var welcome_overlay := Label.new()
	welcome_overlay.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)
	welcome_overlay.text = "WELCOME HOME"
	welcome_overlay.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)
	welcome_overlay.vertical_alignment = (
		VERTICAL_ALIGNMENT_CENTER
	)
	welcome_overlay.add_theme_font_size_override(
		"font_size",
		46
	)
	welcome_overlay.add_theme_color_override(
		"font_color",
		GOLD
	)
	welcome_overlay.add_theme_color_override(
		"font_outline_color",
		Color("#26050B")
	)
	welcome_overlay.add_theme_constant_override(
		"outline_size",
		2
	)
	welcome_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	welcome_overlay.modulate.a = 0.0
	welcome_overlay.z_index = 201

	if ResourceLoader.exists(
		"res://assets/fonts/Yellowtail/Yellowtail-Regular.ttf"
	):
		welcome_overlay.add_theme_font_override(
			"font",
			load(
				"res://assets/fonts/Yellowtail/Yellowtail-Regular.ttf"
			)
		)

	splash.add_child(welcome_overlay)

	await get_tree().process_frame

	# Brief branded pulse as the doors appear.
	var cover_tween := create_tween()
	cover_tween.set_parallel(true)
	cover_tween.set_trans(Tween.TRANS_QUAD)
	cover_tween.set_ease(Tween.EASE_OUT)
	cover_tween.tween_property(
		logo_holder,
		"scale",
		Vector2(1.08, 1.08),
		0.32
	)
	cover_tween.tween_property(
		photo,
		"modulate:a",
		0.0,
		0.32
	)
	cover_tween.tween_property(
		shade,
		"modulate:a",
		0.0,
		0.32
	)
	cover_tween.tween_property(
		logo_holder,
		"modulate:a",
		0.0,
		0.32
	)
	cover_tween.tween_property(
		button_holder,
		"modulate:a",
		0.0,
		0.32
	)
	cover_tween.tween_property(
		black_background,
		"modulate:a",
		0.0,
		0.32
	)
	cover_tween.tween_property(
		left_door,
		"modulate:a",
		1.0,
		0.18
	)
	cover_tween.tween_property(
		right_door,
		"modulate:a",
		1.0,
		0.32
	)
	cover_tween.tween_property(
		welcome_overlay,
		"modulate:a",
		1.0,
		0.40
	)

	await cover_tween.finished
	await get_tree().create_timer(0.22).timeout

	var screen_width := splash.size.x

	var door_tween := create_tween()
	door_tween.set_parallel(true)
	door_tween.set_trans(Tween.TRANS_CUBIC)
	door_tween.set_ease(Tween.EASE_IN_OUT)
	door_tween.tween_property(
		left_door,
		"position:x",
		left_door.position.x - screen_width * 0.55,
		1.15
	)
	door_tween.tween_property(
		right_door,
		"position:x",
		right_door.position.x + screen_width * 0.55,
		1.15
	)
	door_tween.tween_property(
		welcome_overlay,
		"modulate:a",
		0.0,
		0.65
	).set_delay(0.32)

	await door_tween.finished
	splash.queue_free()	
	
func _load_cached_live_data() -> void:
	if FileAccess.file_exists("user://meetings_cache.json"):
		var _file = FileAccess.open("user://meetings_cache.json", FileAccess.READ)
		var _data = JSON.parse_string(_file.get_as_text())
		if _data is Array:
			meetings_data = _data
		
	if FileAccess.file_exists("user://shop_cache.json"):
		var _file = FileAccess.open("user://shop_cache.json", FileAccess.READ)
		var _data = JSON.parse_string(_file.get_as_text())
		if _data is Array:
			shop_products = _data

	if FileAccess.file_exists("user://events_cache.json"):
		var _file = FileAccess.open("user://events_cache.json", FileAccess.READ)
		var _data = JSON.parse_string(_file.get_as_text())
		if _data is Array:
			events_data = _data
	
func _apply_safe_area(
	safe_root: MarginContainer,
	bottom_safe_fill: Panel
) -> void:
	if OS.get_name() != "iOS" and OS.get_name() != "Android":
		bottom_safe_fill.visible = false
		return

	var safe_rect: Rect2i = DisplayServer.get_display_safe_area()
	var screen_size: Vector2i = DisplayServer.screen_get_size()
	var viewport_size: Vector2 = get_viewport_rect().size

	if screen_size.x <= 0 or screen_size.y <= 0:
		return

	var scale_x: float = viewport_size.x / float(screen_size.x)
	var scale_y: float = viewport_size.y / float(screen_size.y)

	var left_margin: int = int(round(safe_rect.position.x * scale_x))
	var top_margin: int = int(round(safe_rect.position.y * scale_y))
	var right_pixels: int = (
		screen_size.x
		- safe_rect.position.x
		- safe_rect.size.x
	)
	var bottom_pixels: int = (
		screen_size.y
		- safe_rect.position.y
		- safe_rect.size.y
	)
	var right_margin: int = int(
		round(max(0, right_pixels) * scale_x)
	)
	var bottom_margin: int = int(
		round(max(0, bottom_pixels) * scale_y)
	)

	safe_root.add_theme_constant_override(
		"margin_left",
		left_margin
	)
	safe_root.add_theme_constant_override(
		"margin_top",
		top_margin
	)
	safe_root.add_theme_constant_override(
		"margin_right",
		right_margin
	)
	safe_root.add_theme_constant_override(
		"margin_bottom",
		bottom_margin
	)

	bottom_safe_fill.visible = (
		OS.get_name() == "iOS"
		and bottom_margin > 0
	)
	bottom_safe_fill.offset_top = -float(bottom_margin)
	
func _build_shell() -> void:
	var bg_image = load("res://assets/freedom.jpeg")

	bg = TextureRect.new()
	bg.texture = bg_image
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var background_tint := ColorRect.new()
	background_tint.color = Color(0.06, 0.005, 0.015, 0.76)
	background_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background_tint.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)
	add_child(background_tint)

	# Fill the iPhone bottom safe area with the navigation color.
	var bottom_safe_fill := Panel.new()
	bottom_safe_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_safe_fill.anchor_left = 0.0
	bottom_safe_fill.anchor_top = 1.0
	bottom_safe_fill.anchor_right = 1.0
	bottom_safe_fill.anchor_bottom = 1.0
	bottom_safe_fill.offset_left = 0.0
	bottom_safe_fill.offset_top = 0.0
	bottom_safe_fill.offset_right = 0.0
	bottom_safe_fill.offset_bottom = 0.0
	bottom_safe_fill.visible = false

	var bottom_fill_style := StyleBoxFlat.new()
	bottom_fill_style.bg_color = Color.from_rgba8(
		74, 22, 27, 255
	)
	bottom_fill_style.border_color = Color.from_rgba8(
		212, 175, 55, 255
	)
	bottom_fill_style.border_width_left = 2
	bottom_fill_style.border_width_right = 2
	bottom_fill_style.border_width_bottom = 2
	bottom_fill_style.corner_radius_bottom_left = 18
	bottom_fill_style.corner_radius_bottom_right = 18

	bottom_safe_fill.add_theme_stylebox_override(
		"panel",
		bottom_fill_style
	)
	add_child(bottom_safe_fill)

	var safe_root := MarginContainer.new()
	shell_safe_root = safe_root
	shell_bottom_fill = bottom_safe_fill
	safe_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(safe_root)

	var root := VBoxContainer.new()
	root.alignment = BoxContainer.ALIGNMENT_BEGIN
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 0)
	safe_root.add_child(root)

	get_viewport().size_changed.connect(
		func():
			_apply_safe_area(safe_root, bottom_safe_fill)
			_update_content_width()
	)

	call_deferred(
		"_apply_safe_area",
		safe_root,
		bottom_safe_fill
	)

	var header := VBoxContainer.new()
	header.custom_minimum_size.y = 0
	header.add_theme_constant_override("separation", 2)
	root.add_child(header)

	title_label = Label.new()
	title_label.add_theme_font_size_override("font_size", 28)
	title_label.add_theme_color_override("font_color", TEXT)
	title_label.add_theme_color_override(
		"font_outline_color",
		Color("#000000")
	)
	title_label.add_theme_constant_override("outline_size", 12)
	title_label.custom_minimum_size.y = 20
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(title_label)
	title_label.visible = false

	var scroll := ScrollContainer.new()
	main_scroll = scroll
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.scroll_deadzone = 12
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)

	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 10)
	shell_margin = MarginContainer.new()
	shell_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shell_margin.add_theme_constant_override("margin_top", 12)
	shell_margin.add_theme_constant_override("margin_bottom", 18)
	shell_margin.add_child(content)
	scroll.add_child(shell_margin)
	_update_content_width()

	nav = HBoxContainer.new()
	nav.custom_minimum_size.y = 64
	nav.alignment = BoxContainer.ALIGNMENT_CENTER
	nav.add_theme_constant_override("separation", 2)
	root.add_child(nav)

	_nav_button("Home", show_home)
	_nav_button("Meetings", show_meetings)
	_nav_button("Events", show_events)
	_nav_button("Shop", show_shop)
	_nav_button("More", show_more)
	get_tree().node_added.connect(_configure_scroll_node)
	_configure_scroll_branch(shell_margin)

func _nav_button(label: String, action: Callable) -> void:
	var button := Button.new()
	button.toggle_mode = true
	button.button_group = nav_button_group
	button.set_meta("page", label)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0, 64)
	button.tooltip_text = label
	var normal := _ui_style(Color("#31060D"), 10, 0)
	var active := _ui_style(Color("#741326"), 10, 1)
	active.border_color = Color("#A64A58")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", active)
	button.add_theme_stylebox_override("pressed", active)
	button.add_theme_stylebox_override("hover_pressed", active)
	button.add_theme_stylebox_override("focus", active)
	var stack := VBoxContainer.new()
	stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 2)
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(stack)
	var icon := NavIcon.new()
	icon.setup(label.to_lower())
	icon.custom_minimum_size = Vector2(26, 26)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	stack.add_child(icon)
	var caption := _ui_label(label, 11, MUTED)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(caption)
	button.pressed.connect(action)
	nav.add_child(button)

func _clear(page_title: String) -> void:
	_cancel_product_images()
	title_label.text = page_title
	title_label.visible = false
	for child in content.get_children():
		content.remove_child(child)
		child.queue_free()
	main_scroll.scroll_vertical = 0
	bg.modulate = Color.WHITE
	_sync_navigation(page_title)

func _add_page_header(page_title: String, subtitle_text: String, icon_name: String, _badge_text: String) -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _ui_style(Color("#5B0715"), 12, 1, 14))
	content.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	panel.add_child(row)
	if icon_name == "home":
		var logo := TextureRect.new()
		logo.texture = load("res://assets/Spotlogo.png")
		logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		logo.custom_minimum_size = Vector2(52, 52)
		row.add_child(logo)
	else:
		var icon := NavIcon.new()
		icon.setup(icon_name)
		icon.icon_color = GOLD
		icon.custom_minimum_size = Vector2(36, 36)
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(icon)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 4)
	row.add_child(box)
	box.add_child(_ui_label(page_title.capitalize(), 23, TEXT))
	box.add_child(_ui_label(subtitle_text, 13, MUTED))

func _animate_section(panel: Control) -> void:
	await get_tree().process_frame

	if not is_instance_valid(panel) or not panel.is_inside_tree():
		return

	panel.pivot_offset = panel.size / 2.0

	var tween := panel.create_tween()
	tween.set_parallel(true)
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(panel, "modulate:a", 1.0, 0.22)
	tween.tween_property(panel, "scale", Vector2.ONE, 0.22)

func _show_map_choice() -> void:
	var apple_maps_url := (
		"https://maps.apple.com/?daddr="
		+ "4220+W+Northern+Ave,+Suite+111,+Phoenix,+AZ"
	)

	var google_maps_url := (
		"https://www.google.com/maps/dir/?api=1&destination="
		+ "4220+W+Northern+Ave,+Suite+111,+Phoenix,+AZ"
	)

	# Android continues directly to Google Maps.
	if OS.has_feature("android"):
		OS.shell_open(google_maps_url)
		return

	var map_dialog := ConfirmationDialog.new()
	map_dialog.title = ""
	map_dialog.dialog_text = (
		"CHOOSE YOUR MAP\n"
		+ "How would you like to get directions to The Spot?"
	)
	map_dialog.ok_button_text = "APPLE MAPS"
	map_dialog.cancel_button_text = "CANCEL"
	map_dialog.exclusive = true
	map_dialog.borderless = true
	map_dialog.unresizable = true

	var google_button: Button = map_dialog.add_button(
		"GOOGLE MAPS",
		false,
		"google_maps"
	)

	add_child(map_dialog)

	var dialog_style := StyleBoxFlat.new()
	dialog_style.bg_color = Color("#35060E")
	dialog_style.border_color = Color("#FFE36E")
	dialog_style.set_border_width_all(3)
	dialog_style.set_corner_radius_all(18)
	dialog_style.shadow_color = Color(0, 0, 0, 0.80)
	dialog_style.shadow_size = 16
	dialog_style.shadow_offset = Vector2(0, 5)
	dialog_style.content_margin_left = 18
	dialog_style.content_margin_right = 18
	dialog_style.content_margin_top = 18
	dialog_style.content_margin_bottom = 16
	map_dialog.add_theme_stylebox_override(
		"panel",
		dialog_style
	)

	var map_message := map_dialog.get_label()
	map_message.autowrap_mode = (
		TextServer.AUTOWRAP_WORD_SMART
	)
	map_message.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)
	map_message.vertical_alignment = (
		VERTICAL_ALIGNMENT_CENTER
	)
	map_message.add_theme_font_size_override(
		"font_size",
		17
	)
	map_message.add_theme_color_override(
		"font_color",
		Color("#FFF0B5")
	)
	map_message.add_theme_color_override(
		"font_outline_color",
		Color("#5B0715")
	)
	map_message.add_theme_constant_override(
		"outline_size",
		3
	)

	var apple_button := map_dialog.get_ok_button()
	var cancel_button := map_dialog.get_cancel_button()

	var choice_normal := StyleBoxFlat.new()
	choice_normal.bg_color = Color("#E30620")
	choice_normal.border_color = Color("#FFE36E")
	choice_normal.set_border_width_all(2)
	choice_normal.set_corner_radius_all(10)
	choice_normal.content_margin_left = 10
	choice_normal.content_margin_right = 10
	choice_normal.content_margin_top = 10
	choice_normal.content_margin_bottom = 10

	var choice_hover := (
		choice_normal.duplicate() as StyleBoxFlat
	)
	choice_hover.bg_color = Color("#FF1733")
	choice_hover.border_color = Color("#FFF0B5")

	var choice_pressed := (
		choice_normal.duplicate() as StyleBoxFlat
	)
	choice_pressed.bg_color = Color("#8A0B1D")

	var map_choice_buttons: Array[Button] = [
		apple_button,
		google_button
	]

	for choice_button in map_choice_buttons:
		choice_button.add_theme_font_size_override(
			"font_size",
			13
		)
		choice_button.add_theme_color_override(
			"font_color",
			Color("#FFF0B5")
		)
		choice_button.add_theme_color_override(
			"font_hover_color",
			Color.WHITE
		)
		choice_button.add_theme_stylebox_override(
			"normal",
			choice_normal
		)
		choice_button.add_theme_stylebox_override(
			"hover",
			choice_hover
		)
		choice_button.add_theme_stylebox_override(
			"focus",
			choice_hover
		)
		choice_button.add_theme_stylebox_override(
			"pressed",
			choice_pressed
		)

	var cancel_style := (
		choice_normal.duplicate() as StyleBoxFlat
	)
	cancel_style.bg_color = Color("#210409")
	cancel_style.border_color = Color("#B5273D")

	cancel_button.add_theme_font_size_override(
		"font_size",
		13
	)
	cancel_button.add_theme_color_override(
		"font_color",
		Color("#E8D4CE")
	)
	cancel_button.add_theme_stylebox_override(
		"normal",
		cancel_style
	)
	cancel_button.add_theme_stylebox_override(
		"hover",
		choice_hover
	)
	cancel_button.add_theme_stylebox_override(
		"focus",
		choice_hover
	)

	map_dialog.confirmed.connect(
		func() -> void:
			OS.shell_open(apple_maps_url)
			map_dialog.queue_free()
	)

	map_dialog.custom_action.connect(
		func(action: StringName) -> void:
			if action == &"google_maps":
				OS.shell_open(google_maps_url)

			map_dialog.queue_free()
	)

	map_dialog.canceled.connect(
		map_dialog.queue_free
	)

	map_dialog.popup_centered(
		Vector2i(340, 280)
	)


func _section(text: String, body: String, button_text := "", url := "") -> void:
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.modulate.a = 0.0
	panel.scale = Vector2(0.98, 0.98)

	var style := StyleBoxFlat.new()
	style.bg_color = Color("#641A24")
	style.border_color = Color("#D4AF37")
	style.set_border_width_all(1)
	style.border_width_left = 4
	style.corner_radius_top_left = 14
	style.corner_radius_top_right = 14
	style.corner_radius_bottom_left = 14
	style.corner_radius_bottom_right = 14
	style.shadow_color = Color(0, 0, 0, 0.5)
	style.shadow_size = 10
	style.shadow_offset = Vector2(0, 3)
	style.content_margin_left = 20
	style.content_margin_right = 18
	style.content_margin_top = 18
	style.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", style)
	content.add_child(panel)
	_animate_section(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)

	var h := Label.new()
	h.text = text
	h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.custom_minimum_size.x = 0
	h.add_theme_font_size_override("font_size", 21)
	h.add_theme_color_override("font_color", Color("#FFE06A"))
	h.add_theme_color_override("font_outline_color", Color("#3A080E"))
	h.add_theme_constant_override("outline_size", 4)
	box.add_child(h)

	var accent_line := ColorRect.new()
	accent_line.color = Color("#D4AF37")
	accent_line.custom_minimum_size = Vector2(0, 2)
	accent_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(accent_line)

	var p := Label.new()
	p.text = body
	p.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.custom_minimum_size.x = 0
	p.add_theme_font_size_override("font_size", 16)
	p.add_theme_color_override("font_color", Color("#F5E9E1"))
	p.add_theme_constant_override("line_spacing", 4)
	box.add_child(p)

	if button_text != "":
		var b := Button.new()
		b.text = button_text
		b.custom_minimum_size = Vector2(0, 52)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 16)
		b.add_theme_color_override("font_color", Color("#FFE06A"))
		b.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
		b.add_theme_color_override("font_pressed_color", Color("#FFFFFF"))
		b.add_theme_color_override("font_outline_color", Color("#3A080E"))
		b.add_theme_constant_override("outline_size", 3)
		box.add_child(b)

		var button_style := StyleBoxFlat.new()
		button_style.bg_color = Color("#A9152D")
		button_style.border_color = Color("#D4AF37")
		button_style.set_border_width_all(2)
		button_style.corner_radius_top_left = 10
		button_style.corner_radius_top_right = 10
		button_style.corner_radius_bottom_left = 10
		button_style.corner_radius_bottom_right = 10
		button_style.shadow_color = Color(0, 0, 0, 0.4)
		button_style.shadow_size = 5
		button_style.shadow_offset = Vector2(0, 2)

		var button_hover_style := button_style.duplicate() as StyleBoxFlat
		button_hover_style.bg_color = Color("#D21F3B")
		button_hover_style.border_color = Color("#FFF09A")

		var button_pressed_style := button_style.duplicate() as StyleBoxFlat
		button_pressed_style.bg_color = Color("#741522")
		button_pressed_style.shadow_size = 2

		b.add_theme_stylebox_override("normal", button_style)
		b.add_theme_stylebox_override("hover", button_hover_style)
		b.add_theme_stylebox_override("pressed", button_pressed_style)
		b.add_theme_stylebox_override("focus", button_hover_style)

		if url == "app://shop":
			b.pressed.connect(show_shop)
		elif url == "app://vip":
			b.pressed.connect(show_vip)
		elif url != "":
			b.pressed.connect(func(): OS.shell_open(url))

func show_home() -> void:
	_clear("Welcome Home")
	title_label.visible = false
	_add_page_header(
		"Welcome Home",
		"Welcome back to your community.",
		"home",
		""
	)

	var hero := PanelContainer.new()
	hero.clip_contents = true
	hero.custom_minimum_size.y = 230
	hero.add_theme_stylebox_override("panel", _ui_style(Color("#21050B"), 12, 1, 8))
	content.add_child(hero)
	var photo := TextureRect.new()
	photo.texture = load("res://assets/spot_opening.png")
	photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero.add_child(photo)
	var shade := ColorRect.new()
	shade.color = Color(0.04, 0.01, 0.02, 0.18)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero.add_child(shade)
	var overlay := Control.new()
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero.add_child(overlay)
	var logo := TextureRect.new()
	logo.texture = load("res://assets/Spotlogo.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(logo)
	logo.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	logo.offset_left = -108
	logo.offset_right = -12
	logo.offset_top = 12
	logo.offset_bottom = 108

	_section(
		"MORE THAN A MEETING",
		"A place to connect, laugh, grow, and experience life in recovery.\n\nMeetings • Fellowship • Events • Games • Community"
	)

	var more_feature := content.get_child(
		content.get_child_count() - 1
	) as PanelContainer

	var more_feature_style := StyleBoxFlat.new()
	more_feature_style.bg_color = CARD
	more_feature_style.border_color = Color("#8D3A4C")
	more_feature_style.set_border_width_all(1)
	more_feature_style.border_width_left = 1
	more_feature_style.set_corner_radius_all(12)
	more_feature_style.shadow_color = Color(0, 0, 0, 0.75)
	more_feature_style.shadow_size = 2
	more_feature_style.shadow_offset = Vector2(0, 1)
	more_feature_style.content_margin_left = 14
	more_feature_style.content_margin_right = 14
	more_feature_style.content_margin_top = 12
	more_feature_style.content_margin_bottom = 14
	more_feature.add_theme_stylebox_override(
		"panel",
		more_feature_style
	)

	var more_feature_box := more_feature.get_child(0) as VBoxContainer
	var more_feature_title := more_feature_box.get_child(0) as Label
	var more_feature_line := more_feature_box.get_child(1) as ColorRect
	var more_feature_body := more_feature_box.get_child(2) as Label

	var feature_eyebrow := Label.new()
	feature_eyebrow.text = "THE SPOT DIFFERENCE"
	feature_eyebrow.add_theme_font_size_override("font_size", 11)
	feature_eyebrow.add_theme_color_override(
		"font_color",
		MUTED
	)
	more_feature_box.add_child(feature_eyebrow)
	more_feature_box.move_child(feature_eyebrow, 0)

	more_feature_box.add_theme_constant_override("separation", 7)
	more_feature_title.text = "More Than a Meeting"
	more_feature_body.text = more_feature_body.text.replace("\n\n", "\n")
	more_feature_title.add_theme_font_size_override("font_size", 22)
	more_feature_title.add_theme_color_override(
		"font_color",
		Color("#FFF0B5")
	)
	more_feature_title.add_theme_constant_override("outline_size", 0)

	more_feature_line.color = Color("#67303D")
	more_feature_line.custom_minimum_size.y = 1

	more_feature_body.add_theme_font_size_override("font_size", 16)
	more_feature_body.add_theme_color_override(
		"font_color",
		Color("#FFF7F0")
	)
	more_feature_body.add_theme_constant_override("line_spacing", 2)

	var date := _phoenix_date()
	var days := ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
	var today: String = days[int(date["weekday"])]
	_build_today_at_spot_card(today)
	var visit := _ui_text_card("Visit The Spot", "4220 W Northern Ave\nSuite 111 · Phoenix, Arizona")
	_add_visit_photo(visit)
	visit.add_child(_ui_action("Get Directions   ›", _show_map_choice))
	# Keep the existing daily recovery thought, after the location card.
	var recovery_thoughts: Array[String] = [
		"Just for today, focus on the next right thing.",
		"Recovery grows stronger every time you choose connection over isolation.",
		"You don't have to have everything figured out today. Just keep moving forward, stay connected, and don't pick up.",
		"Progress doesn't have to be perfect to be real.",
		"Your worst day sober is still a day you gave yourself another chance.",
		"Stay close to the people who remind you why you started.",
		"One honest conversation can change the direction of your whole day.",
		"Recovery isn't about becoming someone else. It's about becoming who you were meant to be.",
		"Keep showing up. Some days that is the victory.",
		"You never have to do recovery alone.",
		"Protect your peace, but don't isolate yourself from your people.",
		"The life you're building is worth protecting today.",
		"Small choices made consistently become a completely different life.",
		"Ask for help before you convince yourself you don't need it."
	]

	var thought_key: int = (
		int(date.get("year", 0)) * 372
		+ int(date.get("month", 0)) * 31
		+ int(date.get("day", 0))
	)

	var thought_index: int = posmod(
		thought_key,
		recovery_thoughts.size()
	)

	_ui_text_card("Recovery Thought", recovery_thoughts[thought_index])

func _build_today_at_spot_card(today: String) -> void:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _ui_style(Color("#21050B"), 12, 1, 12))
	content.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	box.add_child(_ui_label("Today at The Spot", 20, TEXT))
	if meetings_data.is_empty():
		box.add_child(_ui_label("Loading today's meetings...", 14, MUTED))
		return
	var found := 0
	for meeting in meetings_data:
		if meeting is Dictionary and str(meeting.get("day", "")) == today:
			box.add_child(_ui_meeting_row(meeting, true))
			found += 1
	if found == 0:
		box.add_child(_ui_label("No meetings scheduled today.", 14, MUTED))

func _animate_home_logo(logo: TextureRect) -> void:
	if not is_instance_valid(logo):
		return

	logo.pivot_offset = logo.size / 2.0
	logo.modulate.a = 0.0
	logo.scale = Vector2(0.94, 0.94)

	var tween := logo.create_tween()
	tween.set_parallel(true)
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(logo, "modulate:a", 1.0, 0.45)
	tween.tween_property(logo, "scale", Vector2.ONE, 0.45)


func _set_home_meeting_row_hovered(
	row: PanelContainer,
	hovered: bool
) -> void:
	if not is_instance_valid(row):
		return

	row.pivot_offset = row.size / 2.0

	var target_color := Color("#FFF3E6") if hovered else Color.WHITE
	var target_scale := Vector2(1.01, 1.01) if hovered else Vector2.ONE
	var tween := row.create_tween()
	tween.set_parallel(true)
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(row, "modulate", target_color, 0.12)
	tween.tween_property(row, "scale", target_scale, 0.12)


func _on_home_meeting_row_input(
	event: InputEvent,
	row: PanelContainer
) -> void:
	if not is_instance_valid(row):
		return

	var pressed := false
	var released := false

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			pressed = event.pressed
			released = not event.pressed
	elif event is InputEventScreenTouch:
		pressed = event.pressed
		released = not event.pressed

	if not pressed and not released:
		return

	row.pivot_offset = row.size / 2.0

	var tween := row.create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)

	if pressed:
		tween.tween_property(row, "scale", Vector2(0.985, 0.985), 0.08)
	else:
		tween.tween_property(row, "scale", Vector2.ONE, 0.12)


func _open_today_meetings(day_name: String) -> void:
	selected_meeting_day = day_name

	if nav.get_child_count() > 1:
		var meetings_button := nav.get_child(1) as Button

		if meetings_button != null:
			meetings_button.button_pressed = true
			meetings_button.pressed.emit()
			return

	show_meetings()

func show_meetings() -> void:
	_clear("Meetings")
	_add_page_header("Meetings", "Find your people. Keep showing up.", "meetings", "")
	var days := ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
	var picker := OptionButton.new()
	picker.custom_minimum_size = Vector2(0, 56)
	picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	picker.alignment = HORIZONTAL_ALIGNMENT_CENTER
	picker.add_theme_font_size_override("font_size", 18)
	picker.add_theme_color_override("font_color", TEXT)

	var dropdown_style := StyleBoxFlat.new()
	dropdown_style.bg_color = CARD
	dropdown_style.border_color = Color("#8D3A4C")
	dropdown_style.set_border_width_all(1)
	dropdown_style.set_corner_radius_all(12)
	dropdown_style.shadow_color = Color(0, 0, 0, 0.50)
	dropdown_style.shadow_size = 2
	dropdown_style.shadow_offset = Vector2(0, 2)
	picker.add_theme_stylebox_override("normal", dropdown_style)

	var dropdown_hover := dropdown_style.duplicate() as StyleBoxFlat
	dropdown_hover.bg_color = Color("#5B1423")
	picker.add_theme_stylebox_override("hover", dropdown_hover)
	picker.add_theme_stylebox_override("pressed", dropdown_hover)

	for day_name in days:
		picker.add_item(day_name)
			# Style the dropdown's opened menu.
	var day_popup := picker.get_popup()

	var popup_panel_style := StyleBoxFlat.new()
	popup_panel_style.bg_color = CARD
	popup_panel_style.border_color = Color("#8D3A4C")
	popup_panel_style.set_border_width_all(1)
	popup_panel_style.set_corner_radius_all(10)
	popup_panel_style.content_margin_left = 8
	popup_panel_style.content_margin_right = 8
	popup_panel_style.content_margin_top = 8
	popup_panel_style.content_margin_bottom = 8
	day_popup.add_theme_stylebox_override(
		"panel",
		popup_panel_style
	)

	var popup_hover_style := StyleBoxFlat.new()
	popup_hover_style.bg_color = Color("#5B1423")
	popup_hover_style.set_corner_radius_all(8)
	day_popup.add_theme_stylebox_override(
		"hover",
		popup_hover_style
	)

	day_popup.add_theme_font_size_override("font_size", 18)
	day_popup.add_theme_color_override(
		"font_color",
		TEXT
	)
	day_popup.add_theme_color_override(
		"font_hover_color",
		Color.WHITE
	)
	day_popup.add_theme_color_override(
		"font_separator_color",
		Color("#8D3A4C")
	)
	day_popup.add_theme_constant_override("v_separation", 10)

	picker.select(maxi(0, days.find(selected_meeting_day)))
	picker.item_selected.connect(func(index: int): _select_meeting_day(days[index]))
	content.add_child(picker)
	if meetings_data.is_empty():
		if meetings_request.get_http_client_status() == HTTPClient.STATUS_DISCONNECTED:
			meetings_request.request(MEETINGS_API_URL)
		content.add_child(_ui_label("Loading meetings...", 15, MUTED))
		return
	var found := 0
	for meeting in meetings_data:
		if meeting is Dictionary and str(meeting.get("day", "")) == selected_meeting_day:
			content.add_child(_ui_meeting_row(meeting, false))
			found += 1
	if found == 0:
		content.add_child(_ui_label("No meetings scheduled for " + selected_meeting_day + ".", 15, MUTED))
	if not meetings_last_updated.is_empty():
		content.add_child(_ui_label("Schedule refreshed " + meetings_last_updated, 12, MUTED))

func show_vip() -> void:
	_clear("VIP MEMBERSHIP")
	title_label.visible = false

	_add_page_header(
		"VIP MEMBERSHIP",
		"Support the community and enjoy more of The Spot.",
		"shop",
		"VIP"
	)

	# Main VIP feature card.
	var vip_panel := PanelContainer.new()
	vip_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var vip_style := StyleBoxFlat.new()
	vip_style.bg_color = Color("#650818")
	vip_style.border_color = Color("#FFE36E")
	vip_style.set_border_width_all(2)
	vip_style.border_width_left = 6
	vip_style.set_corner_radius_all(16)
	vip_style.shadow_color = Color(0, 0, 0, 0.70)
	vip_style.shadow_size = 10
	vip_style.shadow_offset = Vector2(0, 4)
	vip_style.content_margin_left = 18
	vip_style.content_margin_right = 18
	vip_style.content_margin_top = 18
	vip_style.content_margin_bottom = 18
	vip_panel.add_theme_stylebox_override("panel", vip_style)
	content.add_child(vip_panel)

	var vip_stack := VBoxContainer.new()
	vip_stack.add_theme_constant_override("separation", 10)
	vip_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vip_panel.add_child(vip_stack)

	var vip_mark := Label.new()
	vip_mark.text = "★  THE SPOT VIP  ★"
	vip_mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vip_mark.add_theme_font_size_override("font_size", 16)
	vip_mark.add_theme_color_override("font_color", Color("#FFE36E"))
	vip_mark.add_theme_color_override(
		"font_outline_color",
		Color("#3A080E")
	)
	vip_mark.add_theme_constant_override("outline_size", 3)
	vip_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vip_stack.add_child(vip_mark)

	var vip_title := Label.new()
	vip_title.text = "MORE THAN A MEMBERSHIP"
	vip_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vip_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vip_title.add_theme_font_size_override("font_size", 25)
	vip_title.add_theme_color_override("font_color", Color("#FFF0B5"))
	vip_title.add_theme_color_override(
		"font_outline_color",
		Color("#3A080E")
	)
	vip_title.add_theme_constant_override("outline_size", 3)
	vip_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vip_stack.add_child(vip_title)

	var vip_description := Label.new()
	vip_description.text = "Become part of the community that keeps The Spot growing. VIP membership gives you special perks while supporting a welcoming place for connection, fellowship, and recovery."
	vip_description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vip_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vip_description.add_theme_font_size_override("font_size", 15)
	vip_description.add_theme_color_override(
		"font_color",
		Color("#F5E9E1")
	)
	vip_description.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vip_stack.add_child(vip_description)

	# Benefits card.
	var benefits_panel := PanelContainer.new()
	benefits_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	benefits_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var benefits_style := StyleBoxFlat.new()
	benefits_style.bg_color = Color("#21050A")
	benefits_style.border_color = Color("#B5273D")
	benefits_style.set_border_width_all(2)
	benefits_style.set_corner_radius_all(16)
	benefits_style.shadow_color = Color(0, 0, 0, 0.65)
	benefits_style.shadow_size = 8
	benefits_style.shadow_offset = Vector2(0, 3)
	benefits_style.content_margin_left = 16
	benefits_style.content_margin_right = 16
	benefits_style.content_margin_top = 16
	benefits_style.content_margin_bottom = 16
	benefits_panel.add_theme_stylebox_override(
		"panel",
		benefits_style
	)
	content.add_child(benefits_panel)

	var benefits_stack := VBoxContainer.new()
	benefits_stack.add_theme_constant_override("separation", 12)
	benefits_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	benefits_panel.add_child(benefits_stack)

	var benefits_heading := Label.new()
	benefits_heading.text = "VIP BENEFITS"
	benefits_heading.add_theme_font_size_override("font_size", 21)
	benefits_heading.add_theme_color_override(
		"font_color",
		Color("#FFE36E")
	)
	benefits_heading.mouse_filter = Control.MOUSE_FILTER_IGNORE
	benefits_stack.add_child(benefits_heading)

	var divider := HSeparator.new()
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	divider.add_theme_color_override(
		"separator",
		Color("#FFE36E")
	)
	benefits_stack.add_child(divider)

	var benefits := [
		[
			"★",
			"EVENT ACCESS",
			"Enjoy free admission to eligible events at The Spot."
		],
		[
			"◆",
			"MEMBER PERKS",
			"Receive special benefits created for VIP members."
		],
		[
			"♥",
			"SUPPORT THE COMMUNITY",
			"Help The Spot remain a home for fellowship and recovery."
		],
		[
			"✓",
			"FLEXIBLE OPTIONS",
			"Choose the monthly or annual membership that fits you."
		]
	]

	for benefit in benefits:
		var benefit_row := HBoxContainer.new()
		benefit_row.add_theme_constant_override("separation", 12)
		benefit_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		benefits_stack.add_child(benefit_row)

		var benefit_badge := PanelContainer.new()
		benefit_badge.custom_minimum_size = Vector2(46, 46)
		benefit_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var badge_style := StyleBoxFlat.new()
		badge_style.bg_color = Color("#A9152D")
		badge_style.border_color = Color("#FFE36E")
		badge_style.set_border_width_all(2)
		badge_style.set_corner_radius_all(23)
		benefit_badge.add_theme_stylebox_override(
			"panel",
			badge_style
		)
		benefit_row.add_child(benefit_badge)

		var benefit_icon := Label.new()
		benefit_icon.text = str(benefit[0])
		benefit_icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		benefit_icon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		benefit_icon.add_theme_font_size_override("font_size", 20)
		benefit_icon.add_theme_color_override(
			"font_color",
			Color("#FFE36E")
		)
		benefit_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		benefit_badge.add_child(benefit_icon)

		var benefit_text := VBoxContainer.new()
		benefit_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		benefit_text.add_theme_constant_override("separation", 2)
		benefit_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
		benefit_row.add_child(benefit_text)

		var benefit_title := Label.new()
		benefit_title.text = str(benefit[1])
		benefit_title.add_theme_font_size_override("font_size", 16)
		benefit_title.add_theme_color_override(
			"font_color",
			Color("#FFF0B5")
		)
		benefit_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		benefit_text.add_child(benefit_title)

		var benefit_description := Label.new()
		benefit_description.text = str(benefit[2])
		benefit_description.autowrap_mode = (
			TextServer.AUTOWRAP_WORD_SMART
		)
		benefit_description.add_theme_font_size_override(
			"font_size",
			13
		)
		benefit_description.add_theme_color_override(
			"font_color",
			Color("#E8D4CE")
		)
		benefit_description.mouse_filter = (
			Control.MOUSE_FILTER_IGNORE
		)
		benefit_text.add_child(benefit_description)

	# Membership call-to-action.
	var membership_button := Button.new()
	membership_button.text = "VIEW MEMBERSHIP OPTIONS   ›"
	membership_button.custom_minimum_size.y = 64
	membership_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	membership_button.mouse_default_cursor_shape = (
		Control.CURSOR_POINTING_HAND
	)
	membership_button.add_theme_font_size_override("font_size", 17)
	membership_button.add_theme_color_override(
		"font_color",
		Color("#FFF0B5")
	)
	membership_button.add_theme_color_override(
		"font_hover_color",
		Color.WHITE
	)
	membership_button.add_theme_color_override(
		"font_pressed_color",
		Color.WHITE
	)

	var membership_normal := StyleBoxFlat.new()
	membership_normal.bg_color = Color("#E30620")
	membership_normal.border_color = Color("#FFE36E")
	membership_normal.set_border_width_all(2)
	membership_normal.set_corner_radius_all(14)
	membership_normal.shadow_color = Color(0.90, 0.02, 0.12, 0.60)
	membership_normal.shadow_size = 9
	membership_normal.shadow_offset = Vector2(0, 3)
	membership_button.add_theme_stylebox_override(
		"normal",
		membership_normal
	)

	var membership_hover := (
		membership_normal.duplicate() as StyleBoxFlat
	)
	membership_hover.bg_color = Color("#FF1630")
	membership_hover.border_color = Color("#FFF0B5")
	membership_hover.shadow_size = 13
	membership_button.add_theme_stylebox_override(
		"hover",
		membership_hover
	)
	membership_button.add_theme_stylebox_override(
		"focus",
		membership_hover
	)

	var membership_pressed := (
		membership_normal.duplicate() as StyleBoxFlat
	)
	membership_pressed.bg_color = Color("#8A0B1D")
	membership_pressed.shadow_size = 3
	membership_button.add_theme_stylebox_override(
		"pressed",
		membership_pressed
	)

	membership_button.pressed.connect(
		_open_more_link.bind("https://thespotlounge.com/shop/")
	)
	content.add_child(membership_button)

	var bottom_space := Control.new()
	bottom_space.custom_minimum_size.y = 90
	bottom_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(bottom_space)




func show_more() -> void:
	_clear("More")
	_add_page_header("More", "Explore The Spot.", "more", "")
	var community := _more_group("COMMUNITY")
	community.add_child(_more_action_button("★", "About the Founders", "Meet the people behind The Spot.", show_founders))
	community.add_child(_more_action_button("V", "VIP Membership", "Member perks, event access, and more.", show_vip))
	community.add_child(_more_action_button("▶", "On the Spot Podcast", "Conversations from the community.", _open_more_link.bind("https://www.youtube.com/@thespotsoberlounge1079")))
	var visit := _more_group("VISIT & CONTACT")
	visit.add_child(_more_action_button("⌖", "Contact & Location", "Get in touch and find us.", _show_contact_location))
	visit.add_child(_more_action_button("⌂", "Visit Our Website", "Explore the complete Spot website.", _open_more_link.bind("https://thespotlounge.com/")))
	var settings := _more_group("APP SETTINGS")
	_add_background_music_control()
	var music_control := content.get_child(content.get_child_count() - 1)
	music_control.reparent(settings)
	settings.add_child(_more_action_button("i", "Privacy Policy", "", _open_more_link.bind("https://isaacweigner51-arch.github.io/the-spot-sober-lounge-app/docs/index.html")))
	settings.add_child(_more_action_button("↻", "Check for Updates", "", _check_for_app_update.bind(true)))
	var version := ANDROID_VERSION_NAME if OS.get_name() != "iOS" else IOS_VERSION_NAME
	content.add_child(_ui_label("The Spot Sober Lounge · " + version, 12, MUTED))

func _more_group(group_title: String) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _ui_style(Color("#24070D"), 12, 1, 10))
	content.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(_ui_label(group_title, 14, GOLD))
	var divider := ColorRect.new()
	divider.custom_minimum_size.y = 1
	divider.color = Color("#67303D")
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(divider)
	return box

func _more_action_button(icon_text: String, button_title: String, description: String, action: Callable, _featured: bool = false) -> Button:
	var button := Button.new()
	button.text = ""
	button.custom_minimum_size.y = 74 if not description.is_empty() else 52
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.mouse_force_pass_scroll_events = true
	button.tooltip_text = button_title
	button.add_theme_stylebox_override("normal", _ui_style(CARD, 11, 1))
	button.add_theme_stylebox_override("hover", _ui_style(Color("#741326"), 11, 1))
	button.add_theme_stylebox_override("pressed", _ui_style(Color("#5B0715"), 11, 1))
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 14
	row.offset_right = -14
	row.offset_top = 8
	row.offset_bottom = -8
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 12)
	button.add_child(row)
	var icon := _ui_label("" if icon_text == "▶" else icon_text, 24, GOLD)
	if icon_text == "▶":
		# Draw the podcast play icon without relying on a font glyph.
		icon.draw.connect(func():
			var center := icon.size * 0.5
			icon.draw_colored_polygon(PackedVector2Array([
				center + Vector2(-7, -10),
				center + Vector2(10, 0),
				center + Vector2(-7, 10)
			]), GOLD)
		)
		icon.resized.connect(icon.queue_redraw)
	icon.custom_minimum_size.x = 28
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon.autowrap_mode = TextServer.AUTOWRAP_OFF
	icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(icon)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(box)
	box.add_child(_ui_label(button_title, 16, TEXT))
	if not description.is_empty():
		box.add_child(_ui_label(description, 12, MUTED))
	var arrow := _ui_label("›", 24, GOLD)
	arrow.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	arrow.custom_minimum_size.x = 16
	arrow.autowrap_mode = TextServer.AUTOWRAP_OFF
	arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(arrow)
	row.minimum_size_changed.connect(func():
		button.custom_minimum_size.y = maxf(74 if not description.is_empty() else 52, row.get_combined_minimum_size().y + 16)
	)
	button.pressed.connect(action)
	return button

func _animate_more_button(
	button: Button,
	pressed: bool
) -> void:
	if not is_instance_valid(button):
		return

	button.pivot_offset = button.size / 2.0

	var target_scale := (
		Vector2(0.985, 0.985)
		if pressed
		else Vector2.ONE
	)

	var tween := button.create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(
		button,
		"scale",
		target_scale,
		0.09 if pressed else 0.13
	)


func _open_more_link(url: String) -> void:
	OS.shell_open(url)

func show_founders() -> void:
	_clear("ABOUT THE FOUNDERS")
	title_label.visible = false
	main_scroll.scroll_vertical = 0
	_add_page_header("About the Founders", "The people and purpose behind The Spot.", "meetings", "")

	# One portrait and identity card gives the founders a clear focal point.
	var identity := _founders_story_panel(true)
	var portrait := TextureRect.new()
	portrait.texture = load("res://assets/thespotfounderscorrected.png")
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	portrait.custom_minimum_size.y = 300
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait.resized.connect(_fit_event_poster.bind(portrait))
	identity.add_child(portrait)
	_fit_event_poster.call_deferred(portrait)

	var badge := _ui_label("FOUNDERS OF THE SPOT", 11, GOLD)
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	identity.add_child(badge)
	var names := _ui_label("Bryan Moore & Stefan Tyler", 25, TEXT)
	names.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	identity.add_child(names)
	var purpose := _ui_label("Built around fellowship, connection, and the belief that recovery can feel like life again.", 14, MUTED)
	purpose.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	purpose.add_theme_constant_override("line_spacing", 3)
	identity.add_child(purpose)

	var story := _founders_story_panel()
	story.add_child(_ui_label("OUR PURPOSE", 11, GOLD))
	story.add_child(_ui_label("Why The Spot Exists", 22, TEXT))
	var divider := ColorRect.new()
	divider.color = Color("#67303D")
	divider.custom_minimum_size.y = 1
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	story.add_child(divider)
	var story_text := _ui_label("Recovery should be about more than simply staying sober. The Spot was created to give people a place to belong—somewhere to attend meetings, work steps, build friendships, laugh, have fun, and experience life in recovery together.", 15, TEXT)
	story_text.add_theme_constant_override("line_spacing", 4)
	story.add_child(story_text)

	var belonging := _founders_story_panel()
	belonging.add_child(_ui_label("OUR COMMUNITY", 11, GOLD))
	belonging.add_child(_ui_label("A Place to Belong", 22, TEXT))
	var welcome := _ui_label("Whether someone has one day sober or many years, the goal is the same: walk in, feel welcome, and know you have a place here.", 15, TEXT)
	welcome.add_theme_constant_override("line_spacing", 4)
	belonging.add_child(welcome)

	var closing := _founders_story_panel(true)
	var statement := _ui_label("Walk in. Feel welcome.\nKnow you have a place here.", 20, TEXT)
	statement.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	statement.add_theme_constant_override("line_spacing", 3)
	closing.add_child(statement)
	content.add_child(_ui_action("Back to More   ›", show_more))
	var bottom_space := Control.new()
	bottom_space.custom_minimum_size.y = 22
	bottom_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(bottom_space)


func _founders_story_panel(accent: bool = false) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := _ui_style(CARD, 16, 1, 16)
	if accent:
		style.border_color = Color("#A8783F")
	style.shadow_color = Color(0, 0, 0, 0.3)
	style.shadow_size = 3
	style.shadow_offset = Vector2(0, 3)
	panel.add_theme_stylebox_override("panel", style)
	content.add_child(panel)
	var stack := VBoxContainer.new()
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stack.add_theme_constant_override("separation", 10)
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(stack)
	return stack

func _on_main_scroll_gui_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		var max_scroll: float = maxf(0.0, main_scroll.get_v_scroll_bar().max_value - main_scroll.get_v_scroll_bar().page)
		var at_top := main_scroll.scroll_vertical <= 0
		var at_bottom := main_scroll.scroll_vertical >= max_scroll

		if (at_top and event.relative.y > 0.0) or (at_bottom and event.relative.y < 0.0):
			overscroll_offset += event.relative.y * 0.35
			overscroll_offset = clamp(overscroll_offset, -60.0, 60.0)
			content.position.y = -float(main_scroll.scroll_vertical) + overscroll_offset

	elif event is InputEventScreenTouch and not event.pressed:
		var target_y := -float(main_scroll.scroll_vertical)
		var tween := create_tween()
		tween.tween_property(content, "position:y", target_y, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		overscroll_offset = 0.0
	
func show_shop() -> void:
	_clear("Shop")
	title_label.visible = false
	main_scroll.scroll_vertical = 0
	_add_page_header(
		"SHOP THE SPOT",
		"Wear the message. Support the mission.",
		"shop",
		"SHOP\nNOW"
	)
	content.add_child(_ui_label("Official Spot gear, recovery literature, and more.", 13, MUTED))

	if shop_products.is_empty():
		if not shop_load_error.is_empty():
			_add_shop_status_card(
				"The shop could not load right now.",
				shop_load_error,
				true
			)
			return
		if shop_request.get_http_client_status() == HTTPClient.STATUS_DISCONNECTED:
			shop_request.request(SHOP_API_URL)
		_add_shop_status_card(
			"Loading The Spot Shop…",
			"The latest products and prices will appear here.",
			false
		)
		return

	var category_options := _get_shop_categories()
	if not category_options.has(shop_active_category):
		shop_active_category = "All"
	_add_shop_category_filters(category_options)

	var visible_products: Array[Dictionary] = []
	for product in shop_products:
		if not product is Dictionary:
			continue
		if shop_active_category == "All" or _shop_category_for_product(product) == shop_active_category:
			visible_products.append(product)

	if visible_products.is_empty():
		_add_shop_status_card(
			"No items in this collection yet.",
			"Choose another collection or open the full Spot Shop.",
			false
		)
		content.add_child(_ui_action("OPEN THE FULL SHOP   ›", _open_more_link.bind("https://thespotlounge.com/shop/")))
		return

	shop_product_page = clampi(shop_product_page, 0, (visible_products.size() - 1) / SHOP_PAGE_SIZE)
	var first_product := shop_product_page * SHOP_PAGE_SIZE
	var last_product := mini(first_product + SHOP_PAGE_SIZE, visible_products.size())
	content.add_child(_shop_section_heading("THE SPOT COLLECTION", "%d–%d of %d" % [first_product + 1, last_product, visible_products.size()]))
	for index in range(first_product, last_product):
		_add_shop_product_card(visible_products[index])
	if shop_product_page > 0:
		content.add_child(_ui_action("‹   PREVIOUS PRODUCTS", _change_shop_page.bind(-1)))
	if last_product < visible_products.size():
		content.add_child(_ui_action("NEXT PRODUCTS   ›", _change_shop_page.bind(1)))

	var support_card := PanelContainer.new()
	support_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var support_style := StyleBoxFlat.new()
	support_style.bg_color = Color("#3B1019")
	support_style.border_color = Color("#A8783F")
	support_style.set_border_width_all(1)
	support_style.set_corner_radius_all(14)
	support_style.content_margin_left = 14
	support_style.content_margin_right = 14
	support_style.content_margin_top = 12
	support_style.content_margin_bottom = 12
	support_card.add_theme_stylebox_override("panel", support_style)
	content.add_child(support_card)
	var support_row := HBoxContainer.new()
	support_row.add_theme_constant_override("separation", 12)
	support_card.add_child(support_row)
	var support_mark := _ui_label("✦", 22, GOLD)
	support_mark.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	support_mark.custom_minimum_size.x = 24
	support_mark.autowrap_mode = TextServer.AUTOWRAP_OFF
	support_row.add_child(support_mark)
	var support_copy := VBoxContainer.new()
	support_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	support_copy.add_theme_constant_override("separation", 3)
	support_row.add_child(support_copy)
	support_copy.add_child(_ui_label("WEAR IT. SHARE THE MESSAGE.", 12, TEXT))
	support_copy.add_child(_ui_label("Your purchase supports The Spot community.", 11, MUTED))

	var footer := PanelContainer.new()
	footer.add_theme_stylebox_override("panel", _ui_style(Color("#29070F"), 12, 1, 12))
	content.add_child(footer)
	var footer_box := VBoxContainer.new()
	footer_box.add_theme_constant_override("separation", 8)
	footer.add_child(footer_box)
	footer_box.add_child(_ui_label("See everything from The Spot", 16, TEXT))
	footer_box.add_child(_ui_label("Browse the complete collection and check out securely on the official shop.", 12, MUTED))
	footer_box.add_child(_ui_action("OPEN THE FULL SHOP   ›", _open_more_link.bind("https://thespotlounge.com/shop/")))
	var bottom_space := Control.new()
	bottom_space.custom_minimum_size.y = 22
	bottom_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(bottom_space)


func _shop_section_heading(title: String, trailing: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	var heading := _ui_label(title, 13, TEXT)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_theme_font_size_override("font_size", 13)
	row.add_child(heading)
	if not trailing.is_empty():
		row.add_child(_ui_label(trailing, 11, GOLD))
	return row


func _get_shop_categories() -> Array[String]:
	var found := {"All": true}
	for product in shop_products:
		if product is Dictionary:
			found[_shop_category_for_product(product)] = true
	var options: Array[String] = ["All"]
	for category in ["Apparel", "Hats & Swag", "Recovery Books"]:
		if found.has(category):
			options.append(category)
	var extras: Array[String] = []
	for category in found.keys():
		if category != "All" and not options.has(category):
			extras.append(str(category))
	extras.sort()
	options.append_array(extras)
	return options


func _shop_category_for_product(product: Dictionary) -> String:
	var product_name := str(product.get("name", "")).to_lower()
	var category_text := ""
	var product_categories = product.get("categories", [])
	if product_categories is Array:
		for category in product_categories:
			if category is Dictionary:
				category_text += " " + str(category.get("name", "")) + " " + str(category.get("slug", ""))
	var combined := (product_name + " " + category_text).to_lower()
	if combined.contains("book") or combined.contains("literature") or combined.contains("big book"):
		return "Recovery Books"
	if combined.contains("hat") or combined.contains("cap") or combined.contains("swag") or combined.contains("mug") or combined.contains("sticker") or combined.contains("backpack") or combined.contains("bag"):
		return "Hats & Swag"
	if combined.contains("apparel") or combined.contains("clothing") or combined.contains("shirt") or combined.contains("tee") or combined.contains("tank") or combined.contains("hoodie") or combined.contains("sweatshirt"):
		return "Apparel"
	if product_categories is Array and not product_categories.is_empty() and product_categories[0] is Dictionary:
		var custom_name := _decode_text(str(product_categories[0].get("name", "Other"))).strip_edges()
		if not custom_name.is_empty():
			return custom_name
	return "Other"


func _add_shop_category_filters(categories: Array[String]) -> void:
	var filters := HFlowContainer.new()
	filters.add_theme_constant_override("h_separation", 7)
	filters.add_theme_constant_override("v_separation", 7)
	filters.mouse_filter = Control.MOUSE_FILTER_PASS
	content.add_child(filters)
	var group := ButtonGroup.new()
	for category in categories:
		var chip := Button.new()
		chip.text = category
		chip.toggle_mode = true
		chip.button_group = group
		chip.button_pressed = category == shop_active_category
		chip.custom_minimum_size = Vector2(0, 38)
		chip.focus_mode = Control.FOCUS_NONE
		chip.add_theme_font_size_override("font_size", 12)
		chip.add_theme_color_override("font_color", TEXT)
		chip.add_theme_color_override("font_hover_color", TEXT)
		chip.add_theme_color_override("font_pressed_color", Color("#3A1018"))
		chip.add_theme_stylebox_override("normal", _ui_style(Color("#3B1019"), 17, 1, 10))
		chip.add_theme_stylebox_override("hover", _ui_style(Color("#541522"), 17, 1, 10))
		chip.add_theme_stylebox_override("pressed", _ui_style(GOLD, 17, 1, 10))
		chip.pressed.connect(_select_shop_category.bind(category))
		filters.add_child(chip)


func _select_shop_category(category: String) -> void:
	shop_active_category = category
	shop_product_page = 0
	show_shop()


func _change_shop_page(direction: int) -> void:
	shop_product_page = maxi(0, shop_product_page + direction)
	show_shop()


func _add_shop_product_card(product: Dictionary) -> void:
	var product_name := _decode_text(str(product.get("name", "Unnamed Product")))
	var product_url := str(product.get("permalink", ""))
	var product_images = product.get("images", [])
	var image_urls: Array[String] = []
	if product_images is Array:
		for product_image_data in product_images:
			if not product_image_data is Dictionary:
				continue
			var candidate_url := str(product_image_data.get("src", product_image_data.get("thumbnail", ""))).strip_edges()
			if not candidate_url.is_empty() and not image_urls.has(candidate_url):
				image_urls.append(candidate_url)
	var image_url := image_urls[0] if not image_urls.is_empty() else ""

	var prices = product.get("prices", {})
	var minor_unit := int(prices.get("currency_minor_unit", 2)) if prices is Dictionary else 2
	var raw_price := str(prices.get("price", "0")) if prices is Dictionary else "0"
	var price_value := float(raw_price) / pow(10.0, minor_unit)
	var currency_symbol := str(prices.get("currency_symbol", "$")) if prices is Dictionary else "$"
	var price_text := currency_symbol + ("%.2f" % price_value)
	var has_options := bool(product.get("has_options", false))
	if has_options:
		price_text = "From " + price_text

	var product_card := PanelContainer.new()
	product_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	product_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	product_card.modulate.a = 0.0
	product_card.scale = Vector2(0.99, 0.99)
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = CARD
	card_style.border_color = Color("#8D3A4C")
	card_style.set_border_width_all(1)
	card_style.set_corner_radius_all(17)
	card_style.shadow_color = Color(0, 0, 0, 0.42)
	card_style.shadow_size = 3
	card_style.shadow_offset = Vector2(0, 3)
	card_style.content_margin_left = 9
	card_style.content_margin_right = 9
	card_style.content_margin_top = 9
	card_style.content_margin_bottom = 11
	product_card.add_theme_stylebox_override("panel", card_style)
	content.add_child(product_card)
	_animate_section(product_card)

	var product_layout := VBoxContainer.new()
	product_layout.add_theme_constant_override("separation", 10)
	product_layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	product_card.add_child(product_layout)

	var image_frame := PanelContainer.new()
	image_frame.custom_minimum_size = Vector2.ZERO
	image_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	image_frame.size_flags_vertical = Control.SIZE_FILL
	image_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var image_style := StyleBoxFlat.new()
	image_style.bg_color = Color("#21070C")
	image_style.border_color = Color("#64303A")
	image_style.set_border_width_all(1)
	image_style.set_corner_radius_all(10)
	image_style.content_margin_left = 0
	image_style.content_margin_right = 0
	image_style.content_margin_top = 0
	image_style.content_margin_bottom = 0
	image_frame.add_theme_stylebox_override("panel", image_style)
	product_layout.add_child(image_frame)

	var product_image := TextureRect.new()
	product_image.custom_minimum_size = Vector2(0, 280)
	product_image.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	product_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	product_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	product_image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	product_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	product_image.set_meta("shop_product_photo", true)
	product_image.resized.connect(_fit_shop_product_image.bind(product_image))
	image_frame.add_child(product_image)
	if not image_url.is_empty():
		_load_product_image(image_url, product_image)
	else:
		product_image.texture = load("res://assets/Spotlogo.png")
	_fit_shop_product_image.call_deferred(product_image)
	if image_urls.size() > 1:
		product_layout.add_child(_ui_label("VIEW PRODUCT PHOTOS", 10, MUTED))
		var gallery := HFlowContainer.new()
		gallery.add_theme_constant_override("h_separation", 8)
		gallery.add_theme_constant_override("v_separation", 6)
		gallery.mouse_filter = Control.MOUSE_FILTER_PASS
		product_layout.add_child(gallery)
		var gallery_group := ButtonGroup.new()
		for image_index in range(mini(image_urls.size(), 4)):
			var thumbnail_button := Button.new()
			thumbnail_button.custom_minimum_size = Vector2(58, 58)
			thumbnail_button.toggle_mode = true
			thumbnail_button.button_group = gallery_group
			thumbnail_button.button_pressed = image_index == 0
			thumbnail_button.focus_mode = Control.FOCUS_NONE
			thumbnail_button.tooltip_text = "Product photo %d" % (image_index + 1)
			thumbnail_button.add_theme_stylebox_override("normal", _ui_style(Color("#21070C"), 9, 1, 2))
			thumbnail_button.add_theme_stylebox_override("hover", _ui_style(Color("#541522"), 9, 1, 2))
			thumbnail_button.add_theme_stylebox_override("pressed", _ui_style(Color("#5B1725"), 9, 2, 2))
			var thumbnail := TextureRect.new()
			thumbnail.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			thumbnail.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			thumbnail.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			thumbnail.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			thumbnail.mouse_filter = Control.MOUSE_FILTER_IGNORE
			thumbnail.set_meta("shop_thumbnail", true)
			thumbnail_button.add_child(thumbnail)
			_load_product_image(image_urls[image_index], thumbnail)
			thumbnail_button.pressed.connect(_select_shop_gallery_image.bind(image_urls[image_index], product_image))
			gallery.add_child(thumbnail_button)

	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_theme_constant_override("separation", 5)
	details.mouse_filter = Control.MOUSE_FILTER_IGNORE
	product_layout.add_child(details)
	var title := _ui_label(product_name, 19, TEXT)
	title.add_theme_constant_override("outline_size", 0)
	details.add_child(title)
	if has_options:
		details.add_child(_ui_label("Sizes and colors on the product page", 12, MUTED))
	details.add_child(_ui_label(price_text, 18, GOLD))

	var shop_button := Button.new()
	shop_button.text = "CHOOSE OPTIONS   ›" if has_options else "VIEW ITEM   ›"
	shop_button.custom_minimum_size.y = 48
	shop_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_button.focus_mode = Control.FOCUS_NONE
	shop_button.add_theme_font_size_override("font_size", 14)
	shop_button.add_theme_color_override("font_color", Color("#FFF0B5"))
	shop_button.add_theme_color_override("font_hover_color", Color.WHITE)
	shop_button.add_theme_color_override("font_pressed_color", Color("#FFF0B5"))
	shop_button.add_theme_stylebox_override("normal", _ui_style(Color("#59101E"), 10, 1, 6))
	shop_button.add_theme_stylebox_override("hover", _ui_style(Color("#741326"), 10, 1, 6))
	shop_button.add_theme_stylebox_override("pressed", _ui_style(Color("#3D0A14"), 10, 1, 6))
	if product_url.is_empty():
		shop_button.disabled = true
	else:
		shop_button.pressed.connect(_open_more_link.bind(product_url))
	details.add_child(shop_button)


func _select_shop_gallery_image(image_url: String, target: TextureRect) -> void:
	if is_instance_valid(target) and not image_url.is_empty():
		_load_product_image(image_url, target)

func _fit_shop_product_image(photo: TextureRect) -> void:
	if not is_instance_valid(photo) or photo.size.x <= 0:
		return
	var aspect := 1.0
	if photo.texture != null:
		var dimensions := photo.texture.get_size()
		if dimensions.x > 0:
			aspect = dimensions.y / dimensions.x
	var desired_height := ceilf(photo.size.x * aspect)
	if absf(photo.custom_minimum_size.y - desired_height) > 0.5:
		photo.custom_minimum_size.y = desired_height


func _add_shop_status_card(title: String, detail: String, show_retry: bool) -> void:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _ui_style(Color("#350913"), 14, 1, 16))
	content.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	box.add_child(_ui_label(title, 18, TEXT))
	box.add_child(_ui_label(detail, 13, MUTED))
	if show_retry:
		box.add_child(_ui_action("TRY AGAIN", _retry_shop_request))
		box.add_child(_ui_action("OPEN THE FULL SHOP   ›", _open_more_link.bind("https://thespotlounge.com/shop/")))


func _retry_shop_request() -> void:
	shop_load_error = ""
	show_shop()


func _on_shop_request_completed(
	_result: int,
	_response_code: int,
	_headers: PackedStringArray,
	body: PackedByteArray
) -> void:
	if _result != HTTPRequest.RESULT_SUCCESS:
		shop_load_error = "Check your connection and try again, or open the full shop online."
		if title_label != null and title_label.text == "Shop":
			show_shop()
		return

	if _response_code < 200 or _response_code >= 300:
		shop_load_error = "The store responded with an error. Please try again in a moment."
		if title_label != null and title_label.text == "Shop":
			show_shop()
		return

	var json := JSON.new()
	var parse_error := json.parse(body.get_string_from_utf8())

	if parse_error != OK:
		shop_load_error = "The store sent an unreadable response. Please try again."
		if title_label != null and title_label.text == "Shop":
			show_shop()
		return

	var data = json.data

	if not data is Array:
		shop_load_error = "The store sent an unreadable response. Please try again."
		if title_label != null and title_label.text == "Shop":
			show_shop()
		return

	shop_products = data
	shop_load_error = ""

	var _cache_file := FileAccess.open(
		"user://shop_cache.json",
		FileAccess.WRITE
	)

	if _cache_file != null:
		_cache_file.store_string(JSON.stringify(shop_products))

	if title_label.text == "Shop":
		show_shop()

	for product in shop_products:
		var product_name: String = str(
			product.get("name", "Unnamed Product")
		)
		product_name = product_name.replace(
			"&#8217;",
			"'"
		).replace(
			"&#8211;",
			"-"
		).replace(
			"&#8230;",
			"..."
		)
		print(product_name)

	print("SHOP PRODUCTS LOADED: ", shop_products.size())
		
func _load_product_image(url: String, target: TextureRect) -> void:
	if not is_instance_valid(target) or url.is_empty():
		return
	# Each target has a revision, so a slower photo cannot overwrite a new selection.
	var revision := int(target.get_meta("image_revision", 0)) + 1
	target.set_meta("image_revision", revision)
	product_image_queue.append({"url": url, "target": weakref(target), "revision": revision})
	if not is_instance_valid(product_image_timer):
		product_image_timer = Timer.new()
		product_image_timer.wait_time = 0.10
		product_image_timer.timeout.connect(_pump_product_images)
		add_child(product_image_timer)
	product_image_timer.start()


func _cancel_product_images() -> void:
	product_image_queue.clear()
	for record in product_image_active.values():
		var request: HTTPRequest = record["request"]
		if is_instance_valid(request):
			request.cancel_request()
			request.queue_free()
	product_image_active.clear()
	if is_instance_valid(product_image_timer):
		product_image_timer.stop()


func _pump_product_images() -> void:
	if product_image_queue.is_empty():
		if product_image_active.is_empty():
			product_image_timer.stop()
		return
	# Only one download/decode at a time. Cached images also process one per tick.
	if not product_image_active.is_empty():
		return
	var record: Dictionary = product_image_queue.pop_front()
	var target = record["target"].get_ref()
	if not is_instance_valid(target) or int(target.get_meta("image_revision", 0)) != int(record["revision"]):
		return
	var url: String = record["url"]
	var cache_path := "user://shop_image_" + str(url.hash()) + ".cache"
	if FileAccess.file_exists(cache_path):
		var cached := FileAccess.open(cache_path, FileAccess.READ)
		if cached != null and cached.get_length() <= 8 * 1024 * 1024:
			_apply_product_image_bytes(cached.get_buffer(cached.get_length()), target)
			return
	var request := HTTPRequest.new()
	request.use_threads = true
	request.timeout = 12.0
	request.body_size_limit = 8 * 1024 * 1024
	add_child(request)
	var request_id := request.get_instance_id()
	record["request"] = request
	record["cache_path"] = cache_path
	product_image_active[request_id] = record
	request.request_completed.connect(_on_product_image_loaded.bind(request_id))
	if request.request(url) != OK:
		product_image_active.erase(request_id)
		request.queue_free()


func _on_product_image_loaded(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray, request_id: int) -> void:
	if not product_image_active.has(request_id):
		return
	var record: Dictionary = product_image_active[request_id]
	product_image_active.erase(request_id)
	var request: HTTPRequest = record["request"]
	request.queue_free()
	var target = record["target"].get_ref()
	if not is_instance_valid(target) or int(target.get_meta("image_revision", 0)) != int(record["revision"]):
		return
	if result == HTTPRequest.RESULT_SUCCESS and response_code >= 200 and response_code < 300:
		var file := FileAccess.open(str(record["cache_path"]), FileAccess.WRITE)
		if file != null:
			file.store_buffer(body)
		_apply_product_image_bytes(body, target)


func _apply_product_image_bytes(body: PackedByteArray, target: TextureRect) -> void:
	if not is_instance_valid(target) or body.is_empty() or body.size() > 8 * 1024 * 1024:
		return
	var image := Image.new()
	var load_error := ERR_FILE_UNRECOGNIZED
	# Choose the decoder from the signature rather than logging errors for each
	# wrong-format attempt (the store serves JPG, PNG and WebP).
	if body.size() >= 3 and body[0] == 255 and body[1] == 216:
		load_error = image.load_jpg_from_buffer(body)
	elif body.size() >= 8 and body[0] == 137 and body[1] == 80 and body[2] == 78 and body[3] == 71:
		load_error = image.load_png_from_buffer(body)
	elif body.size() >= 12 and body.slice(0, 4).get_string_from_ascii() == "RIFF" and body.slice(8, 12).get_string_from_ascii() == "WEBP":
		load_error = image.load_webp_from_buffer(body)
	if load_error != OK:
		return
	var max_edge := 128 if target.has_meta("shop_thumbnail") else 1024
	var longest_edge := maxi(image.get_width(), image.get_height())
	if longest_edge > max_edge:
		var scale_factor := float(max_edge) / float(longest_edge)
		image.resize(maxi(1, roundi(image.get_width() * scale_factor)), maxi(1, roundi(image.get_height() * scale_factor)), Image.INTERPOLATE_BILINEAR)
	target.texture = ImageTexture.create_from_image(image)
	if target.has_meta("shop_product_photo"):
		_fit_shop_product_image(target)
	if target.has_meta("event_poster"):
		_fit_event_poster(target)

func _on_membership_request_completed(_result: int, _response_code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	var data = JSON.parse_string(_body.get_string_from_utf8())

	if data is Array:
		print("MEMBERSHIPS LOADED: ", data.size())
	else:
		print("MEMBERSHIP API ERROR")
		
func _on_meetings_request_completed(_result: int, _response_code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	var data = JSON.parse_string(_body.get_string_from_utf8())

	if data is Array:
		print("MEETINGS PAGE LOADED: ", data.size())
		meetings_html = str(data[0].get("content", {}).get("rendered", ""))
		var meeting_regex := RegEx.new()
		meeting_regex.compile('<div class="dvmd_tm_cdata">([^<]*)</div>')
		var meeting_cells := meeting_regex.search_all(meetings_html)
		meetings_data.clear()
		var _current_day: String = ""
		var _pending_time: String = ""
		var _pending_meeting: String = ""
		for cell in meeting_cells:
			var cell_text: String = cell.get_string(1)
			if cell_text in ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]:
				_current_day = cell_text
			elif cell_text in ["Meeting", "Meeting Name", "Room"]:
				continue
			elif "AM" in cell_text or "PM" in cell_text:
				_pending_time = cell_text
			elif _pending_time != "" and _pending_meeting == "":
				_pending_meeting = cell_text
			elif _pending_time != "" and _pending_meeting != "":
				meetings_data.append({
					"day": _current_day,
					"time": _pending_time,
					"meeting": _pending_meeting,
					"room": cell_text
				})
				_pending_time = ""
				_pending_meeting = ""

		print("MEETING CELLS FOUND: ", meeting_cells.size())
		print("MEETINGS PARSED: ", meetings_data.size())
		meetings_last_updated = Time.get_time_string_from_unix_time(int(Time.get_unix_time_from_system()) + PHOENIX_UTC_OFFSET).substr(0, 5)
		var _cache_file = FileAccess.open("user://meetings_cache.json", FileAccess.WRITE)
		_cache_file.store_string(JSON.stringify(meetings_data))
		if title_label.text == "Meetings":
				show_meetings()
		elif title_label.text == "Welcome Home":
				show_home()
	else:
		print("MEETINGS API ERROR")

func _select_meeting_day(day_name: String) -> void:
	selected_meeting_day = day_name
	show_meetings()

func _setup_background_music() -> void:
	if is_instance_valid(background_music_player):
		return

	var settings := ConfigFile.new()
	if settings.load("user://audio_settings.cfg") == OK:
		var preference_version := int(
			settings.get_value("audio", "preference_version", 0)
		)
		if preference_version < MUSIC_PREFERENCE_VERSION:
			# Restore music after the previous touch bug could toggle it off by accident.
			background_music_enabled = true
			settings.set_value("audio", "music_enabled", true)
			settings.set_value("audio", "preference_version", MUSIC_PREFERENCE_VERSION)
			if settings.save("user://audio_settings.cfg") != OK:
				push_warning("Could not restore the background music preference.")
		else:
			background_music_enabled = bool(
				settings.get_value("audio", "music_enabled", true)
			)

	var music := load(
		"res://assets/audio/spot_background.mp3"
	) as AudioStreamMP3

	if music == null:
		push_warning("The Spot background music could not be loaded.")
		return

	music.loop = true
	background_music_player = AudioStreamPlayer.new()
	background_music_player.name = "BackgroundMusic"
	background_music_player.stream = music
	background_music_player.volume_db = -32.0
	add_child(background_music_player)


func _start_background_music() -> void:
	_setup_background_music()

	if not is_instance_valid(background_music_player):
		return
	if not background_music_enabled:
		return
	if background_music_player.playing:
		background_music_player.stream_paused = false
		background_music_started = true
		return

	background_music_started = true
	background_music_player.stream_paused = false
	background_music_player.volume_db = -40.0
	background_music_player.play()
	var fade := create_tween()
	fade.tween_property(
		background_music_player, "volume_db", -32.0, 1.5
	)


func _set_background_music_enabled(enabled: bool) -> void:
	background_music_enabled = enabled

	var settings := ConfigFile.new()
	settings.set_value("audio", "music_enabled", enabled)
	settings.set_value("audio", "preference_version", MUSIC_PREFERENCE_VERSION)
	var save_error := settings.save("user://audio_settings.cfg")
	if save_error != OK:
		push_warning("Could not save the music preference.")

	if not is_instance_valid(background_music_player):
		return

	if not enabled:
		background_music_player.stop()
	else:
		background_music_started = true
		background_music_player.stream_paused = false
		background_music_player.volume_db = -32.0
		background_music_player.play()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		if is_instance_valid(background_music_player):
			background_music_player.stream_paused = true
	elif what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		if is_instance_valid(background_music_player):
			background_music_player.stream_paused = false
			if background_music_enabled and background_music_started and not background_music_player.playing:
				_start_background_music()
		if is_instance_valid(events_request) and is_instance_valid(content):
			_check_event_expiry()
			_refresh_events(true)

func _add_background_music_control() -> void:
	_setup_background_music()

	var music_panel := PanelContainer.new()
	music_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	music_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var music_style := StyleBoxFlat.new()
	music_style.bg_color = Color("#4A0612")
	music_style.border_color = Color("#8D3A4C")
	music_style.set_border_width_all(1)
	music_style.set_corner_radius_all(14)
	music_style.content_margin_left = 14
	music_style.content_margin_right = 14
	music_style.content_margin_top = 8
	music_style.content_margin_bottom = 8
	music_panel.add_theme_stylebox_override("panel", music_style)
	content.add_child(music_panel)

	var music_toggle := CheckButton.new()
	music_toggle.text = "Background music"
	music_toggle.custom_minimum_size.y = 42
	music_toggle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	music_toggle.focus_mode = Control.FOCUS_NONE
	music_toggle.mouse_filter = Control.MOUSE_FILTER_PASS
	music_toggle.add_theme_font_size_override("font_size", 16)
	music_toggle.add_theme_color_override(
		"font_color", Color("#FFF0B5")
	)
	music_toggle.add_theme_color_override(
		"font_hover_color", Color.WHITE
	)
	music_toggle.add_theme_color_override(
		"font_pressed_color", Color("#FFF0B5")
	)
	music_toggle.set_pressed_no_signal(background_music_enabled)
	music_toggle.disabled = not is_instance_valid(
		background_music_player
	)
	music_toggle.toggled.connect(_set_background_music_enabled)
	music_panel.add_child(music_toggle)

func _get_update_platform() -> String:
	if OS.get_name() == "Android":
		return "android"
	if OS.get_name() == "iOS":
		return "ios"
	if OS.has_feature("editor"):
		return "android"
	return ""


func _check_for_app_update(manual: bool = true) -> void:
	var platform_key := _get_update_platform()

	if platform_key.is_empty():
		if manual:
			_show_update_message(
				"Update checking",
				"Update checking is available on iPhone and Android."
			)
		return

	if not is_instance_valid(update_request):
		if manual:
			_show_update_message(
				"Unable to check",
				"The update service is not available right now."
			)
		return

	if update_request.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		if manual:
			_show_update_message(
				"Checking for updates",
				"An update check is already in progress."
			)
		return

	update_check_is_manual = manual
	var cache_buster := str(Time.get_unix_time_from_system())
	var request_error := update_request.request(
		ANDROID_UPDATE_URL + "?time=" + cache_buster
	)

	if request_error != OK:
		update_check_is_manual = false
		if manual:
			_show_update_message(
				"Unable to check",
				"Please check your internet connection and try again."
			)


func _on_update_request_completed(
	result: int,
	response_code: int,
	_headers: PackedStringArray,
	body: PackedByteArray
) -> void:
	var manual_check := update_check_is_manual
	update_check_is_manual = false

	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		if manual_check:
			_show_update_message(
				"Unable to check",
				"Could not reach the update service. Please try again later."
			)
		return

	var update_data = JSON.parse_string(body.get_string_from_utf8())

	if typeof(update_data) != TYPE_DICTIONARY:
		if manual_check:
			_show_update_message(
				"Unable to check",
				"The update information could not be read."
			)
		return

	var platform_key := _get_update_platform()
	var platform_data = update_data.get(platform_key, {})

	if typeof(platform_data) != TYPE_DICTIONARY:
		if manual_check:
			_show_update_message(
				"Unable to check",
				"Update information is unavailable for this device."
			)
		return

	var current_version_code := (
		ANDROID_VERSION_CODE
		if platform_key == "android"
		else IOS_VERSION_CODE
	)
	var current_version_name := (
		ANDROID_VERSION_NAME
		if platform_key == "android"
		else IOS_VERSION_NAME
	)
	var default_store_url := (
		ANDROID_STORE_URL
		if platform_key == "android"
		else IOS_STORE_URL
	)

	var latest_version_code := int(
		platform_data.get("latest_version_code", current_version_code)
	)
	var latest_version_name := str(
		platform_data.get("latest_version_name", current_version_name)
	)
	var release_notes := str(platform_data.get("release_notes", ""))
	var store_url := str(
		platform_data.get("store_url", default_store_url)
	)

	if latest_version_code > current_version_code:
		_show_update_available(
			latest_version_name,
			release_notes,
			store_url
		)
	elif manual_check:
		_show_update_message(
			"You're up to date",
			"The Spot Sober Lounge %s is the newest version."
			% current_version_name
		)


func _show_update_available(
	version_name: String,
	release_notes: String,
	store_url: String
) -> void:
	var message := "A newer version of The Spot Sober Lounge is available."
	if not version_name.is_empty():
		message = "Version %s is now available." % version_name
	if not release_notes.is_empty():
		message += "\n\n" + release_notes

	var store_button_text := (
		"OPEN APP STORE"
		if OS.get_name() == "iOS"
		else "OPEN GOOGLE PLAY"
	)

	_show_branded_update_popup(
		"UPDATE AVAILABLE",
		message,
		store_button_text,
		store_url,
		true
	)


func _show_update_message(title: String, message: String) -> void:
	_show_branded_update_popup(title, message, "OK", "", false)


func _show_branded_update_popup(
	title_text: String,
	message_text: String,
	primary_text: String,
	store_url: String,
	show_later: bool
) -> void:
	var overlay := Control.new()
	overlay.name = "UpdatePopup"
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 2000
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)

	var backdrop := ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0, 0, 0, 0.72)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = minf(
		460.0,
		get_viewport_rect().size.x - 40.0
	)

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#4A0612")
	panel_style.border_color = Color("#FFE36E")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(16)
	panel_style.content_margin_left = 20
	panel_style.content_margin_right = 20
	panel_style.content_margin_top = 20
	panel_style.content_margin_bottom = 20
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)

	var title := Label.new()
	title.text = title_text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", Color("#FFF0B5"))
	box.add_child(title)

	var divider := ColorRect.new()
	divider.color = Color("#E30620")
	divider.custom_minimum_size.y = 3
	box.add_child(divider)

	var message := Label.new()
	message.text = message_text
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.add_theme_font_size_override("font_size", 16)
	message.add_theme_color_override("font_color", Color("#FFF7F0"))
	box.add_child(message)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	box.add_child(buttons)

	if show_later:
		var later_button := _make_update_popup_button("LATER", false)
		later_button.pressed.connect(overlay.queue_free)
		buttons.add_child(later_button)

	var primary_button := _make_update_popup_button(primary_text, true)
	if store_url.is_empty():
		primary_button.pressed.connect(overlay.queue_free)
	else:
		primary_button.pressed.connect(_open_app_store.bind(store_url))
		primary_button.pressed.connect(overlay.queue_free)
	buttons.add_child(primary_button)


func _make_update_popup_button(
	button_text: String,
	primary: bool
) -> Button:
	var button := Button.new()
	button.text = button_text
	button.custom_minimum_size.y = 48
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color("#FFF7F0"))
	button.add_theme_color_override("font_hover_color", Color.WHITE)

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#E30620") if primary else Color("#31060D")
	normal.border_color = Color("#FFE36E")
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(10)
	button.add_theme_stylebox_override("normal", normal)

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#FF1733") if primary else Color("#5B0715")
	button.add_theme_stylebox_override("hover", hover)

	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#9E071A")
	button.add_theme_stylebox_override("pressed", pressed)

	return button


func _open_app_store(store_url: String) -> void:
	OS.shell_open(store_url)


func _ui_style(fill: Color, radius: int = 12, border: int = 1, padding: int = 0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = Color("#8D3A4C")
	style.set_border_width_all(border)
	style.set_corner_radius_all(radius)
	style.content_margin_left = padding
	style.content_margin_right = padding
	style.content_margin_top = padding
	style.content_margin_bottom = padding
	return style

func _ui_label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

func _ui_action(value: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size.y = 46
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.mouse_force_pass_scroll_events = true
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", GOLD)
	button.add_theme_stylebox_override("normal", _ui_style(Color("#5B0715"), 9, 1, 8))
	button.add_theme_stylebox_override("hover", _ui_style(Color("#741326"), 9, 1, 8))
	button.pressed.connect(action)
	return button

func _ui_text_card(heading: String, body: String) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _ui_style(CARD, 12, 1, 14))
	content.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)
	box.add_child(_ui_label(heading, 20, TEXT))
	if not body.is_empty():
		box.add_child(_ui_label(body, 14, MUTED))
	return box

func _decode_text(raw: String) -> String:
	return raw.replace("&amp;", "&").replace("&#8216;", "'").replace("&#8217;", "'").replace("&#8211;", "–").replace("&#8230;", "…").replace("&nbsp;", " ").replace("&#038;", "&").replace("&quot;", '"')

func _ui_meeting_row(meeting: Dictionary, on_home: bool) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _ui_style(CARD, 11, 1, 12))
	panel.mouse_filter = Control.MOUSE_FILTER_PASS if on_home else Control.MOUSE_FILTER_IGNORE
	if on_home:
		panel.gui_input.connect(_on_home_meeting_row_input.bind(panel))
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 12)
	panel.add_child(row)
	var badge := PanelContainer.new()
	badge.custom_minimum_size = Vector2(62, 62)
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_theme_stylebox_override("panel", _ui_style(GOLD, 9, 0, 5))
	row.add_child(badge)
	var time := str(meeting.get("time", "")).replace(" ", "").replace("AM", "\nAM").replace("PM", "\nPM")
	var time_label := _ui_label(time, 17, Color("#351016"))
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	time_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_child(time_label)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.add_theme_constant_override("separation", 4)
	row.add_child(info)
	var parts := _decode_text(str(meeting.get("meeting", ""))).split("|", false)
	info.add_child(_ui_label(parts[0].strip_edges() if not parts.is_empty() else "Meeting", 17, TEXT))
	var details := PackedStringArray()
	for i in range(1, parts.size()):
		details.append(parts[i].strip_edges())
	var room := _decode_text(str(meeting.get("room", "")))
	if not room.is_empty():
		details.append(room)
	if not details.is_empty():
		info.add_child(_ui_label(" • ".join(details), 13, MUTED))
	return panel

func _sync_navigation(page: String) -> void:
	var selected := "Home" if page == "Welcome Home" else page
	if page in ["Founders", "About the Founders", "VIP Membership", "ABOUT THE FOUNDERS", "VIP MEMBERSHIP", "Contact & Location"]:
		selected = "More"
	for button in nav.get_children():
		if button is Button:
			var active: bool = str(button.get_meta("page", "")) == selected
			button.set_pressed_no_signal(active)
			var stack := button.get_child(0) as VBoxContainer
			var icon := stack.get_child(0) as NavIcon
			icon.icon_color = GOLD if active else MUTED
			icon.queue_redraw()
			var label := stack.get_child(1) as Label
			label.add_theme_color_override("font_color", GOLD if active else MUTED)

func _update_content_width() -> void:
	if not is_instance_valid(shell_margin):
		return
	var width := get_viewport_rect().size.x
	var inset := int(maxf(14.0, (width - 680.0) / 2.0))
	shell_margin.add_theme_constant_override("margin_left", inset)
	shell_margin.add_theme_constant_override("margin_right", inset)

func _phoenix_date() -> Dictionary:
	return Time.get_datetime_dict_from_unix_time(int(Time.get_unix_time_from_system()) + PHOENIX_UTC_OFFSET)

func _show_contact_location() -> void:
	_clear("Contact & Location")
	_add_page_header("Contact & Location", "Come on in. We're glad you're here.", "home", "")
	var box := _ui_text_card("Visit The Spot", "4220 W Northern Ave, Suite 111\nPhoenix, Arizona")
	_add_visit_photo(box)
	box.add_child(_ui_action("Get Directions", _show_map_choice))
	box.add_child(_ui_action("Call 480-249-0492", _open_more_link.bind("tel:4802490492")))
	box.add_child(_ui_action("Email The Spot", _open_more_link.bind("mailto:thespotphoenix@gmail.com")))
	content.add_child(_ui_action("Back to More", show_more))

func _add_visit_photo(box: VBoxContainer) -> void:
	var photo_path := "res://assets/spot_front_enhanced_v6.png"
	if not ResourceLoader.exists(photo_path):
		return
	var photo := TextureRect.new()
	photo.texture = load(photo_path)
	photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	photo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	photo.custom_minimum_size.y = 200
	photo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	photo.resized.connect(_fit_event_poster.bind(photo))
	box.add_child(photo)
	box.move_child(photo, 0)
	_fit_event_poster.call_deferred(photo)

# Event records stay intact; only dated, unexpired events enter Upcoming.
func _load_event_metadata() -> void:
	if FileAccess.file_exists("user://event_dates_v2.json"):
		var file := FileAccess.open("user://event_dates_v2.json", FileAccess.READ)
		if file != null:
			var value = JSON.parse_string(file.get_as_text())
			if value is Dictionary:
				event_metadata = value

func _save_event_metadata() -> void:
	var file := FileAccess.open("user://event_dates_v2.json", FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(event_metadata))

func _refresh_events(force: bool = false) -> void:
	if not is_instance_valid(events_request) or events_refreshing:
		return
	if not force and events_last_refresh_ticks >= 0 and Time.get_ticks_msec() - events_last_refresh_ticks < 60000:
		return
	events_refreshing = true
	events_feed_page = 1
	events_feed_pending.clear()
	events_last_error = ""
	_request_event_feed_page()

func _request_event_feed_page() -> void:
	var url := EVENTS_URL + "&page=" + str(events_feed_page) + "&refresh=" + str(Time.get_unix_time_from_system())
	var error := events_request.request(url)
	if error != OK:
		events_refreshing = false
		events_last_error = "Couldn't refresh events. Please try again."
		_refresh_events_view()

func _on_events_request_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code < 200 or response_code >= 300:
		events_refreshing = false
		events_last_error = "Couldn't refresh events. Showing saved information where available."
		_queue_event_dates(false)
		_refresh_events_view()
		return
	var data = JSON.parse_string(body.get_string_from_utf8())
	if not data is Array:
		events_refreshing = false
		events_last_error = "Event information is temporarily unavailable."
		_refresh_events_view()
		return
	for record in data:
		if record is Dictionary and str(record.get("status", "publish")) == "publish":
			events_feed_pending.append(record)
	var total_pages := 1
	for header in headers:
		if header.to_lower().begins_with("x-wp-totalpages:"):
			total_pages = int(header.split(":", false, 1)[1].strip_edges())
	if events_feed_page < total_pages:
		events_feed_page += 1
		_request_event_feed_page.call_deferred()
		return
	# Commit only after all pages succeed, so partial failures don't remove events.
	events_data = events_feed_pending.duplicate(true)
	events_feed_pending.clear()
	events_refreshing = false
	events_last_refresh_ticks = Time.get_ticks_msec()
	var file := FileAccess.open("user://events_cache.json", FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(events_data))
	_queue_event_dates(true)
	_refresh_events_view()

func _queue_event_dates(refresh_known: bool) -> void:
	for record in events_data:
		if not record is Dictionary:
			continue
		var url := str(record.get("link", ""))
		if not url.begins_with("https://thespotlounge.com/"):
			continue
		if (refresh_known or not event_metadata.has(url)) and not event_detail_active.has(url) and not event_detail_queue.has(url):
			event_detail_queue.append(url)
	_pump_event_dates()

func _pump_event_dates() -> void:
	while event_detail_active.size() < 3 and not event_detail_queue.is_empty():
		var url: String = str(event_detail_queue.pop_front())
		var request := HTTPRequest.new()
		request.timeout = 15.0
		add_child(request)
		event_detail_active[url] = request
		request.request_completed.connect(_on_event_dates_received.bind(request, url))
		var separator := "&" if url.contains("?") else "?"
		if request.request(url + separator + "app_refresh=" + str(Time.get_unix_time_from_system())) != OK:
			event_detail_active.erase(url)
			request.queue_free()

func _on_event_dates_received(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray, request: HTTPRequest, url: String) -> void:
	event_detail_active.erase(url)
	if result == HTTPRequest.RESULT_SUCCESS and code >= 200 and code < 300:
		var dates := _parse_event_page(body.get_string_from_utf8())
		if not dates.is_empty():
			event_metadata[url] = dates
			_save_event_metadata()
		else:
			# Successful page with no date: never retain an outdated date as confirmed.
			event_metadata.erase(url)
			_save_event_metadata()
	if is_instance_valid(request):
		request.queue_free()
	_pump_event_dates()
	_check_event_expiry()

func _parse_event_page(html: String) -> Dictionary:
	# Prefer Event JSON-LD if the website supplies explicit start/end timestamps.
	var scripts := RegEx.new()
	scripts.compile('(?is)<script[^>]*type=["\u0027]application/ld\\+json["\u0027][^>]*>(.*?)</script>')
	for block in scripts.search_all(html):
		var value = JSON.parse_string(block.get_string(1))
		var dates := _find_structured_event(value)
		if not dates.is_empty():
			return dates
	# Current Divi event pages expose the event date in visible text, not the API.
	var strip_scripts := RegEx.new()
	strip_scripts.compile("(?is)<(script|style)[^>]*>.*?</\\1>")
	var visible := strip_scripts.sub(html, " ", true)
	var tags := RegEx.new()
	tags.compile("<[^>]+>")
	visible = _decode_text(tags.sub(visible, " ", true))
	var spaces := RegEx.new()
	spaces.compile("\\s+")
	visible = spaces.sub(visible, " ", true)
	var human_date := RegEx.new()
	human_date.compile("(?i)\\b(January|February|March|April|May|June|July|August|September|October|November|December) ([0-9]{1,2}),? ([0-9]{4})(?: ([0-9]{1,2}):([0-9]{2})\\s*(am|pm))?")
	var found := human_date.search(visible)
	if found == null:
		return {}
	var months := ["january", "february", "march", "april", "may", "june", "july", "august", "september", "october", "november", "december"]
	var hour := int(found.get_string(4))
	if not found.get_string(6).is_empty():
		hour = hour % 12 + (12 if found.get_string(6).to_lower() == "pm" else 0)
	var date := {"year": int(found.get_string(3)), "month": months.find(found.get_string(1).to_lower()) + 1, "day": int(found.get_string(2)), "hour": hour, "minute": int(found.get_string(5)), "second": 0}
	var local_start := Time.get_unix_time_from_datetime_dict(date)
	var start := local_start - PHOENIX_UTC_OFFSET
	# No advertised end time: retain through the end of that Phoenix calendar day.
	date["hour"] = 0
	date["minute"] = 0
	var end := Time.get_unix_time_from_datetime_dict(date) - PHOENIX_UTC_OFFSET + 86400
	return {"start": start, "end": end, "label": found.get_string(0), "end_inferred": true}

func _find_structured_event(value: Variant) -> Dictionary:
	if value is Array:
		for entry in value:
			var found := _find_structured_event(entry)
			if not found.is_empty():
				return found
	elif value is Dictionary:
		var type_text := str(value.get("@type", ""))
		if type_text.contains("Event") and value.has("startDate"):
			var start := _parse_event_timestamp(str(value.get("startDate", "")))
			var end := _parse_event_timestamp(str(value.get("endDate", "")))
			if start > 0:
				if end <= start:
					var local_date := Time.get_date_dict_from_unix_time(start + PHOENIX_UTC_OFFSET)
					end = Time.get_unix_time_from_datetime_dict(local_date) - PHOENIX_UTC_OFFSET + 86400
				return {"start": start, "end": end, "label": _format_event_time(start), "end_inferred": not value.has("endDate")}
		for child in value.values():
			if child is Array or child is Dictionary:
				var found := _find_structured_event(child)
				if not found.is_empty():
					return found
	return {}

func _parse_event_timestamp(value: String) -> int:
	var regex := RegEx.new()
	regex.compile("^([0-9]{4})-([0-9]{2})-([0-9]{2})(?:[T ]([0-9]{2}):([0-9]{2})(?::([0-9]{2})(?:\\.[0-9]+)?)?)?(Z|[+-][0-9]{2}:?[0-9]{2})?$")
	var found := regex.search(value.strip_edges())
	if found == null:
		return 0
	var date := {"year": int(found.get_string(1)), "month": int(found.get_string(2)), "day": int(found.get_string(3)), "hour": int(found.get_string(4)), "minute": int(found.get_string(5)), "second": int(found.get_string(6))}
	if int(date["month"]) < 1 or int(date["month"]) > 12 or int(date["day"]) < 1 or int(date["day"]) > 31 or int(date["hour"]) > 23 or int(date["minute"]) > 59:
		return 0
	var offset := PHOENIX_UTC_OFFSET
	var zone := found.get_string(7)
	if zone == "Z":
		offset = 0
	elif not zone.is_empty():
		var compact := zone.replace(":", "")
		offset = (int(compact.substr(1, 2)) * 3600 + int(compact.substr(3, 2)) * 60) * (-1 if zone.begins_with("-") else 1)
	return Time.get_unix_time_from_datetime_dict(date) - offset

func _format_event_time(start: int) -> String:
	var date := Time.get_datetime_dict_from_unix_time(start + PHOENIX_UTC_OFFSET)
	var months := ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
	var hour := int(date["hour"])
	return "%s %d, %d · %d:%02d %s" % [months[int(date["month"]) - 1], int(date["day"]), int(date["year"]), 12 if hour % 12 == 0 else hour % 12, int(date["minute"]), "PM" if hour >= 12 else "AM"]

func _event_is_upcoming(record: Dictionary, now: int) -> bool:
	var metadata: Dictionary = event_metadata.get(str(record.get("link", "")), {})
	return not metadata.is_empty() and int(metadata.get("end", 0)) > now

func _check_event_expiry() -> void:
	var signature := ""
	var now := int(Time.get_unix_time_from_system())
	for record in events_data:
		if record is Dictionary:
			var url := str(record.get("link", ""))
			signature += url + str(_event_is_upcoming(record, now)) + str(event_metadata.get(url, {})) + ";"
	signature += str(event_detail_active.size()) + events_last_error
	if signature != events_visible_signature:
		events_visible_signature = signature
		_refresh_events_view()

func _refresh_events_view() -> void:
	if is_instance_valid(title_label) and title_label.text == "Events":
		var old_scroll := main_scroll.scroll_vertical
		show_events(false)
		_restore_event_scroll.call_deferred(old_scroll)

func _restore_event_scroll(position_y: int) -> void:
	if is_instance_valid(title_label) and title_label.text == "Events":
		main_scroll.scroll_vertical = position_y

func show_events(refresh: bool = true) -> void:
	_clear("Events")
	_add_page_header("Events", "Good people. Good times. Real connection.", "events", "")
	if refresh:
		_refresh_events()
	var upcoming: Array = []
	var unknown: Array = []
	var now := int(Time.get_unix_time_from_system())
	for record in events_data:
		if not record is Dictionary or record.has("local_image"):
			continue
		var url := str(record.get("link", ""))
		if _event_is_upcoming(record, now):
			upcoming.append(record)
		elif not event_metadata.has(url):
			unknown.append(record)
	upcoming.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(event_metadata.get(str(a.get("link", "")), {}).get("start", 0)) < int(event_metadata.get(str(b.get("link", "")), {}).get("start", 0))
	)
	content.add_child(_ui_label("Upcoming at The Spot", 20, TEXT))
	if upcoming.is_empty():
		var message := "Checking event dates..." if events_refreshing or not event_detail_active.is_empty() else "No upcoming events are currently listed."
		content.add_child(_ui_label(message, 14, MUTED))
	for record in upcoming:
		_add_live_event_card(record, true)
	if not unknown.is_empty() and event_detail_active.is_empty() and not events_refreshing:
		content.add_child(_ui_label("Date to be confirmed", 18, TEXT))
		for record in unknown:
			_add_live_event_card(record, false)
	if not events_last_error.is_empty():
		content.add_child(_ui_label(events_last_error, 13, MUTED))
	content.add_child(_ui_action("Refresh Events", _refresh_events.bind(true)))

func _add_live_event_card(record: Dictionary, confirmed: bool) -> void:
	var title_data = record.get("title", {})
	var title := _decode_text(str(title_data.get("rendered", "Event"))) if title_data is Dictionary else "Event"
	var url := str(record.get("link", ""))
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _ui_style(CARD, 12, 1, 14))
	content.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var embedded = record.get("_embedded", {})
	if embedded is Dictionary:
		var media = embedded.get("wp:featuredmedia", [])
		if media is Array and not media.is_empty() and media[0] is Dictionary:
			var image_url := str(media[0].get("source_url", ""))
			if not image_url.is_empty():
				var image := TextureRect.new()
				image.custom_minimum_size.y = 245
				image.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				image.set_meta("event_poster", true)
				image.resized.connect(_fit_event_poster.bind(image))
				image.stretch_mode = TextureRect.STRETCH_SCALE
				image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				box.add_child(image)
				_load_product_image(image_url, image)
	box.add_child(_ui_label(title, 21, TEXT))
	var dates: Dictionary = event_metadata.get(url, {})
	box.add_child(_ui_label(str(dates.get("label", "Date to be confirmed")), 14, GOLD))
	if not confirmed:
		box.add_child(_ui_label("Check the website or contact The Spot to confirm this event's date.", 13, MUTED))
	if not url.is_empty():
		box.add_child(_ui_action("View Event   ›", _open_more_link.bind(url)))

func _fit_event_poster(poster: TextureRect) -> void:
	if is_instance_valid(poster) and poster.texture != null and poster.size.x > 0:
		var dimensions := poster.texture.get_size()
		if dimensions.x > 0:
			var desired_height := ceilf(poster.size.x * dimensions.y / dimensions.x)
			if absf(poster.custom_minimum_size.y - desired_height) > 0.5:
				poster.custom_minimum_size.y = desired_height

func _configure_scroll_node(node: Node) -> void:
	if is_instance_valid(main_scroll) and main_scroll.is_ancestor_of(node) and node is Control:
		if node is Label or node is TextureRect or node is ColorRect:
			node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		else:
			node.mouse_filter = Control.MOUSE_FILTER_PASS
		if node is BaseButton:
			node.mouse_force_pass_scroll_events = true


func _configure_scroll_branch(node: Node) -> void:
	_configure_scroll_node(node)
	for child in node.get_children():
		_configure_scroll_branch(child)


func _input(event: InputEvent) -> void:
	if not is_instance_valid(main_scroll) or not main_scroll.visible:
		return
	# Leave the opening screen and modal popups to their own controls.
	if get_node_or_null("OpeningSplash") != null:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			touch_scroll_velocity = 0.0
			touch_scroll_tracking = main_scroll.get_global_rect().has_point(event.position)
			touch_scroll_dragging = false
			touch_scroll_index = event.index if touch_scroll_tracking else -1
			touch_scroll_start_y = event.position.y
			touch_scroll_start_value = main_scroll.scroll_vertical
			touch_scroll_pressed_button = null
			touch_scroll_button_disabled_by_drag = false
			if touch_scroll_tracking:
				touch_scroll_pressed_button = _get_scroll_button_at(
					get_viewport().gui_get_hovered_control()
				)
		elif touch_scroll_tracking and event.index == touch_scroll_index:
			if touch_scroll_dragging:
				touch_scroll_velocity = clampf(touch_scroll_velocity, -2400.0, 2400.0)
			else:
				touch_scroll_velocity = 0.0
			if touch_scroll_button_disabled_by_drag and is_instance_valid(touch_scroll_pressed_button):
				call_deferred("_restore_touch_scroll_button", touch_scroll_pressed_button)
			touch_scroll_tracking = false
			touch_scroll_dragging = false
			touch_scroll_index = -1
			touch_scroll_pressed_button = null
			touch_scroll_button_disabled_by_drag = false
	elif event is InputEventScreenDrag and touch_scroll_tracking and event.index == touch_scroll_index:
		var drag_distance: float = touch_scroll_start_y - event.position.y
		if not touch_scroll_dragging and absf(drag_distance) >= main_scroll.scroll_deadzone:
			touch_scroll_dragging = true
			if is_instance_valid(touch_scroll_pressed_button) and not touch_scroll_pressed_button.disabled:
				touch_scroll_pressed_button.disabled = true
				touch_scroll_button_disabled_by_drag = true
		if touch_scroll_dragging:
			var input_velocity: float = -event.velocity.y
			if absf(input_velocity) < 1.0:
				input_velocity = -event.relative.y / maxf(get_process_delta_time(), 1.0 / 120.0)
			touch_scroll_velocity = clampf(input_velocity, -2400.0, 2400.0)
			var bar := main_scroll.get_v_scroll_bar()
			var max_value := maxf(bar.min_value, bar.max_value - bar.page)
			bar.value = clampf(touch_scroll_start_value + drag_distance, bar.min_value, max_value)
			get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if touch_scroll_tracking or absf(touch_scroll_velocity) < 18.0:
		if absf(touch_scroll_velocity) < 18.0:
			touch_scroll_velocity = 0.0
		return
	if not is_instance_valid(main_scroll) or not main_scroll.visible:
		touch_scroll_velocity = 0.0
		return
	var bar := main_scroll.get_v_scroll_bar()
	var max_value := maxf(bar.min_value, bar.max_value - bar.page)
	var before := bar.value
	bar.value = clampf(before + touch_scroll_velocity * delta, bar.min_value, max_value)
	if is_equal_approx(before, bar.value):
		touch_scroll_velocity = 0.0
	else:
		touch_scroll_velocity *= exp(-7.0 * delta)


func _get_scroll_button_at(control: Control) -> BaseButton:
	var current: Node = control
	while current != null and current != main_scroll:
		if current is BaseButton:
			return current
		current = current.get_parent()
	return null


func _restore_touch_scroll_button(button: BaseButton) -> void:
	if is_instance_valid(button):
		button.disabled = false
