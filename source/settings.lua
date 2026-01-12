---@diagnostic disable: deprecated
---Options: all the mason user settings
Opts = {}

Opts.defaults = {
    smooth_camera = true,
    use_machine_names = false,
}

---make sure all the opts are stored in the db
function Opts.Init()
    db("opts")
    for k, v in pairs(Opts.defaults) do
        db.opts(k, v)
    end
end

function Opts.Menu()
    local complete = false

    local smooth_camera_green = Scene.CreateObject("glow_green", "smooth_camera_green")
    local smooth_camera_red = Scene.CreateObject("glow_red", "smooth_camera_red")
    local use_machine_names_green = Scene.CreateObject("glow_green", "use_machine_names_green")
    local use_machine_names_red = Scene.CreateObject("glow_red", "use_machine_names_red")

    local function back()
        smooth_camera_green:destroy()
        smooth_camera_red:destroy()
        use_machine_names_green:destroy()
        use_machine_names_red:destroy()
        complete = true
        M.Main()
    end

    local function exit()
        smooth_camera_green:destroy()
        smooth_camera_red:destroy()
        use_machine_names_green:destroy()
        use_machine_names_red:destroy()
        complete = true
        Mini.SetControlsHidden(false)
        Camera.ResetFocus()
        M.busy = false
    end

    Camera.JumpToFocus()

    while not complete do
        smooth_camera_green:setHidden(not db.opts.smooth_camera)
        smooth_camera_red:setHidden(db.opts.smooth_camera)
        use_machine_names_green:setHidden(not db.opts.use_machine_names)
        use_machine_names_red:setHidden(db.opts.use_machine_names)

        smooth_camera_green:setPosition(EdgeTest.World(0.42, 0.15, EdgeTest.Depth() - 500))
        smooth_camera_red:setPosition(EdgeTest.World(0.42, 0.15, EdgeTest.Depth() - 500))
        use_machine_names_green:setPosition(EdgeTest.World(0.42, 0.35, EdgeTest.Depth() - 500))
        use_machine_names_red:setPosition(EdgeTest.World(0.42, 0.35, EdgeTest.Depth() - 500))

        local buttons = {
            {
                "Smooth Camera",
                { 0.15, 0.15 },
                function()
                    db.opts.smooth_camera = not db.opts.smooth_camera
                end,
            },
            {
                "Machine Names",
                { 0.15, 0.35 },
                function()
                    db.opts.use_machine_names = not db.opts.use_machine_names
                end,
            },
            {
                "Button Style",
                { 0.15, 0.55 },
                function()
                    if Button.Type == "OverlayText" then
                        Button.Type = "TextBubble"
                    else
                        Button.Type = "OverlayText"
                    end
                end,
            },
            { Button.Type, { 0.42, 0.55 } },
            { "Import old data", { 0.15, 0.85 }, M.Import },
            { "Back", { 0.02, 0.72 }, back },
            { "X", { 0.02, 0.85 }, exit },
        }

        Button.Menu(buttons)
    end
end
