function Button.KiwiMenu(buttons, depth, opts)
    for _, button_def in pairs(buttons) do
        local text
        local offset
        local func
        if #button_def >= 1 then
            ---@type string
            text = button_def[1]
        end
        if #button_def >= 2 then
            ---@type table
            offset = button_def[2]
        end
        if #button_def >= 3 then
            ---@type function
            func = button_def[3]
        end
        local args = {}
        if #button_def >= 4 then -- if there are args for the function
            for i = 4, #button_def do
                args[#args + 1] = button_def[i]
            end
        end
        text = text or button_def.text
        offset = offset or button_def.offset
        args = args or button_def.args
        func = func or button_def.func

        ButtonController.New(button_def.text, button_def.text, button_def.offset.x, button_def.offset.y, 1, 1)
        ButtonController.SetClickable(button_def.text, true)
    end
end
