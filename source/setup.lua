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
---@type table<number, SceneObject>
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

C.left_arrow = "\020"
C.right_arrow = "\021"
C.down_arrow = "\022"
C.up_arrow = "\023"
C.backward_arrow = "\024"
C.forward_arrow = "\025"
C.rot_cw = "\026"
C.rot_acw = "\027"
C.scale_up = "\028"
C.scale_down = "\029"

Button.Debug = M.Debug
-- EdgeTest.Debug = M.Debug
