extends RefCounted

const URL := "https://thespotlounge.com/events/"
const PHOENIX_OFFSET := -7 * 3600
const WEBSITE_FLYER_ROOT := "https://thespotlounge.com/wp-content/uploads/sb-facebook-feed-images/"

static func _regex(pattern: String) -> RegEx:
	return RegEx.create_from_string(pattern)

static func _field(html: String, css: String, tag: String) -> String:
	var match_result := _regex('(?is)<' + tag + '\\b[^>]*class="' + css + '"[^>]*>(.*?)</' + tag + '>').search(html)
	if match_result == null:
		return ""
	return _regex("<[^>]+>").sub(match_result.get_string(1), " ", true).strip_edges()

# The Facebook feed replaces its temporary CDN URLs with website-hosted
# copies in a browser. Godot reads the HTML directly, so prefer those copies.
static func _attribute(tag: String, name: String) -> String:
	var found := _regex("(?is)\\s" + name + "\\s*=\\s*(?:\"([^\"]*)\"|'([^']*)')").search(tag)
	if found == null:
		return ""
	var value := found.get_string(1) if found.get_string(1) != "" else found.get_string(2)
	return value.replace("&amp;", "&").replace("&#038;", "&").replace("&#38;", "&").strip_edges()

static func _site_image(url: String) -> bool:
	return url.begins_with("https://thespotlounge.com/") and not url.contains("/plugins/custom-facebook-feed")

static func _facebook_image(url: String) -> bool:
	return _regex("(?i)^https://[a-z0-9-]+(?:[.][a-z0-9-]+)*[.]fbcdn[.]net/").search(url) != null

static func _append_unique(urls: Array[String], url: String) -> void:
	if not url.is_empty() and not urls.has(url):
		urls.append(url)

static func _rank_flyers(event_id: String, candidates: Array[String]) -> Array[String]:
	var preferred: Array[String] = []
	var facebook: Array[String] = []
	for url in candidates:
		if _site_image(url):
			_append_unique(preferred, url)
		elif _facebook_image(url):
			_append_unique(facebook, url)
	# Same event-ID naming convention used by the website's Smash Balloon
	# image cache. Only try this for cards with actual Facebook artwork.
	# A missing cached copy falls through to the original CDN URL.
	if not facebook.is_empty() and _regex("^\\d+$").search(event_id) != null:
		_append_unique(preferred, WEBSITE_FLYER_ROOT + event_id + "-0-400.jpg")
	for url in facebook:
		_append_unique(preferred, url)
	return preferred

static func _card_flyers(body: String, event_id: String) -> Array[String]:
	var candidates: Array[String] = []
	for found in _regex("(?is)<img\\b[^>]*>").search_all(body):
		var tag := found.get_string()
		if not _attribute(tag, "class").split(" ", false).has("cff-feed-image"):
			continue
		# Match actual attributes rather than an arbitrary CDN URL in a
		# lightbox link. Attribute order and single quotes may vary.
		for attribute in ["src", "data-lightbox-source", "data-src", "data-orig-source"]:
			_append_unique(candidates, _attribute(tag, attribute))
		break
	return _rank_flyers(event_id, candidates)

# Also repair previously saved records without asking the member to remove
# and re-save them. Native WordPress featured media retains its original URL.
static func image_urls(record: Dictionary) -> Array[String]:
	var candidates: Array[String] = []
	var embedded: Variant = record.get("_embedded", {})
	if not embedded is Dictionary:
		return candidates
	var media: Variant = embedded.get("wp:featuredmedia", [])
	if not media is Array or media.is_empty() or not media[0] is Dictionary:
		return candidates
	_append_unique(candidates, str(media[0].get("source_url", "")))
	var alternatives: Variant = media[0].get("source_urls", [])
	if alternatives is Array:
		for url in alternatives:
			_append_unique(candidates, str(url))
	var event_id := _regex("(?i)^https://(?:www[.])?facebook[.]com/events/(\\d+)(?:/|$|[?])").search(str(record.get("link", "")))
	if event_id != null:
		return _rank_flyers(event_id.get_string(1), candidates)
	var safe: Array[String] = []
	for url in candidates:
		if url.begins_with("https://") or url.begins_with("http://"):
			_append_unique(safe, url)
	return safe

static func parse(html: String) -> Array[Dictionary]:
	var records: Array[Dictionary] = []
	var seen := {}
	var cards := _regex('(?is)<div\\b[^>]*class="cff-item\\s+cff-event\\b[^"]*"[^>]*>').search_all(html)
	for i in range(cards.size()):
		var card := cards[i]
		var id := _regex('\\bid="cff_(\\d+)"').search(card.get_string())
		var stamp := _regex('\\bdata-cff-timestamp="(\\d+)"').search(card.get_string())
		if id == null or stamp == null or seen.has(id.get_string(1)):
			continue
		var next := cards[i + 1].get_start() if i + 1 < cards.size() else html.length()
		var body := html.substr(card.get_end(), mini(next - card.get_end(), 32000))
		var title := _field(body, "cff-event-title", "p")
		var start := int(stamp.get_string(1))
		if title.is_empty() or start <= 0:
			continue
		seen[id.get_string(1)] = true
		var local_start := start + PHOENIX_OFFSET
		var cutoff := local_start - posmod(local_start, 86400) + 86400 - PHOENIX_OFFSET
		var end := _end_time(_field(body, "cff-end-date", "span"), start)
		var record := {
			"link": "https://www.facebook.com/events/" + id.get_string(1) + "/",
			"title": {"rendered": title},
			"content": {"rendered": _field(body, "cff-desc-text", "span")},
			"website_dates": {"start": start, "end": end if end > start else cutoff, "end_inferred": end <= start},
		}
		var flyers := _card_flyers(body, id.get_string(1))
		if not flyers.is_empty():
			record["_embedded"] = {"wp:featuredmedia": [{"source_url": flyers[0], "source_urls": flyers}]}
		if not record.has("_embedded"):
			var poster := ""
			match title.to_lower().replace(".", ""):
				"adopt a family":
					poster = "https://thespotlounge.com/wp-content/uploads/2026/10/1000036548.png"
				"rare":
					poster = "https://thespotlounge.com/wp-content/uploads/2026/10/2026.10.25-1000036514.webp-Preview.png"
			if not poster.is_empty():
				record["_embedded"] = {"wp:featuredmedia": [{"source_url": poster}]}
		records.append(record)
	return records

static func _end_time(label: String, start: int) -> int:
	var match_result := _regex('(?i)(?:([a-z]{3})\\s+(\\d{1,2}),\\s*)?(\\d{1,2}):(\\d{2})\\s*(am|pm)').search(label)
	if match_result == null:
		return 0
	var date := Time.get_datetime_dict_from_unix_time(start + PHOENIX_OFFSET)
	if not match_result.get_string(1).is_empty():
		var months := ["jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec"]
		var month := months.find(match_result.get_string(1).to_lower()) + 1
		if month == 0:
			return 0
		if month < int(date.month):
			date.year += 1
		date.month = month
		date.day = int(match_result.get_string(2))
	date.hour = int(match_result.get_string(3)) % 12 + (12 if match_result.get_string(5).to_lower() == "pm" else 0)
	date.minute = int(match_result.get_string(4))
	date.second = 0
	return Time.get_unix_time_from_datetime_dict(date) - PHOENIX_OFFSET
