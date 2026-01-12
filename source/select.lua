---select an object type to place
---@param category string
function M.Select(category, list_num, num)
    local category_list = L.types[category]
    local list = category_list[1].items
    local list_name = category_list[1].name
    list_num = list_num or 1
    num = num or 1
    local complete = false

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

    -- local function add_pin_menu()
    --     -- taptopin:destroy()
    --     type_exit = true
    --     add_pin((type_list * 100) + type_num)
    -- end

    local function select()
        -- taptopin:destroy()
        complete = true
        M.Add(list[num][1], nil, { category = category, list = list_num, num = num })
    end
    local function back()
        -- taptopin:destroy()
        complete = true
        M.Main()
    end
    local function exit()
        -- taptopin:destroy()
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
            -- if Opts.use_machine_names then
            display = list[num][1]
        end
        local buttons = {

            { C.left_arrow,  { .70, .25 }, prev_list },
            { C.right_arrow, { .80, .25 }, next_list },
            { C.left_arrow,  { .70, .75 }, prev_num },
            { C.right_arrow, { .80, .75 }, next_num },

            { "Select",      { .88, .50 }, select },
            { "Back",        { .02, .77 }, back },
            { "X",           { .02, .90 }, exit },

            { list_name,     { .15, .25 } },
            { display,       { .15, .75 } },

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
