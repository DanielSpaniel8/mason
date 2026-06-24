function M.Main()
    Log("start of main", "main", "main")
    local hero = Scene.Find("hero")
    M.focus = hero:position() + Vector3.New(0, 50)
    Camera.FocusAtPoint(M.focus)
    Mini.SetControlsHidden(true)

    local function exit()
        Mini.SetControlsHidden(false)
        Camera.ResetFocus()
        M.busy = false
    end

    if M.world_name == "none" then
        M.Intro()
        return
    end

    local buttons = {
        { "Objects", { 0.75, 0.10 }, M.Select, "objects" },
        { "Entities", { 0.75, 0.25 }, M.Select, "entities" },
        { "GroundMeshes", { 0.75, 0.40 }, M.Select, "groundmeshes" },
        { "Pinboard", { 0.75, 0.55 }, Pin.Menu },

        { "Finder", { 0.22, 0.10 }, M.Finder },
        { "Worlds", { 0.05, 0.10 }, World.Select },
        { "Settings", { 0.22, 0.25 }, Opts.Menu },
        { "Cheats", { 0.05, 0.25 }, M.Cheats },
        { "Teleport", { 0.05, 0.40 }, M.Teleport },
        { "Old Finder", { 0.05, 0.55 }, M.FinderOld },

        { "World Options", { 0.15, 0.90 }, World.Options },
        { "World: " .. M.world_name, { 0.60, 0.90 } },
        { "X", { 0.02, 0.90 }, exit },
    }

    Button.Menu(buttons, M.focus:z() + 500)
end
