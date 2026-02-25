extends Node

@export var server:String
var secret_key:String = FileAccess.open("secrets.txt", FileAccess.READ).get_as_text().split('\n')[1]
var leaderboard_uuid:String


signal _request_done(response_code, json)

var http = HTTPRequest.new()

func _ready():
	add_child(http)
	http.request_completed.connect(_on_request_completed)

func _do_request(method: HTTPClient.Method, url: String, body: String = ""):
	http.request(url, ["Content-Type: application/json"], method, body)
	var result = await _request_done
	return result

func _sign_score(player_name: String, score: int, timestamp: int) -> String:
	var message:PackedByteArray = (player_name + ":" + str(score) + ":" + str(timestamp)).to_utf8_buffer()
	var key:PackedByteArray = secret_key.to_utf8_buffer()
	var crypto:Crypto = Crypto.new()
	var digest:PackedByteArray = crypto.hmac_digest(HashingContext.HASH_SHA256, key, message)
	return digest.hex_encode()

func _on_request_completed(_result, response_code, _headers, body):
	emit_signal("_request_done", response_code, body)

func set_leaderboard(leaderboard_name:String) -> String:
	var result = await _do_request(HTTPClient.METHOD_POST, server + "/leaderboards/id?create=" + leaderboard_name)
	var json = JSON.parse_string(result[1].get_string_from_utf8())
	leaderboard_uuid = json['id']
	return leaderboard_uuid

func submit_score(player_name: String, score: int) -> void:
	var timestamp:int = int(Time.get_unix_time_from_system())
	var signature:String = _sign_score(player_name, score, timestamp)
	var body = JSON.stringify({
		"player_name": player_name,
		"score": score,
		"timestamp" : timestamp,
		"signature" : signature
		})
	await _do_request(HTTPClient.METHOD_POST, server + "/leaderboard/" + leaderboard_uuid + "/submit", body)

func get_top(n: int = 10) -> Array:
	var result = await _do_request(HTTPClient.METHOD_GET, server + "/leaderboard/" + leaderboard_uuid + "/top?n=" + str(n))
	var json = JSON.parse_string(result[1].get_string_from_utf8())
	return json["top"]
