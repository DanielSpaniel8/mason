---Mason: menu functions and mason scene state
M = {}

M.Debug = true

local hero = Scene.Find("hero")

M.scene_name = Game.CurrentLevelName()
---@type table<string, table>
M.world = {}
---@type table<number, table>
M.scene = {}
M.hidden_objs = {}
M.count = 0
M.focus = hero:position()
M.last_placement = nil
M.objs = {}

---@type string
---this has to exist because M.finder_target gets unset immediately
M.finder_last_target = nil
---identifier for the object selected in the finder
M.finder_target = nil
M.finder_show_markers = true
M.finder_clean_mode = false
M.finder_show_mason = true
M.finder_show_swordigo = false
M.finder_show_hidden = true

M.busy = false

---Characters: special characters used by mason for symbols
C = {}

C.left_arrow = "\20"
C.right_arrow = "\21"
C.down_arrow = "\22"
C.up_arrow = "\23"
C.backward_arrow = "\24"
C.forward_arrow = "\25"
C.rot_cw = "\26"
C.rot_acw = "\27"
C.scale_up = "\28"
C.scale_down = "\29"

Button.Debug = M.Debug
-- EdgeTest.Debug = M.Debug
