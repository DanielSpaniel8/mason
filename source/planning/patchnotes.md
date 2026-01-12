## Mason 11

> If you have objects placed in an older version of mason, you won't see them as soom as you open Mason 11; you will need to import them. You can do this by hitting "Import world from an older version" when you open the menu for the first time or by going to settings and tapping "Import old data".

Completely changed the way worlds are stored. Previously all the objects were stored in the inventory using fake items, now worlds are stored in `.mw` files. This changes a lot:
- changes made to the world are no longer randomly lost, so quiting to the main menu is no longer neccesary.
- object position, rotation and scale are now much more precise, so you can scale objects down without them disappearing.
- previously, you could only have one world per save game, now you can have as many worlds as you want, and switch freely between them without reloading the scene.
- you can now duplicate worlds, back them up and share them with others.
The new world files are stored in `Android/data/daniel.spaniel.mason/files/mason`. You can open this folder using MT Manager and some other file browsers, but most file browsers won't let you go there.

Activating the Mason menu is now done by tapping on Hiro.

The finder was revamped. Instead of bubbles or overlay texts floating by each object, objects are marked by simple green markers. Tapping on a marker opens a menu where you can edit, duplicate or delete the selected object. You can also select any Swordigo object (objects from the game, not placed in mason) and hide them. Hidden objects can be unhidden. You can also teleport the player to the point you're looking at. There's now a zoom control which is seperate from the forwards/backwards controls and a "clean" mode where all the controls are invisible (for taking screenshots).

Settings are now the same across all your worlds.

The fancy icons are back.

Added a cheats menu.

Added The elf from Wellcliff and the first part of the first boss battle.
