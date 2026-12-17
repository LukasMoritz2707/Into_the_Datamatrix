extends Node2D

# Server Stuff
signal player_authenticated(peer_id: int)

var GAME_CODE = 0000
var PORT = 7000

# Log-File
var server_log: FileAccess
const LOG_FILE = "res://server.log"

func _write_server_log(message: String) -> void:
	if server_log == null:
		return
		
	var timestamp = Time.get_datetime_string_from_system()
	server_log.store_line("[%s] %s" % [timestamp, message])
	print("[%s] %s" % [timestamp, message])
	server_log.flush()

##### Show popup notifications #####
func show_popup_for_generate_game() -> void:
	$StartscreenControl/StartServerPopup.show()
	GAME_CODE = randi_range(1000, 9999) # Ensures that game code is stored and random each time the popup is opened
	
	$StartscreenControl/StartServerPopup/PopupGridController/PopupGameCodeTextEdit.text = str(GAME_CODE)
	$StartscreenControl/StartServerPopup/PopupGridController/PopupPortTextEdit.text = str(PORT)
		
func show_popup_for_join_game() -> void:
	$StartscreenControl/JoinGamePopup.show()
	PORT = 7000
		
	$StartscreenControl/JoinGamePopup/PopupGridContainer/PopupPortTextEdit.text = str(PORT)
		
	
##### Button Funktions #####	
func _on_start_game_button_pressed() -> void: 
	show_popup_for_generate_game()
	
func _on_join_button_pressed() -> void:
	show_popup_for_join_game()

func _on_quit_button_pressed() -> void: # Quits game 
	$StartscreenControl/ExitGameConfirmationPanel.show()

func _on_exit_game_confirmation_button_pressed() -> void:
	get_tree().quit()

func _on_exit_game_no_confirmation_button_pressed() -> void:
	$StartscreenControl/ExitGameConfirmationPanel.hide()

func _on_tutorial_button_pressed() -> void:
	#TODO: Add Anleitung to menu via additional scene
	pass 
		
func _on_popup_game_join_game_button_pressed() -> void:
	on_join_server()
	
func _on_popup_start_server_button_pressed() -> void:
	start_server()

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
	

##### Server funktions #####	

## Funktion to start the server, uses the informations provided by StartServerPopup
func start_server() -> void:
	var NUMBER_PLAYERS = $StartscreenControl/StartServerPopup/PopupGridController/PopupNumberPlayersSpinBox.value
	var _CAPITAL = $StartscreenControl/StartServerPopup/PopupGridController/PopupStartcapitalSpinBox.value
	$StartscreenControl/StartGamePopup/PopupVBoxContainer/PopupGamecodeDisplayLabel.text = "Spielcode: %s" % GAME_CODE
	
	var MAX_CLIENTS = NUMBER_PLAYERS - 1 # Deduct host from Player count, since host does not count as client
	
	server_log = FileAccess.open(LOG_FILE, FileAccess.WRITE)
	if server_log == null:
		push_error("Could not open Serverlog")
	
	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_server(PORT, MAX_CLIENTS)
	
	if error != OK:
		var message = ("Could not start server on port %d. Error: %s" % [PORT, error_string(error)])
		push_error(message)
		$StartscreenControl/StartServerPopup/PopupVBoxContainer/PopupStartServerErrorLabel.text = "Server auf Port %d konnte nicht gestartet werden" % PORT
		_write_server_log(message)
		return
	else:
		multiplayer.multiplayer_peer = peer
		_write_server_log("Server started sucessfully")
		
		$StartscreenControl/StartServerPopup.hide()
		$StartscreenControl/StartGamePopup.show()
		
		$StartscreenControl/StartGamePopup/PopupVBoxContainer/PopupPlayersJointLabel.text = "Spieler %d/%d beigetreten" % [multiplayer.get_peers().size() + 1, NUMBER_PLAYERS]
		
		await wait_for_players(MAX_CLIENTS)
		
		_write_server_log("Players %d of %d joined" % [NUMBER_PLAYERS, NUMBER_PLAYERS])
		$StartscreenControl/StartGamePopup/PopupVBoxContainer/PopupStartGameButton.disabled = false

## Funktion that closes server
func close_server() -> void:
	if multiplayer.multiplayer_peer is ENetMultiplayerPeer:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
		
		_write_server_log("Server closed")
		print("Servers closed")

## Funktion that waits for players to join and authenticate
func wait_for_players(NUMBER_PLAYERS) -> void:
	while multiplayer.get_peers().size() < NUMBER_PLAYERS:
		await player_authenticated
		$StartscreenControl/StartGamePopup/PopupVBoxContainer/PopupPlayersJointLabel.text = "Spieler %d/%d beigetreten" % [multiplayer.get_peers().size() + 1, NUMBER_PLAYERS + 1]

## Handles client side server joining
func on_join_server() -> void: #TODO: Errorhandling for Server not running
	$StartscreenControl/JoinGamePopup/PopupVBoxContainer/PopupJoinGameErrorLabel.text = "" # Empty error message after each button press
	var CLIENT_GAME_CODE = int($StartscreenControl/JoinGamePopup/PopupGridContainer/PopupGameCodeTextEdit.get_text())
	var CLIENT_PORT = int($StartscreenControl/JoinGamePopup/PopupGridContainer/PopupPortTextEdit.get_text())
	var IP_ADDRESS = "127.0.0.1"
	
	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_client(IP_ADDRESS, CLIENT_PORT)
	
	if error != OK:
		push_error("Could not conntect to server %s" % IP_ADDRESS) 
		$StartscreenControl/JoinGamePopup/PopupVBoxContainer/PopupJoinGameErrorLabel.text = "Server %s konnte nicht gefunden werden" % IP_ADDRESS
		return
	else:
		multiplayer.multiplayer_peer = peer # Establishes Connection to Server
		multiplayer.connected_to_server.connect(
			func(): submit_game_code.rpc_id(1, CLIENT_GAME_CODE),
			CONNECT_ONE_SHOT
		)
	
## Requests client game_code for authentification	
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
	
## If client submitted wrong code, he gets an error
@rpc("authority", "call_remote", "reliable")
func show_connection_refused_to_client() -> void:
	$StartscreenControl/JoinGamePopup/PopupVBoxContainer/PopupJoinGameErrorLabel.text = "Falscher Gamecode. "
			
## If client submitted correct code he gets a success Popup shown
@rpc("authority", "call_remote", "reliable")
func show_connection_success_to_client() -> void:
	$StartscreenControl/ConnectionSuccesfullPanel.show()	
	push_error("Wrong authentification code")
	
## Switches to Game Startscreen and starts the game
@rpc("authority", "call_local", "reliable")
func on_game_started_by_host() -> void: 
	get_tree().change_scene_to_file("res://Phases/Buyphase/Buyphase.tscn")
