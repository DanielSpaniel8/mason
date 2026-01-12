function example()

    local last_menu = nil -- the menu you just came from

    local function back()
        example_exit = true
        last_menu()
    end
    local function exit()
        example_exit = true
        Game.SetCinematicMode(false, true)
        Camera.ResetFocus()
    end

    local buttons = {
        ["back"] = {"Back", back, nil, Vector3.New(-380, -130)},
        ["exit"] = {"X",    exit, nil, Vector3.New(-380, -200)},
    }
    local menu_pos = Scene.Find("hero"):position()

    example_exit = false
    while not example_exit do

        Program.Wait(0.01)
        Button.Menu(buttons, menu_pos, 30)
        Program.Wait(0.01)

    end

end
