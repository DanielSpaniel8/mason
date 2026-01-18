---select an object type to place or pin
---@param category string
---@param list_num number
---@param num number
---@param pin boolean
function M.Select(category, list_num, num, pin)
    local category_list = L.types[category]
    local list = category_list[1].items
    local list_name = category_list[1].name
    list_num = list_num or 1
    num = num or 1
    pin = pin or false
    local complete = false
    local pin_pos = list_num

    if pin then
        category_list = {}
        for _, cat in pairs(L.types) do
            for _, l in pairs(cat) do
                category_list[#category_list + 1] = l
            end
        end
        list_num = 1
    end

    local function next_list()
        if list_num < #category_list then
            list_num = list_num + 1
        else
            list_num = 1
        end
        num = 1
    end
    local function prev_list()
        if list_num > 1 then
            list_num = list_num - 1
        else
            list_num = #category_list
        end
        num = 1
    end

    local function next_num()
        num = num + 1
        if num > #list then
            num = 1
        end
    end
    local function prev_num()
        if num > 1 then
            num = num - 1
        else
            num = #list
        end
    end

    local function select()
        complete = true
        if pin then
            Pin.Set(pin_pos, list[num][1])
            Pin.Menu()
        else
            M.Add(list[num][1], nil, { category = category, list = list_num, num = num })
        end
    end
    local function back()
        complete = true
        M.Main()
    end
    local function exit()
        complete = true
        Mini.SetControlsHidden(false)
        Camera.ResetFocus()
        M.busy = false
    end

    while not complete do
        list = category_list[list_num].items
        list_name = category_list[list_num].name
        local display = list[num][2]
        if db.opts.use_machine_names then
            display = list[num][1]
        end
        local buttons = {

            { C.left_arrow, { 0.70, 0.25 }, prev_list },
            { C.right_arrow, { 0.80, 0.25 }, next_list },
            { C.left_arrow, { 0.70, 0.75 }, prev_num },
            { C.right_arrow, { 0.80, 0.75 }, next_num },

            { "Select", { 0.88, 0.50 }, select },
            { "Back", { 0.02, 0.77 }, back },
            { "X", { 0.02, 0.90 }, exit },

            { list_name, { 0.15, 0.25 } },
            { display, { 0.15, 0.75 } },
        }

        ---@class SceneObject
        local placeholder = Scene.CreateObject(list[num][1], "placeholder")
        Async(function()
            CollisionShape.DisableAll(placeholder)
        end)
        Async(function()
            PhysicsObject.SetEnabled(placeholder, false)
        end)
        Async(function()
            Entity.SetPhysicsEnabled(placeholder, false)
        end)
        placeholder:setPosition(M.focus)
        placeholder:setScaling(0.75)

        -- if Scene.Find("taptopin") == nil then
        --     taptopin = Touchable.New("taptopin", select, add_pin_menu, 0.5, typeph)
        -- end

        Button.Menu(buttons, M.focus:z() + 500)
        placeholder.mason_destroy = true
        placeholder:destroy()
        -- while placeholder ~= nil do
        --     Program.Wait(0.01)
        -- end
    end
end
