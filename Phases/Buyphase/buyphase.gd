extends Node2D

const CONTRACT_CARD_SCENE: PackedScene = preload("res://Tools/ContractCard.tscn")
var NUMBER_PLAYERS = 3
var ROUNDCOUNTER = 0

var DATACARD_STACK: Array[DataCards] = []

func fill_ContractCard_HBox(CARD: DataCards):
	generate_Card(CardClass.CardType.CONTRACT_CARD, CARD.persons)
	
func generate_Card(CARD_TYPE: CardClass.CardType, PERSONS: Array[Person]) -> void:
	if CARD_TYPE == CardClass.CardType.DATA_CARD:
		pass
	elif CARD_TYPE == CardClass.CardType.CONTRACT_CARD:
		var contract_card := CONTRACT_CARD_SCENE.instantiate() as ContractCard
		contract_card.setup(PERSONS)
		get_node("BuyphaseControl/BuyphaseColorRect/ContractCardHBoxContainer").add_child(contract_card)
	else:
		pass

func _ready() -> void:
	ROUNDCOUNTER += 1
	if ROUNDCOUNTER == 1:
		load_dataCards()
	
	for j in range(NUMBER_PLAYERS):
		fill_ContractCard_HBox(DATACARD_STACK.pop_front())
		
func load_dataCards() -> void:
	var dataCards: Array[DataCards] = []
	var dir = DirAccess.open("res://Cards/DataCards")
	
	if dir == null:
		push_error("Cannot open dir %s" % dir)
		
	dir.list_dir_begin()
	var fileName = dir.get_next()
	
	while fileName != "":
		if not dir.current_is_dir() and fileName.ends_with(".tres"):
			var card = load("res://Cards/DataCards/" + fileName) as DataCards
			if card != null:
				DATACARD_STACK.append(card)
				
		fileName = dir.get_next()
		
	dir.list_dir_end()
	DATACARD_STACK.shuffle()

func load_person_data() -> Array[Person]:
	var persons: Array[Person] = []
	var dir = DirAccess.open("res://Persons")
	
	if dir == null:
		push_error("Cannot open dir %s" % dir)
		return persons
		
	dir.list_dir_begin()
	var fileName = dir.get_next()
	
	while fileName != "":
		if not dir.current_is_dir() and fileName.ends_with(".tres"):
			var person = load("res://Persons/" + fileName) as Person
			if person != null:
				persons.append(person)
				
		fileName = dir.get_next()
		
	dir.list_dir_end()
	
	return persons		
