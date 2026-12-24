# Studio and publishing guide

For installing tools and building from source, see [ARCHITECTURE.md](ARCHITECTURE.md).

## 1. Play it

1. Build the place (`rojo build default.project.json -o build/SnipingForGods.rbxl`) and open it in Roblox Studio.
2. The world looks empty at first. That's normal: it is built by code when the game starts.
3. Press **Play** (F5). Click to shoot, right-click or **Q** for the scope, mouse wheel to zoom.
4. The 🛠️ **Admin** button sends or catches any god. Everyone is an admin inside Studio, never in the live game.

If something looks wrong, open **Window > Output**. Red lines say which script and line had the problem.

## 2. Put it on Roblox (keep it private at first)

1. **File > Publish to Roblox**, then create a new experience.
2. **Set the server size to 8** on the Creator Dashboard. There are eight temples.
3. To test saving in Studio: **File > Experience Settings > Security > Enable Studio Access to API Services**. The live game saves without this.

## 3. Before you go public

- Fill in the **Content Ratings Questionnaire** honestly: cartoon sniper rifles, nobody is hurt, random rewards that can't be bought.
- If you ever sell luck or random items for Robux, Roblox's rules for paid random items apply. The old shop handled them: see [ARCHIVE.md](ARCHIVE.md).
- Roblox has extra requirements for reaching players under 16, and they change. Check https://create.roblox.com/docs/en-us/production/publishing/kids-and-select before launch.

## 4. Change things

Balance is in `src/shared/Config`. Change it in the repository, then rebuild. [CONTENT_GUIDE.md](CONTENT_GUIDE.md) has the steps. To make someone an admin in the live game, add their UserId to `Admins` in `Balance.luau`.

## 5. Opening a new build

If Studio already has an older build open, stop the game and close that window with **Don't Save** first. Saving would write the old version over the new file.
