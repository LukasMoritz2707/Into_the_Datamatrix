extends Node2D

signal player_authenticated(peer_id: int)

var GAME_CODE = 0000
var PORT = 7000

func show_popup_for_generate_game() -> void: # Shows or hides the popup menu for the game generation
	$StartscreenControl/StartServerPopup.show()
	GAME_CODE = randi_range(1000, 9999)
	
	$StartscreenControl/StartServerPopup/PopupGridController/PopupGameCodeTextEdit.text = str(GAME_CODE)
	$StartscreenControl/StartServerPopup/PopupGridController/PopupPortTextEdit.text = str(PORT)
		
func show_popup_for_join_game() -> void:
	$StartscreenControl/JoinGamePopup.show()
	PORT = 7000
		
	$StartscreenControl/JoinGamePopup/PopupGridContainer/PopupPortTextEdit.text = str(PORT)
		
func start_server() -> void:
	$StartscreenControl/StartServerPopup.hide()
	$StartscreenControl/StartGamePopup.show()
		
	var NUMBER_PLAYERS = $StartscreenControl/StartServerPopup/PopupGridController/PopupNumberPlayersSpinBox.value
	var _CAPITAL = $StartscreenControl/StartServerPopup/PopupGridController/PopupStartcapitalSpinBox.value
	
	var MAX_CLIENTS = NUMBER_PLAYERS - 1 # Deduct host from Player count, since host does not count as client
	
	var peer = ENetMultiplayerPeer.new()
	peer.create_server(PORT, MAX_CLIENTS)
	multiplayer.multiplayer_peer = peer	
	
	$StartscreenControl/StartGamePopup/PopupVBoxContainer/PopupPlayersJointLabel.text = "Spieler %d/%d beigetreten" % [multiplayer.get_peers().size() + 1, NUMBER_PLAYERS]
	
	await wait_for_players(MAX_CLIENTS)
	
	$StartscreenControl/StartGamePopup/PopupVBoxContainer/PopupStartGameButton.disabled = false

func close_server() -> void:
	if multiplayer.multiplayer_peer is ENetMultiplayerPeer:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
		
		print("Servers closed")
	
func _on_start_game_button_pressed() -> void: 
	show_popup_for_generate_game()
	
func _on_join_button_pressed() -> void:
	show_popup_for_join_game()

func _on_quit_button_pressed() -> void: # Quits game 
	#TODO: Add popup window confirming quiting 
	get_tree().quit()

func _on_tutorial_button_pressed() -> void:
	#TODO: Add Anleitung to menu via additional scene
	pass 
	
func wait_for_players(NUMBER_PLAYERS) -> void:
	while multiplayer.get_peers().size() < NUMBER_PLAYERS:
		await player_authenticated
		$StartscreenControl/StartGamePopup/PopupVBoxContainer/PopupPlayersJointLabel.text = "Spieler %d/%d beigetreten" % [multiplayer.get_peers().size() + 1, NUMBER_PLAYERS + 1]
		
func _on_popup_game_join_game_button_pressed() -> void:
	on_join_server()

func on_join_server() -> void: #TODO: Errorhandling for Server not running
	var CLIENT_GAME_CODE = int($StartscreenControl/JoinGamePopup/PopupGridContainer/PopupGameCodeTextEdit.get_text())
	var CLIENT_PORT = int($StartscreenControl/JoinGamePopup/PopupGridContainer/PopupPortTextEdit.get_text())
	var IP_ADDRESS = "127.0.0.1"
	
	var peer = ENetMultiplayerPeer.new()
	peer.create_client(IP_ADDRESS, CLIENT_PORT)
	multiplayer.multiplayer_peer = peer # Establishes Connection to Server
	multiplayer.connected_to_server.connect(
		func(): submit_game_code.rpc_id(1, CLIENT_GAME_CODE),
		CONNECT_ONE_SHOT
	)
	
@rpc("any_peer", "call_remote", "reliable")
func submit_game_code(code) -> void:
	if not multiplayer.is_server(): # Server dosn't submit game code
		return
		
	var peer_id = multiplayer.get_remote_sender_id()
	
	if code != GAME_CODE:
		show_connection_refused_to_client.rpc_id(peer_id)
		await get_tree().create_timer(0.2).timeout
		multiplayer.multiplayer_peer.disconnect_peer(peer_id)
		return
	
	player_authenticated.emit(peer_id)
	show_connection_success_to_client.rpc_id(peer_id)
	print("Player connected")
	
@rpc("authority", "call_remote", "reliable")
func show_connection_refused_to_client() -> void:
	$StartscreenControl/ConnectionRefusedPopup.show()
	
@rpc("authority", "call_remote", "reliable")
func show_connection_success_to_client() -> void:
	$StartscreenControl/ConnectionSuccesfullPanel.show()	
	
@rpc("authority", "call_local", "reliable")
func on_game_started_by_host() -> void:
	get_tree().change_scene_to_file("res://Phases/Buyphase/Buyphase.tscn")

func _on_popup_start_server_button_pressed() -> void:
	start_server()

func _on_connection_refused_button_pressed() -> void:
	$StartscreenControl/ConnectionRefusedPopup.hide()
	
func _on_join_game_exit_button_pressed() -> void:
	$StartscreenControl/JoinGamePopup.hide()

func _on_start_game_exit_button_pressed() -> void:
	close_server()
	$StartscreenControl/StartGamePopup.hide()

func _on_start_server_exit_button_pressed() -> void:
	$StartscreenControl/StartServerPopup.hide()
	
func _on_popup_start_game_button_pressed() -> void:
	if multiplayer.is_server():
		on_game_started_by_host.rpc()
	
