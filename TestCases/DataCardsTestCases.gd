class_name DataClassTestCases
extends GdUnitTestSuite

var card = DataCards.new()
var cardTwo = DataCards.new()
	
var person = Person.new()

func before() -> void:
	person = Person.new()
	
	person.name = "Test Name"
	person.userName_Kartei = "Test_Name"
	person.age = 20
	person.mailMailmon = "TestMail@"
	person.health = "gesund"
	person.income = 2000
	person.lastCharge = "Finanzbetrug"
	person.sex = "männlich"
	person.sexualOrientation = "hetero"
	person.lastBuy = "unter 1000"
	person.religion = "christlich"
	person.partner_Kartei = "Partner_Name"
	person.hobby = "TestHobby"
	person.jobStatus = "arbeitslos"
	person.relationshipStatus = "ledig"
	
	card = DataCards.new()
	card.id = 0
	card.databroker = BrokerEnum.BrokerName.DEACONBEACON
	card.cost = 1000
	card.persons.append(person)

	cardTwo = DataCards.new()
	cardTwo.id = 1
	cardTwo.databroker = BrokerEnum.BrokerName.GESICHTSKARTEI
	cardTwo.cost = 2000
	cardTwo.persons.append(person)
	
func test_Datacard_FieldnameFunktion():
	assert_array(card.informationByBroker).is_equal(
		["name", "userName_Kartei", "religion", "lastCharge"]
	)
	
	assert_array(cardTwo.informationByBroker).is_equal(
		["userName_Kartei", "mailMailmon", "partner_Kartei", "relationshipStatus"]
	)
	
func test_Datacard_Person():
	var expectedValues = ["Test Name", "Test_Name", "christlich", "Finanzbetrug"]
	
	var fieldName = card.informationByBroker
	for i in range(fieldName.size()):
		assert_str(person.get(fieldName[i])).is_equal(expectedValues[i])
		
	expectedValues = ["Test_Name", "TestMail@", "Partner_Name", "ledig"]
	fieldName = cardTwo.informationByBroker
	for i in range(fieldName.size()):
		assert_str(person.get(fieldName[i])).is_equal(expectedValues[i])
