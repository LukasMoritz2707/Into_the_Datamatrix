@tool
extends EditorScript

const PersonRessource = preload("res://Persons/Person.gd")

func _run():
	var inputFile = FileAccess.open("res://Ressources/CSV_Files/Person.csv", FileAccess.READ)
	if inputFile == null:
		push_error("Could not open file")
		return
	
	var outputDir = "res://Persons/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(outputDir))
	
	inputFile.get_csv_line() # Skips header line
	
	var counter = 0
	
	while not inputFile.eof_reached():
		var row = inputFile.get_csv_line()
		if row[0].is_empty():
			continue
		if row.size() < 15:
			continue
		
		var person = Person.new()
		person.name = row[0]
		person.userName_Kartei = row[1]
		person.mailMailmon = row[2]
		person.lastBuy = row[3]
		person.health = row[4]
		person.income = int(row[5])
		person.jobStatus = row[6]
		person.sexualOrientation = row[7]
		person.age = int(row[8])
		person.sex = row[9]
		person.hobby = row[10]
		person.partner_Kartei = row[11]
		person.relationshipStatus = row[12]
		person.religion = row[13]
		person.lastCharge = row[14]
		
		var outputPath = "%s/%s.tres" % [outputDir, row[0]]
		var error = ResourceSaver.save(person, outputPath)
		if error != OK:
			push_error("Could not save %s, (Error: %d)" % [outputPath, error])	
		else:
			counter+=1
	
	print("Imported %d persons" % counter)
