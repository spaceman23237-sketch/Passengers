# Passengers

A Roblox horror game. You're driving down a forest road at night and something is following you. Reach the gas station before it reaches you.

This is the first version: one road, one car, one demon.

## Set up your Windows PC (once)

1. Install [GitHub Desktop](https://desktop.github.com) and sign in with your GitHub account.
2. In GitHub Desktop, choose **File > Clone repository**, pick **Passengers**, and choose **Clone**. This puts the game's files in a folder on your PC.
3. Open the [Rojo downloads page](https://github.com/rojo-rbx/rojo/releases/latest). Under **Assets**, download the zip with **windows** in its name. Open the zip and copy `rojo.exe` into the folder from step 2. (In GitHub Desktop, **Repository > Show in Explorer** opens that folder.)
4. Close Roblox Studio if it's open, then double-click `start.bat` in that folder. It adds the Rojo plugin to Studio, builds the game and opens it.

If Windows warns about an unknown app, that's because `rojo.exe` or `start.bat` isn't signed. Only continue if you downloaded Rojo from the link above.

## Play it

Press **Play** (or F5) in Studio. The world looks empty until then, because the scripts build the road when the game starts.

| Key | What it does |
| --- | --- |
| W | Drive |
| A / D | Steer |
| S | Brake, then reverse |
| Right mouse drag | Look around, including behind you |

- Stay on the road. The grass slows you down.
- Swerve around the wrecks with orange lights.
- Your headlights flicker when it's close.

Press **Stop** (Shift+F5) to finish.

## Get new changes

1. In GitHub Desktop, choose **Fetch origin**, then **Pull origin**.
2. Double-click `start.bat` and leave its black window open.
3. In Studio, open the **Plugins** tab, choose **Rojo**, then **Connect**. The new scripts sync in.

Edit scripts in the files, not in Studio. Rojo copies from the files into Studio, so script edits made in Studio get overwritten.

## Change how it feels

The numbers are in `src/shared/Config.luau`: car speed, demon speed, road length and more. For an easier game, lower the demon's `EndSpeed`. For a scarier one, raise it.

## Where things are

| Folder | What's in it |
| --- | --- |
| `src/server` | Builds the world and car, runs the chase |
| `src/client` | Driving, how the demon looks, screen text |
| `src/shared` | Settings, road shape, chase rules |
