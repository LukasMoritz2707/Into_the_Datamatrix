@tool
extends EditorScript

const DataClassCSVFileName = preload("res://Tools/DataCards.gd")

func _run():
	var inputFile = FileAccess.open("res://Ressources/CSV_Files/DataCards.csv", FileAccess.READ)
	if inputFile == null:
		push_error("Could not open file")
		return
	
	var outputDir = "res://Cards/DataCards"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(outputDir))
	
	inputFile.get_csv_line() # Skips header line
	
	var counter = 0
	
	while not inputFile.eof_reached():
		var row = inputFile.get_csv_line()
		if row.size() < 4 or row[0].is_empty():
			continue
		
		var dataCard = DataCards.new()
		dataCard.id = int(row[0])
		dataCard.databroker = row[1] as BrokerEnum.BrokerName
		dataCard.cost = int(row[2])
		var person_names: Array[String] = []
		for item in row[3].split(";"):
			var value = item.strip_edges()
			value = value.replace("[", "")
			value = value.replace("]", "")
			if not value.is_empty():
				person_names.append(value)

		dataCard.persons = load_persons_from_list(person_names)
		var outputPath = "%s/%s.tres" % [outputDir, row[0]]
		var error = ResourceSaver.save(dataCard, outputPath)
		if error != OK:
			push_error("Could not save %s, (Error: %d)" % [outputPath, error])	
		else:
			counter+=1
	
	print("Imported %d Cards" % counter)
	
	
func load_persons_from_list(PersonStringList: Array[String]) -> Array[Person]:
	var PersonClassList: Array[Person] = []
	var dir = DirAccess.open("res://Persons")
	
	if dir == null:
		push_error("Cannot open dir %s" % dir)
		return PersonClassList
	
	var currentPerson
	
	for i in range(PersonStringList.size()):
		currentPerson = PersonStringList[i]
		dir.list_dir_begin()
		var fileName = dir.get_next()
		while fileName != "":
			if not dir.current_is_dir() and fileName.ends_with(".tres"):
				if fileName.trim_suffix(".tres") == currentPerson:
					var person = load("res://Persons/" + fileName) as Person
					if person != null:
						PersonClassList.append(person)
					
			fileName = dir.get_next()
	dir.list_dir_end()

	return PersonClassList
