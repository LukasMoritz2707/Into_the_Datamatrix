class_name PersonTestCases
extends GdUnitTestSuite

func test_personFieldNames():
	var person = Person.new()
	
	person.name = "Test Case"
	
	assert_str(person.name).is_equal("Test Case")
