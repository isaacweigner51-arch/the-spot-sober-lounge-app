extends RefCounted
## Keep the weekly poster separate from the searchable schedule.
const THANKSGIVING = preload("res://assets/flyers/thanksgiving-2026.jpg")
const SALE = preload("res://assets/flyers/black-friday-2026.jpg")
const MEETINGS = preload("res://assets/flyers/weekly-meetings.jpg")

static func add_to(parent: Container, section: String) -> bool:
	# Phoenix stays at UTC−7 year-round. Expire after each posted end date.
	var now := int(Time.get_unix_time_from_system()) - 7 * 3600
	match section:
		"events":
			if now < Time.get_unix_time_from_datetime_string("2026-11-26T21:00:00"):
				_add_card(parent, "Thanksgiving at The Spot", "Thu, Nov 26 • 8 AM–9 PM\nMeetings every hour. Bring a side to share. All are welcome.", THANKSGIVING)
				return true
		"shop":
			if now < Time.get_unix_time_from_datetime_string("2026-11-29T00:00:00"):
				_add_card(parent, "Black Friday Weekend Sale", "Nov 27–28 • While supplies last\nHats and shirts $20 • Hoodies $30\nBuy 2 beanies, get 1 free • Hat or beanie + hoodie $50", SALE)
				return true
		"meetings":
			_add_card(parent, "Weekly Meeting Poster", "See the printed Sunday–Saturday schedule.", MEETINGS)
			return true
	return false

static func _add_card(parent: Container, title: String, details: String, texture: Texture2D) -> void:
	var card := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#350D17")
	style.border_color = Color("#D4AF37")
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	card.add_theme_stylebox_override("panel", style)
	parent.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	card.add_child(box)
	var heading := Label.new()
	heading.text = title
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading.add_theme_color_override("font_color", Color("#FFE36E"))
	heading.add_theme_font_size_override("font_size", 20)
	box.add_child(heading)
	var summary := Label.new()
	summary.text = details
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(summary)
	var toggle := Button.new()
	toggle.text = "View Flyer"
	toggle.custom_minimum_size.y = 44
	box.add_child(toggle)
	var poster := TextureRect.new()
	poster.texture = texture
	poster.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	poster.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	poster.mouse_filter = Control.MOUSE_FILTER_IGNORE
	poster.hide()
	box.add_child(poster)
	# A member may switch tabs before the first deferred layout pass.
	# Store instance IDs rather than capturing controls that can be freed.
	var size_poster := _size_poster.bind(box.get_instance_id(), poster.get_instance_id(), texture)
	box.resized.connect(size_poster)
	size_poster.call_deferred()
	toggle.pressed.connect(func() -> void:
		poster.visible = not poster.visible
		toggle.text = "Hide Flyer" if poster.visible else "View Flyer"
	)


static func _size_poster(box_id: int, poster_id: int, texture: Texture2D) -> void:
	var box := instance_from_id(box_id) as VBoxContainer
	var poster := instance_from_id(poster_id) as TextureRect
	if not is_instance_valid(box) or not is_instance_valid(poster) or box.is_queued_for_deletion() or poster.is_queued_for_deletion():
		return
	if texture == null or texture.get_width() <= 0:
		return
	var width := maxf(box.size.x, 1.0)
	poster.custom_minimum_size.y = ceilf(width * float(texture.get_height()) / float(texture.get_width()))
