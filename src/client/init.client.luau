local Dialogue = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Dialogue"))
local Voice = require(script.Voice)

require(script.Sfx).start()
Voice.start(require(script.Screens).start())
require(script.DriveController).start()
require(script.Demon).start()
require(script.Combat).start()
Voice.say(Dialogue.Welcome[1], Dialogue.Welcome[2])
