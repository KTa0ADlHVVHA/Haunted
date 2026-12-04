extends Node

var country: String = ""
var is_vpn: bool = false
var location_found: bool = false

var http: HTTPRequest


func _ready() -> void:
	
	http = HTTPRequest.new()
	http.timeout = 5.0
	add_child(http)
	http.request_completed.connect(_on_request_completed)
	lookup_country()


func lookup_country() -> void:
	country = ""
	is_vpn = false
	location_found = false
	http.request("https://api.ipquery.io/?format=json")


func _on_request_completed(
	result: int,
	response_code: int,
	_headers: PackedStringArray,
	body: PackedByteArray
) -> void:

	if result != HTTPRequest.RESULT_SUCCESS:
		return

	if response_code != 200:
		return

	var data = JSON.parse_string(
		body.get_string_from_utf8()
	)

	if not data is Dictionary:
		return

	var location = data.get("location", {})
	var risk = data.get("risk", {})

	country = str(location.get("country", ""))
	is_vpn = risk.get("is_vpn", false)
	location_found = not country.is_empty()

	if is_vpn:
		country = ""
		location_found = false
