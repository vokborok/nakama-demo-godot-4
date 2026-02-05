extends Control
class_name NakamaMultiplayer

var session : NakamaSession
var client : NakamaClient
var socket : NakamaSocket
var createdMatch
var multiplayerBridge
static var Players = {}

signal onStartGame()
#@export var multiplayerScene  : PackedScene

const KEY:= "top_secret_herotrio"

func _ready():
	client = Nakama.create_client(KEY, "72.62.251.245", 7350, "http")
	
	client.timeout = 10
	
	
	

func updateUserInfo(username, dislayname, avaterurl = "", language = "en", location = "us", timezone = "est"):
	await client.update_account_async(session, username, dislayname, avaterurl, language, location, timezone)

func _onSocketConnected():
	print("Socket connected")
	pass

func _onSocketClosed():
	print("Socket closed")
	pass

func _onSocketErr():
	print("Socket error")
	pass

func _onMatchPresence(presence: NakamaRTAPI.MatchPresenceEvent):
	print(presence)
	
func _onMatchState(state: NakamaRTAPI.MatchData):
	print("data is: " + state.data)

func _process(delta):
	pass


func _on_login_button_button_down() -> void:
	 #session = await client.authenticate_device_async(OS.get_unique_id(),null, true)  # for web 
	session = await client.authenticate_email_async($Panel2/EmailInput.text, $Panel2/PasswordInput.text)
	
	socket = Nakama.create_socket_from(client)
	
	await socket.connect_async(session)

	socket.connected.connect(_onSocketConnected)
	socket.closed.connect(_onSocketClosed)
	socket.received_error.connect(_onSocketErr)
	
	socket.received_match_presence.connect(_onMatchPresence)
	socket.received_match_state.connect(_onMatchState)
	setupMultiplayerBridge()
	
	updateUserInfo("vokborok", "vokborokDisplay")
	var account = await client.get_account_async(session)
	print("accaunt is: " + str(account))
	#
	$Panel/UserAccountText.text = account.user.username
	$Panel/DisplayNameText.text = account.user.display_name

func setupMultiplayerBridge():
	multiplayerBridge = NakamaMultiplayerBridge.new(socket)
	multiplayerBridge.match_join_error.connect(onMatchJoinError)
	var multiplayer = get_tree().get_multiplayer()
	multiplayer.set_multiplayer_peer(multiplayerBridge.multiplayer_peer)
	multiplayer.peer_connected.connect(onPeerConnected)
	multiplayer.peer_disconnected.connect(onPeerDisconnected)

func onPeerDisconnected(id):
	print("PEER DICSONNECTED ID IS: " + str(id))

func onPeerConnected(id):
	print("PEER SONNECTED ID IS: " + str(id))
	if !Players.has(id):
		Players[id] = {
			"name" : id,
			"ready" : 0
		}
	if !Players.has(multiplayer.get_unique_id()):
		Players[multiplayer.get_unique_id()] = {
			"name" : multiplayer.get_unique_id(),
			"ready" : 0
		}



func onMatchJoinError(error):
	print("UNABLE TO JOIN MATCH: " + str(error.message))

func onMatchJoin():
	print("JOINED MATCH: " + createdMatch.match_id)
	
func _on_button_button_down() -> void:
	var saveGame = {
		"name" : "username",
		"items" : [{
			"id" : 1,
			"name" : "gun",
			"ammo" : 10
		},
		{
			"id" : 2,
			"name" : "sword",
			"ammo" : 0
		}],
		"level" : 10
	}
	var data = JSON.stringify(saveGame)
	var result = await client.write_storage_objects_async(session, [NakamaWriteStorageObject.new("saves", "savegame", 1, 1,data,"")])
	if result.is_exception():
		print("error" + str(result))
		return
	print("STORED DATA SUCCESSFULLY")
func _on_button_2_button_down() -> void:
	var result = await client.list_storage_objects_async(session, "saves", session.user_id, 5)
	if result.is_exception():
		print("error" + str(result))
		return
	print("LIST DATA SUCCESSFULLY")
	for i in result.objects:
		print(i.value)
	pass # Replace with function body.


func _on_button_3_button_down() -> void:
	var result = await client.read_storage_objects_async(session, [NakamaStorageObjectId.new("saves", "savegame", session.user_id)])
	if result.is_exception():
		print("error" + str(result))
		return
	print("READ DATA SUCCESSFULLY")
	for i in result.objects:
		print(i.value)
	pass # Replace with function body.


func _on_joincreate_button_down() -> void:
	multiplayerBridge.join_named_match($Panel4/LineEdit.text)
	#createdMatch = await socket.create_match_async($Panel4/LineEdit.text)
	#if createdMatch.is_exception():
		#print("Failed to create match: " + str(createdMatch))
		#return
	#print("MATCH CREATED: " + createdMatch.match_id)
	pass # Replace with function body.


func _on_ping_button_down() -> void:
	#sendData.rpc("hello")
	var data = {"hello" : "data"}
	socket.send_match_state_async(createdMatch.match_id, 1, JSON.stringify(data)) # to send data to backend to decide
	pass # Replace with function body.



@rpc("any_peer")
func sendData(message):
	print(message)
	


func _on_start_match_making_button_down() -> void:
	print("_on_start_match_making_button_down pressed")
	var query = "+properties.region:US +properties.rank:>=4 +properties.rank<=10"
	var stringP = {"region" : "US"}
	var numberP = {"rank" : 6}
	var ticket = await socket.add_matchmaker_async() #query, 2, 4, stringP, numberP)
	if ticket.is_exception():
		print("failed to create match: " + str(ticket))
	print("match created, ticket number: " + str(ticket))
	socket.received_matchmaker_matched.connect(onMatchMakerMAtched)
	pass # Replace with function body.


func onMatchMakerMAtched(matched: NakamaRTAPI.MatchmakerMatched):
	var joinedMatch = await socket.join_matched_async(matched)
	createdMatch = joinedMatch
	


func _on_add_friend_button_down() -> void:
	var id = [$Panel5/LineEdit.text]
	var username =[]
	var result = await client.add_friends_async(session, null, id)
	pass # Replace with function body.


func _on_get_friend_button_down() -> void:
	var result = await client.list_friends_async(session)
	for i in result.friends:
		if i.state == 0:
			var currentlabel = Label.new()
			currentlabel.text = str(i.user.username)
			$Panel6/VBoxContainer.add_child(currentlabel)
			print("friend: " + str(i))
	pass # Replace with function body.


func _on_rm_friend_button_down() -> void:
	var result = await client.delete_friends_async(session, [], [$Panel5/LineEdit.text])


func _on_start_game_button_down() -> void:
	Ready.rpc(multiplayer.get_unique_id())
	pass # Replace with function body.

@rpc("any_peer", "call_local")
func Ready(id):
	Players[id].ready = 1
	
	if multiplayer.is_server():
		var readyPlayers = 0
		for i in Players:
			if Players[i].ready == 1:
				readyPlayers += 1
		if readyPlayers == Players.size():
			StartGame.rpc()

@rpc("any_peer", "call_local")
func StartGame()	:
	hide()
	onStartGame.emit()
	
	pass
	
	
		
