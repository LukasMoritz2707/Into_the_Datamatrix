extends PanelContainer
class_name ContractCard

func setup(PERSONS: Array[Person]) -> void:
	$ColorRect/HBoxContainer/DatabrokerLabel.text = "DEACONBEACON"
	$ColorRect/HBoxContainer2/CostLabel.text = str(2000)
	
	var grid = $ColorRect/GridContainer as GridContainer
	
	for i in range(PERSONS.size()):
		add_person_labels(grid, PERSONS[i])

func add_person_labels(grid: GridContainer, person: Person) -> void:
	var values = [
 		person.name,
		str(person.age),
 		person.jobStatus,
 		person.lastCharge]

	for value in values:
		var label = Label.new()
		label.add_theme_font_size_override("font_size", 8)
		label.text = str(value)
		grid.add_child(label)
