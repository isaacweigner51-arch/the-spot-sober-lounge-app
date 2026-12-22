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
const IOS_VERSION_CODE := 8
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
var _spot_page_tween: Tween
var _spot_page_name := ""
var _spot_page_tab := ""
const SPOT_NAV_ORDER := ["Home", "Meetings", "My Spot", "Events", "More"]
var events_request: HTTPRequest
var events_data: Array = []
var event_schedule_cache: Dictionary = {}
var event_metadata: Dictionary = {}
const SpotWebsiteEvents = preload("res://scripts/spot_website_events.gd")
var website_events: Array = []
var website_events_request: HTTPRequest
var event_detail_queue: Array = []
var event_detail_active: Dictionary = {}
var events_feed_pending: Array = []
var events_feed_page := 1
var events_refreshing := false
var events_last_refresh_ticks := -1
var events_last_error := ""
var events_visible_signature := ""
var _spot_website_events_loading := false
var _spot_website_events_error := ""
var _spot_event_query := ""
var _spot_event_range := "All upcoming"
var _spot_event_results: VBoxContainer
var _spot_event_status: Label
var _spot_event_saved_button: Button
var _spot_event_search_timer: Timer
var _spot_event_render_signature := ""
var _spot_home_event_box: VBoxContainer
var _spot_home_event_signature := ""
var _spot_home_meetings_box: VBoxContainer
var _spot_home_meetings_signature := ""
var _spot_meetings_loading := false
var _spot_meetings_error := ""
var _spot_meetings_status: Label
var _spot_meeting_cache_caption: Label
var _spot_meeting_filter_panel: PanelContainer
var _spot_meeting_filter_button: Button
var _spot_meeting_day_picker: OptionButton
var _spot_meeting_today_button: Button
var _spot_meeting_week_button: Button
var _spot_meeting_filters_open := false
var _spot_event_origin := "Events"
var _spot_event_return_scroll := 0
var _spot_meeting_return_scroll := 0
var _spot_reduce_motion := false
var _spot_page_build_serial := 0
var meetings_last_updated := ""
var shell_safe_root: MarginContainer
var shell_bottom_fill: Panel
var shell_margin: MarginContainer
var membership_request: HTTPRequest
var meetings_request: HTTPRequest
var meetings_html: String = ""
var meetings_data: Array = []
var selected_meeting_day: String = ""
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


const PERSONAL_PATH := "user://spot_personal_v1.json"
const WEEKDAYS := ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
var saved_meetings: Dictionary = {}
var saved_events: Dictionary = {}
var recovery_date := ""
var recovery_reflection := ""
var spot_reflection := ""
var anniversary_celebrations := true
var last_anniversary_seen := ""
var opening_complete := false
var anniversary_overlay: Control
var meeting_query := ""
var meeting_fellowship := "All fellowships"
var meeting_time_filter := "Any time"
var meeting_format_filter := "Any format"
var meeting_results: VBoxContainer
var saved_meetings_button: Button
var personal_search_timer: Timer
var schedule_saved_at := 0
var saved_events_view_signature := ""
const SPOT_SUPABASE_URL := "https://miozjxjugcddehnefojz.supabase.co"
const SPOT_SUPABASE_PUBLISHABLE_KEY := "sb_publishable_wxnVTgN99MJr1fdk-hGm5g_TbCgeLis"
var spot_stories: Array = []
var stories_read_request: HTTPRequest
var stories_submit_request: HTTPRequest
var stories_loading := false
var stories_loaded := false
const STORIES_PAGE_SIZE := 10
var stories_has_more := false
var stories_appending := false
var stories_cursor_date := ""
var stories_cursor_id := ""
var stories_view_generation := 0
var stories_return_scroll := 0
var stories_error := ""
var stories_notice := ""
var story_submitting := false
var story_submit_error := ""
var story_draft_name := ""
var story_draft_body := ""
var story_form_status: Label
const SPOT_TESTIMONIALS_ENDPOINT := SPOT_SUPABASE_URL + "/functions/v1/spot-testimonials"
const SPOT_ABUSE_EMAIL := "walkingfreeagain@gmail.com"
var story_installation_token := ""
var story_submission_id := ""
var story_moderation_consent := false
var stories_safety_request: HTTPRequest
var stories_safety_busy := false
var stories_safety_action := ""
var stories_safety_record: Dictionary = {}
var event_details_record: Dictionary = {}
var _spot_push := preload("res://scripts/spot_push.gd").new()
const SpotRecoveryTools = preload("res://scripts/spot_recovery_tools.gd")
var _spot_tools := SpotRecoveryTools.new()
var _spot_log_week := ""
var _spot_log_notice := ""
var _spot_contact_notice := ""
var _spot_log_form_origin := "Meeting Log"
var _spot_log_form_scroll := 0
var _spot_log_form_meeting: Dictionary = {}
var _spot_log_form_entry: Dictionary = {}


func _ready() -> void:
	add_child(_spot_push)
	selected_meeting_day = WEEKDAYS[int(_phoenix_date().weekday)]
	_load_personal_data()
	_spot_tools.load_data()
	_spot_community_start()
	shop_request = HTTPRequest.new()
	add_child(shop_request)
	shop_request.request_completed.connect(_on_shop_request_completed)

	events_request = HTTPRequest.new()
	events_request.timeout = 15.0
	add_child(events_request)
	events_request.request_completed.connect(_on_events_request_completed)
	website_events_request = HTTPRequest.new()
	website_events_request.timeout = 15.0
	website_events_request.body_size_limit = 2 * 1024 * 1024
	add_child(website_events_request)
	website_events_request.request_completed.connect(_on_website_events_received)


	membership_request = HTTPRequest.new()
	add_child(membership_request)
	membership_request.request_completed.connect(_on_membership_request_completed)

	meetings_request = HTTPRequest.new()
	meetings_request.timeout = 15.0
	add_child(meetings_request)
	meetings_request.request_completed.connect(_on_meetings_request_completed)

	update_request = HTTPRequest.new()
	update_request.timeout = 8.0
	add_child(update_request)
	update_request.request_completed.connect(_on_update_request_completed)

	_load_cached_live_data()
	_load_event_metadata()
	_load_website_events_cache()
	_spot_meetings_loading = true
	_build_shell()
	_setup_background_music()
	show_home()
	_show_opening_screen()
	_spot_refresh_meetings()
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
	photo.texture = _spot_texture("res://assets/spot_opening.png")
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
	logo.texture = _spot_texture("res://assets/Spotlogo.png")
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
	tagline_style.bg_color = Color("#460B16")
	tagline_style.border_color = Color("#8D3A4C")
	tagline_style.set_border_width_all(1)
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
	tagline_label.add_theme_color_override("font_color", TEXT)
	tagline_label.add_theme_color_override("font_outline_color", Color("#3A080E"))
	tagline_label.add_theme_constant_override("outline_size", 0)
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
		TEXT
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
		Color("#23080E")
	)
	enter_button.add_theme_constant_override("outline_size", 0)

	var normal_style := StyleBoxFlat.new()
	normal_style.bg_color = CARD
	normal_style.border_color = Color("#8D3A4C")
	normal_style.set_border_width_all(1)
	normal_style.set_corner_radius_all(14)
	normal_style.shadow_color = Color(0, 0, 0, 0.35)
	normal_style.shadow_size = 2
	normal_style.shadow_offset = Vector2.ZERO
	enter_button.add_theme_stylebox_override(
		"normal",
		normal_style
	)

	var hover_style := normal_style.duplicate() as StyleBoxFlat
	hover_style.bg_color = Color("#5B1423")
	hover_style.border_color = Color("#A8783F")
	hover_style.shadow_color = Color(0, 0, 0, 0.35)
	hover_style.shadow_size = 2
	enter_button.add_theme_stylebox_override(
		"hover",
		hover_style
	)
	enter_button.add_theme_stylebox_override(
		"focus",
		hover_style
	)

	var pressed_style := normal_style.duplicate() as StyleBoxFlat
	pressed_style.bg_color = Color("#741326")
	pressed_style.border_color = Color("#A8783F")
	pressed_style.shadow_size = 1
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

	await enter_button.pressed
	_start_background_music()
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
	opening_complete = true
	_maybe_show_anniversary.call_deferred()
	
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
	var bg_image = _spot_texture("res://assets/freedom.jpeg")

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

	# Keep the navigation and background still while the page content moves.
	var page_frame := Control.new()
	page_frame.name = "PageMotionFrame"
	page_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page_frame.mouse_filter = Control.MOUSE_FILTER_PASS
	page_frame.clip_contents = true
	root.add_child(page_frame)

	var scroll := ScrollContainer.new()
	main_scroll = scroll
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.scroll_deadzone = 12
	page_frame.add_child(scroll)
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	shell_margin = MarginContainer.new()
	shell_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shell_margin.add_theme_constant_override("margin_top", 14)
	shell_margin.add_theme_constant_override("margin_bottom", 20)
	shell_margin.add_child(content)
	scroll.add_child(shell_margin)
	_update_content_width()

	nav = HBoxContainer.new()
	nav.custom_minimum_size.y = 72
	nav.alignment = BoxContainer.ALIGNMENT_CENTER
	nav.add_theme_constant_override("separation", 0)
	var nav_panel := PanelContainer.new()
	var nav_background := _ui_style(Color("#310B14"), 0, 0, 0)
	nav_background.border_width_top = 1
	nav_background.border_color = Color("#67303D")
	nav_panel.add_theme_stylebox_override("panel", nav_background)
	root.add_child(nav_panel)
	nav_panel.add_child(nav)

	_nav_button("Home", show_home)
	_nav_button("Meetings", show_meetings)
	_nav_button("My Spot", show_my_spot)
	_nav_button("Events", show_events)
	_nav_button("More", show_more)
	get_tree().node_added.connect(_configure_scroll_node)
	_configure_scroll_branch(shell_margin)

func _nav_button(label: String, action: Callable) -> void:
	var button := Button.new()
	button.toggle_mode = true
	button.button_group = nav_button_group
	button.set_meta("page", label)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0, 72)
	button.tooltip_text = label
	var normal := _ui_style(Color(0, 0, 0, 0), 0, 0, 0)
	var active := _ui_style(Color("#4A1020"), 8, 1, 0)
	active.border_color = Color("#C5A25B")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", active)
	button.add_theme_stylebox_override("pressed", active)
	button.add_theme_stylebox_override("hover_pressed", active)
	button.add_theme_stylebox_override("focus", active)
	var stack := VBoxContainer.new()
	stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 5)
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(stack)
	var icon: NavIcon = MySpotIcon.new() if label == "My Spot" else NavIcon.new()
	icon.setup(label.to_lower())
	icon.custom_minimum_size = Vector2(25, 25)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	stack.add_child(icon)
	var caption := _ui_label(label, 11, MUTED)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(caption)
	button.pressed.connect(action)
	nav.add_child(button)

func _clear(page_title: String) -> void:
	_spot_page_build_serial += 1
	var next_tab := _spot_navigation_tab(page_title)
	var changed := page_title != _spot_page_name or next_tab != _spot_page_tab
	if changed:
		_spot_reset_page_scroll()
		_spot_transition_page(page_title, next_tab)
	_spot_page_name = page_title
	_spot_page_tab = next_tab
	_cancel_product_images()
	title_label.text = page_title
	title_label.visible = false
	for child in content.get_children():
		content.remove_child(child)
		child.queue_free()
	main_scroll.scroll_vertical = 0
	bg.modulate = Color.WHITE
	_sync_navigation(page_title)

func _spot_reset_page_scroll() -> void:
	touch_scroll_velocity = 0.0
	touch_scroll_tracking = false
	touch_scroll_dragging = false
	touch_scroll_index = -1
	if is_instance_valid(touch_scroll_pressed_button) and touch_scroll_button_disabled_by_drag:
		_restore_touch_scroll_button(touch_scroll_pressed_button)
	touch_scroll_pressed_button = null
	touch_scroll_button_disabled_by_drag = false

func _spot_transition_page(next_page: String, next_tab: String) -> void:
	# Repeated taps can interrupt this tween; never queue page changes or lock input.
	if _spot_page_tween != null and _spot_page_tween.is_valid():
		_spot_page_tween.kill()
	main_scroll.position.x = 0.0
	main_scroll.modulate = Color.WHITE
	if _spot_page_name.is_empty() or _spot_reduce_motion:
		return
	var previous_index := SPOT_NAV_ORDER.find(_spot_page_tab)
	var next_index := SPOT_NAV_ORDER.find(next_tab)
	var direction := 1.0
	if previous_index != next_index:
		direction = 1.0 if next_index > previous_index else -1.0
	elif next_page == next_tab or next_page == "Welcome Home":
		direction = -1.0
	elif _spot_page_name in ["Event Details", "Meeting Details", "Testimonial"]:
		direction = -1.0
	main_scroll.position.x = 16.0 * direction
	main_scroll.modulate.a = 0.78
	_spot_page_tween = main_scroll.create_tween()
	_spot_page_tween.set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_spot_page_tween.tween_property(main_scroll, "position:x", 0.0, 0.23)
	_spot_page_tween.tween_property(main_scroll, "modulate:a", 1.0, 0.20)

func _add_page_header(page_title: String, subtitle_text: String, icon_name: String, _badge_text: String) -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _ui_style(Color("#5B0715"), 12, 1, 14))
	content.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	panel.add_child(row)
	if icon_name == "home":
		var logo := TextureRect.new()
		logo.texture = _spot_texture("res://assets/Spotlogo.png")
		logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		logo.custom_minimum_size = Vector2(52, 52)
		row.add_child(logo)
	else:
		var icon: NavIcon = MySpotIcon.new() if icon_name == "my spot" else NavIcon.new()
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
	if _spot_reduce_motion:
		panel.modulate.a = 1.0
		panel.scale = Vector2.ONE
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

	var brand_panel := PanelContainer.new()
	brand_panel.add_theme_stylebox_override("panel", _ui_style(CARD, 12, 1, 8))
	content.add_child(brand_panel)
	var brand_box := VBoxContainer.new()
	brand_box.add_theme_constant_override("separation", 4)
	brand_panel.add_child(brand_box)
	var hero := PanelContainer.new()
	hero.clip_contents = true
	hero.custom_minimum_size.y = 230
	hero.add_theme_stylebox_override("panel", _ui_style(Color("#21050B"), 8, 0, 0))
	brand_box.add_child(hero)
	var photo := TextureRect.new()
	photo.texture = _spot_texture("res://assets/spot_opening.png")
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
	logo.texture = _spot_texture("res://assets/Spotlogo.png")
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
	more_feature_style.set_border_width_all(0)
	more_feature_style.border_width_left = 0
	more_feature_style.set_corner_radius_all(12)
	more_feature_style.shadow_color = Color(0, 0, 0, 0.75)
	more_feature_style.shadow_size = 0
	more_feature_style.shadow_offset = Vector2(0, 1)
	more_feature_style.content_margin_left = 6
	more_feature_style.content_margin_right = 6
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

	more_feature.reparent(brand_box)
	var quick := HBoxContainer.new()
	quick.add_theme_constant_override("separation", 8)
	content.add_child(quick)
	quick.add_child(_ui_action("Today's Meetings", _spot_open_today))
	quick.add_child(_ui_action("Explore Events", show_events))
	_add_personal_home_card()
	var date := _phoenix_date()
	var days := ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
	var today: String = days[int(date["weekday"])]
	_build_today_at_spot_card(today)
	_spot_home_event_box = _ui_text_card("Next at The Spot", "")
	_spot_home_event_signature = ""
	_spot_update_home_event()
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

func _build_today_at_spot_card(_today: String) -> void:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _ui_style(Color("#21050B"), 12, 1, 12))
	content.add_child(panel)
	_spot_home_meetings_box = VBoxContainer.new()
	_spot_home_meetings_box.add_theme_constant_override("separation", 10)
	panel.add_child(_spot_home_meetings_box)
	_spot_home_meetings_signature = ""
	_spot_update_home_meetings()

func _spot_open_today() -> void:
	_spot_meeting_filters_open = false
	selected_meeting_day = WEEKDAYS[int(_phoenix_date().weekday)]
	meeting_query = ""
	meeting_fellowship = "All fellowships"
	meeting_time_filter = "Any time"
	meeting_format_filter = "Any format"
	show_meetings()

func _spot_update_home_meetings() -> void:
	if not is_instance_valid(title_label) or title_label.text != "Welcome Home" or not is_instance_valid(_spot_home_meetings_box):
		return
	var now := int(Time.get_unix_time_from_system())
	var date := Time.get_datetime_dict_from_unix_time(now + PHOENIX_UTC_OFFSET)
	var today: String = WEEKDAYS[int(date.weekday)]
	var records: Array = []
	for meeting in meetings_data:
		if meeting is Dictionary and str(meeting.get("day", "")) == today:
			records.append(meeting)
	records.sort_custom(func(a: Dictionary, b: Dictionary): return _meeting_minutes(a) < _meeting_minutes(b))
	var next: Dictionary = {}
	var minutes_now := int(date.hour) * 60 + int(date.minute)
	for meeting in records:
		if _meeting_minutes(meeting) >= minutes_now:
			next = meeting
			break
	var signature := JSON.stringify([today, date.day, records, next, _spot_meetings_loading, _spot_meetings_error])
	if signature == _spot_home_meetings_signature:
		return
	_spot_home_meetings_signature = signature
	var box := _spot_home_meetings_box
	_spot_clear_children(box)
	box.add_child(_ui_label("Today at The Spot", 20, TEXT))
	box.add_child(_ui_label(today + " · " + _spot_short_date(now) + " · Phoenix time", 13, GOLD))
	if records.is_empty():
		var message := "Loading today's schedule…" if _spot_meetings_loading else ("Meeting schedule unavailable. Try refreshing." if not _spot_meetings_error.is_empty() and meetings_data.is_empty() else "No meetings scheduled today.")
		box.add_child(_ui_label(message, 14, MUTED))
	elif not next.is_empty():
		box.add_child(_ui_label("Next scheduled today", 13, GOLD))
		box.add_child(_ui_meeting_row(next, false))
		box.add_child(_ui_action("Meeting Details   ›", show_meeting_details.bind(next, "home")))
		if records.size() > 1:
			box.add_child(_ui_label("Other meetings today", 13, MUTED))
			for meeting in records:
				if meeting != next:
					box.add_child(_ui_meeting_row(meeting, false))
	else:
		box.add_child(_ui_label("Today's listed start times have passed.", 14, MUTED))
		for meeting in records:
			box.add_child(_ui_meeting_row(meeting, false))
	box.add_child(_ui_action("View Today's Schedule   ›", _spot_open_today))

func _spot_update_home_event() -> void:
	if not is_instance_valid(title_label) or title_label.text != "Welcome Home" or not is_instance_valid(_spot_home_event_box):
		return
	var now := int(Time.get_unix_time_from_system())
	var records := _spot_upcoming_events(now)
	var record: Dictionary = records[0] if not records.is_empty() else {}
	var dates: Dictionary = event_metadata.get(str(record.get("link", "")), {})
	var signature := JSON.stringify([record, dates, _spot_events_pending(), _spot_event_warning()])
	if signature == _spot_home_event_signature:
		return
	_spot_home_event_signature = signature
	var box := _spot_home_event_box
	_spot_clear_children(box)
	box.add_child(_ui_label("Next at The Spot", 20, TEXT))
	if not record.is_empty():
		box.add_child(_spot_event_preview(record, dates))
		if int(dates.get("start", 0)) < now:
			box.add_child(_ui_label("Published start time has passed. Check the event details.", 12, MUTED))
		box.add_child(_ui_action("Event Details   ›", show_event_details.bind(record)))
	else:
		var message := "Checking upcoming gatherings…" if _spot_events_pending() else ("Event listings could not be refreshed." if not _spot_event_warning().is_empty() else "New gatherings will appear as they're posted.")
		box.add_child(_ui_label(message, 14, MUTED))
	box.add_child(_ui_action("Explore All Events   ›", show_events))

func _spot_event_preview(record: Dictionary, dates: Dictionary) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var start := int(dates.get("start", 0))
	if start > 0:
		var date := Time.get_datetime_dict_from_unix_time(start + PHOENIX_UTC_OFFSET)
		var badge := PanelContainer.new()
		badge.custom_minimum_size = Vector2(64, 70)
		badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		badge.add_theme_stylebox_override("panel", _ui_style(Color("#C5A25B"), 9, 0, 7))
		var stamp := VBoxContainer.new()
		stamp.alignment = BoxContainer.ALIGNMENT_CENTER
		stamp.add_theme_constant_override("separation", 1)
		badge.add_child(stamp)
		var month := _ui_label(_spot_month_name(int(date.month)).substr(0, 3).to_upper(), 12, Color("#260A10"))
		month.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stamp.add_child(month)
		var day := _ui_label(str(date.day), 25, Color("#260A10"))
		day.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stamp.add_child(day)
		row.add_child(badge)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(words)
	words.add_child(_ui_label(_spot_event_title(record), 18, TEXT))
	words.add_child(_ui_label(str(dates.get("label", "Date to be confirmed")), 13, GOLD))
	return row

func _spot_short_date(stamp: int) -> String:
	var date := Time.get_datetime_dict_from_unix_time(stamp + PHOENIX_UTC_OFFSET)
	return _spot_month_name(int(date.month)).substr(0, 3) + " " + str(date.day)

func _spot_month_name(month: int) -> String:
	return ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"][clampi(month - 1, 0, 11)]

func _spot_clear_children(parent: Node) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()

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
	if not selected_meeting_day in ["Any day"] + WEEKDAYS:
		selected_meeting_day = WEEKDAYS[int(_phoenix_date().weekday)]
	_add_page_header("Meetings", "Find a meeting at The Spot.", "meetings", "")
	_add_meeting_filters()
	_spot_meetings_status = _ui_label("", 12, MUTED)
	content.add_child(_spot_meetings_status)
	meeting_results = VBoxContainer.new()
	meeting_results.add_theme_constant_override("separation", 8)
	content.add_child(meeting_results)
	_spot_meeting_cache_caption = _ui_label(_offline_schedule_caption(), 12, MUTED)
	content.add_child(_spot_meeting_cache_caption)
	# The searchable schedule always comes before the printed flyer.
	preload("res://scripts/spot_flyers.gd").add_to(content, "meetings")
	_spot_update_meeting_status()
	_update_meeting_results()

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
	community.add_child(_more_action_button("i", "Community Updates", "News and announcements from The Spot.", show_community_updates))
	community.add_child(_more_action_button("♥", "Testimonials", "What The Spot means to our community.", show_our_stories))
	community.add_child(_more_action_button("V", "VIP Membership", "Member perks, event access, and more.", show_vip))
	community.add_child(_more_action_button("▶", "On the Spot Podcast", "Conversations from the community.", _open_more_link.bind("https://www.youtube.com/@thespotsoberlounge1079")))
	var visit := _more_group("SHOP & VISIT")
	visit.add_child(_more_action_button("shop", "Shop The Spot", "Wear the message. Support the mission.", show_shop))
	visit.add_child(_more_action_button("⌖", "Contact & Location", "Get in touch and find us.", _show_contact_location))
	visit.add_child(_more_action_button("⌂", "Visit Our Website", "Explore the complete Spot website.", _open_more_link.bind("https://thespotlounge.com/")))
	var settings := _more_group("APP SETTINGS")
	_add_anniversary_toggle(settings)
	_add_background_music_control()
	var music_control := content.get_child(content.get_child_count() - 1)
	music_control.reparent(settings)
	_add_setting_toggle(settings, "Reduce navigation motion", _spot_reduce_motion, _spot_set_reduced_motion)
	var push_start := settings.get_child_count()
	_spot_push.add_controls(settings)
	for index in range(push_start, settings.get_child_count()):
		var control := settings.get_child(index)
		if control is Label:
			control.add_theme_color_override("font_color", MUTED)
		elif control is Button:
			control.add_theme_stylebox_override("normal", _ui_style(Color("#5B0715"), 9, 1, 8))
			control.add_theme_color_override("font_color", GOLD)
			control.add_theme_font_size_override("font_size", 14)
			control.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	settings.add_child(_more_action_button("i", "Privacy Policy", "", _open_more_link.bind("https://isaacweigner51-arch.github.io/the-spot-sober-lounge-app/docs/index.html")))
	settings.add_child(_more_action_button("↻", "Check for Updates", "", _check_for_app_update.bind(true)))
	var version := ANDROID_VERSION_NAME if OS.get_name() != "iOS" else IOS_VERSION_NAME
	content.add_child(_ui_label("The Spot Sober Lounge · " + version, 12, MUTED))

func _spot_set_reduced_motion(enabled: bool) -> void:
	_spot_reduce_motion = enabled
	_save_personal_data()

func _more_group(group_title: String) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.set_meta("spot_scroll_decoration", true)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _ui_style(Color("#24070D"), 12, 1, 10))
	content.add_child(panel)
	var box := VBoxContainer.new()
	box.set_meta("spot_scroll_decoration", true)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 9)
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
	var icon := _ui_label("" if icon_text in ["▶", "shop", "♥"] else icon_text, 24, GOLD)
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
	if icon_text == "♥":
		# Draw the heart directly; no installed font or emoji glyph is required.
		icon.draw.connect(func():
			var points := PackedVector2Array()
			var center := icon.size * 0.5
			for index in range(64):
				var angle := TAU * float(index) / 64.0
				var x := 16.0 * pow(sin(angle), 3)
				var y := 13.0 * cos(angle) - 5.0 * cos(2.0 * angle) - 2.0 * cos(3.0 * angle) - cos(4.0 * angle)
				points.append(center + Vector2(x, -y) * 0.65)
			icon.draw_colored_polygon(points, GOLD)
		)
		icon.resized.connect(icon.queue_redraw)
	if icon_text == "shop":
		icon.draw.connect(func():
			var center := icon.size * 0.5
			icon.draw_rect(Rect2(center + Vector2(-8, -4), Vector2(16, 17)), GOLD, false, 2, true)
			icon.draw_arc(center + Vector2(0, -4), 5, PI, TAU, 20, GOLD, 2, true)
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
	portrait.texture = _spot_texture("res://assets/thespotfounderscorrected.png")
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
	preload("res://scripts/spot_flyers.gd").add_to(content, "shop")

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
		product_image.texture = _spot_texture("res://assets/Spotlogo.png")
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
		
func _load_product_image(url: String, target: TextureRect, alternatives: Array[String] = []) -> void:
	if not is_instance_valid(target) or url.is_empty():
		return
	# Each target has a revision, so a slower photo cannot overwrite a new selection.
	var revision := int(target.get_meta("image_revision", 0)) + 1
	target.set_meta("image_revision", revision)
	product_image_queue.append({"url": url, "target": weakref(target), "revision": revision, "alternatives": alternatives.duplicate()})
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
	if is_instance_valid(product_image_timer) and _spot_decode_thread == null:
		product_image_timer.stop()


func _image_target_is_current(target: Variant, record: Dictionary) -> bool:
	return is_instance_valid(target) and target.is_inside_tree() and not target.is_queued_for_deletion() and int(target.get_meta("image_revision", 0)) == int(record["revision"])


func _retry_image_or_finish(record: Dictionary, retry_network: bool = false) -> void:
	var target: Variant = record["target"].get_ref()
	if not _image_target_is_current(target, record):
		return
	record.erase("request")
	record.erase("from_cache")
	if retry_network:
		# Corrupt cached bytes are never allowed to prevent a new download.
		record["skip_cache"] = true
		product_image_queue.push_front(record)
		return
	var alternatives: Array = record.get("alternatives", [])
	if not alternatives.is_empty():
		record["url"] = str(alternatives.pop_front())
		record["alternatives"] = alternatives
		record.erase("skip_cache")
		record.erase("cache_path")
		product_image_queue.push_front(record)
		return
	if target.has_meta("event_poster"):
		_set_event_flyer_status(target, false)


func _pump_product_images() -> void:
	_spot_finish_image_decode()
	if _spot_decode_thread != null:
		return
	if product_image_queue.is_empty():
		if product_image_active.is_empty():
			product_image_timer.stop()
		return
	# Only one download/decode at a time. Cached images also process one per tick.
	if not product_image_active.is_empty():
		return
	var record: Dictionary = product_image_queue.pop_front()
	var target: Variant = record["target"].get_ref()
	if not _image_target_is_current(target, record):
		return
	var url: String = record["url"]
	# Version event artwork independently of historical Shop caches. This also
	# avoids reusing an invalid response from the previous event-image build.
	var cache_path := "user://event_flyer_v2_" + url.sha256_text() + ".cache" if target.has_meta("event_poster") else "user://shop_image_" + str(url.hash()) + ".cache"
	record["cache_path"] = cache_path
	record["from_cache"] = false
	if not bool(record.get("skip_cache", false)) and FileAccess.file_exists(cache_path):
		var cached := FileAccess.open(cache_path, FileAccess.READ)
		if cached != null and cached.get_length() > 0 and cached.get_length() <= 8 * 1024 * 1024:
			record["from_cache"] = true
			_apply_product_image_bytes(cached.get_buffer(cached.get_length()), target, record)
			return
	var request := HTTPRequest.new()
	request.use_threads = true
	request.timeout = 12.0
	request.body_size_limit = 8 * 1024 * 1024
	add_child(request)
	var request_id := request.get_instance_id()
	record["request"] = request
	product_image_active[request_id] = record
	request.request_completed.connect(_on_product_image_loaded.bind(request_id))
	if request.request(url) != OK:
		product_image_active.erase(request_id)
		request.queue_free()
		_retry_image_or_finish(record)


func _on_product_image_loaded(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray, request_id: int) -> void:
	if not product_image_active.has(request_id):
		return
	var record: Dictionary = product_image_active[request_id]
	product_image_active.erase(request_id)
	var request: HTTPRequest = record["request"]
	request.queue_free()
	record.erase("request")
	var target: Variant = record["target"].get_ref()
	if not _image_target_is_current(target, record):
		return
	if result == HTTPRequest.RESULT_SUCCESS and response_code >= 200 and response_code < 300:
		# Validate in the existing worker before committing bytes to disk.
		_apply_product_image_bytes(body, target, record)
	else:
		_retry_image_or_finish(record)


func _apply_product_image_bytes(body: PackedByteArray, target: TextureRect, record: Dictionary) -> void:
	if not _image_target_is_current(target, record):
		return
	if body.is_empty() or body.size() > 8 * 1024 * 1024 or _spot_decode_thread != null:
		_retry_image_or_finish(record, bool(record.get("from_cache", false)))
		return
	_spot_decode_target = weakref(target)
	_spot_decode_revision = int(target.get_meta("image_revision", 0))
	_spot_decode_record = record
	_spot_decode_bytes = body
	var maximum := 128 if target.has_meta("shop_thumbnail") else 1024
	_spot_decode_thread = Thread.new()
	var error := _spot_decode_thread.start(_spot_decode_image.bind(body, maximum), Thread.PRIORITY_LOW)
	if error != OK:
		_spot_decode_thread = null
		_spot_decode_target = null
		_spot_decode_record = {}
		_spot_decode_bytes = PackedByteArray()
		_retry_image_or_finish(record)
		return
	if is_instance_valid(product_image_timer):
		product_image_timer.start()

func _on_membership_request_completed(_result: int, _response_code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	var data = JSON.parse_string(_body.get_string_from_utf8())

	if data is Array:
		print("MEMBERSHIPS LOADED: ", data.size())
	else:
		print("MEMBERSHIP API ERROR")
		
func _spot_refresh_meetings() -> void:
	if not is_instance_valid(meetings_request):
		return
	if meetings_request.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		return
	_spot_meetings_loading = true
	_spot_meetings_error = ""
	if meetings_request.request(MEETINGS_API_URL) != OK:
		_spot_meetings_loading = false
		_spot_meetings_error = "Couldn't refresh meetings. Try again when connected."
	_spot_update_meeting_status()
	if meetings_data.is_empty():
		_update_meeting_results()
	_spot_update_home_meetings()

func _spot_update_meeting_status() -> void:
	if is_instance_valid(title_label) and title_label.text == "Meetings" and is_instance_valid(_spot_meetings_status):
		_spot_meetings_status.text = "Refreshing schedule…" if _spot_meetings_loading else _spot_meetings_error
		_spot_meetings_status.visible = not _spot_meetings_status.text.is_empty()
		if is_instance_valid(_spot_meeting_cache_caption):
			_spot_meeting_cache_caption.text = _offline_schedule_caption()

func _spot_meetings_failed() -> void:
	_spot_meetings_error = "Couldn't refresh the schedule. Showing saved information where available."
	_spot_update_meeting_status()
	_update_meeting_results()
	_spot_update_home_meetings()

func _on_meetings_request_completed(_result: int, _response_code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	_spot_meetings_loading = false
	if _result != HTTPRequest.RESULT_SUCCESS or _response_code < 200 or _response_code >= 300:
		_spot_meetings_failed()
		return
	var data = JSON.parse_string(_body.get_string_from_utf8())

	if data is Array:
		if data.is_empty() or not data[0] is Dictionary:
			_spot_meetings_failed()
			return
		print("MEETINGS PAGE LOADED: ", data.size())
		meetings_html = str(data[0].get("content", {}).get("rendered", ""))
		var meeting_regex := RegEx.new()
		meeting_regex.compile('<div class="dvmd_tm_cdata">([^<]*)</div>')
		var meeting_cells := meeting_regex.search_all(meetings_html)
		var previous_meetings := meetings_data.duplicate(true)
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

		if meetings_data.is_empty():
			meetings_data = previous_meetings
			_spot_meetings_failed()
			return
		_spot_meetings_error = ""
		schedule_saved_at = int(Time.get_unix_time_from_system())
		_save_personal_data()
		print("MEETING CELLS FOUND: ", meeting_cells.size())
		print("MEETINGS PARSED: ", meetings_data.size())
		meetings_last_updated = Time.get_time_string_from_unix_time(int(Time.get_unix_time_from_system()) + PHOENIX_UTC_OFFSET).substr(0, 5)
		var _cache_file = FileAccess.open("user://meetings_cache.json", FileAccess.WRITE)
		if _cache_file != null:
			_cache_file.store_string(JSON.stringify(meetings_data))
		_spot_update_meeting_status()
		_update_meeting_results()
		_spot_update_home_meetings()
	else:
		_spot_meetings_failed()
		print("MEETINGS API ERROR")

func _select_meeting_day(day_name: String) -> void:
	selected_meeting_day = day_name
	_update_meeting_results()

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
		if opening_complete:
			_maybe_show_anniversary.call_deferred()
		if is_instance_valid(events_request) and is_instance_valid(content):
			_check_event_expiry()
			_refresh_events(true)

func _add_background_music_control() -> void:
	_setup_background_music()
	var toggle := _add_setting_toggle(content, "Background music", background_music_enabled, _set_background_music_enabled)
	toggle.disabled = not is_instance_valid(background_music_player)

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
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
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
	box.add_theme_constant_override("separation", 8)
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

func _spot_navigation_tab(page: String) -> String:
	var selected := "Home" if page == "Welcome Home" else page
	if page in ["Founders", "About the Founders", "VIP Membership", "ABOUT THE FOUNDERS", "VIP MEMBERSHIP", "Contact & Location"]:
		selected = "More"
	if page in ["My Spot", "My Meetings", "My Events", "Recovery Milestones", "My Week at The Spot", "My Reminders", "Meeting Log", "Meeting Goal", "Support Circle", "Edit Support Contact"]:
		selected = "My Spot"
	elif page == "Event Details":
		selected = "Home" if _spot_event_origin == "Welcome Home" else ("My Spot" if _spot_event_origin in ["My Events", "My Week at The Spot", "My Spot"] else "Events")
	elif page in ["Community Updates", "Testimonials", "Share Your Story", "Testimonial"]:
		selected = "More"
	elif page == "Shop":
		selected = "More"
	elif page == "Log Meeting":
		selected = _spot_navigation_tab("Meeting Details") if _spot_log_form_origin == "Meeting Details" else "My Spot"
	elif page == "Meeting Details":
		selected = "Home" if _spot_meeting_origin == "home" else ("My Spot" if _spot_meeting_origin in ["week", "saved", "my_spot"] else "Meetings")
	return selected

func _sync_navigation(page: String) -> void:
	var selected := _spot_navigation_tab(page)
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
			_spot_animate_nav_selection(button, stack, active)

func _spot_animate_nav_selection(button: Button, stack: VBoxContainer, active: bool) -> void:
	var had_state := button.has_meta("spot_nav_active")
	var was_active := bool(button.get_meta("spot_nav_active", false))
	button.set_meta("spot_nav_active", active)
	if had_state and was_active == active:
		return
	if button.has_meta("spot_nav_tween"):
		var old_tween := button.get_meta("spot_nav_tween") as Tween
		if old_tween != null and old_tween.is_valid():
			old_tween.kill()
	stack.scale = Vector2.ONE
	stack.modulate = Color.WHITE
	if not had_state or not active or _spot_reduce_motion:
		return
	# Animate only the icon/caption, not the button's hit area or gold outline.
	stack.pivot_offset = stack.size / 2.0
	stack.scale = Vector2(0.94, 0.94)
	stack.modulate.a = 0.80
	var tween := stack.create_tween()
	button.set_meta("spot_nav_tween", tween)
	tween.set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(stack, "scale", Vector2.ONE, 0.20)
	tween.tween_property(stack, "modulate:a", 1.0, 0.17)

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
	var first_visit := _ui_text_card("Your First Visit", "You don't need an app account to plan a visit. Browse the meeting schedule, save the gatherings you're interested in, and use the storefront photo above to find us.")
	first_visit.add_child(_ui_label("Before you arrive", 18, GOLD))
	first_visit.add_child(_ui_label("Meeting formats and event arrangements vary. Check the listed details and contact The Spot with questions about accessibility, admission, hours, or finding the right gathering for you.", 14, TEXT))
	first_visit.add_child(_ui_action("Explore Meetings", show_meetings))
	first_visit.add_child(_ui_action("Explore Events", show_events))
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

func _set_website_events(records: Array) -> void:
	var accepted: Array = []
	for record in records:
		if not record is Dictionary or not record.get("website_dates") is Dictionary:
			continue
		var dates: Dictionary = record["website_dates"]
		var url := str(record.get("link", ""))
		if url.is_empty() or int(dates.get("start", 0)) <= 0:
			continue
		dates["label"] = _format_event_time(int(dates.start))
		if not bool(dates.get("end_inferred", false)):
			dates["label"] += " – " + _format_event_time(int(dates.end))
		event_metadata[url] = dates
		accepted.append(record)
	website_events = accepted


func _load_website_events_cache() -> void:
	var file := FileAccess.open("user://spot_website_events_v2.json", FileAccess.READ)
	if file == null:
		return
	var cached: Variant = JSON.parse_string(file.get_as_text())
	if cached is Array:
		_set_website_events(cached)


func _on_website_events_received(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	_spot_website_events_loading = false
	_spot_website_events_error = ""
	if result == HTTPRequest.RESULT_SUCCESS and code == 200:
		var records := SpotWebsiteEvents.parse(body.get_string_from_utf8())
		if not records.is_empty():
			_set_website_events(records)
			var file := FileAccess.open("user://spot_website_events_v2.json", FileAccess.WRITE)
			if file != null:
				file.store_string(JSON.stringify(website_events))
		else:
			_spot_website_events_error = "Website event dates could not be verified. Existing listings are retained."
	else:
		_spot_website_events_error = "Website events couldn't be refreshed. Existing listings are retained."
	_refresh_events_view()

func _event_identity(record: Dictionary) -> String:
	var dates: Dictionary = event_metadata.get(str(record.get("link", "")), {})
	if dates.is_empty():
		return ""
	var title_data: Variant = record.get("title", {})
	if not title_data is Dictionary:
		return ""
	var title := _decode_text(str(title_data.get("rendered", ""))).to_lower()
	title = RegEx.create_from_string("[^a-z0-9]+").sub(title, "", true)
	if title.is_empty():
		return ""
	return title + "|" + str(floori(float(int(dates.start) + PHOENIX_UTC_OFFSET) / 86400.0))

func _merged_live_events() -> Array:
	var combined: Array = website_events.duplicate()
	var seen := {}
	for record in website_events:
		var identity := _event_identity(record)
		if not identity.is_empty():
			seen[identity] = true
	for record in events_data:
		if record is Dictionary and not seen.has(_event_identity(record)):
			combined.append(record)
	return combined

func _refresh_events(force: bool = false) -> void:
	if not is_instance_valid(events_request) or events_refreshing:
		return
	if not force and events_last_refresh_ticks >= 0 and Time.get_ticks_msec() - events_last_refresh_ticks < 60000:
		return
	if is_instance_valid(website_events_request) and website_events_request.get_http_client_status() == HTTPClient.STATUS_DISCONNECTED:
		_spot_website_events_error = ""
		_spot_website_events_loading = website_events_request.request(SpotWebsiteEvents.URL) == OK
		if not _spot_website_events_loading:
			_spot_website_events_error = "Website events couldn't be refreshed. Existing listings are retained."
	events_refreshing = true
	events_feed_page = 1
	events_feed_pending.clear()
	events_last_error = ""
	_spot_update_event_results()
	_request_event_feed_page()
	_spot_update_home_event()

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
	if is_instance_valid(title_label) and title_label.text == "My Events":
		var saved_signature := JSON.stringify(_saved_upcoming_events(now))
		if saved_signature != saved_events_view_signature:
			saved_events_view_signature = saved_signature
			var old_scroll := main_scroll.scroll_vertical
			show_my_events()
			main_scroll.set_deferred("scroll_vertical", old_scroll)
	for record in _merged_live_events():
		if record is Dictionary:
			var url := str(record.get("link", ""))
			signature += url + str(_event_is_upcoming(record, now)) + str(event_metadata.get(url, {})) + ";"
	signature += str(event_detail_active.size()) + events_last_error
	if signature != events_visible_signature:
		events_visible_signature = signature
		_refresh_events_view()
	_spot_update_home_meetings()
	_spot_update_home_event()

func _refresh_events_view() -> void:
	if is_instance_valid(title_label) and title_label.text == "Events":
		_spot_update_event_results()
	_spot_update_home_event()
	_spot_update_home_meetings()

func _restore_event_scroll(position_y: int) -> void:
	if is_instance_valid(title_label) and title_label.text == "Events":
		main_scroll.scroll_vertical = position_y

func show_events(refresh: bool = true) -> void:
	_clear("Events")
	_add_page_header("Events", "Good people. Good times. Real connection.", "events", "")
	var controls := _ui_text_card("Find a gathering", "")
	var search := LineEdit.new()
	search.placeholder_text = "Search events"
	search.clear_button_enabled = true
	search.text = _spot_event_query
	search.custom_minimum_size.y = 48
	search.add_theme_stylebox_override("normal", _ui_style(Color("#23080E"), 10, 1, 9))
	search.add_theme_color_override("font_color", TEXT)
	controls.add_child(search)
	search.text_changed.connect(func(value: String):
		_spot_event_query = value
		if not is_instance_valid(_spot_event_search_timer):
			_spot_event_search_timer = Timer.new()
			_spot_event_search_timer.one_shot = true
			_spot_event_search_timer.wait_time = 0.18
			_spot_event_search_timer.timeout.connect(_spot_update_event_results)
			add_child(_spot_event_search_timer)
		_spot_event_search_timer.start()
	)
	var options := ["All upcoming", "Next 7 days", "This month"]
	_add_personal_filter(options, _spot_event_range, func(value: String):
		_spot_event_range = value
		_spot_update_event_results()
	, controls)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	controls.add_child(actions)
	_spot_event_saved_button = _ui_action("My Saved Events", show_my_events)
	actions.add_child(_spot_event_saved_button)
	actions.add_child(_ui_action("Refresh", _refresh_events.bind(true)))
	_spot_event_status = _ui_label("", 12, MUTED)
	controls.add_child(_spot_event_status)
	_spot_event_results = VBoxContainer.new()
	_spot_event_results.add_theme_constant_override("separation", 12)
	content.add_child(_spot_event_results)
	_spot_event_render_signature = ""
	_spot_update_event_results()
	if refresh:
		_refresh_events()

func _spot_events_pending() -> bool:
	return events_refreshing or _spot_website_events_loading or not event_detail_active.is_empty()

func _spot_event_warning() -> String:
	if not events_last_error.is_empty() and not _spot_website_events_error.is_empty():
		return "Couldn't refresh event listings. Showing last available information."
	return _spot_website_events_error if not _spot_website_events_error.is_empty() else events_last_error

func _spot_event_title(record: Dictionary) -> String:
	var title_data: Variant = record.get("title", {})
	var title := _plain_spot_content(str(title_data.get("rendered", "Event"))) if title_data is Dictionary else "Event"
	return title if not title.is_empty() else "Event"

func _spot_upcoming_events(now: int) -> Array:
	var upcoming: Array = []
	var rare_shown := false
	for record in _merged_live_events():
		if record is Dictionary and not record.has("local_image") and _event_is_upcoming(record, now):
			upcoming.append(record)
	upcoming.sort_custom(func(a: Dictionary, b: Dictionary):
		return int(event_metadata.get(str(a.get("link", "")), {}).get("start", 0)) < int(event_metadata.get(str(b.get("link", "")), {}).get("start", 0))
	)
	var result: Array = []
	for record in upcoming:
		var identity := _event_identity(record)
		if identity.begins_with("rare|") or identity.begins_with("rarerecoveryaccountabilityreadinessemployment|"):
			if rare_shown:
				continue
			rare_shown = true
		result.append(record)
	return result

func _spot_event_matches(record: Dictionary, now: int, confirmed: bool) -> bool:
	var query := _spot_event_query.strip_edges().to_lower()
	if not query.is_empty() and not _spot_event_title(record).to_lower().contains(query):
		return false
	if _spot_event_range == "All upcoming":
		return true
	if not confirmed:
		return false
	var start := int(event_metadata.get(str(record.get("link", "")), {}).get("start", 0))
	var local := Time.get_datetime_dict_from_unix_time(now + PHOENIX_UTC_OFFSET)
	var today_start := now - int(local.hour) * 3600 - int(local.minute) * 60 - int(local.second)
	if _spot_event_range == "Next 7 days":
		return start < today_start + 7 * 86400
	var date := Time.get_datetime_dict_from_unix_time(maxi(start, now) + PHOENIX_UTC_OFFSET)
	return int(date.year) == int(local.year) and int(date.month) == int(local.month)

func _spot_event_month_key(start: int) -> String:
	var date := Time.get_datetime_dict_from_unix_time(start + PHOENIX_UTC_OFFSET)
	return _spot_month_name(int(date.month)) + " " + str(date.year)

func _spot_update_event_status() -> void:
	if is_instance_valid(title_label) and title_label.text == "Events" and is_instance_valid(_spot_event_status):
		_spot_event_status.text = "Updating listings…" if _spot_events_pending() else (_spot_event_warning() if not _spot_event_warning().is_empty() else "Dates and times shown in Phoenix time.")
		if is_instance_valid(_spot_event_saved_button):
			_spot_event_saved_button.text = "Saved (" + str(_saved_upcoming_events(int(Time.get_unix_time_from_system())).size()) + ")"

func _spot_update_event_results() -> void:
	if not is_instance_valid(title_label) or title_label.text != "Events" or not is_instance_valid(_spot_event_results):
		return
	_spot_update_event_status()
	var now := int(Time.get_unix_time_from_system())
	var matches: Array = []
	var unknown: Array = []
	var date_rows: Array = []
	for record in _spot_upcoming_events(now):
		if _spot_event_matches(record, now, true):
			matches.append(record)
			date_rows.append(event_metadata.get(str(record.get("link", "")), {}))
	var pending := _spot_events_pending()
	if not pending and _spot_event_range == "All upcoming":
		for record in _merged_live_events():
			if record is Dictionary and not record.has("local_image") and not event_metadata.has(str(record.get("link", ""))) and _spot_event_matches(record, now, false):
				unknown.append(record)
	var unfiltered := _spot_event_query.strip_edges().is_empty() and _spot_event_range == "All upcoming"
	var signature := JSON.stringify([matches, date_rows, unknown, unfiltered, pending if matches.is_empty() else false, _spot_event_warning() if matches.is_empty() else ""])
	if signature == _spot_event_render_signature:
		return
	_spot_event_render_signature = signature
	_cancel_product_images()
	var results := _spot_event_results
	_spot_clear_children(results)
	var has_holiday_flyer := false
	if unfiltered:
		has_holiday_flyer = preload("res://scripts/spot_flyers.gd").add_to(results, "events")
	results.add_child(_ui_label(str(matches.size()) + (" upcoming event" if matches.size() == 1 else " upcoming events") + (" · Phoenix time" if not matches.is_empty() else ""), 14, MUTED))
	var month := ""
	for record in matches:
		var dates: Dictionary = event_metadata.get(str(record.get("link", "")), {})
		var next_month := _spot_event_month_key(int(dates.get("start", 0)))
		if next_month != month:
			month = next_month
			results.add_child(_ui_label(month, 20, GOLD))
		_add_live_event_card(record, true, results)
	if matches.is_empty() and not has_holiday_flyer:
		var message := "Checking event dates…" if pending else ("No events match your search or date range." if not unfiltered else ("Event listings are temporarily unavailable." if not _spot_event_warning().is_empty() and unknown.is_empty() else "No upcoming events are currently listed."))
		results.add_child(_ui_label(message, 15, TEXT))
	if not unknown.is_empty():
		results.add_child(_ui_label("Date to be confirmed", 18, GOLD))
		for record in unknown:
			_add_live_event_card(record, false, results)

func _add_live_event_card(record: Dictionary, confirmed: bool, parent: Container = null) -> void:
	var title := _spot_event_title(record)
	var url := str(record.get("link", ""))
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _ui_style(CARD, 12, 1, 14))
	panel.set_meta("spot_event_link", url)
	if parent == null:
		content.add_child(panel)
	else:
		parent.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var image_urls := SpotWebsiteEvents.image_urls(record)
	if not image_urls.is_empty():
		var status := _ui_label("Loading flyer…", 12, MUTED)
		status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(status)
		var image := TextureRect.new()
		image.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		image.set_meta("event_poster", true)
		image.set_meta("event_flyer_status", weakref(status))
		image.resized.connect(_fit_event_poster.bind(image))
		image.hide()
		box.add_child(image)
		var first_url: String = image_urls.pop_front()
		_load_product_image(first_url, image, image_urls)
	box.add_child(_ui_label(title, 21, TEXT))
	var dates: Dictionary = event_metadata.get(url, {})
	box.add_child(_ui_label(str(dates.get("label", "Date to be confirmed")), 14, GOLD))
	if not confirmed:
		box.add_child(_ui_label("Check the website or contact The Spot to confirm this event's date.", 13, MUTED))
	if not url.is_empty():
		var save := _ui_action("Remove from My Events" if saved_events.has(url) else "Save to My Events", _toggle_saved_event.bind(record))
		save.set_meta("spot_event_save_url", url)
		box.add_child(save)
		box.add_child(_ui_action("Event Details   ›", show_event_details.bind(record)))

func _set_event_flyer_status(poster: TextureRect, loaded: bool) -> void:
	if not is_instance_valid(poster):
		return
	var status_ref: Variant = poster.get_meta("event_flyer_status", null)
	if status_ref is WeakRef:
		var status: Variant = status_ref.get_ref()
		if is_instance_valid(status):
			status.visible = not loaded
			if not loaded:
				status.text = "Flyer unavailable right now"
	if loaded:
		poster.show()
		_fit_event_poster(poster)
		_spot_fit_event_poster_id.call_deferred(poster.get_instance_id())
	else:
		poster.hide()

func _spot_fit_event_poster_id(instance_id: int) -> void:
	var poster := instance_from_id(instance_id) as TextureRect
	_fit_event_poster(poster)

func _fit_event_poster(poster: TextureRect) -> void:
	if is_instance_valid(poster) and poster.texture != null and poster.size.x > 0:
		var dimensions := poster.texture.get_size()
		if dimensions.x > 0:
			var desired_height := ceilf(poster.size.x * dimensions.y / dimensions.x)
			if absf(poster.custom_minimum_size.y - desired_height) > 0.5:
				poster.custom_minimum_size.y = desired_height

# Apply after construction so each control keeps its own fill, shape and spacing.
func _apply_gold_interaction(node: Node) -> void:
	if not is_instance_valid(node) or node.is_queued_for_deletion() or not is_ancestor_of(node):
		return
	if node is CheckButton or node is CheckBox:
		return
	if node is Button and node.has_meta("page"):
		return # Navigation retains its selected-tab outline.
	var control := node as Control
	var normal := control.get_theme_stylebox("normal")
	var states := ["hover", "pressed", "hover_pressed", "focus"] if node is Button else ["focus"]
	for state in states:
		var source: StyleBox = control.get_theme_stylebox(state) if control.has_theme_stylebox_override(state) else normal
		var outline: StyleBoxFlat
		if source is StyleBoxFlat:
			outline = source.duplicate() as StyleBoxFlat
		else:
			outline = _ui_style(Color.TRANSPARENT, 8, 1)
		outline.border_color = GOLD
		outline.set_border_width_all(1)
		if state == "focus" and node is Button:
			outline.bg_color = Color.TRANSPARENT
			outline.shadow_size = 0
		control.add_theme_stylebox_override(state, outline)
	if node is OptionButton:
		var popup := node.get_popup() as PopupMenu
		var highlight := popup.get_theme_stylebox("hover")
		var popup_outline := highlight.duplicate() as StyleBoxFlat if highlight is StyleBoxFlat else _ui_style(Color("#5B1423"), 8, 1, 4)
		popup_outline.border_color = GOLD
		popup_outline.set_border_width_all(1)
		popup.add_theme_stylebox_override("hover", popup_outline)

func _configure_scroll_node(node: Node) -> void:
	# Defer by instance ID, not a node reference: a rapid page change may free
	# the node before the deferred styling work runs.
	if node is Button or node is LineEdit or node is TextEdit or (node is PanelContainer and (node.get_parent() == content or node.has_meta("spot_event_link"))):
		_spot_deferred_control_polish.call_deferred(node.get_instance_id())
	if is_instance_valid(main_scroll) and main_scroll.is_ancestor_of(node) and node is Control:
		if node is Label or node is TextureRect or node is ColorRect or node.has_meta("spot_scroll_decoration"):
			node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		else:
			node.mouse_filter = Control.MOUSE_FILTER_PASS
		if node is BaseButton:
			node.mouse_force_pass_scroll_events = true

func _spot_deferred_control_polish(instance_id: int) -> void:
	var node := instance_from_id(instance_id) as Node
	if not is_instance_valid(node) or node.is_queued_for_deletion() or not is_ancestor_of(node):
		return
	if node is Button or node is LineEdit or node is TextEdit:
		_apply_gold_interaction(node)
	if node is Button and not node.toggle_mode and not node is OptionButton:
		_spot_wire_button_feedback(node)
	if node is PanelContainer and (node.get_parent() == content or node.has_meta("spot_event_link")):
		_spot_polish_card(node)

func _spot_polish_card(panel: PanelContainer) -> void:
	if not is_instance_valid(panel) or panel.is_queued_for_deletion() or (panel.get_parent() != content and not panel.has_meta("spot_event_link")):
		return
	if not panel.has_theme_stylebox_override("panel"):
		return
	var style := panel.get_theme_stylebox("panel") as StyleBoxFlat
	if style == null or style.shadow_size > 0 or style.bg_color.a < 0.85:
		return
	# Keep the existing palette, corner treatment, margins and borders.
	var polished := style.duplicate() as StyleBoxFlat
	polished.shadow_color = Color(0.02, 0.0, 0.01, 0.24)
	polished.shadow_size = 4
	polished.shadow_offset = Vector2(0, 2)
	panel.add_theme_stylebox_override("panel", polished)

func _spot_wire_button_feedback(button: Button) -> void:
	if not is_instance_valid(button) or button.is_queued_for_deletion() or not is_instance_valid(main_scroll):
		return
	if not main_scroll.is_ancestor_of(button) or button.toggle_mode or button is OptionButton or button.has_meta("spot_tap_color"):
		return
	button.set_meta("spot_tap_color", button.self_modulate)
	button.button_down.connect(_spot_button_feedback.bind(button, true))
	button.button_up.connect(_spot_button_feedback.bind(button, false))
	button.mouse_exited.connect(_spot_button_feedback.bind(button, false))

func _spot_button_feedback(button: Button, pressed: bool) -> void:
	if not is_instance_valid(button) or button.is_queued_for_deletion() or not button.has_meta("spot_tap_color"):
		return
	if button.has_meta("spot_tap_tween"):
		var old_tween := button.get_meta("spot_tap_tween") as Tween
		if old_tween != null and old_tween.is_valid():
			old_tween.kill()
	var base_color: Color = button.get_meta("spot_tap_color")
	var target := base_color * Color(0.90, 0.90, 0.90, 1.0) if pressed and not button.disabled else base_color
	var tween := button.create_tween()
	button.set_meta("spot_tap_tween", tween)
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(button, "self_modulate", target, 0.08 if pressed else 0.13)


func _configure_scroll_branch(node: Node) -> void:
	_configure_scroll_node(node)
	for child in node.get_children():
		_configure_scroll_branch(child)


func _input(event: InputEvent) -> void:
	if has_node("RecoveryOverlay"):
		return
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
				# A touch has no reliable mouse-hover target on iPhone/Android.
				touch_scroll_pressed_button = _spot_scroll_button_at_position(event.position)
		elif touch_scroll_tracking and event.index == touch_scroll_index:
			if touch_scroll_dragging:
				touch_scroll_velocity = clampf(touch_scroll_velocity, -2400.0, 2400.0)
			else:
				touch_scroll_velocity = 0.0
			if touch_scroll_button_disabled_by_drag and is_instance_valid(touch_scroll_pressed_button):
				_spot_restore_touch_scroll_button_id.call_deferred(touch_scroll_pressed_button.get_instance_id())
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
	if has_node("RecoveryOverlay"):
		touch_scroll_velocity = 0.0
		return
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


func _spot_restore_touch_scroll_button_id(instance_id: int) -> void:
	var button := instance_from_id(instance_id) as BaseButton
	_restore_touch_scroll_button(button)

func _restore_touch_scroll_button(button: BaseButton) -> void:
	if is_instance_valid(button):
		button.disabled = false
		if button is Button:
			_spot_button_feedback(button, false)

# Personal tools use local storage only; no account or analytics are required.
func _load_personal_data() -> void:
	if not FileAccess.file_exists(PERSONAL_PATH):
		return
	var file := FileAccess.open(PERSONAL_PATH, FileAccess.READ)
	if file == null:
		return
	var data: Variant = JSON.parse_string(file.get_as_text())
	if not data is Dictionary:
		return
	if data.get("meetings") is Dictionary:
		saved_meetings = data["meetings"]
	if data.get("events") is Dictionary:
		saved_events = data["events"]
	recovery_date = str(data.get("recovery_date", ""))
	schedule_saved_at = int(data.get("schedule_saved_at", 0))
	recovery_reflection = str(data.get("reflection", ""))
	spot_reflection = str(data.get("spot_reflection", ""))
	anniversary_celebrations = bool(data.get("celebrations", true))
	_spot_reduce_motion = bool(data.get("reduce_navigation_motion", false))
	last_anniversary_seen = str(data.get("anniversary_seen", ""))

func _save_personal_data() -> void:
	var file := FileAccess.open(PERSONAL_PATH, FileAccess.WRITE)
	if file == null:
		_show_update_message("Unable to save", "Your device could not save this change. Please check available storage.")
		return
	file.store_string(JSON.stringify({"meetings": saved_meetings, "events": saved_events, "recovery_date": recovery_date, "schedule_saved_at": schedule_saved_at, "reflection": recovery_reflection, "spot_reflection": spot_reflection, "celebrations": anniversary_celebrations, "reduce_navigation_motion": _spot_reduce_motion, "anniversary_seen": last_anniversary_seen}))

func _meeting_key(meeting: Dictionary) -> String:
	return JSON.stringify([str(meeting.get("day", "")).strip_edges(), str(meeting.get("time", "")).strip_edges(), str(meeting.get("meeting", "")).strip_edges(), str(meeting.get("room", "")).strip_edges()])

func _meeting_minutes(meeting: Dictionary) -> int:
	var rx := RegEx.new()
	rx.compile("(?i)([0-9]{1,2}):([0-9]{2})\\s*(AM|PM)")
	var match_time := rx.search(str(meeting.get("time", "")))
	if match_time == null:
		return -1
	var hour := int(match_time.get_string(1))
	var minute := int(match_time.get_string(2))
	if hour < 1 or hour > 12 or minute > 59:
		return -1
	return (hour % 12 + (12 if match_time.get_string(3).to_upper() == "PM" else 0)) * 60 + minute

func _next_meeting_timestamp(meeting: Dictionary, now: int) -> int:
	var day_index := WEEKDAYS.find(str(meeting.get("day", "")))
	var minutes := _meeting_minutes(meeting)
	if day_index < 0 or minutes < 0:
		return 0
	var local := Time.get_datetime_dict_from_unix_time(now + PHOENIX_UTC_OFFSET)
	var midnight := now + PHOENIX_UTC_OFFSET - int(local.hour) * 3600 - int(local.minute) * 60 - int(local.second)
	var days := (day_index - int(local.weekday) + 7) % 7
	var next_time := midnight + days * 86400 + minutes * 60 - PHOENIX_UTC_OFFSET
	if next_time < now:
		next_time += 7 * 86400
	return next_time

func _saved_meeting_records() -> Array:
	var records: Array = []
	for key in saved_meetings:
		if not saved_meetings[key] is Dictionary:
			continue
		var record: Dictionary = saved_meetings[key]
		# Use the current feed record when it still has the same identity.
		for live in meetings_data:
			if live is Dictionary and _meeting_key(live) == key:
				record = live
				break
		records.append(record)
	records.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var a_day := WEEKDAYS.find(str(a.get("day", "")))
		var b_day := WEEKDAYS.find(str(b.get("day", "")))
		return a_day < b_day if a_day != b_day else _meeting_minutes(a) < _meeting_minutes(b)
	)
	return records

func _toggle_saved_meeting(meeting: Dictionary) -> void:
	var key := _meeting_key(meeting)
	if saved_meetings.has(key):
		if _spot_reminders.has(_spot_reminder_id("meeting", meeting)) and not _spot_remove_reminder(_spot_reminder_id("meeting", meeting)):
			_show_update_message("Reminder", "Remove this meeting reminder in My Reminders before removing the meeting.")
			return
		saved_meetings.erase(key)
	else:
		saved_meetings[key] = meeting.duplicate(true)
	_save_personal_data()
	var previous_scroll := main_scroll.scroll_vertical
	if title_label.text == "Meeting Details":
		show_meeting_details(_spot_meeting_details_record, _spot_meeting_origin)
		_spot_restore_page_scroll("Meeting Details", previous_scroll)
	elif title_label.text == "My Meetings":
		show_my_meetings()
		_spot_restore_page_scroll("My Meetings", previous_scroll)
	elif title_label.text == "My Week at The Spot":
		show_my_week()
		_spot_restore_page_scroll("My Week at The Spot", previous_scroll)
	else:
		_update_meeting_results()

func _add_meeting_filters() -> void:
	# Keep frequently used navigation in reach; advanced filtering is optional.
	var shortcuts := HBoxContainer.new()
	shortcuts.add_theme_constant_override("separation", 8)
	content.add_child(shortcuts)
	saved_meetings_button = _ui_action("My Meetings (" + str(saved_meetings.size()) + ")", show_my_meetings)
	shortcuts.add_child(saved_meetings_button)
	shortcuts.add_child(_ui_action("Refresh", _spot_refresh_meetings))

	var schedule := HBoxContainer.new()
	schedule.add_theme_constant_override("separation", 6)
	content.add_child(schedule)
	_spot_meeting_today_button = _ui_action("Today", func(): _select_meeting_day(WEEKDAYS[int(_phoenix_date().weekday)]))
	_spot_meeting_week_button = _ui_action("Full Week", func(): _select_meeting_day("Any day"))
	for button in [_spot_meeting_today_button, _spot_meeting_week_button]:
		button.toggle_mode = true
		schedule.add_child(button)

	var search_row := HBoxContainer.new()
	search_row.add_theme_constant_override("separation", 8)
	content.add_child(search_row)
	var search := LineEdit.new()
	search.placeholder_text = "Search meetings"
	search.clear_button_enabled = true
	search.text = meeting_query
	search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search.custom_minimum_size.y = 46
	search.add_theme_stylebox_override("normal", _ui_style(CARD, 10, 1, 10))
	search.add_theme_color_override("font_color", TEXT)
	search.text_changed.connect(func(value: String):
		meeting_query = value
		if personal_search_timer == null:
			personal_search_timer = Timer.new()
			personal_search_timer.one_shot = true
			personal_search_timer.wait_time = 0.20
			personal_search_timer.timeout.connect(_update_meeting_results)
			add_child(personal_search_timer)
		personal_search_timer.start()
	)
	search_row.add_child(search)
	_spot_meeting_filter_button = _ui_action("Filters", _spot_toggle_meeting_filters)
	_spot_meeting_filter_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	_spot_meeting_filter_button.custom_minimum_size.x = 96
	search_row.add_child(_spot_meeting_filter_button)

	_spot_meeting_filter_panel = PanelContainer.new()
	_spot_meeting_filter_panel.add_theme_stylebox_override("panel", _ui_style(CARD, 11, 1, 10))
	content.add_child(_spot_meeting_filter_panel)
	var filter_box := VBoxContainer.new()
	filter_box.add_theme_constant_override("separation", 8)
	_spot_meeting_filter_panel.add_child(filter_box)
	_add_personal_filter(["Any day"] + WEEKDAYS, selected_meeting_day, _select_meeting_day, filter_box, "Day: ")
	_spot_meeting_day_picker = filter_box.get_child(0) as OptionButton
	_add_personal_filter(["All fellowships", "AA", "CA", "CMA", "FA", "HA", "NA", "RA", "CoDA", "Al-Anon", "Workshops", "All inclusive"], meeting_fellowship, func(value: String): meeting_fellowship = value; _update_meeting_results(), filter_box, "Group: ")
	_add_personal_filter(["Any time", "Morning", "Afternoon", "Evening"], meeting_time_filter, func(value: String): meeting_time_filter = value; _update_meeting_results(), filter_box, "Time: ")
	_add_personal_filter(["Any format", "Open", "Closed"], meeting_format_filter, func(value: String): meeting_format_filter = value; _update_meeting_results(), filter_box, "Format: ")
	filter_box.add_child(_ui_action("Clear Search & Filters", _reset_meeting_filters))
	_spot_sync_meeting_controls()

func _spot_toggle_meeting_filters() -> void:
	_spot_meeting_filters_open = not _spot_meeting_filters_open
	_spot_sync_meeting_controls()

func _spot_sync_meeting_controls() -> void:
	if not is_instance_valid(_spot_meeting_filter_panel) or not is_instance_valid(_spot_meeting_filter_button):
		return
	var today: String = WEEKDAYS[int(_phoenix_date().weekday)]
	var count := int(meeting_fellowship != "All fellowships") + int(meeting_time_filter != "Any time") + int(meeting_format_filter != "Any format")
	if selected_meeting_day != today and selected_meeting_day != "Any day":
		count += 1
	_spot_meeting_filter_panel.visible = _spot_meeting_filters_open
	_spot_meeting_filter_button.text = ("Filters (" + str(count) + ")" if count > 0 else "Filters") + ("  −" if _spot_meeting_filters_open else "  +")
	var filter_style := _ui_style(Color("#5B0715"), 9, 1, 8)
	if count > 0 or _spot_meeting_filters_open:
		filter_style.border_color = GOLD
	_spot_meeting_filter_button.add_theme_stylebox_override("normal", filter_style)
	for button in [_spot_meeting_today_button, _spot_meeting_week_button]:
		if not is_instance_valid(button):
			continue
		var selected := selected_meeting_day == (today if button == _spot_meeting_today_button else "Any day")
		button.set_pressed_no_signal(selected)
		var active_style := _ui_style(Color("#5B1423"), 9, 1, 8)
		active_style.border_color = GOLD
		button.add_theme_stylebox_override("pressed", active_style)
		button.add_theme_stylebox_override("hover_pressed", active_style)
	if is_instance_valid(_spot_meeting_day_picker):
		_spot_meeting_day_picker.select(maxi((["Any day"] + WEEKDAYS).find(selected_meeting_day), 0))

func _add_personal_filter(options: Array, selected: String, action: Callable, parent: Container = null, label_prefix: String = "") -> void:
	var picker := OptionButton.new()
	picker.fit_to_longest_item = false
	picker.clip_text = true
	picker.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	picker.custom_minimum_size.y = 44
	picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	picker.add_theme_stylebox_override("normal", _ui_style(CARD, 10, 1, 10))
	picker.add_theme_color_override("font_color", TEXT)
	picker.add_theme_font_size_override("font_size", 15)
	var popup := picker.get_popup()
	popup.add_theme_stylebox_override("panel", _ui_style(CARD, 10, 1, 8))
	popup.add_theme_stylebox_override("hover", _ui_style(Color("#5B1423"), 8, 0, 4))
	popup.add_theme_color_override("font_color", TEXT)
	popup.add_theme_color_override("font_hover_color", Color.WHITE)
	popup.add_theme_font_size_override("font_size", 16)
	popup.add_theme_constant_override("v_separation", 10)
	for option in options:
		picker.add_item(label_prefix + str(option))
	picker.select(maxi(options.find(selected), 0))
	picker.item_selected.connect(func(index: int): action.call(str(options[index])))
	if parent == null:
		content.add_child(picker)
	else:
		picker.size_flags_stretch_ratio = 1.0
		parent.add_child(picker)

# Match complete category names, avoiding abbreviations inside other words.
func _meeting_category_matches(text: String, pattern: String) -> bool:
	var rx := RegEx.new()
	rx.compile("(?i)(^|[^a-z])(?:" + pattern + ")([^a-z]|$)")
	return rx.search(text) != null

func _meeting_matches(meeting: Dictionary) -> bool:
	if selected_meeting_day != "Any day" and str(meeting.get("day", "")) != selected_meeting_day:
		return false
	var text := _decode_text(str(meeting.get("meeting", "")) + " " + str(meeting.get("room", "")))
	if not meeting_query.strip_edges().is_empty() and not text.to_lower().contains(meeting_query.strip_edges().to_lower()):
		return false
	if meeting_fellowship != "All fellowships":
		var category_text := text + " " + str(meeting.get("fellowship", "")) + " " + str(meeting.get("category", ""))
		if meeting_fellowship == "Workshops":
			if not _meeting_category_matches(category_text, "workshops?"):
				return false
		elif meeting_fellowship == "All inclusive":
			var explicitly_inclusive := _meeting_category_matches(category_text, "all[ -]+inclusive|all[ -]+paths?|all[ -]+pathways?")
			var named_fellowship := _meeting_category_matches(category_text, "AA|CA|CMA|FA|HA|NA|RA|CoDA|Al[ -]?Anon|Alateen")
			if not explicitly_inclusive and named_fellowship:
				return false
		elif not _meeting_category_matches(category_text, meeting_fellowship):
			return false
	var mins := _meeting_minutes(meeting)
	if meeting_time_filter != "Any time":
		if mins < 0:
			return false
		if meeting_time_filter == "Morning" and mins >= 720:
			return false
		if meeting_time_filter == "Afternoon" and (mins < 720 or mins >= 1020):
			return false
		if meeting_time_filter == "Evening" and mins < 1020:
			return false
	if meeting_format_filter != "Any format":
		var parts := _decode_text(str(meeting.get("meeting", ""))).split("|")
		var wanted := "O" if meeting_format_filter == "Open" else "C"
		var matched := false
		for part in parts:
			if part.strip_edges().to_upper() == wanted or part.strip_edges().to_lower() == meeting_format_filter.to_lower() or part.to_lower().contains(meeting_format_filter.to_lower() + " meeting") or part.to_lower().contains(meeting_format_filter.to_lower() + " format"):
				matched = true
		if not matched:
			return false
	return true

func _update_meeting_results() -> void:
	if title_label == null or title_label.text != "Meetings" or not is_instance_valid(meeting_results):
		return
	if is_instance_valid(saved_meetings_button):
		saved_meetings_button.text = "My Meetings (" + str(saved_meetings.size()) + ")"
	_spot_sync_meeting_controls()
	for child in meeting_results.get_children():
		meeting_results.remove_child(child)
		child.queue_free()
	var matching: Array = []
	for meeting in meetings_data:
		if meeting is Dictionary and _meeting_matches(meeting):
			matching.append(meeting)
	var today := int(_phoenix_date().weekday)
	matching.sort_custom(func(a: Dictionary, b: Dictionary):
		var a_day := posmod(WEEKDAYS.find(str(a.get("day", ""))) - today, 7)
		var b_day := posmod(WEEKDAYS.find(str(b.get("day", ""))) - today, 7)
		return _meeting_minutes(a) < _meeting_minutes(b) if a_day == b_day else a_day < b_day
	)
	var scope := "Full week" if selected_meeting_day == "Any day" else ("Today" if selected_meeting_day == WEEKDAYS[today] else selected_meeting_day)
	meeting_results.add_child(_ui_label(scope + " · " + str(matching.size()) + (" matching meeting" if matching.size() == 1 else " matching meetings"), 14, MUTED))
	var current_day := ""
	for meeting in matching:
		var day := str(meeting.get("day", ""))
		if day != current_day:
			current_day = day
			var caption := "Today · " + day if day == WEEKDAYS[today] else day
			meeting_results.add_child(_ui_label(caption, 19, GOLD))
		meeting_results.add_child(_spot_compact_meeting_card(meeting))
	if matching.is_empty():
		var message := "Loading meeting schedule…" if _spot_meetings_loading and meetings_data.is_empty() else ("Meeting schedule unavailable. Tap Refresh to try again." if not _spot_meetings_error.is_empty() and meetings_data.is_empty() else "No matching meetings. Try another day or clear your filters.")
		meeting_results.add_child(_ui_label(message, 15, TEXT))

func _offline_schedule_caption() -> String:
	if schedule_saved_at > 0:
		return "Schedule saved " + Time.get_date_string_from_unix_time(schedule_saved_at + PHOENIX_UTC_OFFSET) + ". Available offline; times may change."
	return "Downloaded schedules and saved meetings remain available offline. Confirm current times with The Spot."

func show_my_meetings() -> void:
	_clear("My Meetings")
	_add_page_header("My Meetings", "Your week at The Spot. Saved on this device.", "meetings", "")
	content.add_child(_ui_action("Browse & Save Meetings", show_meetings))
	var records := _saved_meeting_records()
	if records.is_empty():
		content.add_child(_ui_label("Save meetings from the Meetings tab to build your personal weekly schedule.", 16, MUTED))
	var day := ""
	for meeting in records:
		if str(meeting.get("day", "")) != day:
			day = str(meeting.get("day", ""))
			content.add_child(_ui_label(day, 20, GOLD))
		content.add_child(_personal_meeting_card(meeting))
	content.add_child(_ui_label(_offline_schedule_caption(), 12, MUTED))

func _add_personal_home_card() -> void:
	var panel := PanelContainer.new()
	panel.name = "MySpotHomeFeature"
	var feature := _ui_style(Color("#321019"), 14, 1, 16)
	feature.border_color = Color("#B89350")
	feature.border_width_left = 4
	panel.add_theme_stylebox_override("panel", feature)
	content.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	box.add_child(header)
	var icon := MySpotIcon.new()
	icon.setup("my spot")
	icon.icon_color = GOLD
	icon.custom_minimum_size = Vector2(32, 44)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(icon)
	var heading := VBoxContainer.new()
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_theme_constant_override("separation", 2)
	header.add_child(heading)
	heading.add_child(_ui_label("YOUR CONNECTION TO THE SPOT", 10, Color("#D0B47A")))
	heading.add_child(_ui_label("My Spot", 27, TEXT))
	box.add_child(_ui_label("Your plans. Your people. Your place.", 14, MUTED))
	var now := int(Time.get_unix_time_from_system())
	var next_plan := _spot_next_saved_plan(now)
	var meeting_panel := PanelContainer.new()
	meeting_panel.add_theme_stylebox_override("panel", _ui_style(Color("#21090F"), 10, 0, 12))
	box.add_child(meeting_panel)
	var meeting_box := VBoxContainer.new()
	meeting_box.add_theme_constant_override("separation", 6)
	meeting_panel.add_child(meeting_box)
	meeting_box.add_child(_ui_label("MY NEXT PLAN", 11, GOLD))
	if not next_plan.is_empty():
		_spot_add_saved_plan_preview(meeting_box, next_plan, "home")
	else:
		meeting_box.add_child(_ui_label("Make plans to come on in.", 18, TEXT))
		meeting_box.add_child(_ui_label("Save a meeting or event to build your week at The Spot.", 13, MUTED))
	var event_count := _saved_upcoming_events(now).size()
	var selections := str(saved_meetings.size()) + (" saved meeting" if saved_meetings.size() == 1 else " saved meetings") + " · " + str(event_count) + (" saved event" if event_count == 1 else " saved events")
	meeting_box.add_child(_ui_label(selections, 11, Color("#D0B47A")))
	if _valid_recovery_date(recovery_date):
		var recovery := _recovery_stats()
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		box.add_child(row)
		var years := int(recovery.get("years", 0))
		var caption := str(years) + (" YEAR" if years == 1 else " YEARS") if years > 0 else str(recovery.get("days", 0)) + " DAYS"
		var coin := _recovery_coin(caption, 80)
		coin.custom_minimum_size.x = 80
		row.add_child(coin)
		var words := VBoxContainer.new()
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.alignment = BoxContainer.ALIGNMENT_CENTER
		words.add_theme_constant_override("separation", 5)
		row.add_child(words)
		words.add_child(_ui_label("MY RECOVERY", 10, Color("#D0B47A")))
		words.add_child(_ui_label(str(recovery.get("duration", "")), 18, TEXT))
		words.add_child(_ui_label("Celebrating you today!" if bool(recovery.get("anniversary", false)) else str(recovery.get("next_label", "")) + " · " + str(recovery.get("remaining", 0)) + " days to go", 12, MUTED))
	var open := _ui_action("Open My Spot   ›", show_my_spot)
	var button_style := _ui_style(Color("#C5A25B"), 9, 0, 10)
	var button_hover := _ui_style(Color("#D8B875"), 9, 0, 10)
	open.add_theme_stylebox_override("normal", button_style)
	open.add_theme_stylebox_override("hover", button_hover)
	open.add_theme_stylebox_override("pressed", button_hover)
	for state in ["font_color", "font_hover_color", "font_pressed_color"]:
		open.add_theme_color_override(state, Color("#260A10"))
	box.add_child(open)
	var quick_tools := HBoxContainer.new()
	quick_tools.add_theme_constant_override("separation", 8)
	box.add_child(quick_tools)
	quick_tools.add_child(_ui_action("Meeting Log", _spot_open_current_log))
	quick_tools.add_child(_ui_action("Support Circle", show_support_circle))
	if not next_plan.is_empty():
		box.add_child(_ui_label("Based on your saved schedule; confirm any changes.", 10, MUTED))

func _toggle_saved_event(record: Dictionary) -> void:
	var url := str(record.get("link", ""))
	if url.is_empty():
		return
	if saved_events.has(url):
		if _spot_reminders.has(_spot_reminder_id("event", record)) and not _spot_remove_reminder(_spot_reminder_id("event", record)):
			_show_update_message("Reminder", "Remove this event reminder in My Reminders before removing the event.")
			return
		saved_events.erase(url)
	else:
		saved_events[url] = {"record": record.duplicate(true), "dates": event_metadata.get(url, {}).duplicate(true)}
	_save_personal_data()
	if title_label.text == "My Events":
		show_my_events()
	elif title_label.text == "Event Details" or title_label.text == "Events":
		_spot_refresh_event_save_buttons(content, url)
		_spot_update_event_status()
	elif title_label.text == "My Week at The Spot":
		show_my_week()
	else:
		show_events(false)

func _spot_refresh_event_save_buttons(node: Node, url: String) -> void:
	if node is Button and str(node.get_meta("spot_event_save_url", "")) == url:
		node.text = "Remove from My Events" if saved_events.has(url) else "Save to My Events"
	for child in node.get_children():
		_spot_refresh_event_save_buttons(child, url)

func _saved_upcoming_events(now: int) -> Array:
	var items: Array = []
	for url in saved_events:
		var value: Variant = saved_events[url]
		if not value is Dictionary or not value.get("record") is Dictionary:
			continue
		var dates: Dictionary = event_metadata.get(url, value.get("dates", {}))
		var end := int(dates.get("end", int(dates.get("start", 0)) + 4 * 3600))
		if int(dates.get("start", 0)) > 0 and end < now:
			continue
		items.append({"record": value["record"], "dates": dates})
	items.sort_custom(func(a: Dictionary, b: Dictionary): return int(a.dates.get("start", 0)) < int(b.dates.get("start", 0)))
	return items

func show_my_events() -> void:
	_clear("My Events")
	_add_page_header("My Events", "Your saved upcoming events. Available offline.", "events", "")
	content.add_child(_ui_action("Browse Events", show_events))
	var items := _saved_upcoming_events(int(Time.get_unix_time_from_system()))
	saved_events_view_signature = JSON.stringify(items)
	if items.is_empty():
		content.add_child(_ui_label("No saved upcoming events. Save an event from the Events tab. Past events are hidden automatically.", 16, MUTED))
	for item in items:
		var record: Dictionary = item.record
		var title_data: Variant = record.get("title", {})
		var event_title := _decode_text(str(title_data.get("rendered", "Event"))) if title_data is Dictionary else "Event"
		var box := _ui_text_card(event_title, str(item.dates.get("label", "Date to be confirmed")))
		box.add_child(_ui_label("4220 W Northern Ave · Suite 111 · Phoenix", 13, MUTED))
		box.add_child(_ui_action("Remove from My Events", _toggle_saved_event.bind(record)))
		box.add_child(_spot_plan_actions("event", record))
		box.add_child(_ui_action("Add to Calendar", _add_event_to_calendar.bind(record)))
		box.add_child(_ui_action("Event Details   ›", show_event_details.bind(record)))
	content.add_child(_ui_label("Saved event details are available offline. Dates may change; refresh Events when connected.", 12, MUTED))

func _valid_recovery_date(value: String) -> bool:
	var rx := RegEx.new()
	rx.compile("^[0-9]{4}-[0-9]{2}-[0-9]{2}$")
	if rx.search(value) == null:
		return false
	var parts := value.split("-")
	var y := int(parts[0])
	var m := int(parts[1])
	var d := int(parts[2])
	if y < 1900 or m < 1 or m > 12 or d < 1 or d > 31:
		return false
	var month_days := [31, 29 if y % 4 == 0 and (y % 100 != 0 or y % 400 == 0) else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	if d > month_days[m - 1]:
		return false
	var stamp := int(Time.get_unix_time_from_datetime_string(value + "T00:00:00"))
	if Time.get_date_string_from_unix_time(stamp) != value:
		return false
	return value <= _recovery_today()

func _recovery_days() -> int:
	if not _valid_recovery_date(recovery_date):
		return 0
	var today := _recovery_today()
	return int((Time.get_unix_time_from_datetime_string(today + "T00:00:00") - Time.get_unix_time_from_datetime_string(recovery_date + "T00:00:00")) / 86400)

func show_recovery() -> void:
	_clear("Recovery Milestones")
	_add_page_header("Recovery Milestones", "Every day matters. This is your journey.", "home", "")
	if _valid_recovery_date(recovery_date):
		var stats := _recovery_stats()
		var hero := _ui_text_card("YOUR RECOVERY", "")
		hero.add_child(_recovery_coin(str(stats.get("years", 0)) + " YEARS" if int(stats.get("years", 0)) > 0 else str(stats.get("days", 0)) + " DAYS", 130))
		var duration := _ui_label(str(stats.get("duration", "")), 28, GOLD)
		duration.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hero.add_child(duration)
		var total := _ui_label(str(stats.get("days", 0)) + " days — one day at a time.", 16, TEXT)
		total.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hero.add_child(total)
		hero.add_child(_ui_label("Since " + _display_recovery_date(recovery_date), 13, MUTED))
		hero.add_child(_ui_label("Your recovery is more than a number. Each day is part of the life you are building.", 15, TEXT))
		var progress := _ui_text_card("Celebrating you today" if bool(stats.get("anniversary", false)) else "Your Next Milestone", str(stats.get("next_label", "")) + " · " + _display_recovery_date(str(stats.get("next_date", ""))))
		progress.add_child(_ui_label(str(stats.get("remaining", 0)) + " days to go", 17, GOLD))
		var bar := ProgressBar.new()
		bar.custom_minimum_size.y = 12
		bar.show_percentage = false
		bar.value = float(stats.get("progress", 0)) * 100.0
		bar.add_theme_stylebox_override("background", _ui_style(Color("#23080E"), 6, 0))
		bar.add_theme_stylebox_override("fill", _ui_style(Color("#C5A25B"), 6, 0))
		progress.add_child(bar)
		var badges := _ui_text_card("Milestones Reached", "A few markers along your journey.")
		var grid := GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		badges.add_child(grid)
		for label in _recovery_badges(stats):
			var badge := PanelContainer.new()
			badge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			badge.add_theme_stylebox_override("panel", _ui_style(Color("#2F0A12"), 10, 1, 10))
			var caption := _ui_label(str(label), 15, GOLD)
			caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			badge.add_child(caption)
			grid.add_child(badge)
		content.add_child(_ui_action("Create My Milestone Card", _show_milestone_card))
	else:
		var welcome := _ui_text_card("One day at a time.", "Add your recovery start date to celebrate your progress and see the next milestone on your journey.")
		welcome.add_child(_ui_action("Set My Start Date", _edit_recovery_date))
	var reflection := _ui_text_card("What has recovery made possible for you?", "A private reflection, saved only on this device.")
	if recovery_reflection.is_empty():
		reflection.add_child(_ui_label("A moment of gratitude. A relationship rebuilt. Something you are proud of. This space is yours.", 14, MUTED))
	else:
		reflection.add_child(_ui_label(recovery_reflection, 16, TEXT))
	reflection.add_child(_ui_action("Write My Reflection" if recovery_reflection.is_empty() else "Edit My Reflection", _edit_recovery_reflection))
	var settings := _ui_text_card("My Recovery Settings", "")
	if not recovery_date.is_empty():
		settings.add_child(_ui_action("Change Start Date", _edit_recovery_date))
		settings.add_child(_ui_action("Delete My Recovery Date", _confirm_delete_recovery_date))
	_add_anniversary_toggle(settings)
	content.add_child(_ui_label("Your date and reflection stay on this device. No account is needed. Nothing is shared unless you choose to copy a milestone message or share a screenshot. Removing the app may erase saved information.", 12, MUTED))

func _edit_recovery_date() -> void:
	var popup := ConfirmationDialog.new()
	popup.title = "Recovery Start Date"
	popup.ok_button_text = "Save Date"
	popup.dialog_hide_on_ok = false
	popup.min_size = Vector2i(300, 310)
	_style_recovery_dialog(popup)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	popup.add_child(box)
	box.add_child(_ui_label("Month / Day / Year", 16, TEXT))
	var today := Time.get_date_dict_from_system()
	var values := [int(today.month), int(today.day), int(today.year)]
	if _valid_recovery_date(recovery_date):
		var parts := recovery_date.split("-")
		values = [int(parts[1]), int(parts[2]), int(parts[0])]
	var fields: Array[SpinBox] = []
	for i in range(3):
		var spin := SpinBox.new()
		spin.min_value = 1900 if i == 2 else 1
		spin.max_value = int(today.year) if i == 2 else (12 if i == 0 else 31)
		spin.value = values[i]
		spin.prefix = ["Month", "Day", "Year"][i]
		spin.custom_minimum_size.y = 48
		var entry := spin.get_line_edit()
		entry.add_theme_stylebox_override("normal", _ui_style(CARD, 9, 1, 10))
		entry.add_theme_stylebox_override("focus", _ui_style(Color("#5B1423"), 9, 1, 10))
		entry.add_theme_color_override("font_color", TEXT)
		entry.add_theme_color_override("caret_color", GOLD)
		entry.add_theme_color_override("selection_color", Color("#8D3A4C"))
		entry.add_theme_font_size_override("font_size", 17)
		box.add_child(spin)
		fields.append(spin)
	popup.confirmed.connect(func():
		for field in fields:
			field.apply()
		var value := "%04d-%02d-%02d" % [int(fields[2].value), int(fields[0].value), int(fields[1].value)]
		if not _valid_recovery_date(value):
			_show_update_message("Check Date", "Choose a valid calendar date today or earlier.")
			return
		recovery_date = value
		_save_personal_data()
		show_recovery()
		popup.queue_free()
		_maybe_show_anniversary.call_deferred()
	)
	popup.canceled.connect(popup.queue_free)
	popup.close_requested.connect(popup.queue_free)
	add_child(popup)
	popup.popup_centered()

func _confirm_delete_recovery_date() -> void:
	var popup := ConfirmationDialog.new()
	popup.title = "Delete Recovery Date?"
	_style_recovery_dialog(popup)
	popup.dialog_text = "This removes your start date and milestones from this device."
	popup.confirmed.connect(func():
		recovery_date = ""
		_save_personal_data()
		show_recovery()
		popup.queue_free()
	)
	popup.canceled.connect(popup.queue_free)
	popup.close_requested.connect(popup.queue_free)
	add_child(popup)
	popup.popup_centered()

func _reset_meeting_filters() -> void:
	_spot_meeting_filters_open = false
	selected_meeting_day = "Any day"
	meeting_query = ""
	meeting_fellowship = "All fellowships"
	meeting_time_filter = "Any time"
	meeting_format_filter = "Any format"
	show_meetings()

func _style_recovery_dialog(popup: ConfirmationDialog) -> void:
	var colors := Theme.new()
	colors.set_stylebox("panel", "AcceptDialog", _ui_style(Color("#23080E"), 12, 1, 16))
	colors.set_stylebox("embedded_border", "Window", _ui_style(Color("#23080E"), 12, 1, 8))
	colors.set_stylebox("embedded_unfocused_border", "Window", _ui_style(Color("#23080E"), 12, 1, 8))
	colors.set_color("title_color", "Window", GOLD)
	colors.set_color("title_outline_modulate", "Window", Color.TRANSPARENT)
	colors.set_font_size("title_font_size", "Window", 18)
	colors.set_color("font_color", "Label", TEXT)
	colors.set_font_size("font_size", "Label", 16)
	popup.theme = colors
	for button in [popup.get_ok_button(), popup.get_cancel_button()]:
		button.custom_minimum_size.y = 46
		button.add_theme_font_size_override("font_size", 16)
		button.add_theme_color_override("font_color", GOLD)
		button.add_theme_color_override("font_hover_color", TEXT)
		button.add_theme_color_override("font_pressed_color", TEXT)
		button.add_theme_stylebox_override("normal", _ui_style(CARD, 9, 1, 10))
		button.add_theme_stylebox_override("hover", _ui_style(Color("#5B1423"), 9, 1, 10))
		button.add_theme_stylebox_override("pressed", _ui_style(Color("#741326"), 9, 1, 10))
		button.add_theme_stylebox_override("focus", _ui_style(Color("#5B1423"), 9, 1, 10))

func _display_recovery_date(value: String) -> String:
	var parts := value.split("-")
	if parts.size() != 3:
		return value
	return "%02d/%02d/%04d" % [int(parts[1]), int(parts[2]), int(parts[0])]

func _recovery_today() -> String:
	return Time.get_date_string_from_system()

func _calendar_day_stamp(value: String) -> int:
	return int(Time.get_unix_time_from_datetime_string(value + "T00:00:00"))

func _shift_recovery_months(months: int) -> String:
	var parts := recovery_date.split("-")
	var absolute := int(parts[0]) * 12 + int(parts[1]) - 1 + months
	var year := int(absolute / 12)
	var month := absolute % 12 + 1
	var lengths := [31, 29 if year % 4 == 0 and (year % 100 != 0 or year % 400 == 0) else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	return "%04d-%02d-%02d" % [year, month, mini(int(parts[2]), int(lengths[month - 1]))]

func _recovery_stats(today: String = "") -> Dictionary:
	if not _valid_recovery_date(recovery_date):
		return {}
	if today.is_empty():
		today = _recovery_today()
	var start := recovery_date.split("-")
	var now := today.split("-")
	var months := (int(now[0]) - int(start[0])) * 12 + int(now[1]) - int(start[1])
	if _shift_recovery_months(months) > today:
		months -= 1
	months = maxi(months, 0)
	var years := int(months / 12)
	var days := maxi(0, int((_calendar_day_stamp(today) - _calendar_day_stamp(recovery_date)) / 86400))
	var remaining_days := maxi(0, int((_calendar_day_stamp(today) - _calendar_day_stamp(_shift_recovery_months(months))) / 86400))
	var duration_parts := PackedStringArray()
	if years > 0:
		duration_parts.append(str(years) + (" year" if years == 1 else " years"))
	if months % 12 > 0:
		duration_parts.append(str(months % 12) + (" month" if months % 12 == 1 else " months"))
	if remaining_days > 0 or duration_parts.is_empty():
		duration_parts.append(str(remaining_days) + (" day" if remaining_days == 1 else " days"))
	var anniversary := years > 0 and _shift_recovery_months(years * 12) == today
	var previous_date := recovery_date
	var next_date := _shift_recovery_months((years + 1) * 12)
	var next_label := str(years + 1) + (" year anniversary" if years + 1 == 1 else " year anniversary")
	var targets: Array = []
	for count in [1, 7, 30, 60, 90]:
		targets.append({"date": Time.get_date_string_from_unix_time(_calendar_day_stamp(recovery_date) + int(count) * 86400), "label": str(count) + (" day" if count == 1 else " days")})
	targets.append({"date": _shift_recovery_months(6), "label": "6 months"})
	targets.append({"date": _shift_recovery_months(9), "label": "9 months"})
	targets.append({"date": _shift_recovery_months(18), "label": "18 months"})
	for year in range(1, years + 2):
		targets.append({"date": _shift_recovery_months(year * 12), "label": str(year) + " year anniversary"})
	targets.sort_custom(func(a: Dictionary, b: Dictionary): return str(a.date) < str(b.date))
	for target in targets:
		if str(target.date) <= today:
			previous_date = str(target.date)
		else:
			next_date = str(target.date)
			next_label = str(target.label)
			break
	var distance := maxi(1, _calendar_day_stamp(next_date) - _calendar_day_stamp(previous_date))
	var progress := clampf(float(_calendar_day_stamp(today) - _calendar_day_stamp(previous_date)) / float(distance), 0.0, 1.0)
	return {"days": days, "years": years, "months": months, "duration": ", ".join(duration_parts), "anniversary": anniversary, "next_date": next_date, "next_label": next_label, "remaining": maxi(0, int((_calendar_day_stamp(next_date) - _calendar_day_stamp(today)) / 86400)), "progress": progress}

func _recovery_badges(stats: Dictionary) -> Array[String]:
	var badges: Array[String] = []
	var days := int(stats.get("days", 0))
	for count in [1, 7, 30, 60, 90]:
		if days >= count:
			badges.append(str(count) + (" day" if count == 1 else " days"))
	if int(stats.get("months", 0)) >= 6:
		badges.append("6 months")
	if int(stats.get("months", 0)) >= 9:
		badges.append("9 months")
	var years := int(stats.get("years", 0))
	for year in range(1, mini(years, 5) + 1):
		badges.append(str(year) + (" year" if year == 1 else " years"))
		if year == 1 and int(stats.get("months", 0)) >= 18:
			badges.append("18 months")
	if years > 5:
		badges.append(str(years) + " years")
	if badges.is_empty():
		badges.append("A new beginning")
	return badges

func _add_anniversary_toggle(box: VBoxContainer) -> void:
	_add_setting_toggle(box, "Anniversary celebrations", anniversary_celebrations, func(enabled: bool):
		anniversary_celebrations = enabled
		_save_personal_data()
	)

func _add_setting_toggle(box: VBoxContainer, caption: String, enabled: bool, action: Callable) -> CheckButton:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.custom_minimum_size.y = 58
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := _ui_style(CARD, 11, 1)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", style)
	box.add_child(panel)
	var toggle := CheckButton.new()
	toggle.text = caption
	toggle.custom_minimum_size.y = 42
	toggle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	toggle.focus_mode = Control.FOCUS_NONE
	toggle.mouse_filter = Control.MOUSE_FILTER_PASS
	toggle.mouse_force_pass_scroll_events = true
	toggle.add_theme_font_size_override("font_size", 15)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		toggle.add_theme_color_override(state, TEXT)
	toggle.add_theme_color_override("font_disabled_color", MUTED)
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		toggle.add_theme_stylebox_override(state, _ui_style(Color.TRANSPARENT, 0, 0))
	toggle.set_pressed_no_signal(enabled)
	toggle.toggled.connect(action)
	panel.add_child(toggle)
	return toggle

func _recovery_coin(caption: String, height: int) -> Control:
	var coin := Control.new()
	coin.custom_minimum_size.y = height
	coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coin.draw.connect(func():
		var center := coin.size * 0.5
		var radius := float(height) * 0.43
		coin.draw_circle(center, radius, Color("#321019"))
		coin.draw_arc(center, radius, 0, TAU, 96, Color("#C5A25B"), 3, true)
		coin.draw_arc(center, radius - 7, 0, TAU, 96, Color("#785B33"), 1, true)
	)
	coin.resized.connect(coin.queue_redraw)
	var words := VBoxContainer.new()
	words.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_theme_constant_override("separation", 4)
	coin.add_child(words)
	var label := _ui_label(caption, 14 if height <= 100 else (17 if height <= 150 else 24), GOLD)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.add_child(label)
	var motto := _ui_label("ONE DAY AT A TIME", 7 if height <= 100 else (9 if height <= 150 else 11), MUTED)
	motto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.add_child(motto)
	return coin

func _recovery_overlay() -> Dictionary:
	if has_node("RecoveryOverlay"):
		return {}
	touch_scroll_velocity = 0.0
	touch_scroll_tracking = false
	touch_scroll_dragging = false
	if is_instance_valid(touch_scroll_pressed_button) and touch_scroll_button_disabled_by_drag:
		touch_scroll_pressed_button.disabled = false
	touch_scroll_pressed_button = null
	touch_scroll_button_disabled_by_drag = false
	var overlay := Control.new()
	overlay.name = "RecoveryOverlay"
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 2500
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)
	var backdrop := ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.04, 0.01, 0.02, 0.92)
	overlay.add_child(backdrop)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	for side in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 70)
	overlay.add_child(margin)
	var center := CenterContainer.new()
	margin.add_child(center)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(minf(380, get_viewport_rect().size.x - 48), maxf(180, minf(660, get_viewport_rect().size.y - 140)))
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	center.add_child(scroll)
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var style := _ui_style(CARD, 18, 1, 20)
	style.border_color = Color("#A8783F")
	panel.add_theme_stylebox_override("panel", style)
	scroll.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	return {"overlay": overlay, "box": box}

func _anniversary_key(today: String = "") -> String:
	if today.is_empty():
		today = _recovery_today()
	var stats := _recovery_stats(today)
	if not bool(stats.get("anniversary", false)):
		return ""
	return recovery_date + ":" + today

func _should_celebrate(today: String = "") -> bool:
	var key := _anniversary_key(today)
	return anniversary_celebrations and not key.is_empty() and key != last_anniversary_seen

func _maybe_show_anniversary() -> void:
	if not opening_complete or not is_instance_valid(content) or has_node("RecoveryOverlay") or not _should_celebrate():
		return
	var view := _recovery_overlay()
	if view.is_empty():
		return
	var overlay: Control = view.overlay
	anniversary_overlay = overlay
	var box: VBoxContainer = view.box
	var stats := _recovery_stats()
	last_anniversary_seen = _anniversary_key()
	_save_personal_data()
	var years := int(stats.get("years", 0))
	var coin := _recovery_coin(str(years) + (" YEAR" if years == 1 else " YEARS"), 190)
	box.add_child(coin)
	var headline := _ui_label("Celebrating " + str(years) + (" Year" if years == 1 else " Years"), 27, GOLD)
	headline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(headline)
	var body := _ui_label("One day at a time.\nToday, we celebrate you.", 18, TEXT)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(body)
	box.add_child(_ui_label("Thank you for being part of The Spot community.", 15, MUTED))
	box.add_child(_ui_action("Continue to The Spot", func(): overlay.queue_free()))
	var confetti := RecoveryConfetti.new()
	confetti.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	confetti.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(confetti)
	if not OS.has_feature("headless"):
		var tween := coin.create_tween()
		tween.tween_property(coin, "modulate:a", 0.6, 0.7)
		tween.tween_property(coin, "modulate:a", 1.0, 0.7)

class RecoveryConfetti extends Control:
	var elapsed := 0.0
	func _process(delta: float) -> void:
		elapsed += delta
		if elapsed >= 5.0:
			queue_free()
			return
		queue_redraw()
	func _draw() -> void:
		var colors := [Color("#D4B36B"), Color("#F5F1E8"), Color("#8D3A4C")]
		for i in range(28):
			var x := fposmod(float(i * 79) + sin(elapsed * 1.4 + i) * 14, maxf(size.x, 1))
			var y := fposmod(float(i * 41) + elapsed * (55 + i % 5 * 12), maxf(size.y, 1))
			var color: Color = colors[i % 3]
			color.a = minf(0.8, maxf(0, 5.0 - elapsed))
			draw_rect(Rect2(x, y, 4 + i % 3, 8), color)

func _edit_recovery_reflection() -> void:
	var view := _recovery_overlay()
	if view.is_empty():
		return
	var overlay: Control = view.overlay
	var box: VBoxContainer = view.box
	box.add_child(_ui_label("My Recovery Reflection", 23, GOLD))
	box.add_child(_ui_label("What has recovery made possible for you?", 16, TEXT))
	var editor := TextEdit.new()
	editor.text = recovery_reflection
	editor.placeholder_text = "Write a moment of gratitude or something you are proud of..."
	editor.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	editor.custom_minimum_size = Vector2(0, 180)
	editor.add_theme_stylebox_override("normal", _ui_style(Color("#23080E"), 10, 1, 10))
	editor.add_theme_stylebox_override("focus", _ui_style(Color("#23080E"), 10, 1, 10))
	editor.add_theme_color_override("font_color", TEXT)
	editor.add_theme_font_size_override("font_size", 16)
	box.add_child(editor)
	var status := _ui_label("Private. Saved on this device only.", 13, MUTED)
	box.add_child(status)
	box.add_child(_ui_action("Save Reflection", func():
		if editor.text.length() > 4000:
			status.text = "Please keep your reflection to 4,000 characters or fewer."
			return
		recovery_reflection = editor.text.strip_edges()
		_save_personal_data()
		overlay.queue_free()
		show_recovery()
	))
	box.add_child(_ui_action("Cancel", func(): overlay.queue_free()))

func _milestone_message(include_date: bool) -> String:
	var stats := _recovery_stats()
	var day_count := str(stats.get("days", 0))
	var separator := day_count.length() - 3
	while separator > 0:
		day_count = day_count.insert(separator, ",")
		separator -= 3
	var message := "MY RECOVERY JOURNEY\n\n" + str(stats.get("duration", "")) + "\n" + day_count + " days of showing up for yourself.\n\nEvery day matters. This journey is yours."
	if include_date:
		message += "\n\nRecovery start date: " + _display_recovery_date(recovery_date)
	return message + "\nThe Spot Sober Lounge"

func _show_milestone_card() -> void:
	var view := _recovery_overlay()
	if view.is_empty():
		return
	var overlay: Control = view.overlay
	var box: VBoxContainer = view.box
	box.add_child(_recovery_coin("MY RECOVERY", 150))
	var message := _ui_label(_milestone_message(false), 22, GOLD)
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(message)
	var include_date := CheckButton.new()
	include_date.text = "Include my start date"
	include_date.custom_minimum_size.y = 44
	include_date.toggled.connect(func(enabled: bool): message.text = _milestone_message(enabled))
	box.add_child(include_date)
	var status := _ui_label("Save a screenshot or copy your message to share. Your reflection stays private.", 13, MUTED)
	box.add_child(status)
	box.add_child(_ui_action("Copy My Celebration", func():
		DisplayServer.clipboard_set(_milestone_message(include_date.button_pressed))
		status.text = "Message copied. Paste it wherever you choose."
	))
	box.add_child(_ui_action("Close", func(): overlay.queue_free()))

func _recovery_more_caption() -> String:
	if not _valid_recovery_date(recovery_date):
		return "Celebrate your progress and keep private reflections."
	return str(_recovery_stats().get("duration", "")) + " · One day at a time."

class MySpotIcon extends NavIcon:
	func _draw() -> void:
		var w := size.x
		var h := size.y
		draw_arc(Vector2(w * 0.5, h * 0.3), w * 0.13, 0, TAU, 32, icon_color, 2.5, true)
		draw_arc(Vector2(w * 0.5, h * 0.84), w * 0.30, PI, TAU, 32, icon_color, 2.5, true)
		draw_line(Vector2(w * 0.2, h * 0.84), Vector2(w * 0.8, h * 0.84), icon_color, 2.5, true)

func show_my_spot() -> void:
	_clear("My Spot")
	_add_page_header("My Spot", "Your connection to The Spot.", "my spot", "")
	var week := _ui_text_card("My Week at The Spot", "Your saved meetings and events, together in one schedule.")
	week.add_child(_ui_action("Plan My Week   ›", show_my_week))
	week.add_child(_ui_action("My Reminders   ›", _spot_show_reminders))
	var log := _ui_text_card("My Meeting Log", _spot_meeting_log_caption())
	log.add_child(_ui_action("View My Meeting Log   ›", _spot_open_current_log))
	log.add_child(_ui_action("Log a Meeting   +", _spot_open_log_form.bind({}, {})))
	var circle := _ui_text_card("Support Circle", "Keep trusted people within reach.")
	circle.add_child(_ui_action("Open Support Circle   ›", show_support_circle))
	if _valid_recovery_date(recovery_date):
		var stats := _recovery_stats()
		var hero := _ui_text_card("YOUR RECOVERY", "")
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		hero.add_child(row)
		var years := int(stats.get("years", 0))
		var caption := str(years) + (" YEAR" if years == 1 else " YEARS") if years > 0 else str(stats.get("days", 0)) + " DAYS"
		var coin := _recovery_coin(caption, 90)
		coin.custom_minimum_size.x = 100
		row.add_child(coin)
		var words := VBoxContainer.new()
		words.alignment = BoxContainer.ALIGNMENT_CENTER
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(words)
		words.add_child(_ui_label(str(stats.get("duration", "")), 23, GOLD))
		words.add_child(_ui_label(str(stats.get("days", 0)) + " days.\nOne day at a time.", 14, TEXT))
		var divider := ColorRect.new()
		divider.custom_minimum_size.y = 1
		divider.color = Color("#67303D")
		hero.add_child(divider)
		hero.add_child(_ui_label("Celebrating you today!" if bool(stats.get("anniversary", false)) else "Your next milestone · " + str(stats.get("next_label", "")), 14, GOLD))
		var progress := ProgressBar.new()
		progress.custom_minimum_size.y = 8
		progress.show_percentage = false
		progress.value = float(stats.get("progress", 0)) * 100
		progress.add_theme_stylebox_override("background", _ui_style(Color("#23080E"), 5, 0))
		progress.add_theme_stylebox_override("fill", _ui_style(Color("#C5A25B"), 5, 0))
		hero.add_child(progress)
		hero.add_child(_ui_label(_display_recovery_date(str(stats.get("next_date", ""))) + " · " + str(stats.get("remaining", 0)) + " days to go", 12, MUTED))
		hero.add_child(_ui_action("Celebrate My Progress   ›", show_recovery))
	else:
		var welcome := _ui_text_card("Your Journey Matters", "Save your meetings, keep private reflections, and celebrate your recovery. No account needed.")
		welcome.add_child(_ui_action("Set My Recovery Start Date", _edit_recovery_date))
	var next := _ui_text_card("My Next Plan", "")
	var now := int(Time.get_unix_time_from_system())
	var next_plan := _spot_next_saved_plan(now)
	if next_plan.is_empty():
		next.add_child(_ui_label("Save a meeting or event to start planning your week at The Spot.", 14, MUTED))
	else:
		_spot_add_saved_plan_preview(next, next_plan, "my_spot")
		next.add_child(_ui_label("Based on your saved schedule. Confirm any changes with The Spot.", 11, MUTED))
	next.add_child(_ui_action("View My Week   ›", show_my_week))
	next.add_child(_ui_action("My Meetings · " + str(saved_meetings.size()) + " saved   ›", show_my_meetings))
	var tools := _more_group("MAKE IT YOURS")
	var upcoming := _saved_upcoming_events(now).size()
	tools.add_child(_more_action_button("★", "My Events", str(upcoming) + " saved upcoming" if upcoming > 0 else "The gatherings you want to be part of.", show_my_events))
	tools.add_child(_more_action_button("⌖", "Plan a Visit", "Directions, contact information, and your first visit.", _show_contact_location))
	tools.add_child(_more_action_button("i", "Community Updates", "What's happening at The Spot.", show_community_updates))
	tools.add_child(_more_action_button("♥", "What The Spot Means to Me", "Read community testimonials and share your story.", show_our_stories))
	content.add_child(_ui_label("No account. Your personal information stays on this device.", 12, MUTED))

func _spot_next_saved_plan(now: int) -> Dictionary:
	var best: Dictionary = {}
	for meeting in _saved_meeting_records():
		var stamp := _next_meeting_timestamp(meeting, now)
		if stamp >= now and stamp > 0 and (best.is_empty() or stamp < int(best.stamp)):
			best = {"kind": "meeting", "stamp": stamp, "record": meeting}
	for item in _saved_upcoming_events(now):
		var stamp := int(item.dates.get("start", 0))
		if stamp >= now and stamp > 0 and (best.is_empty() or stamp < int(best.stamp)):
			best = {"kind": "event", "stamp": stamp, "record": item.record, "dates": item.dates}
	return best

func _spot_add_saved_plan_preview(box: VBoxContainer, plan: Dictionary, origin: String) -> void:
	var record: Dictionary = plan.record
	if plan.kind == "event":
		box.add_child(_spot_event_preview(record, plan.dates))
		box.add_child(_ui_action("Event Details   ›", show_event_details.bind(record)))
	else:
		box.add_child(_ui_label(_format_event_time(int(plan.stamp)) + " · Phoenix time", 13, GOLD))
		box.add_child(_ui_meeting_row(record, false))
		box.add_child(_ui_action("Meeting Details   ›", show_meeting_details.bind(record, origin)))

func _edit_spot_reflection() -> void:
	var view := _recovery_overlay()
	if view.is_empty():
		return
	var overlay: Control = view.overlay
	var box: VBoxContainer = view.box
	box.add_child(_ui_label("The Spot & My Recovery", 23, GOLD))
	box.add_child(_ui_label("What has The Spot brought to your recovery?", 17, TEXT))
	box.add_child(_ui_label("A place to belong? A connection that mattered? Think about why The Spot is important to you.", 14, MUTED))
	var editor := TextEdit.new()
	editor.text = spot_reflection
	editor.placeholder_text = "The Spot has helped me…"
	editor.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	editor.custom_minimum_size = Vector2(0, 180)
	editor.add_theme_stylebox_override("normal", _ui_style(Color("#23080E"), 10, 1, 10))
	editor.add_theme_stylebox_override("focus", _ui_style(Color("#23080E"), 10, 1, 10))
	editor.add_theme_color_override("font_color", TEXT)
	editor.add_theme_font_size_override("font_size", 16)
	box.add_child(editor)
	var status := _ui_label("Private. This note is not sent to The Spot or included in your milestone card.", 12, MUTED)
	box.add_child(status)
	box.add_child(_ui_action("Save My Reflection", func():
		if editor.text.length() > 4000:
			status.text = "Please keep your reflection to 4,000 characters or fewer."
			return
		spot_reflection = editor.text.strip_edges()
		_save_personal_data()
		overlay.queue_free()
		show_my_spot()
	))
	box.add_child(_ui_action("Cancel", func(): overlay.queue_free()))

func _plain_spot_content(raw: String) -> String:
	var hidden := RegEx.new()
	hidden.compile("(?is)<(script|style)[^>]*>.*?</\\1>")
	var clean := hidden.sub(raw, "", true)
	var breaks := RegEx.new()
	breaks.compile("(?i)<br\\s*/?>|</p>|</div>|</li>|</h[1-6]>")
	clean = breaks.sub(clean, "\n", true)
	var tags := RegEx.new()
	tags.compile("<[^>]+>")
	clean = _decode_text(tags.sub(clean, "", true)).replace("&#8212;", "—").replace("&lt;", "<").replace("&gt;", ">")
	while clean.contains("\n\n\n"):
		clean = clean.replace("\n\n\n", "\n\n")
	return clean.strip_edges().substr(0, 12000)

func show_event_details(record: Dictionary) -> void:
	if title_label.text != "Event Details":
		_spot_event_origin = title_label.text if title_label.text in ["Events", "My Events", "My Week at The Spot", "Welcome Home", "My Spot"] else "Events"
		_spot_event_return_scroll = main_scroll.scroll_vertical
	var requested_url := str(record.get("link", ""))
	for current in _merged_live_events():
		if current is Dictionary and str(current.get("link", "")) == requested_url and not requested_url.is_empty():
			record = current
			break
	_clear("Event Details")
	event_details_record = record.duplicate(true)
	_spot_add_back_action(_spot_event_back_caption(), _spot_back_from_event)
	_add_page_header("Event Details", "Make plans to connect at The Spot.", "events", "")
	var url := str(record.get("link", ""))
	if not event_metadata.has(url) and saved_events.has(url):
		event_metadata[url] = saved_events[url].get("dates", {}).duplicate(true)
	_add_live_event_card(record, event_metadata.has(url))
	var card := content.get_child(content.get_child_count() - 1) as PanelContainer
	var box := card.get_child(0) as VBoxContainer
	var details_button := box.get_child(box.get_child_count() - 1)
	box.remove_child(details_button)
	details_button.queue_free()
	var body: Variant = record.get("content", {})
	var description := _plain_spot_content(str(body.get("rendered", ""))) if body is Dictionary else ""
	box.add_child(_spot_plan_actions("event", record))
	box.add_child(_ui_action("Add to Calendar", _add_event_to_calendar.bind(record)))
	box.add_child(_ui_label("About This Gathering", 18, GOLD))
	box.add_child(_ui_label(description if not description.is_empty() else "The published flyer contains the event information. Contact The Spot if you have questions or need help confirming the details.", 14, TEXT))
	var visit := _ui_text_card("Plan Your Visit", "The Spot Sober Lounge\n4220 W Northern Ave · Suite 111 · Phoenix, Arizona\nCheck the flyer for any alternate venue or special arrangements.")
	visit.add_child(_ui_action("Get Directions", _show_map_choice))
	visit.add_child(_ui_action("Contact The Spot", _show_contact_location))
	if not url.is_empty():
		visit.add_child(_ui_action("Original Event Listing", _open_more_link.bind(url)))
	content.add_child(_ui_action("Back to " + _spot_event_back_caption(), _spot_back_from_event))

func _spot_event_back_caption() -> String:
	match _spot_event_origin:
		"Welcome Home": return "Home"
		"My Events": return "My Events"
		"My Spot": return "My Spot"
		"My Week at The Spot": return "My Week"
	return "Events"

func _spot_back_from_event() -> void:
	var origin := _spot_event_origin
	var scroll := _spot_event_return_scroll
	match origin:
		"Welcome Home": show_home()
		"My Events": show_my_events()
		"My Spot": show_my_spot()
		"My Week at The Spot": show_my_week()
		_: show_events(false)
	_spot_restore_page_scroll(title_label.text, scroll)
	if origin == "Events":
		_spot_reveal_returned_event.call_deferred(str(event_details_record.get("link", "")), _spot_page_build_serial)

func _spot_reveal_returned_event(url: String, serial: int) -> void:
	# Reveal the original card after layout. A later page change cancels this.
	await get_tree().process_frame
	if serial != _spot_page_build_serial or not is_instance_valid(title_label) or title_label.text != "Events" or not is_instance_valid(_spot_event_results):
		return
	for child in _spot_event_results.get_children():
		if child is Control and not url.is_empty() and str(child.get_meta("spot_event_link", "")) == url:
			main_scroll.scroll_vertical = maxi(0, roundi(main_scroll.scroll_vertical + child.global_position.y - main_scroll.global_position.y - 8))
			return

func _spot_add_back_action(caption: String, action: Callable) -> void:
	var back := _ui_action("‹   " + caption, action)
	back.alignment = HORIZONTAL_ALIGNMENT_LEFT
	back.add_theme_stylebox_override("normal", _ui_style(Color.TRANSPARENT, 0, 0, 8))
	content.add_child(back)

func _spot_restore_page_scroll(page: String, position_y: int) -> void:
	var serial := _spot_page_build_serial
	await get_tree().process_frame
	if serial == _spot_page_build_serial and is_instance_valid(title_label) and title_label.text == page:
		main_scroll.scroll_vertical = position_y

func _week_items(now: int) -> Array:
	var items: Array = []
	var local := Time.get_datetime_dict_from_unix_time(now + PHOENIX_UTC_OFFSET)
	var today_start := now - int(local.hour) * 3600 - int(local.minute) * 60 - int(local.second)
	var finish := today_start + 7 * 86400
	for meeting in _saved_meeting_records():
		var stamp := _next_meeting_timestamp(meeting, now)
		if stamp >= now and stamp < finish:
			items.append({"stamp": stamp, "kind": "meeting", "record": meeting})
	for item in _saved_upcoming_events(now):
		var stamp := int(item.dates.get("start", 0))
		var end := int(item.dates.get("end", stamp + 4 * 3600))
		if stamp > 0 and stamp < finish and end >= now:
			items.append({"stamp": stamp, "kind": "event", "record": item.record})
	items.sort_custom(func(a: Dictionary, b: Dictionary): return int(a.stamp) < int(b.stamp))
	return items

func show_community_updates() -> void:
	_clear("Community Updates")
	_add_page_header("Community Updates", "Stay connected with The Spot.", "more", "")
	_ui_text_card("Catch up with the community", "Find The Spot’s latest announcements, photos, and community news on our Facebook Page.")
	content.add_child(_ui_action("Latest updates on Facebook   ›", _open_community_facebook))
	content.add_child(_ui_label("Opens Facebook in the app or your browser.", 12, MUTED))
	content.add_child(_ui_action("Upcoming Events", show_events))
	content.add_child(_ui_action("Back to More", show_more))

func _open_community_facebook() -> void:
	OS.shell_open("https://www.facebook.com/thespotsoberlounge/")

func show_our_stories() -> void:
	stories_view_generation += 1
	_clear("Testimonials")
	_add_testimonials_hero()
	if not stories_notice.is_empty():
		content.add_child(_ui_label(stories_notice, 15, GOLD))
	if not stories_error.is_empty():
		content.add_child(_ui_label(stories_error, 14, MUTED))
	elif stories_loading:
		content.add_child(_ui_label("Loading community stories...", 14, MUTED))
	elif stories_loaded and spot_stories.is_empty():
		content.add_child(_ui_label("Be part of our first stories. Share what The Spot has meant to you.", 15, TEXT))
	if not spot_stories.is_empty():
		content.add_child(_ui_label("COMMUNITY VOICES", 12, GOLD))
	for record in spot_stories:
		if record is Dictionary:
			_add_testimonial_card(record)
	if stories_has_more:
		var more := _ui_action("Loading..." if stories_loading else "Load more testimonials   ↓", _load_more_spot_stories)
		more.disabled = stories_loading
		content.add_child(more)
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 10)
	content.add_child(footer)
	var refresh := _testimonial_secondary_action("↻  Refresh", _refresh_spot_stories)
	refresh.disabled = stories_loading
	footer.add_child(refresh)
	footer.add_child(_testimonial_secondary_action("‹  Back to More", show_more))
	content.add_child(_testimonial_secondary_action("Report abuse: " + SPOT_ABUSE_EMAIL, _email_testimonial_support))
	content.add_child(_testimonial_secondary_action("Restore stories from blocked contributors", _confirm_restore_testimonial_blocks))
	if not stories_loaded and not stories_loading and stories_error.is_empty():
		_refresh_spot_stories()

func _stories_headers() -> PackedStringArray:
	return PackedStringArray(["apikey: " + SPOT_SUPABASE_PUBLISHABLE_KEY, "Content-Type: application/json", "Accept: application/json"])

func _refresh_spot_stories() -> void:
	_request_spot_stories(false)

func _load_more_spot_stories() -> void:
	if stories_has_more and not stories_loading:
		_request_spot_stories(true)

func _spot_installation_token() -> String:
	if not story_installation_token.is_empty():
		return story_installation_token
	var settings := ConfigFile.new()
	if settings.load("user://spot_testimonial_safety.cfg") == OK:
		var saved := str(settings.get_value("safety", "installation_token", ""))
		var pattern := RegEx.new()
		pattern.compile("^[a-f0-9]{64}$")
		if pattern.search(saved) != null:
			story_installation_token = saved
			return saved
	var generated := Crypto.new().generate_random_bytes(32).hex_encode()
	settings.set_value("safety", "installation_token", generated)
	if settings.save("user://spot_testimonial_safety.cfg") != OK:
		return ""
	story_installation_token = generated
	return generated

func _spot_new_submission_id() -> String:
	var bytes := Crypto.new().generate_random_bytes(16)
	bytes[6] = (bytes[6] & 15) | 64
	bytes[8] = (bytes[8] & 63) | 128
	var value := bytes.hex_encode()
	return value.substr(0, 8) + "-" + value.substr(8, 4) + "-" + value.substr(12, 4) + "-" + value.substr(16, 4) + "-" + value.substr(20, 12)

func _request_spot_stories(append: bool) -> void:
	if stories_loading:
		return
	if stories_read_request == null:
		stories_read_request = HTTPRequest.new()
		stories_read_request.timeout = 15.0
		stories_read_request.body_size_limit = 1024 * 1024
		add_child(stories_read_request)
		stories_read_request.request_completed.connect(_on_spot_stories_received)
	stories_loading = true
	stories_appending = append
	stories_error = ""
	var token := _spot_installation_token()
	var payload := {"action": "list", "installation_token": token}
	if append:
		payload["cursor_date"] = stories_cursor_date
		payload["cursor_id"] = stories_cursor_id
	var error := ERR_CANT_CREATE if token.is_empty() else stories_read_request.request(SPOT_TESTIMONIALS_ENDPOINT, _stories_headers(), HTTPClient.METHOD_POST, JSON.stringify(payload))
	if error != OK:
		stories_loading = false
		stories_error = "We couldn't load stories. Please try again."
	if is_instance_valid(title_label) and title_label.text == "Testimonials":
		_redraw_testimonials_preserving_scroll()

func _on_spot_stories_received(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	stories_loading = false
	var data: Variant = JSON.parse_string(body.get_string_from_utf8()) if result == HTTPRequest.RESULT_SUCCESS and code in [200, 206] else null
	if data is Dictionary:
		data = data.get("stories", null)
	if data is Array:
		stories_has_more = data.size() > STORIES_PAGE_SIZE
		var page: Array = data.slice(0, STORIES_PAGE_SIZE)
		if not stories_appending:
			spot_stories.clear()
		for record in page:
			if not record is Dictionary:
				continue
			var exists := false
			for existing in spot_stories:
				if str(existing.get("id", "")) == str(record.get("id", "")):
					exists = true
					break
			if not exists:
				spot_stories.append(record)
		if not page.is_empty() and page.back() is Dictionary:
			stories_cursor_date = str(page.back().get("created_at", ""))
			stories_cursor_id = str(page.back().get("id", ""))
		elif not stories_appending:
			stories_cursor_date = ""
			stories_cursor_id = ""
		stories_loaded = true
		stories_error = ""
	else:
		stories_error = "We couldn't load more stories. Tap Load more to retry." if stories_appending else "We couldn't load stories. Please try again."
	if is_instance_valid(title_label) and title_label.text == "Testimonials":
		_redraw_testimonials_preserving_scroll()

func _redraw_testimonials_preserving_scroll() -> void:
	var position := main_scroll.scroll_vertical
	show_our_stories()
	_restore_testimonials_scroll(position, stories_view_generation)

func _restore_testimonials_scroll(position: int, generation: int) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(title_label) and title_label.text == "Testimonials" and stories_view_generation == generation:
		main_scroll.scroll_vertical = position

func _testimonial_preview(story: String) -> String:
	if story.length() <= 240:
		return story
	var preview := story.left(240)
	var last_space := preview.rfind(" ")
	if last_space > 180:
		preview = preview.left(last_space)
	return preview.strip_edges() + "…"

func _show_full_testimonial(record: Dictionary) -> void:
	stories_return_scroll = main_scroll.scroll_vertical
	_clear("Testimonial")
	_add_page_header("Their Story", "What The Spot means to our community.", "more", "")
	_add_testimonial_card(record, true)
	content.add_child(_ui_action("‹  Back to Testimonials", _back_to_testimonials))
	content.add_child(_testimonial_secondary_action("Share Your Story   ›", _show_share_story))
	content.add_child(_testimonial_secondary_action("Abuse support: " + SPOT_ABUSE_EMAIL, _email_testimonial_support.bind(str(record.get("id", "")))))

func _back_to_testimonials() -> void:
	show_our_stories()
	_restore_testimonials_scroll(stories_return_scroll, stories_view_generation)

func _show_share_story() -> void:
	_clear("Share Your Story")
	_add_page_header("Share Your Story", "Tell us what The Spot has meant to you.", "more", "")
	content.add_child(_ui_label("Stories that pass the automatic safety check publish immediately. Share only details you're comfortable making public.", 15, TEXT))
	content.add_child(_ui_label("First name (optional)", 14, GOLD))
	var name_field := LineEdit.new()
	name_field.placeholder_text = "Leave blank to appear as Anonymous"
	name_field.max_length = 60
	name_field.text = story_draft_name
	name_field.custom_minimum_size.y = 48
	name_field.add_theme_stylebox_override("normal", _ui_style(CARD, 10, 1, 10))
	name_field.add_theme_color_override("font_color", TEXT)
	name_field.add_theme_font_size_override("font_size", 15)
	name_field.text_changed.connect(func(value: String):
		story_draft_name = value
		story_submission_id = ""
	)
	name_field.editable = not story_submitting
	content.add_child(name_field)
	content.add_child(_ui_label("Your story · 20–2,000 characters", 14, GOLD))
	var editor := TextEdit.new()
	editor.placeholder_text = "How has The Spot helped you find connection or made a difference in your life?"
	editor.text = story_draft_body
	editor.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	editor.custom_minimum_size = Vector2(0, 210)
	editor.add_theme_stylebox_override("normal", _ui_style(CARD, 10, 1, 10))
	editor.add_theme_color_override("font_color", TEXT)
	editor.add_theme_font_size_override("font_size", 16)
	editor.text_changed.connect(func():
		story_draft_body = editor.text
		story_submission_id = ""
	)
	editor.editable = not story_submitting
	content.add_child(editor)
	content.add_child(_ui_label("By submitting, you give The Spot permission to publish your story and first name (or Anonymous) in the app. Please avoid other people's names or private information.", 13, MUTED))
	content.add_child(_ui_label("Your first name and story are sent to OpenAI for an automated content safety check before publication. Do not include private contact details. No app account or administrator approval is required.", 13, MUTED))
	var consent := CheckBox.new()
	consent.text = "I agree to the notice above."
	consent.button_pressed = story_moderation_consent
	consent.disabled = story_submitting
	consent.add_theme_font_size_override("font_size", 14)
	consent.add_theme_color_override("font_color", TEXT)
	consent.toggled.connect(func(value: bool): story_moderation_consent = value)
	content.add_child(consent)
	story_form_status = _ui_label("Sending your story..." if story_submitting else story_submit_error, 14, GOLD)
	content.add_child(story_form_status)
	var submit := _ui_action("Sending..." if story_submitting else "Publish My Testimonial", _submit_spot_story)
	submit.disabled = story_submitting
	content.add_child(submit)
	content.add_child(_ui_action("Back to Testimonials", show_our_stories))
	content.add_child(_testimonial_secondary_action("Abuse support: " + SPOT_ABUSE_EMAIL, _email_testimonial_support))

func _story_payload() -> Dictionary:
	var name := story_draft_name.strip_edges()
	if story_submission_id.is_empty():
		story_submission_id = _spot_new_submission_id()
	return {"action": "submit", "installation_token": _spot_installation_token(), "submission_id": story_submission_id, "display_name": "Anonymous" if name.is_empty() else name, "story": story_draft_body.strip_edges(), "consent_to_publish": true, "moderation_consent": story_moderation_consent}

func _submit_spot_story() -> void:
	if story_submitting:
		return
	var payload := _story_payload()
	var length := str(payload.story).length()
	story_submit_error = ""
	if length < 20 or length > 2000:
		story_submit_error = "Please write between 20 and 2,000 characters."
	elif str(payload.display_name).length() > 60:
		story_submit_error = "Please keep your first name to 60 characters or fewer."
	elif not story_moderation_consent:
		story_submit_error = "Please agree to the automatic safety-check and public-posting notice."
	elif str(payload.installation_token).is_empty():
		story_submit_error = "We couldn't save this app's private identifier. Please restart the app. Your draft is still here."
	if not story_submit_error.is_empty():
		if is_instance_valid(story_form_status):
			story_form_status.text = story_submit_error
		return
	if stories_submit_request == null:
		stories_submit_request = HTTPRequest.new()
		stories_submit_request.timeout = 45.0
		stories_submit_request.body_size_limit = 64 * 1024
		add_child(stories_submit_request)
		stories_submit_request.request_completed.connect(_on_spot_story_submitted)
	story_submitting = true
	var headers := _stories_headers()
	var error := stories_submit_request.request(SPOT_TESTIMONIALS_ENDPOINT, headers, HTTPClient.METHOD_POST, JSON.stringify(payload))
	if error != OK:
		story_submitting = false
		story_submit_error = "Your story couldn't be sent. Your draft is still here; please try again."
	_show_share_story()

func _on_spot_story_submitted(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	story_submitting = false
	var response: Variant = JSON.parse_string(body.get_string_from_utf8())
	if result == HTTPRequest.RESULT_SUCCESS and code >= 200 and code < 300 and response is Dictionary and response.get("published", false) == true:
		story_draft_name = ""
		story_draft_body = ""
		story_submit_error = ""
		story_submission_id = ""
		story_moderation_consent = false
		stories_notice = "Thank you! Your testimonial is now published."
		stories_loaded = false
		stories_error = ""
		if is_instance_valid(title_label) and title_label.text in ["Testimonials", "Share Your Story"]:
			show_our_stories()
	else:
		story_submit_error = str(response.get("error", "We couldn't confirm publication. Your draft is still here; you can retry safely.")) if response is Dictionary else "We couldn't confirm publication. Your draft is still here; you can retry safely."
		if is_instance_valid(title_label) and title_label.text == "Share Your Story":
			_show_share_story()

func _add_testimonials_hero() -> void:
	var panel := PanelContainer.new()
	var style := _ui_style(Color("#230810"), 18, 1, 22)
	style.border_color = Color("#AE8C48")
	style.border_width_top = 3
	style.shadow_color = Color(0, 0, 0, 0.35)
	style.shadow_size = 5
	panel.add_theme_stylebox_override("panel", style)
	content.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	box.add_child(_ui_label("TESTIMONIALS  ·  THE SPOT", 12, GOLD))
	box.add_child(_ui_label("A place to belong.", 32, GOLD))
	box.add_child(_ui_label("Real people. Real connection.\nSee what The Spot means to our community.", 16, TEXT))
	var share := _ui_action("Share Your Story   ›", _show_share_story)
	share.custom_minimum_size.y = 54
	share.add_theme_font_size_override("font_size", 17)
	share.add_theme_stylebox_override("normal", _ui_style(GOLD, 12, 0, 12))
	share.add_theme_stylebox_override("hover", _ui_style(Color("#F3CF61"), 12, 1, 12))
	share.add_theme_stylebox_override("pressed", _ui_style(Color("#DDB54D"), 12, 1, 12))
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		share.add_theme_color_override(state, Color("#2C0812"))
	box.add_child(share)

func _add_testimonial_card(record: Dictionary, full_story: bool = false) -> void:
	var panel := PanelContainer.new()
	var style := _ui_style(Color("#310C17"), 16, 1, 20)
	style.border_color = Color("#896A3D")
	style.border_width_left = 4
	style.shadow_color = Color(0, 0, 0, 0.3)
	style.shadow_size = 4
	style.shadow_offset = Vector2(0, 3)
	panel.add_theme_stylebox_override("panel", style)
	content.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	var story := str(record.get("story", ""))
	var displayed_story := story if full_story else _testimonial_preview(story)
	var body := _ui_label("“" + displayed_story + "”", 18, Color("#FFF6E9"))
	body.add_theme_constant_override("line_spacing", 5)
	box.add_child(body)
	var divider := HSeparator.new()
	var line := StyleBoxLine.new()
	line.color = Color("#735031")
	line.thickness = 1
	divider.add_theme_stylebox_override("separator", line)
	box.add_child(divider)
	var author := HBoxContainer.new()
	author.add_theme_constant_override("separation", 12)
	box.add_child(author)
	var name := str(record.get("display_name", "Anonymous"))
	var badge := PanelContainer.new()
	badge.custom_minimum_size = Vector2(42, 42)
	badge.add_theme_stylebox_override("panel", _ui_style(Color("#5B2533"), 21, 0, 4))
	var initial := _ui_label("♥" if name == "Anonymous" else name.left(1).to_upper(), 20, GOLD)
	initial.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	initial.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_child(initial)
	author.add_child(badge)
	var identity := VBoxContainer.new()
	identity.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identity.add_theme_constant_override("separation", 2)
	author.add_child(identity)
	identity.add_child(_ui_label(name, 17, GOLD))
	identity.add_child(_ui_label("The Spot community", 12, MUTED))
	if not full_story and story.length() > 240:
		box.add_child(_testimonial_secondary_action("Read full story   ›", _show_full_testimonial.bind(record)))
	var safety := HBoxContainer.new()
	safety.add_theme_constant_override("separation", 8)
	box.add_child(safety)
	safety.add_child(_testimonial_secondary_action("Report", _show_testimonial_report.bind(record)))
	safety.add_child(_testimonial_secondary_action("Block contributor", _confirm_block_testimonial_author.bind(record)))

func _email_testimonial_support(story_id: String = "") -> void:
	var subject := "The Spot — testimonial abuse report"
	var message := "Please describe the concern."
	if not story_id.is_empty():
		message += "\n\nTestimonial ID: " + story_id
	OS.shell_open("mailto:" + SPOT_ABUSE_EMAIL + "?subject=" + subject.uri_encode() + "&body=" + message.uri_encode())

func _show_testimonial_report(record: Dictionary) -> void:
	if stories_safety_busy:
		return
	var popup := ConfirmationDialog.new()
	popup.title = "Report this testimonial"
	popup.dialog_text = "Choose a reason. The story will be hidden for you and a report saved for abuse support."
	popup.ok_button_text = "Send report"
	var choices := OptionButton.new()
	var labels := ["Harassment or bullying", "Hateful content", "Sexual content", "Threats or harmful instructions", "Private information", "Spam or advertising", "Other concern"]
	var reasons := ["harassment", "hate", "sexual", "threat", "privacy", "spam", "other"]
	for label in labels:
		choices.add_item(label)
	choices.custom_minimum_size = Vector2(280, 48)
	popup.add_child(choices)
	add_child(popup)
	popup.confirmed.connect(func():
		_send_testimonial_safety_action("report", record, str(reasons[choices.selected]))
		popup.queue_free()
	)
	popup.canceled.connect(popup.queue_free)
	popup.popup_centered(Vector2i(340, 210))

func _confirm_block_testimonial_author(record: Dictionary) -> void:
	var popup := ConfirmationDialog.new()
	popup.title = "Block this contributor?"
	popup.dialog_text = "Their stories will be hidden on this installation. You can restore blocked stories from Testimonials. Older stories without a contributor identifier can only be hidden individually."
	popup.ok_button_text = "Block"
	add_child(popup)
	popup.confirmed.connect(func():
		_send_testimonial_safety_action("block", record)
		popup.queue_free()
	)
	popup.canceled.connect(popup.queue_free)
	popup.popup_centered(Vector2i(340, 210))

func _confirm_restore_testimonial_blocks() -> void:
	var popup := ConfirmationDialog.new()
	popup.title = "Restore blocked stories?"
	popup.dialog_text = "This clears your personal story and contributor blocks. Stories hidden by support will stay hidden."
	popup.ok_button_text = "Restore"
	add_child(popup)
	popup.confirmed.connect(func():
		_send_testimonial_safety_action("clear_blocks", {})
		popup.queue_free()
	)
	popup.canceled.connect(popup.queue_free)
	popup.popup_centered(Vector2i(340, 190))

func _send_testimonial_safety_action(action: String, record: Dictionary, reason: String = "") -> void:
	if stories_safety_busy:
		return
	var token := _spot_installation_token()
	if token.is_empty():
		stories_notice = "We couldn't save this app's private identifier. Please restart the app."
		show_our_stories()
		return
	if stories_safety_request == null:
		stories_safety_request = HTTPRequest.new()
		stories_safety_request.timeout = 45.0
		stories_safety_request.body_size_limit = 64 * 1024
		add_child(stories_safety_request)
		stories_safety_request.request_completed.connect(_on_testimonial_safety_action)
	stories_safety_action = action
	stories_safety_record = record.duplicate()
	var payload := {"action": action, "installation_token": token, "story_id": str(record.get("id", "")), "reason": reason}
	stories_safety_busy = true
	var error := stories_safety_request.request(SPOT_TESTIMONIALS_ENDPOINT, _stories_headers(), HTTPClient.METHOD_POST, JSON.stringify(payload))
	if error != OK:
		stories_safety_busy = false
		stories_notice = "We couldn't send that request. Please try again or email " + SPOT_ABUSE_EMAIL + "."
		show_our_stories()

func _on_testimonial_safety_action(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	stories_safety_busy = false
	var response: Variant = JSON.parse_string(body.get_string_from_utf8())
	if result != HTTPRequest.RESULT_SUCCESS or code < 200 or code >= 300 or not response is Dictionary:
		stories_notice = str(response.get("error", "We couldn't complete that request. Please try again.")) if response is Dictionary else "We couldn't complete that request. Please try again."
	else:
		if stories_safety_action == "report":
			stories_notice = "Report saved and this story hidden for you. Abuse support: " + SPOT_ABUSE_EMAIL + "."
		elif stories_safety_action == "block":
			stories_notice = "This older story is now hidden for you." if response.get("legacy_story_only", false) else "This contributor's stories are now hidden for you."
		else:
			stories_notice = "Your personal blocks have been cleared."
		stories_loaded = false
		stories_error = ""
		spot_stories.clear()
	if is_instance_valid(title_label) and title_label.text in ["Testimonials", "Testimonial"]:
		show_our_stories()

func _testimonial_secondary_action(caption: String, action: Callable) -> Button:
	var button := _ui_action(caption, action)
	button.custom_minimum_size.y = 42
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_stylebox_override("normal", _ui_style(Color("#230810"), 10, 1, 8))
	button.add_theme_stylebox_override("hover", _ui_style(Color("#4A1425"), 10, 1, 8))
	return button

# SPOT_CALENDAR_V25_BEGIN
var _spot_calendar_timer: Timer
var _spot_calendar_status: Label
var _spot_calendar_waiting := false

func _calendar_native() -> Object:
	if Engine.has_singleton("SpotCalendar"):
		var bridge := Engine.get_singleton("SpotCalendar")
		if bridge.has_method("is_available") and bridge.has_method("open_event") and bridge.has_method("take_result") and bool(bridge.call("is_available")):
			return bridge
	return null

func _calendar_meeting_payload(meeting: Dictionary, now: int) -> Dictionary:
	var start := _next_meeting_timestamp(meeting, now)
	if start <= 0:
		return {}
	var heading := _decode_text(str(meeting.get("meeting", "Meeting at The Spot"))).split("|")[0].strip_edges()
	return {"title": heading, "start": start, "end": start + 3600, "timezone": "America/Phoenix", "location": "The Spot Sober Lounge, 4220 W Northern Ave, Suite 111, Phoenix, AZ", "notes": "Meeting at The Spot Sober Lounge. " + str(meeting.get("room", "")) + "\nThe 60-minute duration is a starting estimate; confirm the end time and any schedule changes with The Spot.", "weekly": false, "kind": "meeting"}

func _calendar_event_payload(record: Dictionary, now: int) -> Dictionary:
	var url := str(record.get("link", ""))
	var dates: Dictionary = event_metadata.get(url, {})
	if dates.is_empty() and saved_events.get(url) is Dictionary:
		dates = saved_events[url].get("dates", {})
	var start := int(dates.get("start", 0))
	var end := int(dates.get("end", start + 3600))
	if start <= 0 or end <= now or end <= start:
		return {}
	var title_data: Variant = record.get("title", {})
	var heading := _decode_text(str(title_data.get("rendered", "Event at The Spot"))) if title_data is Dictionary else "Event at The Spot"
	return {"title": heading, "start": start, "end": end, "timezone": "America/Phoenix", "location": "The Spot Sober Lounge, 4220 W Northern Ave, Suite 111, Phoenix, AZ", "notes": "Event listed by The Spot Sober Lounge. Check the flyer for its venue and end time.\n" + url, "weekly": false, "kind": "event"}

func _add_meeting_to_calendar(meeting: Dictionary) -> void:
	_show_calendar_review(_calendar_meeting_payload(meeting, int(Time.get_unix_time_from_system())))

func _add_event_to_calendar(record: Dictionary) -> void:
	_show_calendar_review(_calendar_event_payload(record, int(Time.get_unix_time_from_system())))

func _show_calendar_review(payload: Dictionary) -> void:
	var view := _recovery_overlay()
	if view.is_empty():
		return
	var overlay: Control = view.overlay
	var box: VBoxContainer = view.box
	box.add_child(_ui_label("Add to Calendar", 24, GOLD))
	if payload.is_empty():
		box.add_child(_ui_label("This listing needs a confirmed date and time before it can be added to Calendar. Check the event details or contact The Spot.", 15, TEXT))
		box.add_child(_ui_action("Close", func(): overlay.queue_free()))
		return
	box.add_child(_ui_label(_format_event_time(int(payload.start)) + " · Phoenix time", 14, TEXT))
	box.add_child(_ui_label("Your phone will display this in your calendar's time zone.", 12, MUTED))
	box.add_child(_ui_label("Title", 13, GOLD))
	var name_field := LineEdit.new()
	name_field.text = str(payload.title)
	name_field.max_length = 200
	name_field.custom_minimum_size.y = 44
	name_field.add_theme_stylebox_override("normal", _ui_style(Color("#21090F"), 8, 1, 10))
	name_field.add_theme_color_override("font_color", TEXT)
	box.add_child(name_field)
	box.add_child(_ui_label("Location · edit if the flyer lists another venue", 12, GOLD))
	var place_field := LineEdit.new()
	place_field.text = str(payload.location)
	place_field.max_length = 500
	place_field.custom_minimum_size.y = 44
	place_field.add_theme_stylebox_override("normal", _ui_style(Color("#21090F"), 8, 1, 10))
	place_field.add_theme_color_override("font_color", TEXT)
	box.add_child(place_field)
	box.add_child(_ui_label("Duration in minutes · confirm the end time", 12, GOLD))
	var duration := SpinBox.new()
	duration.min_value = 1
	duration.max_value = 10080
	duration.step = 1
	duration.value = maxi(1, int((int(payload.end) - int(payload.start)) / 60))
	duration.custom_minimum_size.y = 44
	duration.get_line_edit().add_theme_stylebox_override("normal", _ui_style(Color("#21090F"), 8, 1, 10))
	duration.get_line_edit().add_theme_color_override("font_color", TEXT)
	box.add_child(duration)
	var recurrence := OptionButton.new()
	if str(payload.kind) == "meeting":
		recurrence.add_item("Just this meeting")
		recurrence.add_item("Weekly · next 12 meetings")
		recurrence.custom_minimum_size.y = 44
		recurrence.add_theme_stylebox_override("normal", _ui_style(CARD, 8, 1, 10))
		recurrence.add_theme_color_override("font_color", TEXT)
		box.add_child(recurrence)
	else:
		recurrence.queue_free()
	box.add_child(_ui_label("Review the date, time, repeat setting, and alert in your calendar editor before saving. Calendar entries won't automatically update if The Spot's schedule changes.", 12, MUTED))
	_spot_calendar_status = _ui_label("", 13, MUTED)
	var status := _spot_calendar_status
	box.add_child(status)
	var open := _ui_action("Continue to Calendar   ›", func():
		if name_field.text.strip_edges().is_empty():
			status.text = "Enter a title before continuing."
			return
		duration.apply()
		var request := payload.duplicate(true)
		request.title = name_field.text.strip_edges()
		request.location = place_field.text.strip_edges()
		request.end = int(request.start) + int(duration.value) * 60
		request.weekly = str(payload.kind) == "meeting" and recurrence.selected == 1
		var bridge := _calendar_native()
		if bridge == null:
			status.text = "Calendar isn't available on this device."
			return
		if _spot_calendar_waiting:
			status.text = "Finish or cancel the current calendar entry first."
			return
		bridge.call("take_result")
		var result := int(bridge.call("open_event", JSON.stringify(request)))
		if result != OK:
			status.text = "Couldn't open Calendar. Please try again."
			return
		status.text = "Review your entry in Calendar and choose Save or Cancel."
		_spot_calendar_waiting = true
		if not is_instance_valid(_spot_calendar_timer):
			_spot_calendar_timer = Timer.new()
			_spot_calendar_timer.wait_time = 0.25
			_spot_calendar_timer.timeout.connect(_poll_calendar_result)
			add_child(_spot_calendar_timer)
		_spot_calendar_timer.start()
	)
	if _calendar_native() == null:
		open.disabled = true
		status.text = "Calendar isn't available on this device."
	box.add_child(open)
	box.add_child(_ui_action("Close", func(): overlay.queue_free()))

func _poll_calendar_result() -> void:
	var bridge := _calendar_native()
	if bridge == null:
		_spot_calendar_waiting = false
		_spot_calendar_timer.stop()
		return
	var result := str(bridge.call("take_result"))
	if result.is_empty():
		return
	_spot_calendar_waiting = false
	_spot_calendar_timer.stop()
	if not is_instance_valid(_spot_calendar_status):
		return
	match result:
		"saved": _spot_calendar_status.text = "Saved to Calendar. Manage this entry and its alerts in your calendar app."
		"cancelled": _spot_calendar_status.text = "Calendar entry cancelled."
		"returned": _spot_calendar_status.text = "Back from Calendar. Check your calendar app to confirm whether you saved the entry."
		_: _spot_calendar_status.text = "Couldn't open Calendar. Check that a calendar app is installed and try again."
# SPOT_CALENDAR_V25_END

# SPOT_STABILITY_V26_BEGIN
var _spot_decode_thread: Thread
var _spot_decode_target: WeakRef
var _spot_decode_revision := 0
var _spot_decode_record: Dictionary = {}
var _spot_decode_bytes := PackedByteArray()
var _spot_texture_cache: Dictionary = {}

func _spot_texture(path: String) -> Texture2D:
	if not _spot_texture_cache.has(path):
		_spot_texture_cache[path] = load(path) as Texture2D
	return _spot_texture_cache[path]

func _spot_decode_image(body: PackedByteArray, maximum: int) -> Image:
	# This worker owns only raw bytes and its own Image, never scene-tree nodes.
	if body.is_empty() or body.size() > 8 * 1024 * 1024:
		return null
	var image := Image.new()
	var error := ERR_FILE_UNRECOGNIZED
	if body.size() >= 3 and body[0] == 255 and body[1] == 216:
		error = image.load_jpg_from_buffer(body)
	elif body.size() >= 8 and body[0] == 137 and body[1] == 80 and body[2] == 78 and body[3] == 71:
		error = image.load_png_from_buffer(body)
	elif body.size() >= 12 and body.slice(0, 4).get_string_from_ascii() == "RIFF" and body.slice(8, 12).get_string_from_ascii() == "WEBP":
		error = image.load_webp_from_buffer(body)
	if error != OK:
		return null
	var longest := maxi(image.get_width(), image.get_height())
	if longest > maximum:
		var ratio := float(maximum) / float(longest)
		image.resize(maxi(1, roundi(image.get_width() * ratio)), maxi(1, roundi(image.get_height() * ratio)), Image.INTERPOLATE_BILINEAR)
	return image

func _spot_finish_image_decode() -> void:
	if _spot_decode_thread == null or _spot_decode_thread.is_alive():
		return
	var image: Image = _spot_decode_thread.wait_to_finish()
	_spot_decode_thread = null
	var target: Variant = _spot_decode_target.get_ref() if _spot_decode_target != null else null
	_spot_decode_target = null
	var record: Dictionary = _spot_decode_record
	var source_bytes: PackedByteArray = _spot_decode_bytes
	_spot_decode_record = {}
	_spot_decode_bytes = PackedByteArray()
	if record.is_empty():
		return
	if image == null:
		var was_cached := bool(record.get("from_cache", false))
		if was_cached:
			DirAccess.remove_absolute(str(record.get("cache_path", "")))
		_retry_image_or_finish(record, was_cached)
		return
	# Cache only bytes that decoded as a genuine supported image.
	if not bool(record.get("from_cache", false)):
		var file := FileAccess.open(str(record["cache_path"]), FileAccess.WRITE)
		if file != null:
			file.store_buffer(source_bytes)
	if not _image_target_is_current(target, record) or int(target.get_meta("image_revision", 0)) != _spot_decode_revision:
		return
	target.texture = ImageTexture.create_from_image(image)
	if target.has_meta("shop_product_photo"):
		_fit_shop_product_image(target)
	if target.has_meta("event_poster"):
		_set_event_flyer_status(target, true)

func _exit_tree() -> void:
	# Shutdown joins safely; switching tabs never waits for a running worker.
	if _spot_decode_thread != null and _spot_decode_thread.is_started():
		_spot_decode_thread.wait_to_finish()
	_spot_decode_thread = null
# SPOT_STABILITY_V26_END

# SPOT_SCROLL_V27_BEGIN
func _spot_scroll_button_at_position(position: Vector2) -> BaseButton:
	if not is_instance_valid(main_scroll) or not main_scroll.get_global_rect().has_point(position):
		return null
	return _spot_hit_scroll_button(main_scroll, position)

func _spot_hit_scroll_button(node: Node, position: Vector2) -> BaseButton:
	if node is Control:
		var control := node as Control
		if not control.is_visible_in_tree():
			return null
		if control.clip_contents and not control.get_global_rect().has_point(position):
			return null
	# Reverse child order matches the usual visual stacking of these menu rows.
	var children := node.get_children()
	for index in range(children.size() - 1, -1, -1):
		var found := _spot_hit_scroll_button(children[index], position)
		if found != null:
			return found
	if node is BaseButton:
		var button := node as BaseButton
		if not button.disabled and button.mouse_filter != Control.MOUSE_FILTER_IGNORE and button.get_global_rect().has_point(position):
			return button
	return null
# SPOT_SCROLL_V27_END


# SPOT_COMMUNITY_V29_BEGIN
const SPOT_REMINDERS_PATH := "user://spot_reminders_v29.json"
var _spot_reminders: Dictionary = {}
var _spot_reminder_pending: Dictionary = {}
var _spot_reminder_status: Label
var _spot_reminder_save_button: Button
var _spot_community_timer: Timer

func _spot_community_start() -> void:
	if FileAccess.file_exists(SPOT_REMINDERS_PATH):
		var file := FileAccess.open(SPOT_REMINDERS_PATH, FileAccess.READ)
		if file != null:
			var data: Variant = JSON.parse_string(file.get_as_text())
			if data is Dictionary:
				_spot_reminders = data
	for id in _spot_reminders.keys():
		var record: Variant = _spot_reminders[id]
		if not record is Dictionary or (not bool(record.get("weekly", false)) and int(record.get("fire", 0)) <= int(Time.get_unix_time_from_system())):
			_spot_reminders.erase(id)
	_spot_community_timer = Timer.new()
	_spot_community_timer.wait_time = 0.3
	_spot_community_timer.timeout.connect(_spot_community_poll)
	add_child(_spot_community_timer)
	_spot_community_timer.start()

func _spot_community_bridge() -> Object:
	if Engine.has_singleton("SpotCalendar"):
		var bridge := Engine.get_singleton("SpotCalendar")
		if bridge.has_method("community_version") and int(bridge.call("community_version")) >= 29:
			return bridge
	return null

func _spot_store_reminders() -> bool:
	var file := FileAccess.open(SPOT_REMINDERS_PATH + ".tmp", FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(_spot_reminders))
	file.flush()
	var valid := file.get_error() == OK
	file.close()
	if not valid:
		return false
	return DirAccess.rename_absolute(SPOT_REMINDERS_PATH + ".tmp", SPOT_REMINDERS_PATH) == OK

func _spot_reminder_id(kind: String, record: Dictionary) -> String:
	var identity := _meeting_key(record) if kind == "meeting" else str(record.get("link", ""))
	return "spot." + kind + "." + identity.sha256_text().substr(0, 24)

func _spot_reminder_request(payload: Dictionary, minutes: int, weekly: bool, now: int) -> Dictionary:
	if payload.is_empty() or minutes not in [15, 30, 60]:
		return {}
	var start := int(payload.get("start", 0))
	var fire := start - minutes * 60
	# Never move a one-off reminder into the past or silently change its date.
	if fire <= now:
		if weekly:
			start += 7 * 86400
			fire += 7 * 86400
		else:
			return {}
	return {"id": str(payload.id), "title": str(payload.title).substr(0, 200), "body": "Starts in " + str(minutes) + " minutes at The Spot. Confirm any schedule changes.", "start": start, "fire": fire, "minutes": minutes, "weekly": weekly, "kind": str(payload.kind)}

func _spot_show_meeting_reminder(record: Dictionary) -> void:
	var payload := _calendar_meeting_payload(record, int(Time.get_unix_time_from_system()))
	if not payload.is_empty():
		payload.id = _spot_reminder_id("meeting", record)
	_spot_show_reminder(payload)

func _spot_show_event_reminder(record: Dictionary) -> void:
	var payload := _calendar_event_payload(record, int(Time.get_unix_time_from_system()))
	if not payload.is_empty():
		payload.id = _spot_reminder_id("event", record)
	_spot_show_reminder(payload)

func _spot_plan_actions(kind: String, record: Dictionary) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var reminder := _spot_show_meeting_reminder.bind(record) if kind == "meeting" else _spot_show_event_reminder.bind(record)
	row.add_child(_ui_action("Remind Me", reminder))
	row.add_child(_ui_action("Share", _spot_share_invitation.bind(kind, record)))
	return row

func _spot_show_reminder(payload: Dictionary) -> void:
	var view := _recovery_overlay()
	if view.is_empty():
		return
	var overlay: Control = view.overlay
	var box: VBoxContainer = view.box
	box.add_child(_ui_label("Make time for your people.", 23, GOLD))
	if payload.is_empty():
		box.add_child(_ui_label("This listing needs a confirmed future date and time before you can set a reminder.", 15, TEXT))
		box.add_child(_ui_action("Close", func(): overlay.queue_free()))
		return
	box.add_child(_ui_label(str(payload.title), 19, TEXT))
	box.add_child(_ui_label(_format_event_time(int(payload.start)) + " · Phoenix time", 14, MUTED))
	box.add_child(_ui_label("Remind me", 14, GOLD))
	var lead := OptionButton.new()
	for minutes in [15, 30, 60]:
		lead.add_item(str(minutes) + " minutes before", minutes)
	lead.select(1)
	lead.custom_minimum_size.y = 48
	lead.add_theme_stylebox_override("normal", _ui_style(CARD, 8, 1, 10))
	lead.add_theme_color_override("font_color", TEXT)
	box.add_child(lead)
	var weekly := CheckButton.new()
	weekly.text = "Repeat every week"
	weekly.custom_minimum_size.y = 48
	weekly.visible = str(payload.kind) == "meeting"
	box.add_child(weekly)
	var existing: Dictionary = _spot_reminders.get(str(payload.id), {})
	if not existing.is_empty():
		weekly.button_pressed = bool(existing.get("weekly", false))
		var index := lead.get_item_index(int(existing.get("minutes", 30)))
		if index >= 0:
			lead.select(index)
	box.add_child(_ui_label("Optional phone notification. The meeting or event name may appear on your lock screen. Reminders use the time shown here and do not automatically follow schedule changes. Delivery depends on your phone's notification and battery settings.", 12, MUTED))
	_spot_reminder_status = _ui_label("", 13, MUTED)
	var status := _spot_reminder_status
	box.add_child(status)
	var bridge := _spot_community_bridge()
	_spot_reminder_save_button = _ui_action("Save reminder", func():
		if not _spot_reminder_pending.is_empty():
			status.text = "Finish the current notification request first."
			return
		var request := _spot_reminder_request(payload, lead.get_selected_id(), weekly.visible and weekly.button_pressed, int(Time.get_unix_time_from_system()))
		if request.is_empty():
			status.text = "That reminder time has already passed. Choose a shorter lead time, or a weekly reminder for the next meeting."
			return
		if not _spot_reminders.has(request.id) and _spot_reminders.size() >= 30:
			status.text = "You can save 30 reminders. Remove one in My Reminders first."
			return
		_spot_reminder_pending = request
		_spot_reminder_save_button.disabled = true
		status.text = "Allow notifications if your phone asks."
		if int(bridge.call("schedule_reminder", JSON.stringify(request))) != OK:
			_spot_reminder_pending = {}
			_spot_reminder_save_button.disabled = false
			status.text = "Your phone couldn't schedule this reminder. Try again."
	)
	box.add_child(_spot_reminder_save_button)
	if bridge == null:
		_spot_reminder_save_button.disabled = true
		status.text = "App reminders require the updated phone build. Add to Calendar is still available."
	if not existing.is_empty():
		box.add_child(_ui_action("Remove reminder", func():
			if _spot_remove_reminder(str(payload.id)):
				overlay.queue_free()
			else:
				status.text = "Unable to remove the phone reminder. Please try again."
		))
	box.add_child(_ui_action("Close", func(): overlay.queue_free()))

func _spot_community_poll() -> void:
	var bridge := _spot_community_bridge()
	if bridge == null:
		return
	var result: Variant = JSON.parse_string(str(bridge.call("take_community_result")))
	if not result is Dictionary or _spot_reminder_pending.is_empty():
		return
	if str(result.get("id", "")) != str(_spot_reminder_pending.get("id", "")):
		return
	var message := "Your phone couldn't save the reminder. Please try again."
	if str(result.get("status", "")) == "scheduled":
		var id := str(_spot_reminder_pending.id)
		var previous: Variant = _spot_reminders.get(id)
		_spot_reminders[id] = _spot_reminder_pending.duplicate(true)
		if _spot_store_reminders():
			message = "Reminder saved on this phone." + (" Repeats weekly until you remove it." if bool(_spot_reminder_pending.weekly) else "")
		else:
			bridge.call("cancel_reminder", id)
			if previous is Dictionary:
				_spot_reminders[id] = previous
				bridge.call("schedule_reminder", JSON.stringify(previous))
			else:
				_spot_reminders.erase(id)
			message = "Not saved: check your phone's free storage and try again."
	elif str(result.get("status", "")) == "denied":
		message = "Notifications are off. Enable them in your phone's settings, then save the reminder again."
	_spot_reminder_pending = {}
	if is_instance_valid(_spot_reminder_status):
		_spot_reminder_status.text = message
	else:
		_show_update_message("Meeting reminders", message)
	if is_instance_valid(_spot_reminder_save_button):
		_spot_reminder_save_button.disabled = false

func _spot_remove_reminder(id: String) -> bool:
	if str(_spot_reminder_pending.get("id", "")) == id:
		return false
	var bridge := _spot_community_bridge()
	if bridge == null:
		return false
	var previous: Variant = _spot_reminders.get(id)
	_spot_reminders.erase(id)
	if not _spot_store_reminders():
		if previous is Dictionary:
			_spot_reminders[id] = previous
		return false
	if int(bridge.call("cancel_reminder", id)) != OK:
		if previous is Dictionary:
			_spot_reminders[id] = previous
		_spot_store_reminders()
		return false
	return true

func _spot_show_reminders() -> void:
	_clear("My Reminders")
	_add_page_header("My Reminders", "Make room for connection.", "my spot", "")
	var count := 0
	for id in _spot_reminders.keys():
		var record: Variant = _spot_reminders[id]
		if not record is Dictionary:
			continue
		if not bool(record.get("weekly", false)) and int(record.get("fire", 0)) <= int(Time.get_unix_time_from_system()):
			continue
		count += 1
		var local := Time.get_datetime_dict_from_unix_time(int(record.get("start", 0)) + PHOENIX_UTC_OFFSET)
		var when := str(WEEKDAYS[int(local.weekday)]) + " · " + Time.get_time_string_from_unix_time(int(record.get("start", 0)) + PHOENIX_UTC_OFFSET).substr(0, 5) + " Phoenix time · Weekly" if bool(record.get("weekly", false)) else _format_event_time(int(record.get("start", 0)))
		var box := _ui_text_card(str(record.get("title", "The Spot")), str(record.get("minutes", 30)) + " minutes before\n" + when)
		box.add_child(_ui_action("Remove reminder", func():
			if _spot_remove_reminder(str(id)):
				_spot_show_reminders()
			else:
				_show_update_message("Reminder", "Unable to remove this reminder. Check that you're using the updated phone build.")
		))
	if count == 0:
		_ui_text_card("Your plans, on your time.", "Choose Remind Me on a meeting or event to set an optional notification.")
	content.add_child(_ui_label("These are saved reminder settings. Your phone controls notification delivery. Times do not automatically update when a listing changes. Removing a saved meeting or event also removes its reminder.", 12, MUTED))
	var bridge := _spot_community_bridge()
	if bridge != null:
		content.add_child(_ui_action("Phone notification settings", func(): bridge.call("open_notification_settings")))
		content.add_child(_ui_action("Test notification · in 1 minute", _spot_test_reminder))
	content.add_child(_ui_action("Back to My Spot", show_my_spot))

func _spot_test_reminder() -> void:
	var bridge := _spot_community_bridge()
	if bridge == null or not _spot_reminder_pending.is_empty():
		return
	var now := int(Time.get_unix_time_from_system())
	_spot_reminder_pending = {"id": "spot.test", "title": "The Spot reminder test", "body": "Your phone reminders are working. You're welcome at The Spot.", "fire": now + 60, "start": now + 120, "minutes": 1, "weekly": false, "kind": "test"}
	_spot_reminder_status = null
	_spot_reminder_save_button = null
	if int(bridge.call("schedule_reminder", JSON.stringify(_spot_reminder_pending))) != OK:
		_spot_reminder_pending = {}
		_show_update_message("Reminder test", "Your phone couldn't schedule the test notification.")

func _spot_invitation(kind: String, record: Dictionary) -> String:
	var now := int(Time.get_unix_time_from_system())
	var payload := _calendar_meeting_payload(record, now) if kind == "meeting" else _calendar_event_payload(record, now)
	var heading := "Event at The Spot"
	var when := "Date to be confirmed — check the event details."
	if not payload.is_empty():
		heading = str(payload.title)
		when = _format_event_time(int(payload.start)) + " · Phoenix time"
	elif kind == "event":
		var title_data: Variant = record.get("title", {})
		if title_data is Dictionary:
			heading = _decode_text(str(title_data.get("rendered", heading)))
	return "Meet me at The Spot\n\n" + heading + "\n" + when + "\n\nThe Spot Sober Lounge\n4220 W Northern Ave · Suite 111\nPhoenix, Arizona\nCheck the listing or flyer for any alternate venue.\n\nConfirm current details with The Spot."

func _spot_share_invitation(kind: String, record: Dictionary) -> void:
	var view := _recovery_overlay()
	if view.is_empty():
		return
	var overlay: Control = view.overlay
	var box: VBoxContainer = view.box
	var text := _spot_invitation(kind, record)
	box.add_child(_ui_label("Bring someone along.", 24, GOLD))
	box.add_child(_ui_label(text, 15, TEXT))
	var bridge := _spot_community_bridge()
	if bridge != null:
		box.add_child(_ui_action("Share invitation", func():
			if int(bridge.call("share_text", text)) != OK:
				_show_update_message("Share invitation", "The share sheet couldn't open. Use Copy Details instead.")
		))
	else:
		box.add_child(_ui_label("Copy details to share. The native share sheet is available in the updated phone build.", 12, MUTED))
	var status := _ui_label("Only the details shown above are shared.", 12, MUTED)
	box.add_child(status)
	box.add_child(_ui_action("Copy details", func():
		DisplayServer.clipboard_set(text)
		status.text = "Copied. Paste into a message when you're ready."
	))
	box.add_child(_ui_action("Close", func(): overlay.queue_free()))

func _spot_week_status() -> void:
	var box := _ui_text_card("Your plans stay with you.", "Saved meeting times and event details are stored on this phone. You can use them without service; online flyers and images may be unavailable.")
	box.add_child(_ui_label(_offline_schedule_caption(), 12, MUTED))
	box.add_child(_ui_label("Refresh the listings when connected to check for changes. Reminders and calendar entries keep the time you chose until you change them.", 12, MUTED))
	box.add_child(_ui_action("My Reminders   ›", _spot_show_reminders))
# SPOT_COMMUNITY_V29_END

# SPOT_WEEK_V33_BEGIN
var _spot_week_selected_date := ""
var _spot_meeting_details_record: Dictionary = {}
var _spot_meeting_origin := "meetings"

func _spot_week_days(now: int) -> Array:
	var local := Time.get_datetime_dict_from_unix_time(now + PHOENIX_UTC_OFFSET)
	var start := now - int(local.hour) * 3600 - int(local.minute) * 60 - int(local.second)
	var days: Array = []
	for index in range(7):
		var stamp := start + index * 86400
		var day := Time.get_datetime_dict_from_unix_time(stamp + PHOENIX_UTC_OFFSET)
		days.append({"date": Time.get_date_string_from_unix_time(stamp + PHOENIX_UTC_OFFSET), "stamp": stamp, "weekday": int(day.weekday), "day": int(day.day)})
	return days

func _spot_week_item_date(item: Dictionary, now: int) -> String:
	var stamp := int(item.get("stamp", 0))
	# An event continuing from yesterday remains accessible under Today.
	var date := Time.get_date_string_from_unix_time(stamp + PHOENIX_UTC_OFFSET)
	var today := Time.get_date_string_from_unix_time(now + PHOENIX_UTC_OFFSET)
	return today if str(item.get("kind", "")) == "event" and date < today else date

func _spot_select_week_date(date: String) -> void:
	_spot_week_selected_date = date
	show_my_week()

func show_my_week() -> void:
	_clear("My Week at The Spot")
	_add_page_header("My Week", "Your saved plans · Phoenix time", "my spot", "")
	var personal_actions := HBoxContainer.new()
	personal_actions.add_theme_constant_override("separation", 8)
	content.add_child(personal_actions)
	personal_actions.add_child(_ui_action("Meeting Log", _spot_open_current_log))
	personal_actions.add_child(_ui_action("Log Attendance", _spot_open_log_form.bind({}, {})))
	var now := int(Time.get_unix_time_from_system())
	var days := _spot_week_days(now)
	var dates: Array = []
	for day in days:
		dates.append(str(day.date))
	if not dates.has(_spot_week_selected_date):
		_spot_week_selected_date = str(days[0].date)
	var groups: Dictionary = {}
	for item in _week_items(now):
		var date := _spot_week_item_date(item, now)
		if not groups.has(date):
			groups[date] = []
		groups[date].append(item)
	var strip := HBoxContainer.new()
	strip.add_theme_constant_override("separation", 4)
	content.add_child(strip)
	for day in days:
		var date := str(day.date)
		var selected := date == _spot_week_selected_date
		var button := Button.new()
		button.text = str(WEEKDAYS[int(day.weekday)]).substr(0, 3).to_upper() + "\n" + str(day.day) + "\n" + ("•" if groups.has(date) else " ")
		button.tooltip_text = str(WEEKDAYS[int(day.weekday)]) + " " + _display_recovery_date(date) + ", " + str(groups.get(date, []).size()) + " saved plans"
		button.custom_minimum_size.y = 82
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.mouse_force_pass_scroll_events = true
		button.add_theme_font_size_override("font_size", 13)
		var style := _ui_style(GOLD if selected else CARD, 9, 1, 4)
		style.border_color = GOLD if selected else Color("#8D3A4C")
		button.add_theme_stylebox_override("normal", style)
		button.add_theme_stylebox_override("pressed", style)
		button.add_theme_color_override("font_color", Color("#351016") if selected else TEXT)
		button.pressed.connect(_spot_select_week_date.bind(date))
		strip.add_child(button)
	var weekday := Time.get_datetime_dict_from_datetime_string(_spot_week_selected_date + "T00:00:00", true)
	content.add_child(_ui_label(str(WEEKDAYS[int(weekday.weekday)]) + " · " + _display_recovery_date(_spot_week_selected_date), 20, GOLD))
	var selected_items: Array = groups.get(_spot_week_selected_date, [])
	content.add_child(_ui_label(str(selected_items.size()) + (" saved plan" if selected_items.size() == 1 else " saved plans"), 13, MUTED))
	if selected_items.is_empty():
		_ui_text_card("Make room for connection.", "No upcoming saved plans for this day. Save meetings and events to see them here.")
	for item in selected_items:
		if str(item.kind) == "meeting":
			content.add_child(_spot_week_meeting_card(item.record, now))
		else:
			var title_data: Variant = item.record.get("title", {})
			var heading := _decode_text(str(title_data.get("rendered", "Event"))) if title_data is Dictionary else "Event"
			var box := _ui_text_card(heading, _format_event_time(int(item.stamp)) + " · Phoenix time")
			if int(item.stamp) < now:
				box.add_child(_ui_label("Already started · check the event details", 12, MUTED))
			box.add_child(_ui_action("Event Details   ›", show_event_details.bind(item.record)))
	var offline := _ui_text_card("Saved plans available offline", "Refresh listings when connected to check for changes.")
	for label in offline.get_children():
		if label is Label:
			label.add_theme_font_size_override("font_size", 14)
	var browse := HBoxContainer.new()
	browse.add_theme_constant_override("separation", 8)
	browse.add_child(_ui_action("Browse Meetings", show_meetings))
	browse.add_child(_ui_action("Explore Events", show_events))
	content.add_child(browse)
	content.add_child(_ui_label("Saved times and details work offline. New listings and remote images need a connection. Confirm schedule changes with The Spot.", 12, MUTED))

func _spot_week_meeting_card(meeting: Dictionary, now: int) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	box.add_child(_ui_meeting_row(meeting, false))
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 8)
	var reminder: Dictionary = _spot_reminders.get(_spot_reminder_id("meeting", meeting), {})
	var active := not reminder.is_empty() and (bool(reminder.get("weekly", false)) or int(reminder.get("fire", 0)) > now)
	footer.add_child(_ui_label(str(reminder.get("minutes", 30)) + "-minute reminder" if active else "Saved on this device", 12, MUTED))
	var open := _ui_action("Details   ›", show_meeting_details.bind(meeting, "week"))
	open.custom_minimum_size.y = 38
	open.add_theme_font_size_override("font_size", 13)
	footer.add_child(open)
	box.add_child(footer)
	return box

# One large touch target per meeting. Actions stay on its detail page.
func _spot_compact_meeting_card(meeting: Dictionary) -> Button:
	var button := Button.new()
	button.set_meta("spot_meeting_row", true)
	button.custom_minimum_size.y = 76
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.mouse_force_pass_scroll_events = true
	button.tooltip_text = _decode_text(str(meeting.get("meeting", "Meeting")))
	button.add_theme_stylebox_override("normal", _ui_style(CARD, 11, 1, 8))
	button.add_theme_stylebox_override("hover", _ui_style(Color("#741326"), 11, 1, 8))
	button.add_theme_stylebox_override("pressed", _ui_style(Color("#5B0715"), 11, 1, 8))
	var row := HBoxContainer.new()
	row.set_meta("spot_scroll_decoration", true)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 10
	row.offset_right = -10
	row.offset_top = 8
	row.offset_bottom = -8
	row.add_theme_constant_override("separation", 10)
	button.add_child(row)
	var badge := PanelContainer.new()
	badge.set_meta("spot_scroll_decoration", true)
	badge.custom_minimum_size = Vector2(60, 58)
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	badge.add_theme_stylebox_override("panel", _ui_style(GOLD, 9, 0, 4))
	row.add_child(badge)
	var time := str(meeting.get("time", "")).strip_edges().to_upper().replace(" ", "").replace("AM", "\nAM").replace("PM", "\nPM")
	var time_label := _ui_label(time, 16, Color("#351016"))
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	time_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_child(time_label)
	var info := VBoxContainer.new()
	info.set_meta("spot_scroll_decoration", true)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.add_theme_constant_override("separation", 2)
	row.add_child(info)
	var parts := _decode_text(str(meeting.get("meeting", "Meeting"))).split("|", false)
	info.add_child(_ui_label(parts[0].strip_edges() if not parts.is_empty() else "Meeting", 17, TEXT))
	var summary := _spot_meeting_summary(meeting)
	if not summary.is_empty():
		info.add_child(_ui_label(summary, 13, MUTED))
	if saved_meetings.has(_meeting_key(meeting)):
		info.add_child(_ui_label("Saved", 12, GOLD))
	var arrow := _ui_label("›", 24, GOLD)
	arrow.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	arrow.custom_minimum_size.x = 14
	arrow.autowrap_mode = TextServer.AUTOWRAP_OFF
	arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(arrow)
	# Wrapped names and room details must have enough vertical space on small phones.
	row.minimum_size_changed.connect(func():
		button.custom_minimum_size.y = maxf(76, row.get_combined_minimum_size().y + 16)
	)
	button.pressed.connect(show_meeting_details.bind(meeting, "meetings"))
	return button

func _personal_meeting_card(meeting: Dictionary) -> VBoxContainer:
	var card := VBoxContainer.new()
	card.add_theme_constant_override("separation", 6)
	card.add_child(_ui_meeting_row(meeting, false))
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	var saved := saved_meetings.has(_meeting_key(meeting))
	actions.add_child(_ui_action("Saved · Remove" if saved else "Save Meeting", _toggle_saved_meeting.bind(meeting)))
	var origin := "saved" if title_label.text == "My Meetings" else "meetings"
	actions.add_child(_ui_action("Details   ›", show_meeting_details.bind(meeting, origin)))
	card.add_child(actions)
	return card

func _spot_meeting_format(meeting: Dictionary) -> String:
	var parts := _decode_text(str(meeting.get("meeting", ""))).split("|", false)
	for index in range(1, parts.size()):
		var value := parts[index].strip_edges().to_upper()
		if value in ["O", "OPEN", "OPEN MEETING"]:
			return "open"
		if value in ["C", "CLOSED", "CLOSED MEETING"]:
			return "closed"
	return ""

func _spot_meeting_summary(meeting: Dictionary) -> String:
	var parts := _decode_text(str(meeting.get("meeting", ""))).split("|", false)
	var details := PackedStringArray()
	for index in range(1, parts.size()):
		var value := parts[index].strip_edges()
		if value.to_upper() == "O":
			value = "Open meeting"
		elif value.to_upper() == "C":
			value = "Closed meeting"
		if not value.is_empty() and not details.has(value):
			details.append(value)
	var room := _decode_text(str(meeting.get("room", ""))).strip_edges()
	if not room.is_empty():
		details.append(room)
	return " · ".join(details)

func _spot_back_from_meeting() -> void:
	var scroll := _spot_meeting_return_scroll
	if _spot_meeting_origin == "week":
		show_my_week()
	elif _spot_meeting_origin == "saved":
		show_my_meetings()
	elif _spot_meeting_origin == "home":
		show_home()
	elif _spot_meeting_origin == "my_spot":
		show_my_spot()
	else:
		show_meetings()
	_spot_restore_page_scroll(title_label.text, scroll)

func show_meeting_details(meeting: Dictionary, origin: String = "meetings") -> void:
	if title_label.text != "Meeting Details":
		_spot_meeting_return_scroll = main_scroll.scroll_vertical
	_spot_meeting_details_record = meeting.duplicate(true)
	_spot_meeting_origin = origin
	_clear("Meeting Details")
	var back_caption := "My Week" if origin == "week" else ("My Meetings" if origin == "saved" else ("Home" if origin == "home" else ("My Spot" if origin == "my_spot" else "Meetings")))
	_spot_add_back_action(back_caption, _spot_back_from_meeting)
	var parts := _decode_text(str(meeting.get("meeting", "Meeting"))).split("|", false)
	var heading := parts[0].strip_edges() if not parts.is_empty() else "Meeting"
	var box := _ui_text_card(heading, str(meeting.get("day", "")) + " · " + str(meeting.get("time", "")) + " · Phoenix time")
	box.add_theme_constant_override("separation", 12)
	var summary := _spot_meeting_summary(meeting)
	if not summary.is_empty():
		box.add_child(_ui_label(summary, 14, MUTED))
	var format := _spot_meeting_format(meeting)
	if not format.is_empty():
		var help := _ui_action("What does " + format.capitalize() + " mean?", _spot_explain_meeting_format.bind(format))
		help.add_theme_stylebox_override("normal", _ui_style(Color.TRANSPARENT, 0, 0, 0))
		help.add_theme_font_size_override("font_size", 12)
		help.alignment = HORIZONTAL_ALIGNMENT_LEFT
		help.custom_minimum_size.y = 36
		box.add_child(help)
	var line := ColorRect.new()
	line.color = Color("#773442")
	line.custom_minimum_size.y = 1
	box.add_child(line)
	box.add_child(_ui_label("The Spot Sober Lounge", 15, TEXT))
	box.add_child(_ui_label("4220 W Northern Ave · Suite 111\nPhoenix, Arizona", 13, MUTED))
	var saved := saved_meetings.has(_meeting_key(meeting))
	var save := _ui_action("Saved to My Meetings" if saved else "Save to My Meetings", _toggle_saved_meeting.bind(meeting))
	save.tooltip_text = "Remove from My Meetings" if saved else "Save this meeting on your device"
	if saved:
		var style := _ui_style(Color("#351016"), 9, 1, 10)
		style.border_color = GOLD
		save.add_theme_stylebox_override("normal", style)
	box.add_child(save)
	var log_button := _ui_action("Log Attendance", _spot_open_log_form.bind(meeting, {}))
	box.add_child(log_button)
	var recent_dates := _spot_most_recent_occurrences(meeting, int(Time.get_unix_time_from_system()))
	if not recent_dates.is_empty() and _spot_tools.has_entry_for_occurrence(_meeting_key(meeting), recent_dates[0]):
		box.add_child(_ui_label("Most recent occurrence logged · " + _display_recovery_date(recent_dates[0]), 12, GOLD))
	box.add_child(_spot_plan_actions("meeting", meeting))
	box.add_child(_ui_action("More options   ···", _spot_show_meeting_options.bind(meeting)))
	content.add_child(_ui_label("Confirm current times and any schedule changes with The Spot.", 12, MUTED))

func _spot_explain_meeting_format(format: String) -> void:
	var message := "Open meetings welcome anyone interested in learning about recovery. Check the group's listing for its specific format." if format == "open" else "Closed meetings are intended for people who identify with the fellowship's recovery focus. Check the group's requirements before attending."
	_show_update_message(format.capitalize() + " meetings", message)

func _spot_show_meeting_options(meeting: Dictionary) -> void:
	var view := _recovery_overlay()
	if view.is_empty():
		return
	var overlay: Control = view.overlay
	var box: VBoxContainer = view.box
	box.add_child(_ui_label("Meeting options", 22, GOLD))
	box.add_child(_ui_action("Get Directions", _spot_finish_meeting_options.bind(overlay, _show_map_choice)))
	box.add_child(_ui_action("Add to Calendar", _spot_finish_meeting_options.bind(overlay, _add_meeting_to_calendar.bind(meeting))))
	box.add_child(_ui_action("Close", func(): overlay.queue_free()))

func _spot_finish_meeting_options(overlay: Control, action: Callable) -> void:
	if is_instance_valid(overlay):
		if overlay.get_parent() != null:
			overlay.get_parent().remove_child(overlay)
		overlay.queue_free()
	action.call()
# SPOT_WEEK_V33_END

# Private native tools. They use a separate versioned local data file.
func _spot_private_tools_locked() -> bool:
	if not _spot_tools.locked:
		return false
	_ui_text_card("Private tools unavailable", _spot_tools.error_message)
	return true

func _spot_meeting_log_caption() -> String:
	if _spot_tools.locked:
		return "View your private log."
	var count := _spot_tools.entries_for_week(SpotRecoveryTools.week_start(SpotRecoveryTools.today())).size()
	var goal := int(_spot_tools.state.goal)
	return str(count) + (" meeting logged this week" if count == 1 else " meetings logged this week") + (" · goal " + str(goal) if goal > 0 else "")

func _spot_open_current_log() -> void:
	_spot_log_week = SpotRecoveryTools.week_start(SpotRecoveryTools.today())
	_spot_log_notice = ""
	show_meeting_log()

func _spot_shift_log_week(offset: int) -> void:
	var candidate := SpotRecoveryTools.shift_date(_spot_log_week, offset * 7)
	var current := SpotRecoveryTools.week_start(SpotRecoveryTools.today())
	if candidate.is_empty() or candidate > current or candidate < "1900-01-01":
		return
	_spot_log_week = candidate
	_spot_log_notice = ""
	show_meeting_log()

func show_meeting_log() -> void:
	_clear("Meeting Log")
	_spot_add_back_action("My Spot", show_my_spot)
	_add_page_header("Meeting Log", "Your own record of meetings attended.", "meetings", "")
	if _spot_private_tools_locked():
		return
	var now := int(Time.get_unix_time_from_system())
	var current := SpotRecoveryTools.week_start(SpotRecoveryTools.today(now))
	if not SpotRecoveryTools.valid_date(_spot_log_week) or _spot_log_week > current:
		_spot_log_week = current
	var week_end := SpotRecoveryTools.shift_date(_spot_log_week, 6)
	var entries := _spot_tools.entries_for_week(_spot_log_week)
	var heading := "This Week" if _spot_log_week == current else "Week of " + _display_recovery_date(_spot_log_week)
	var summary := _ui_text_card(heading, _display_recovery_date(_spot_log_week) + " – " + _display_recovery_date(week_end) + " · Sunday–Saturday · Phoenix time")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	summary.add_child(row)
	row.add_child(_ui_action("‹ Prior Week", _spot_shift_log_week.bind(-1)))
	var next := _ui_action("Next Week ›", _spot_shift_log_week.bind(1))
	next.disabled = _spot_log_week == current
	row.add_child(next)
	if _spot_log_week != current:
		summary.add_child(_ui_action("Back to This Week", _spot_open_current_log))
	summary.add_child(_ui_label(str(entries.size()) + (" meeting logged" if entries.size() == 1 else " meetings logged"), 24, GOLD))
	var strip := HBoxContainer.new()
	strip.add_theme_constant_override("separation", 3)
	summary.add_child(strip)
	for index in range(7):
		var date := SpotRecoveryTools.shift_date(_spot_log_week, index)
		var count := _spot_tools.entry_count_on(date)
		var tile := PanelContainer.new()
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var style := _ui_style(Color("#38101B"), 8, 1, 4)
		if date == SpotRecoveryTools.today(now):
			style.border_color = GOLD
		tile.add_theme_stylebox_override("panel", style)
		tile.tooltip_text = _display_recovery_date(date) + " · " + str(count) + " logged"
		strip.add_child(tile)
		var column := VBoxContainer.new()
		column.alignment = BoxContainer.ALIGNMENT_CENTER
		column.add_theme_constant_override("separation", 2)
		tile.add_child(column)
		var day := _ui_label(str(WEEKDAYS[index]).substr(0, 3), 11, MUTED)
		day.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(day)
		var total := _ui_label(str(count), 17, GOLD if count > 0 else TEXT)
		total.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(total)
	if _spot_log_week == current:
		var goal := int(_spot_tools.state.goal)
		if goal > 0:
			summary.add_child(_ui_label(str(entries.size()) + " of " + str(goal) + " personal goal" + (" · Goal reached" if entries.size() >= goal else ""), 14, TEXT))
			var progress := ProgressBar.new()
			progress.custom_minimum_size.y = 8
			progress.show_percentage = false
			progress.max_value = goal
			progress.value = mini(entries.size(), goal)
			progress.add_theme_stylebox_override("background", _ui_style(Color("#23080E"), 5, 0))
			progress.add_theme_stylebox_override("fill", _ui_style(Color("#C5A25B"), 5, 0))
			summary.add_child(progress)
		else:
			summary.add_child(_ui_label("Optional weekly goal · choose what works for you.", 13, MUTED))
		summary.add_child(_ui_action("Set Weekly Goal" if goal == 0 else "Edit Weekly Goal", _spot_edit_log_goal))
	summary.add_child(_ui_action("Log a Meeting   +", _spot_open_log_form.bind({}, {})))
	summary.add_child(_ui_action("Copy Weekly Recap", _spot_open_recap))
	if not _spot_log_notice.is_empty():
		content.add_child(_ui_label(_spot_log_notice, 13, GOLD))
	content.add_child(_ui_label("Meeting History", 20, TEXT))
	if entries.is_empty():
		_ui_text_card("No meetings recorded this week", "Add an attended meeting here or log it directly from a meeting's details. Saved future plans do not count as attendance.")
	var last_date := ""
	for entry in entries:
		if last_date != str(entry.date):
			last_date = str(entry.date)
			content.add_child(_ui_label(_display_recovery_date(last_date), 17, GOLD))
		var info := str(entry.get("fellowship", "Not specified"))
		if info == "Not specified":
			info = ""
		if not str(entry.get("time", "")).is_empty():
			info += (" · " if not info.is_empty() else "") + str(entry.time)
		var box := _ui_text_card(str(entry.name), info if not info.is_empty() else "Personally recorded")
		var actions := HBoxContainer.new()
		actions.add_theme_constant_override("separation", 8)
		box.add_child(actions)
		actions.add_child(_ui_action("Edit", _spot_open_log_form.bind({}, entry)))
		actions.add_child(_ui_action("Remove", _spot_confirm_remove_log.bind(str(entry.id))))
	content.add_child(_ui_label("Self-reported, not independently verified. The app keeps your log locally and does not upload it. Copy a recap only when you choose to share it.", 12, MUTED))

func _spot_tool_input(placeholder: String, initial: String, maximum: int) -> LineEdit:
	var field := LineEdit.new()
	field.placeholder_text = placeholder
	field.text = initial
	field.max_length = maximum
	field.clear_button_enabled = true
	field.custom_minimum_size.y = 48
	field.add_theme_stylebox_override("normal", _ui_style(Color("#23080E"), 10, 1, 10))
	field.add_theme_color_override("font_color", TEXT)
	field.add_theme_font_size_override("font_size", 15)
	return field

func _spot_tool_picker(values: Array, selected: String) -> OptionButton:
	var picker := OptionButton.new()
	picker.fit_to_longest_item = false
	picker.clip_text = true
	picker.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	picker.custom_minimum_size.y = 48
	picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	picker.add_theme_stylebox_override("normal", _ui_style(Color("#23080E"), 10, 1, 10))
	picker.add_theme_color_override("font_color", TEXT)
	picker.add_theme_font_size_override("font_size", 15)
	var popup := picker.get_popup()
	popup.add_theme_stylebox_override("panel", _ui_style(CARD, 10, 1, 8))
	popup.add_theme_stylebox_override("hover", _ui_style(Color("#5B1423"), 8, 1, 4))
	popup.add_theme_color_override("font_color", TEXT)
	popup.add_theme_font_size_override("font_size", 15)
	for value in values:
		picker.add_item(str(value))
	picker.select(maxi(0, values.find(selected)))
	return picker

func _spot_most_recent_occurrences(meeting: Dictionary, now: int) -> Array[String]:
	return SpotRecoveryTools.occurrence_dates(WEEKDAYS.find(str(meeting.get("day", ""))), _meeting_minutes(meeting), now)

func _spot_open_log_form(meeting: Dictionary = {}, entry: Dictionary = {}) -> void:
	if _spot_tools.locked:
		_show_update_message("Private tools", _spot_tools.error_message)
		return
	_spot_log_form_origin = title_label.text
	_spot_log_form_scroll = main_scroll.scroll_vertical
	_spot_log_form_meeting = meeting.duplicate(true)
	_spot_log_form_entry = entry.duplicate(true)
	_spot_show_log_form()

func _spot_show_log_form() -> void:
	_clear("Log Meeting")
	_spot_add_back_action("Cancel", _spot_return_from_log_form.bind(false))
	var editing := not _spot_log_form_entry.is_empty()
	var scheduled := not _spot_log_form_meeting.is_empty() and not editing
	_add_page_header("Edit Meeting" if editing else "Log a Meeting", "Record a meeting you actually attended.", "meetings", "")
	var box := _ui_text_card("Attendance details", "")
	var now := int(Time.get_unix_time_from_system())
	var date_today := SpotRecoveryTools.today(now)
	var heading := str(_spot_log_form_entry.get("name", ""))
	var time_label := str(_spot_log_form_entry.get("time", ""))
	if scheduled:
		var parts := _decode_text(str(_spot_log_form_meeting.get("meeting", "Meeting"))).split("|", false)
		heading = parts[0].strip_edges() if not parts.is_empty() else "Meeting"
		time_label = str(_spot_log_form_meeting.get("time", ""))
	box.add_child(_ui_label("Meeting name", 13, GOLD))
	var name := _spot_tool_input("Meeting name", heading, 100)
	name.editable = not scheduled
	box.add_child(name)
	box.add_child(_ui_label("Date attended · Phoenix time", 13, GOLD))
	var date_field: LineEdit
	var date_picker: OptionButton
	var dates: Array[String] = []
	if scheduled:
		dates = _spot_most_recent_occurrences(_spot_log_form_meeting, now)
		if dates.is_empty():
			_spot_log_notice = "This published meeting does not have a usable schedule. Log it manually instead."
			box.add_child(_ui_label(_spot_log_notice, 14, TEXT))
			box.add_child(_ui_action("Log Manually", func(): _spot_log_form_meeting = {}; _spot_show_log_form()))
			return
		date_picker = _spot_tool_picker(dates, dates[0])
		box.add_child(date_picker)
		box.add_child(_ui_label("Choose the occurrence you actually attended, not a future meeting.", 12, MUTED))
	else:
		var default_date := date_today
		if _spot_log_form_origin == "Meeting Log" and SpotRecoveryTools.valid_date(_spot_log_week):
			var selected_week_end := SpotRecoveryTools.shift_date(_spot_log_week, 6)
			if selected_week_end < date_today:
				default_date = selected_week_end
		date_field = _spot_tool_input("YYYY-MM-DD", str(_spot_log_form_entry.get("date", default_date)), 10)
		box.add_child(date_field)
		var dates_row := HBoxContainer.new()
		dates_row.add_theme_constant_override("separation", 8)
		box.add_child(dates_row)
		dates_row.add_child(_ui_action("Today", func(): date_field.text = date_today))
		dates_row.add_child(_ui_action("Yesterday", func(): date_field.text = SpotRecoveryTools.shift_date(date_today, -1)))
	box.add_child(_ui_label("Time (optional)", 13, GOLD))
	var time := _spot_tool_input("e.g. 7:00 PM", time_label, 40)
	time.editable = not scheduled
	box.add_child(time)
	box.add_child(_ui_label("Fellowship (optional)", 13, GOLD))
	var fellowship_value := str(_spot_log_form_entry.get("fellowship", "Not specified"))
	if scheduled:
		var meeting_text := str(_spot_log_form_meeting.get("meeting", ""))
		for value in SpotRecoveryTools.FELLOWSHIPS:
			if value not in ["Not specified", "Other"] and _meeting_category_matches(meeting_text, value):
				fellowship_value = value
				break
	var fellowship := _spot_tool_picker(SpotRecoveryTools.FELLOWSHIPS, fellowship_value)
	box.add_child(fellowship)
	var status := _ui_label("This is your personal record, not verified attendance. Nothing is submitted to The Spot.", 13, MUTED)
	box.add_child(status)
	box.add_child(_ui_action("Save Changes" if editing else "Log Attendance", func():
		var date: String = dates[date_picker.selected] if scheduled else date_field.text.strip_edges()
		var key := _meeting_key(_spot_log_form_meeting) if scheduled else ""
		if editing and date == str(_spot_log_form_entry.date) and name.text.strip_edges() == str(_spot_log_form_entry.name) and time.text.strip_edges() == str(_spot_log_form_entry.get("time", "")):
			key = str(_spot_log_form_entry.get("schedule_key", ""))
		if not _spot_tools.save_entry(name.text, date, time.text, fellowship.get_item_text(fellowship.selected), int(Time.get_unix_time_from_system()), key, str(_spot_log_form_entry.get("id", ""))):
			status.text = _spot_tools.error_message
			return
		_spot_log_week = SpotRecoveryTools.week_start(date)
		_spot_log_notice = "Meeting updated." if editing else "Meeting added to your private log."
		_spot_return_from_log_form(true)
	))
	box.add_child(_ui_action("Cancel", _spot_return_from_log_form.bind(false)))

func _spot_return_from_log_form(saved: bool) -> void:
	var origin := _spot_log_form_origin
	var previous_scroll := _spot_log_form_scroll
	if origin == "Meeting Details":
		var previous_meeting_scroll := _spot_meeting_return_scroll
		show_meeting_details(_spot_meeting_details_record, _spot_meeting_origin)
		_spot_meeting_return_scroll = previous_meeting_scroll
		_spot_restore_page_scroll("Meeting Details", previous_scroll)
		if saved:
			_show_update_message("Meeting logged", "Your self-reported attendance is saved in My Spot → Meeting Log.")
	elif origin == "My Week at The Spot":
		show_my_week()
		_spot_restore_page_scroll(origin, previous_scroll)
		if saved:
			_show_update_message("Meeting logged", "Your self-reported attendance is saved in My Spot → Meeting Log.")
	elif origin == "My Spot":
		show_my_spot()
		_spot_restore_page_scroll(origin, previous_scroll)
		if saved:
			_show_update_message("Meeting logged", "Your self-reported attendance is saved in My Spot → Meeting Log.")
	else:
		show_meeting_log()

func _spot_edit_log_goal() -> void:
	_clear("Meeting Goal")
	_spot_add_back_action("Meeting Log", show_meeting_log)
	_add_page_header("Weekly Meeting Goal", "Choose a target that works for you.", "meetings", "")
	if _spot_private_tools_locked():
		return
	var box := _ui_text_card("Optional goal", "A goal is a personal planning tool, not a recovery requirement.")
	var values: Array = ["No goal"]
	for index in range(1, 22):
		values.append(str(index) + (" meeting" if index == 1 else " meetings"))
	var picker := _spot_tool_picker(values, str(values[int(_spot_tools.state.goal)]))
	box.add_child(picker)
	var status := _ui_label("", 13, MUTED)
	box.add_child(status)
	box.add_child(_ui_action("Save Goal", func():
		if not _spot_tools.set_goal(picker.selected):
			status.text = _spot_tools.error_message
			return
		_spot_log_notice = "Weekly goal updated."
		show_meeting_log()
	))
	box.add_child(_ui_action("Cancel", show_meeting_log))

func _spot_open_recap() -> void:
	var view := _recovery_overlay()
	if view.is_empty():
		return
	var box: VBoxContainer = view.box
	var overlay: Control = view.overlay
	box.add_child(_ui_label("Copy Weekly Recap", 22, GOLD))
	box.add_child(_ui_label("Choose what to copy. Your log is never sent automatically. Other apps may be able to read the clipboard.", 14, TEXT))
	var details := CheckBox.new()
	details.text = "Include meeting details"
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.button_pressed = false
	details.add_theme_color_override("font_color", TEXT)
	details.custom_minimum_size.y = 44
	box.add_child(details)
	var preview := _ui_label(_spot_tools.weekly_recap(_spot_log_week, false, int(Time.get_unix_time_from_system())), 14, MUTED)
	box.add_child(preview)
	details.toggled.connect(func(enabled: bool): preview.text = _spot_tools.weekly_recap(_spot_log_week, enabled, int(Time.get_unix_time_from_system())))
	var status := _ui_label("", 13, GOLD)
	box.add_child(status)
	box.add_child(_ui_action("Copy to Clipboard", func():
		DisplayServer.clipboard_set(preview.text)
		status.text = "Copied. Paste into a message or document if you choose."
	))
	box.add_child(_ui_action("Close", func(): overlay.queue_free()))

func _spot_confirm_remove_log(id: String) -> void:
	_spot_confirm_private_remove("Remove meeting?", "This removes this attendance entry from your private log.", func():
		_spot_log_notice = "Meeting removed." if _spot_tools.remove_entry(id) else _spot_tools.error_message
		show_meeting_log()
	)

func _spot_confirm_private_remove(caption: String, message: String, action: Callable) -> void:
	var popup := ConfirmationDialog.new()
	popup.title = caption
	popup.dialog_text = message
	popup.ok_button_text = "Remove"
	_style_recovery_dialog(popup)
	popup.confirmed.connect(func():
		action.call()
		popup.queue_free()
	)
	popup.canceled.connect(popup.queue_free)
	popup.close_requested.connect(popup.queue_free)
	add_child(popup)
	popup.popup_centered()

func show_support_circle() -> void:
	_clear("Support Circle")
	_spot_add_back_action("My Spot", show_my_spot)
	_add_page_header("Support Circle", "Keep your trusted people close.", "my spot", "")
	if _spot_private_tools_locked():
		return
	var introduction := _ui_text_card("Your people", "Save the name and number of a sponsor, trusted friend, family member, or another person you choose. No contact-list permission is needed.")
	introduction.add_child(_ui_action("Add a Contact   +", _spot_show_contact_form.bind({})))
	if not _spot_contact_notice.is_empty():
		content.add_child(_ui_label(_spot_contact_notice, 13, GOLD))
	if _spot_tools.state.contacts.is_empty():
		_ui_text_card("No contacts yet", "Add someone you trust to make calling or texting easier.")
	for item in _spot_tools.state.contacts:
		var info := str(item.get("role", ""))
		var box := _ui_text_card(str(item.name), info)
		box.add_child(_ui_label(str(item.phone), 14, MUTED))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		box.add_child(row)
		row.add_child(_ui_action("Call", _spot_contact_action.bind("tel", str(item.phone))))
		row.add_child(_ui_action("Text", _spot_contact_action.bind("sms", str(item.phone))))
		var management := HBoxContainer.new()
		management.add_theme_constant_override("separation", 8)
		box.add_child(management)
		management.add_child(_ui_action("Edit", _spot_show_contact_form.bind(item)))
		management.add_child(_ui_action("Remove", _spot_confirm_remove_contact.bind(str(item.id))))
	content.add_child(_ui_label("The app does not upload your contacts or send messages automatically. Calling or texting opens your device's phone or messaging app. This is not an emergency or crisis service.", 12, MUTED))

func _spot_show_contact_form(contact: Dictionary = {}) -> void:
	_clear("Edit Support Contact")
	_spot_add_back_action("Support Circle", show_support_circle)
	_add_page_header("Add Contact" if contact.is_empty() else "Edit Contact", "Saved privately by you.", "my spot", "")
	if _spot_private_tools_locked():
		return
	var box := _ui_text_card("Contact details", "")
	box.add_child(_ui_label("Name", 13, GOLD))
	var person := _spot_tool_input("Name", str(contact.get("name", "")), 80)
	box.add_child(person)
	box.add_child(_ui_label("Relationship (optional)", 13, GOLD))
	var role := _spot_tool_input("Sponsor, friend, family…", str(contact.get("role", "")), 60)
	box.add_child(role)
	box.add_child(_ui_label("Phone number", 13, GOLD))
	var phone := _spot_tool_input("Phone number, including country code if needed", str(contact.get("phone", "")), 32)
	phone.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_PHONE
	box.add_child(phone)
	var status := _ui_label("Only enter contact information you are comfortable keeping in the app.", 13, MUTED)
	box.add_child(status)
	box.add_child(_ui_action("Save Contact", func():
		if not _spot_tools.save_contact(person.text, role.text, phone.text, str(contact.get("id", ""))):
			status.text = _spot_tools.error_message
			return
		_spot_contact_notice = "Contact saved."
		show_support_circle()
	))
	box.add_child(_ui_action("Cancel", show_support_circle))

func _spot_contact_action(kind: String, number: String) -> void:
	var uri := SpotRecoveryTools.contact_uri(kind, number)
	if uri.is_empty() or OS.shell_open(uri) != OK:
		_show_update_message("Unable to open", "Your device could not open the " + ("phone app." if kind == "tel" else "messaging app."))

func _spot_confirm_remove_contact(id: String) -> void:
	_spot_confirm_private_remove("Remove contact?", "Remove this person from your Support Circle? This does not modify your device contacts.", func():
		_spot_contact_notice = "Contact removed." if _spot_tools.remove_contact(id) else _spot_tools.error_message
		show_support_circle()
	)
