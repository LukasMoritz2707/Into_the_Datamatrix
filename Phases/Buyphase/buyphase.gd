extends Node2D

const CONTRACT_CARD_SCENE: PackedScene = preload("res://Tools/ContractCard.tscn")
var NUMBER_PLAYERS = 3
var PERSONS_PER_CARD = 3

func fill_ContractCard_HBox(PERSONS: Array[Person]):
	generate_Card(CardClass.CardType.CONTRACT_CARD, PERSONS)
	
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
	var personArray = load_person_data()
	var CardPerson: Array[Person] = []
	for j in range(NUMBER_PLAYERS):
		for i in range(PERSONS_PER_CARD):
			CardPerson.append(personArray.pop_front())
		fill_ContractCard_HBox(CardPerson)
		CardPerson.clear()
		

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
