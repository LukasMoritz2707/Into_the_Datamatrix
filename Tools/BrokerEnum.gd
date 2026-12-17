extends Object

class_name BrokerEnum

enum BrokerName{
	DEACONBEACON,
	GESICHTSKARTEI,
	MAILMON,
	MATSCHMICH,
	BUYNBYEBYE,
	FUZZY_DUCK
}

## Information that each Broker offers about a person
const BROKER_INFORMATION = {
	BrokerName.DEACONBEACON: ["name", "userName_Kartei", "religion", "lastCharge"],
	BrokerName.GESICHTSKARTEI: ["userName_Kartei", "mailMailmon", "partner_Kartei", "relationshipStatus"],
	BrokerName.MAILMON: ["mailMailmon", "userName_Kartei", "sex", "hobby"],
	BrokerName.MATSCHMICH: ["mailMailmon", "userName_Kartei", "sexualOrientation", "age"],
	BrokerName.BUYNBYEBYE: ["name", "mailMailmon", "income", "jobStatus"],
	BrokerName.FUZZY_DUCK: ["name", "userName_Kartei", "lastBuy", "health"]
}
