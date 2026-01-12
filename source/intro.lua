function M.Intro()
    Button.Menu({
        { "Welcome to Mason!\nYou don't have any worlds yet,\nwhat would you like to do?", { .05, .05 } },
        { "Make a new world", { .10, .40 }, function()
            local name = Keys("Enter a name for your new world")
            if name == "" then
                Mini.SetControlsHidden(false)
                Camera.ResetFocus()
                M.busy = false
            end
            while name == "none" do
                Game.ShowNotification("sorry, you can't use \"none\" as a world name")
                name = Keys("Enter a name for your new world")
            end
            World.New(name)
            Mini.SetControlsHidden(false)
            Camera.ResetFocus()
            M.busy = false
        end },
        { "Import world from an older version", { .10, .60 }, function()
            M.Import()
            Mini.SetControlsHidden(false)
            Camera.ResetFocus()
            M.busy = false
        end },
        { "Open the main menu", { .10, .80 }, function()
            M.world_name = ""
            M.Main()
        end },
    })
end
