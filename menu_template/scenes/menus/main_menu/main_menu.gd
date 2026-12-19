extends MainMenu

enum MultiplayerBackend { STEAM, ENET }
@export var max_number_player := 8
@export var port_server := 7777
@onready var backend: OptionButton = %Backend

@export var lobby_packed_scene: PackedScene
@onready var connection_status: Label = %ConnectionStatus

# TODO line edit
var ip_address = 0


func _on_connect_button_pressed() -> void:
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var error: Error = peer.create_client(ip_address.text, max_number_player)
	if error:
		print("Client Error %s" % error)
		connection_status.text = "Client Error: %s" % error_string(error)
		return
	Global.ip_address = ip_address.text
	multiplayer.multiplayer_peer = peer
	connection_status.text = "Connecting..."
	multiplayer.connection_failed.connect(_on_connection_failed)
	Global.players_synced.connect(_on_players_synced)


func _on_host_button_pressed() -> void:
	match backend.selected:
		MultiplayerBackend.ENET:
			print("Create ENET Server")
			var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
			var error: Error = peer.create_server(port_server, max_number_player)
			if error:
				print("Server Error %s" % error)
			else:
				multiplayer.multiplayer_peer = peer
				Global.add_local_player()
				Global.change_level(lobby_packed_scene.resource_path)
		MultiplayerBackend.STEAM:
			print("Create Steam Lobby")
			Steam.createLobby(Steam.LOBBY_TYPE_PUBLIC, max_number_player)


func _on_lobby_created(connected: int, lobby_id: int) -> void:
	if connected == 1:
		print("Created lobby %s", % lobby_id)
		SteamInit.lobby_id = lobby_id
		SteamInit.peer.host_with_lobby(lobby_id)
		multiplayer.multiplayer_peer = SteamInit.peer

		Steam.setLobbyJoinable(lobby_id, true)
		Steam.setLobbyData(lobby_id, "name", Steam.getPersonaName() + "'s lobby")
		Steam.setLobbyData(lobby_id, "game", ProjectSettings.get_setting("application/config/name"))

		var set_relay: bool = Steam.allowP2PPacketRelay(true)
		print("Allowing Steam to relay backup: %s" % set_relay)

		Global.add_local_player()


func _on_lobby_joined(lobby_id: int, _permissions: int, _locked: bool, response: int) -> void:
	if response != Steam.CHAT_ROOM_ENTER_RESPONSE_SUCCESS:
		connection_status.text = "Failed to join lobby (response %d)" % response
		for lobby_button: Button in get_tree().get_nodes_in_group("lobby_button"):
			lobby_button.disabled = false
		return
	if Steam.getLobbyOwner(lobby_id) == Steam.getSteamID():
		Global.change_level(lobby_packed_scene.resource_path)
		return
	SteamInit.lobby_id = lobby_id
	SteamInit.peer.connect_to_lobby(lobby_id)
	multiplayer.multiplayer_peer = SteamInit.peer

	# wait for sync
	connection_status.text = "Connecting..."
	multiplayer.connection_failed.connect(_on_connection_failed, CONNECT_ONE_SHOT)
	Global.players_synced.connect(_on_players_synced, CONNECT_ONE_SHOT)


func _on_connection_failed():
	pass


func _on_players_synced():
	pass
