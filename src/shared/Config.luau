-- Every number worth tweaking lives here. Distances are in studs, speeds in studs per second.
return {
	Road = {
		Length = 12000,
		Width = 48,
		SegmentLength = 20,
		Seed = 1313,
		FirstWreck = 900,
		WreckGapMin = 450,
		WreckGapMax = 800,
	},
	Car = {
		StartDistance = 40,
		MaxSpeed = 95,
		OffRoadMaxSpeed = 50,
		ReverseSpeed = 25,
		Acceleration = 28,
		Braking = 80,
		Coasting = 14,
		TurnRate = 1.1, -- radians per second
		RideHeight = 3, -- height of the car's centre above the ground
	},
	Demon = {
		GraceSeconds = 6, -- head start before it moves
		StartGap = 200,
		MaxGap = 220, -- it never falls further behind than this
		StartSpeed = 62,
		EndSpeed = 88,
		CatchDistance = 14,
		NearDistance = 130, -- lights flicker inside this range
	},
	EndScreenSeconds = 6,
}
