extends Node

signal level_changed
signal players_synced
var players: Dictionary


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.server_disconnected.connect(_on_server_disconnected)


func _on_peer_connected():
	pass


func _on_peer_disconnected():
	pass


func _on_connected_to_server():
	print("GLOBAL CONNECTED TO SERVER")
	var local_id: int = multiplayer.get_unique_id()

	var player_name: String = str(local_id)
	if multiplayer.multiplayer_peer is SteamMultiplayerPeer:
		player_name = SteamInit.steam_name
	# player specific data
	Global.players[local_id] = {
		"name": player_name,
	}
	send_player_to_server.rpc_id(1, Global.players[local_id])


func _on_server_disconnected():
	pass


# Call after created a server/client, update the players dictionary
func add_local_player() -> void:
	var local_id: int = multiplayer.get_unique_id()
	print("GLOBAL ADD LOCAL PLAYER %d" % local_id)

	var player_name: String = str(local_id)
	if SteamInit.steam_running and multiplayer.multiplayer_peer is SteamMultiplayerPeer:
		player_name = Steam.getPersonaName()

	if not players.has(local_id):
		# player specific data
		Global.players[local_id] = {
			"name": player_name,
		}
	# let everyone know
	set_player_name.rpc(local_id, player_name)
	if multiplayer.is_server():
		players_synced.emit()


func change_level(scene_path: String):
	level_changed.emit(scene_path)


@rpc("any_peer", "call_remote", "reliable")
func send_player_to_server(player: Dictionary) -> void:
	if multiplayer.is_server():
		print("SERVER RECEIVED PLAYER DATA")
		var sender_id: int = multiplayer.get_remote_sender_id()
		players[sender_id] = player

		_sync_players_to_peer.rpc_id(sender_id, players)


func set_player_name():
	pass


@rpc("authority", "call_remote", "reliable")
func _sync_players_to_peer(player_data: Dictionary) -> void:
	print("GLOBAL RECEIVED PLAYER SYNC: %s" % player_data)
	players = player_data.duplicate(true)
	players_synced.emit()
