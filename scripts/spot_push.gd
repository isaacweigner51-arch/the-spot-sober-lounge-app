extends Node
## Shared Firebase opt-in for The Spot's public announcements.
const TOPIC := "spot_events_and_deals"
const SETTINGS := "user://spot_push.cfg"
var _core: Object
var _messaging: Object
var _enabled := false
var _ever_enabled := false
var _ready_to_send := false
var _waiting_permission := false
var _ios_apns_ready := false
var _status := ""
var _label: Label
var _button: Button

func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS) == OK:
		_enabled = bool(config.get_value("alerts", "enabled", false))
		_ever_enabled = bool(config.get_value("alerts", "ever_enabled", _enabled))
	if _ever_enabled:
		call_deferred("_start")

func add_controls(container: Container) -> void:
	_label = Label.new()
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	container.add_child(_label)
	_button = Button.new()
	_button.custom_minimum_size.y = 48
	_button.pressed.connect(_toggle)
	container.add_child(_button)
	_refresh()

func _refresh() -> void:
	if is_instance_valid(_label):
		_label.text = "Optional: get push alerts for events and special offers. " + _status
	if is_instance_valid(_button):
		_button.text = "Turn Off Events & Deals Alerts" if _enabled else "Turn On Events & Deals Alerts"

func _toggle() -> void:
	var next_enabled := not _enabled
	var config := ConfigFile.new()
	config.set_value("alerts", "enabled", next_enabled)
	config.set_value("alerts", "ever_enabled", true)
	if config.save(SETTINGS) != OK:
		_status = "Could not save your preference. Please try again."
		_refresh()
		return
	_enabled = next_enabled
	_ever_enabled = true
	_status = "Connecting…" if _enabled else "Opt-out saved. Changes sync when connected."
	_refresh()
	_start()

func _start() -> void:
	if not Engine.has_singleton("GodotxFirebaseCore") or not Engine.has_singleton("GodotxFirebaseMessaging"):
		_status = "Push delivery is unavailable in this build."
		_refresh()
		return
	if _ready_to_send:
		_sync()
		return
	if _core != null:
		return
	_core = Engine.get_singleton("GodotxFirebaseCore")
	_messaging = Engine.get_singleton("GodotxFirebaseMessaging")
	_core.core_initialized.connect(_on_core)
	_messaging.messaging_permission_granted.connect(_on_granted)
	_messaging.messaging_permission_denied.connect(_on_denied)
	_messaging.messaging_token_received.connect(_on_token)
	_messaging.messaging_error.connect(_on_error)
	_core.initialize()

func _on_core(success: bool) -> void:
	if not success:
		_on_error("Initialization failed")
		return
	_messaging.initialize()
	_ready_to_send = true
	_sync()

func _sync() -> void:
	if not _enabled:
		_messaging.unsubscribe_from_topic(TOPIC)
	elif not _waiting_permission:
		_waiting_permission = true
		_messaging.request_permission()

func _on_granted() -> void:
	if OS.get_name() == "iOS" and _enabled:
		var apns_ready := [false]
		var mark_ready := func(token: String) -> void:
			apns_ready[0] = not token.is_empty()

		_messaging.messaging_apn_token_received.connect(mark_ready)
		for attempt in range(12):
			if not _enabled or apns_ready[0]:
				break
			_messaging.get_apns_token()
			await get_tree().create_timer(0.5).timeout
		_messaging.messaging_apn_token_received.disconnect(mark_ready)
		_ios_apns_ready = apns_ready[0]

		if _enabled and not apns_ready[0]:
			_on_error("Apple push registration timed out")
			return

	_waiting_permission = false
	if _enabled:
		_messaging.get_token()

func _on_denied() -> void:
	_waiting_permission = false
	if _enabled:
		_status = "Notifications are blocked in your phone settings."
		_refresh()

func _on_token(token: String) -> void:
	if OS.get_name() == "iOS" and not _ios_apns_ready:
		return
	if not _enabled:
		_messaging.unsubscribe_from_topic(TOPIC)
	elif not token.is_empty():
		_messaging.subscribe_to_topic(TOPIC)
		_status = "Opt-in saved. Alerts sync when connected."
		_refresh()

func _on_error(_message: String) -> void:
	_waiting_permission = false
	_status = "Could not sync alerts. Reopen the app when connected to retry."
	_refresh()
