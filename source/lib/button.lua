---library to show menus with clickable buttons
Button = {}

---@class Button.ButtonList
---@field [integer] Button.Button

---@class Button.Button table
---@field [1]? string
---@field [2]? Button.ButtonOffset
---@field [3]? function
---@field text? string
---@field offset? Button.ButtonOffset
---@field func? function
---@field args? table
---@field type? string
---@field radius? number
---@field closer? boolean
---@field [integer]? any

---@class Button.ButtonOffset
---@field [1] number
---@field [2] number

---@class Button.ButtonOpts
---@field type? string
---@field persist? boolean
---@field static? boolean
---@field pos? Vector3
---@field radius? number
---@field hold? boolean
---@field hold_for_child? boolean

---show debug notifications
Button.Debug = false

---default button type
Button.Type = "OverlayText"

---add a bunch of buttons
---@param buttons Button.ButtonList a list of buttons which look like this:
---    {"type", {x_pos, y_pos}, func, args...}
---    (func is optional)
---    (there can be any number of args, including 0)
---@param depth? number depth which the menu will display at
---@param opts? Button.ButtonOpts options (persist, static, hold, pos)
---@return SceneObject menu_object
function Button.Menu(buttons, depth, opts)
    opts = opts or {}
    opts.persist = opts.persist or false
    opts.static = opts.static or false
    if opts.hold == nil then
        opts.hold = true
    end
    if opts.hold_for_child == nil then
        opts.hold_for_child = false
    end
    opts.pos = opts.pos or Scene.Find("hero"):position()

    if type(EdgeTest) == "nil" and Button.Debug then
        Game.ShowNotification("B.Menu: EdgeTest library not found")
        Program.Wait(2)
    end

    if depth == nil then
        if EdgeTest.Depth == nil then
            depth = Scene.Find("hero"):depth()
        else
            depth = EdgeTest.Depth() - 150
        end
    end

    ---@class SceneObject
    local menu = Scene.CreateObject("button_menu", "bmenu")
    menu:setPosition(opts.pos)
    menu.persist = opts.persist
    menu.static = opts.static
    menu.hold_for_child = opts.hold_for_child
    menu.buttons = {}
    menu.menu_depth = depth
    menu.close = false
    menu.complete = false
    menu.child_complete = false

    for k, button_def in pairs(buttons) do
        local text
        local offset
        local func
        if #button_def >= 1 then
            ---@type string
            text = button_def[1]
        end
        if #button_def >= 2 then
            ---@type table|Vector3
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
        local type = button_def.type or opts.type or Button.Type

        ---@class SceneObject
        local button
        local radius = opts.radius or 25
        if button_def.radius ~= nil then
            radius = button_def.radius
        end
        if Button.FindInTable({ "dot" }, type) then
            button = Scene.CreateObject(type .. "_button", "button_" .. k)
        elseif Button.FindInTable({ "TextBubble", "bubble" }, type) then
            button = Scene.CreateObject("bubble_button", "button_" .. k)
            button:addComponent("TextBubble")
            TextBubble.ShowText(button, text)
            if func ~= nil then
                TextBubble.SetTouchHandlingEnabled(button, true)
            end
        else
            button = Scene.CreateObject("ot_button", "button_" .. k)
            OverlayText.SetText(button, text)
            -- button.text = type
        end
        button:setHidden(true)
        button.func = func
        button.offset = offset
        if args ~= {} then
            button.args = args
        end
        button.closer = button_def.closer or false
        button.hold_for_child = button_def.hold_for_child or false
        button.parent = menu
        button:setScaling(0.1)
        Touchable.SetTouchRadius(button, radius)
        menu.buttons[#menu.buttons + 1] = button
    end

    if opts.hold then
        while not menu.complete do
            Program.Wait(0.01)
        end
        while not menu.child_complete do
            Program.Wait(0.01)
        end
    end

    return menu
end

---make a persistant button menu
---@param buttons Button.ButtonList
---@param depth number
---@return SceneObject
function Button.PMenu(buttons, depth)
    return Button.Menu(buttons, depth, { persist = true })
end

---find if value is in table
---@param table table
---@param value any
---@return boolean
function Button.FindInTable(table, value)
    for _, v in pairs(table) do
        if v == value then
            return true
        end
    end
    return false
end
