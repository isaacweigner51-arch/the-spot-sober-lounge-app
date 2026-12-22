extends RefCounted
## User-controlled personal tools. No network, account, location or analytics calls.
const DEFAULT_PATH := "user://spot_recovery_tools_v1.json"
const PHOENIX_OFFSET := -7 * 3600
const MAX_ENTRIES := 5000
const MAX_CONTACTS := 25
const MAX_FILE_BYTES := 4 * 1024 * 1024
const FELLOWSHIPS := ["Not specified", "AA", "CA", "CMA", "HA", "NA", "FA", "RA", "CoDA", "Al-Anon", "Other"]

var path := DEFAULT_PATH
var state: Dictionary = {"version": 1, "goal": 0, "entries": [], "contacts": []}
var locked := false
var error_message := ""

func load_data() -> bool:
	locked = false
	error_message = ""
	if not FileAccess.file_exists(path):
		state = {"version": 1, "goal": 0, "entries": [], "contacts": []}
		return true
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > MAX_FILE_BYTES:
		return _lock()
	var decoder := JSON.new()
	var parse_status := decoder.parse(file.get_as_text())
	file.close()
	if parse_status != OK:
		return _lock()
	var parsed: Variant = decoder.data
	if not parsed is Dictionary or not _is_number(parsed.get("version")) or int(parsed.version) != 1 or not parsed.get("entries") is Array or not parsed.get("contacts") is Array or not _is_number(parsed.get("goal", 0)):
		return _lock()
	if parsed.entries.size() > MAX_ENTRIES or parsed.contacts.size() > MAX_CONTACTS:
		return _lock()
	var seen := {}
	for entry in parsed.entries:
		if not entry is Dictionary or not entry.get("id") is String or not entry.get("name") is String or not entry.get("date") is String or not valid_date(entry.date):
			return _lock()
		if entry.id.is_empty() or entry.name.strip_edges().is_empty() or seen.has(entry.id) or not entry.get("time", "") is String or not entry.get("fellowship", "") is String or not entry.get("schedule_key", "") is String or not _is_number(entry.get("created", 0)):
			return _lock()
		seen[str(entry.id)] = true
	for contact in parsed.contacts:
		if not contact is Dictionary or not contact.get("id") is String or not contact.get("name") is String or not contact.get("phone") is String or not contact.get("role", "") is String:
			return _lock()
		if contact.id.is_empty() or contact.name.strip_edges().is_empty() or normalize_phone(contact.phone).is_empty() or seen.has(contact.id):
			return _lock()
		seen[str(contact.id)] = true
	state = parsed
	state["goal"] = clampi(int(state.get("goal", 0)), 0, 21)
	return true

static func _is_number(value: Variant) -> bool:
	return value is int or value is float

func _lock() -> bool:
	locked = true
	error_message = "Your private tools file could not be read. It has not been overwritten. Reopen the app after checking your device storage."
	return false

func _commit(candidate: Dictionary) -> bool:
	if locked:
		return false
	error_message = ""
	var temporary := path + ".tmp"
	var bytes := JSON.stringify(candidate)
	if bytes.to_utf8_buffer().size() > MAX_FILE_BYTES:
		error_message = "Your private tools storage is full."
		return false
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		error_message = "Unable to save. Check available device storage."
		return false
	file.store_string(bytes)
	file.flush()
	var status := file.get_error()
	file.close()
	if status != OK or DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary), ProjectSettings.globalize_path(path)) != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary))
		error_message = "Unable to save. Your previous information was kept."
		return false
	state = candidate
	return true

static func today(now: int = -1) -> String:
	if now < 0:
		now = int(Time.get_unix_time_from_system())
	return Time.get_date_string_from_unix_time(now + PHOENIX_OFFSET)

static func valid_date(value: String) -> bool:
	if RegEx.create_from_string("^\\d{4}-\\d{2}-\\d{2}$").search(value) == null:
		return false
	var parts := value.split("-")
	var year := int(parts[0])
	var month := int(parts[1])
	var day := int(parts[2])
	if year < 1900 or year > 9999 or month < 1 or month > 12:
		return false
	var leap := year % 4 == 0 and (year % 100 != 0 or year % 400 == 0)
	var lengths := [31, 29 if leap else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	return day >= 1 and day <= int(lengths[month - 1])

static func shift_date(value: String, days: int) -> String:
	if not valid_date(value):
		return ""
	var stamp := Time.get_unix_time_from_datetime_string(value + "T00:00:00")
	return Time.get_date_string_from_unix_time(stamp + days * 86400)

static func week_start(value: String) -> String:
	if not valid_date(value):
		return ""
	var stamp := Time.get_unix_time_from_datetime_string(value + "T00:00:00")
	var date := Time.get_datetime_dict_from_unix_time(stamp)
	return shift_date(value, -int(date.weekday))

static func occurrence_dates(weekday: int, minutes: int, now: int, count: int = 6) -> Array[String]:
	var dates: Array[String] = []
	if weekday < 0 or weekday > 6 or minutes < 0 or minutes >= 1440:
		return dates
	var local := Time.get_datetime_dict_from_unix_time(now + PHOENIX_OFFSET)
	var since_midnight := int(local.hour) * 3600 + int(local.minute) * 60 + int(local.second)
	var elapsed_days := posmod(int(local.weekday) - weekday, 7)
	var date := today(now)
	if elapsed_days == 0 and minutes * 60 > since_midnight:
		elapsed_days = 7
	for index in range(clampi(count, 1, 52)):
		dates.append(shift_date(date, -elapsed_days - index * 7))
	return dates

func entries_for_week(start: String) -> Array:
	var result: Array = []
	if not valid_date(start):
		return result
	var end := shift_date(start, 6)
	for entry in state.entries:
		if str(entry.date) >= start and str(entry.date) <= end:
			result.append(entry.duplicate(true))
	result.sort_custom(func(a: Dictionary, b: Dictionary):
		return int(a.get("created", 0)) < int(b.get("created", 0)) if a.date == b.date else a.date < b.date
	)
	return result

func entry_count_on(date: String) -> int:
	var count := 0
	for entry in state.entries:
		if str(entry.date) == date:
			count += 1
	return count

func has_entry_for_occurrence(schedule_key: String, date: String) -> bool:
	if schedule_key.is_empty():
		return false
	for entry in state.entries:
		if str(entry.get("schedule_key", "")) == schedule_key and str(entry.date) == date:
			return true
	return false

func set_goal(goal: int) -> bool:
	if goal < 0 or goal > 21:
		error_message = "Choose a goal from 0 to 21 meetings."
		return false
	var candidate := state.duplicate(true)
	candidate.goal = goal
	return _commit(candidate)

static func _id() -> String:
	return Crypto.new().generate_random_bytes(16).hex_encode()

func save_entry(name: String, date: String, time_label: String, fellowship: String, now: int, schedule_key: String = "", id: String = "") -> bool:
	error_message = ""
	if locked:
		error_message = "The existing file is protected. Reopen the app after checking storage."
		return false
	name = name.strip_edges()
	time_label = time_label.strip_edges()
	fellowship = fellowship.strip_edges()
	if name.is_empty() or name.length() > 100 or time_label.length() > 40:
		error_message = "Enter a meeting name (up to 100 characters) and an optional time (up to 40 characters)."
		return false
	if not valid_date(date) or date > today(now):
		error_message = "Choose a valid date on or before today (Phoenix time)."
		return false
	if not FELLOWSHIPS.has(fellowship):
		fellowship = "Not specified"
	var matched := -1
	for index in range(state.entries.size()):
		var entry: Dictionary = state.entries[index]
		if not id.is_empty() and str(entry.id) == id:
			matched = index
			continue
		if str(entry.date) == date and ((not schedule_key.is_empty() and str(entry.get("schedule_key", "")) == schedule_key) or (str(entry.name).to_lower() == name.to_lower() and str(entry.get("time", "")).to_lower() == time_label.to_lower())):
			error_message = "A matching meeting is already logged for this date and time."
			return false
	if not id.is_empty() and matched < 0:
		error_message = "This entry no longer exists. Return to your meeting log."
		return false
	if matched < 0 and state.entries.size() >= MAX_ENTRIES:
		error_message = "Your meeting log has reached its storage limit."
		return false
	var candidate := state.duplicate(true)
	var saved := {"id": _id() if matched < 0 else id, "date": date, "name": name, "time": time_label, "fellowship": fellowship, "schedule_key": schedule_key, "created": now if matched < 0 else int(state.entries[matched].get("created", now))}
	if matched < 0:
		candidate.entries.append(saved)
	else:
		candidate.entries[matched] = saved
	return _commit(candidate)

func remove_entry(id: String) -> bool:
	var candidate := state.duplicate(true)
	for index in range(candidate.entries.size()):
		if str(candidate.entries[index].id) == id:
			candidate.entries.remove_at(index)
			return _commit(candidate)
	error_message = "This entry is no longer in your log."
	return false

func weekly_recap(start: String, include_details: bool, now: int) -> String:
	var end := shift_date(start, 6)
	var entries := entries_for_week(start)
	var lines: Array[String] = ["My meeting recap", start + " through " + end + " (Phoenix time)", str(entries.size()) + (" meeting recorded" if entries.size() == 1 else " meetings recorded"), "Self-reported attendance; not independently verified."]
	if week_start(today(now)) == start and int(state.goal) > 0:
		lines.insert(3, "Personal weekly goal: " + str(state.goal))
	if include_details:
		for entry in entries:
			var line := str(entry.date) + " — " + str(entry.name)
			if not str(entry.get("time", "")).is_empty():
				line += " · " + str(entry.time)
			if str(entry.get("fellowship", "Not specified")) != "Not specified":
				line += " · " + str(entry.fellowship)
			lines.append(line)
	return "\n".join(lines)

static func normalize_phone(value: String) -> String:
	value = value.strip_edges()
	if RegEx.create_from_string("^\\+?[0-9 ().-]+$").search(value) == null:
		return ""
	var digits := RegEx.create_from_string("[^0-9]").sub(value, "", true)
	if digits.length() < 7 or digits.length() > 15:
		return ""
	return ("+" if value.begins_with("+") else "") + digits

func save_contact(name: String, role: String, phone: String, id: String = "") -> bool:
	error_message = ""
	if locked:
		error_message = "The existing file is protected. Reopen the app after checking storage."
		return false
	name = name.strip_edges()
	role = role.strip_edges()
	var number := normalize_phone(phone)
	if name.is_empty() or name.length() > 80 or role.length() > 60:
		error_message = "Enter a contact name (up to 80 characters) and optional relationship (up to 60 characters)."
		return false
	if number.is_empty():
		error_message = "Enter a valid phone number with 7–15 digits, optionally including a country code."
		return false
	var matched := -1
	for index in range(state.contacts.size()):
		var item: Dictionary = state.contacts[index]
		if not id.is_empty() and str(item.id) == id:
			matched = index
			continue
		if str(item.phone) == number and str(item.name).to_lower() == name.to_lower():
			error_message = "That contact is already saved."
			return false
	if not id.is_empty() and matched < 0:
		error_message = "This contact no longer exists."
		return false
	if matched < 0 and state.contacts.size() >= MAX_CONTACTS:
		error_message = "Your support circle can contain up to 25 contacts."
		return false
	var candidate := state.duplicate(true)
	var saved := {"id": _id() if matched < 0 else id, "name": name, "role": role, "phone": number}
	if matched < 0:
		candidate.contacts.append(saved)
	else:
		candidate.contacts[matched] = saved
	return _commit(candidate)

func remove_contact(id: String) -> bool:
	var candidate := state.duplicate(true)
	for index in range(candidate.contacts.size()):
		if str(candidate.contacts[index].id) == id:
			candidate.contacts.remove_at(index)
			return _commit(candidate)
	error_message = "This contact is no longer saved."
	return false

static func contact_uri(kind: String, phone: String) -> String:
	var number := normalize_phone(phone)
	if number.is_empty() or kind not in ["tel", "sms"]:
		return ""
	return kind + ":" + number
