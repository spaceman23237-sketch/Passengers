-- Sound effects. These use the sounds that come inside Roblox, so nothing has to be uploaded.
-- To use a better one: in Studio open Toolbox > Creator Store > Audio, right-click a sound,
-- choose Copy Asset ID, and set Id = "rbxassetid://PASTE_IT_HERE" on the line you want to change.
-- File is the built-in sound that plays when there is no Id.
return {
	-- Loops
	Engine = { File = "action_falling", Volume = 0.35, Speed = 0.5, Looped = true },
	Wind = { File = "action_falling", Volume = 0.12, Speed = 0.25, Looped = true },
	-- One-shots
	Heartbeat = { File = "bass", Volume = 0.8, Speed = 0.6 },
	Crash = { File = "collide", Volume = 1, Speed = 0.7 },
	Click = { File = "button", Volume = 0.5, Speed = 1 },
	VanDoor = { File = "switch", Volume = 0.8, Speed = 0.6 },
	ChurchBell = { File = "electronicpingshort", Volume = 0.8, Speed = 0.25 },
	Roar = { File = "uuhhh", Volume = 1.2, Speed = 0.3 },
	Claw = { File = "swordslash", Volume = 0.9, Speed = 0.7 },
	CrossBeam = { File = "electronicpingshort", Volume = 0.35, Speed = 1.6 },
	DemonHurt = { File = "splat", Volume = 0.6, Speed = 0.7 },
	Fireball = { File = "Rocket whoosh 01", Volume = 0.6, Speed = 0.8 },
	DemonDeath = { File = "impact_explosion_03", Volume = 1.2, Speed = 0.6 },
	Victory = { File = "victory", Volume = 0.7, Speed = 0.8 },
}
