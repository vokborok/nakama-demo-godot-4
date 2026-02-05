extends Node2D

var client : NakamaClient

const KEY:= "top_secret_herotrio"

func _ready():
	client = Nakama.create_client(KEY, "72.62.251.245", 7350, "http")
	client.timeout = 10



#var _session: NakamaSession
#
#var _client:= Nakama.create_client(KEY, "72.62.251.245", 7350, "http")
#
#func authenticate_async(email: String, password: String) -> int:
	#var result:= OK
	#var new_session: NakamaSession = await _client.authenticate_email_async(email, password, null, true)
	#if not new_session.is_exception():
		#_session = new_session
	#else:
		#result = new_session.get_exception().status_code
	#return result
