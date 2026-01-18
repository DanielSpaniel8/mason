Log("start of init", "init", "init.lua")
local hero = Scene.Find("hero")

fs.mkdir("/ExternalFiles/mason")
Log("made mason dir")

Opts.Init()
Log("initialized options")
db("world_name", "")
db("state")
db("pins")
db.pins = {
    "bush",
    "pot",
    "torch",
    "tree",
    "elf",
    "selma",
}
Pin.Setup()
db.state("resume_pos", false)
db.state("inf_mana", false)
db.state("immune", false)
db.state("show_coords", false)
-- if db.world_name == nil then
--     db.world_name = ""
-- end
-- if db.state == nil then
--     db.state = {}
-- end
-- if db.state.resume_pos == nil then
--     db.state.resume_pos = false
-- end
-- if db.state.inf_mana == nil then
--     db.state.inf_mana = false
-- end
-- if db.state.immune == nil then
--     db.state.immune = false
-- end
-- if db.state.show_coords == nil then
--     db.state.show_coords = false
-- end
Log("initialized db")

if db.world_name == "" then
    local saved_worlds = World.List()
    if #saved_worlds ~= 0 then
        M.world_name = saved_worlds[1]
        World.Load(M.world_name)
        M.Load(M.world)
    else
        M.world_name = "none"
        return
    end
else
    M.world_name = db.world_name
    World.Load(M.world_name)
    M.Load(M.world)
end
Log("world load done")

if db.state.resume_pos then
    if M.scene.resume_pos ~= nil then
        db.state.resume_pos = false
        local pos = M.scene.resume_pos
        hero:setPosition(Vector3.New(pos[1], pos[2], pos[3]))
        Camera.FocusAtShape(hero)
        Camera.JumpToFocus()
        Camera.ResetFocus()
    end
end
Log("resome pos tested")

Async(function()
    if db.state.inf_mana then
        while db.state.inf_mana do
            Program.Wait(0.01)
            Health.SetCurrentMana(hero, Health.MaxMana(hero))
        end
    end
end)
Async(function()
    if db.state.immune then
        while db.state.immune do
            Program.Wait(1)
            Health.SetImmunityTime(hero, 2)
        end
    end
end)
Async(function()
    if db.state.show_coords then
        local disp = Scene.CreateObject("overlaytext", "coords_disp")
        while db.state.show_coords do
            Program.Wait(0.1)
            disp:setPosition(hero:position() + Vector3.New(0, 60))
            OverlayText.SetText(disp, "")
            Program.Wait(0.005)
            OverlayText.SetText(
                disp,
                Math.Floor(hero:position():x(), 0.01) .. "\n" .. Math.Floor(hero:position():y(), 0.01)
            )
        end
        disp:destroy()
    end
end)
Log("async cheats done")

-- only unlock selma when players have visited the grave
if Character.HasFlag("mason_unlock_selma") then
    local entities_list = L.types.entities
    for _, v in pairs(entities_list) do
        if v.name == "Plains and Forest" then
            v.items[#v.items + 1] = { "selma", "Selma" }
        end
    end
end
Log("selma test done")

-- this check prevents Game._SetCinematicMode being set to the patched Game.SetCinematicMode
if Game._SetCinematicMode == nil then
    Game._SetCinematicMode = Game.SetCinematicMode
    ---@diagnostic disable-next-line: duplicate-set-field
    function Game.SetCinematicMode(enabled, animate)
        M.busy = enabled
        Game._SetCinematicMode(enabled, animate)
    end
    Log("set up cine function")
end
