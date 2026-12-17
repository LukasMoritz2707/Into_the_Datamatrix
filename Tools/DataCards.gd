extends Resource

class_name DataCards

@export var id: int
@export var databroker: BrokerEnum.BrokerName
@export var cost: int
@export var persons: Array[Person] = []

## Gets the fieldnames based of the brokers name. Each broker has a set of informations that he overs 
var informationByBroker: Array:
	get: 
		return BrokerEnum.BROKER_INFORMATION.get(databroker, [])
