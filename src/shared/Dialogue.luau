-- Everything the characters say. "Companion" becomes Maya or Jake.
-- Keep lines short and spread out: Roblox allows about 7 spoken lines a minute with one player.
return {
	Welcome = { "Narrator", "Some passengers should never be let in." },
	Chosen = {
		Girl = { "Girl", "Hey, I'm Maya. I packed snacks. Let's go!" },
		Boy = { "Boy", "Hey, I'm Jake. I call the front seat!" },
	},
	-- Said on the quiet part of the drive, at these distances.
	Drive = {
		{ At = 500, Line = { "Radio", "It's midnight on the forest road. Whatever you do, folks, don't stop for anyone." } },
		{ At = 1500, Line = { "Companion", "Creepy. The old church should be at the end of this road. We can camp there." } },
	},
	SeesHitchhiker = { "Companion", "Wait, there's someone up ahead. Is that a hitchhiker?" },
	Stopped = { "Hitchhiker", "So kind of you to stop. I've been waiting for a ride." },
	RevealStopped = { "Demon", "Now you belong to me." },
	RevealPassed = { "Demon", "You should have stopped for me." },
	Run = { "Companion", "That's not a person! Drive! Get us to the church!" },
	-- Said during the chase, when the van is this far through it (0 to 1).
	ChaseLines = {
		{ At = 0.35, Line = { "Demon", "I can smell your fear." } },
		{ At = 0.65, Line = { "Companion", "I can see the road ending. Keep going!" } },
		{ At = 0.92, Line = { "Companion", "There's the church! Go, go, go!" } },
	},
	BossStart = { "Demon", "You think these walls can save you?" },
	BossHelp = { "Companion", "Use the cross! Aim at it and don't let it touch you!" },
	BossAngry = { "Demon", "Enough! I will burn you all!" },
	BossAlmost = { "Companion", "It's getting weak! Keep hitting it!" },
	BossDead = { "Demon", "No! The light!" },
	Won = { "Companion", "It's gone. We actually did it. Never picking up a hitchhiker again." },
	Lost = { "Demon", "Every road leads back to me." },
	ThankYou = { "Narrator", "The road is quiet again. Thank you for playing." },
}
