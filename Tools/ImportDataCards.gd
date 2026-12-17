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
		if row.size() < 9 or row[0].is_empty():
			continue
		
		var dataCard = DataCards.new()
		dataCard.id = row[0]
		dataCard.databroker = row[1]
		dataCard.cost = row[2]
		dataCard.identifierOne = row[3]
		dataCard.identifierTwo = row[4]
		dataCard.informationTypeOne = row[5]
		dataCard.informationStringOne = row[6]
		dataCard.informationTypeTwo = row[7]
		dataCard.informationStringTwo = row[8] 
		
		var outputPath = "%s/%s.tres" % [outputDir, row[0]]
		var error = ResourceSaver.save(dataCard, outputPath)
		if error != OK:
			push_error("Could not save %s, (Error: %d)" % [outputPath, error])	
		else:
			counter+=1
	
	print("Imported %d Cards" % counter)
