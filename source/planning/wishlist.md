# general
- add pin system
- make the font smaller for buttons
make walking npcs stay close to where you placed them
show last five types in the main menu
add world screen with :
    all objects menu
    - [x] reload scene (keep hiro's position when reloading scene)
    - [x] reload mason
    - [x] reload world option in world menu should reload the world file from disk
use icon from grove_corpse.pod
fix falling platform and box respawn and add falling platforms back
settings option for black bgs in menus
add object groups :
    transform
    delete
    save
    add to scene
    seperate a.k.a. explode
add layers :
    hide objects on layers
    hide finder markers for layers
add box select to delete and group objects in a square area
add ruler and tapemeasure
carousel for type_select
sound fx
add sound fx setting
undo button
redo button[?]
add sky_input controls for add
add snipe button to the add screen to tap on the screen and move the object to where you tapped
pause/freeze entities when mason is open
find a better name than "entities"
add guides for introducing screens
- easter eggs (1 so far)
make sure to finish the paused finder with setkeepactive
add fuzzy finder for objects and maybe for other stuff
- [x] use nt's db.lua for settings and such
- [x] maybe make my own?
- [x] inf health and mana cheats should persist across scenes
- [x] text for signs, npcs and overlay texts
- [x] emergency escape button (quintuple tap bottom left to escape mason if there's a freeze)
- [x] add an optional worklight to be able to see what you're doing
- [x] test on 32bit

# objects to add
- add the bosses
- [x] add elf lady and selma
add the redhead npc from cairnwood
add wasteland trees
add simple glow
add overlay text
add more groundmesh shapes: ghost_lord fight
add water (different colours) and lava
add the little doorway/entrance object from crypt
- [x] add more groundmesh colours: before wasteland, firey depths, crypt

# finder
options to edit and duplicate non-mason objects
add list visible objects button to finder[?]
add more finder modes:
    ingame controls mode (using sky_input)
    simple and complex control modes[???]
LNI clipboard for all objs
- [x] selected obj should pulse to indicate it was selected

# system
M.Load should handle loading the world file and settings the world_name options

# bugs
finder sometimes freezes the system
fix the thing where buttons appear breifly at 0-0 before being positioned, temp fix by setting them hidden until positioning time
- [x] finder currently doesn't allow selecting objects
- [x] black screen after getting knocked out by the first corruptor
- [x] fix hall of trials bug: fixed by removing icecastle.scl from game_common, might cause issues with missing objects types
- [x] deleting objects in finder sometimes doesn't work, and can cause a freeze
