-- Every number worth tweaking lives here. Distances are in studs, speeds in studs per second.
return {
	MaxPlayers = 4,
	ThankYouSeconds = 14,
	LostSeconds = 7,

	Road = {
		Length = 13000, -- the church is at the end
		Width = 48,
		SegmentLength = 20,
		Seed = 1313,
		FirstWreck = 3800,
		WreckGapMin = 450,
		WreckGapMax = 800,
	},
	Van = {
		StartDistance = 40,
		MaxSpeed = 95,
		OffRoadMaxSpeed = 50,
		ReverseSpeed = 25,
		Acceleration = 28,
		Braking = 80,
		Coasting = 14,
		TurnRate = 1.1, -- radians per second
		RideHeight = 3, -- height of the van's centre above the ground
	},
	Hitchhiker = {
		Distance = 3000, -- where it waits along the road
		WarnDistance = 550, -- your companion spots it this far away
		StopRange = 70, -- stopping this close counts as picking it up
		StoppedGap = 110, -- how close the demon starts if you stopped for it
	},
	Demon = {
		GraceSeconds = 3, -- head start before it chases
		StartGap = 220,
		MaxGap = 250, -- it never falls further behind than this
		StartSpeed = 62,
		EndSpeed = 86,
		CatchDistance = 16,
		NearDistance = 130, -- lights flicker inside this range
	},
	Boss = {
		Health = 600,
		HealthPerExtraPlayer = 450,
		Speed = 12, -- players run at 16
		AngrySpeed = 15, -- below half health
		ClawDamage = 25,
		ClawRange = 9,
		ClawCooldown = 1.6,
		FireDamage = 15,
		FireSpeed = 42,
		FireEvery = 4.5,
		AngryFireEvery = 2.8,
	},
	Cross = {
		Damage = 8,
		Cooldown = 0.5,
		Range = 150,
	},
}
