# Passengers

A Roblox horror game for up to 4 players. You're on a camper van trip at night. Pick who comes along, watch out for the hitchhiker, outrun the demon, and kill it in the church at the end of the road.

## Set up your Windows PC (once)

1. Install [GitHub Desktop](https://desktop.github.com) and sign in with your GitHub account.
2. In GitHub Desktop, choose **File > Clone repository**, pick **Passengers**, and choose **Clone**. This puts the game's files in a folder on your PC.
3. Open the [Rojo downloads page](https://github.com/rojo-rbx/rojo/releases/latest). Under **Assets**, download the zip with **windows** in its name. Open the zip and copy `rojo.exe` into the folder from step 2. (In GitHub Desktop, **Repository > Show in Explorer** opens that folder.)
4. Close Roblox Studio if it's open, then double-click `start.bat` in that folder. It adds the Rojo plugin to Studio, builds the game and opens it.

If Windows warns about an unknown app, that's because `rojo.exe` or `start.bat` isn't signed. Only continue if you downloaded Rojo from the link above.

## Play it

Press **Play** (or F5) in Studio. The world looks empty until then, because the scripts build it when the game starts. Press **Stop** (Shift+F5) to finish.

1. **Welcome screen:** pick Girl (Maya) or Boy (Jake), then **Start the trip**. The first player to join picks, starts and drives. Friends ride in the back.
2. **The road:** drive toward the church. The grass slows you down, and wrecks with orange lights block one side.
3. **The hitchhiker:** drive past, or stop and see what happens.
4. **The chase:** don't let the demon catch the van. Your headlights flicker when it's close.
5. **The church:** click or tap the demon to hit it with the cross. Keep moving and dodge the fireballs.
6. **Thank you screen:** then it goes back to the start.

| Key | In the van | In the church |
| --- | --- | --- |
| W A S D | Drive, steer, brake and reverse | Walk |
| Space | | Jump |
| Mouse | Hold right button to look around | Click to use the cross |

## Turn on voices and multiplayer

The characters speak with Roblox's text-to-speech, which may not work until the game is on Roblox. Without it you still get captions.

1. In Studio, choose **File > Publish to Roblox** and give the game a name. It stays private until you make it public.
2. In the game's settings on the [Creator Dashboard](https://create.roblox.com/dashboard/creations), set the maximum players per server to **4**.
3. To test with several players on your own PC, use Studio's **Test** tab, pick the number of players and start a local server.

The **Invite friends** button only works in the real Roblox app, not in Studio.

## Get new changes

1. In GitHub Desktop, choose **Fetch origin**, then **Pull origin**.
2. Double-click `start.bat` and leave its black window open.
3. In Studio, open the **Plugins** tab, choose **Rojo**, then **Connect**. The new scripts sync in.

Edit scripts in the files, not in Studio. Rojo copies from the files into Studio, so script edits made in Studio get overwritten.

## Change things

| File in `src/shared` | What you can change |
| --- | --- |
| `Config.luau` | Speeds, road length, demon health and damage |
| `Dialogue.luau` | Everything the characters say |
| `Cast.luau` | Which voice each character uses |
| `Sounds.luau` | Sound effects, with steps for swapping in better ones |

The rest: `src/server` runs the game and builds the world, and `src/client` handles driving, screens, voices and sound.
