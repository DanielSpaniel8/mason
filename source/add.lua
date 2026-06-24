---open a menu to add an object to the scene
---@param type string
---@param state? table position, rotation, scaling
---@param selection_state? table category, list, num
---@param last_menu? function
function M.Add(type, state, selection_state, last_menu)
    if state == nil then
        state = {
            position = M.focus,
            rotation = 0,
            scaling = 1,
        }
    end
    if selection_state == nil then
        selection_state = {
            category = "objects",
            list = 1,
            num = 1,
        }
    end
    M.focus = state.position

    ---@class SceneObject
    local placeholder
    if Util.IsNaughty(type) then
        placeholder = Scene.CreateObject("powershard", "placeholder")
    elseif type == "overlaytext" then
        placeholder = Scene.CreateObject("npc_healer_cast", "placeholder")
    else
        placeholder = Scene.CreateObject(type, "placeholder")
    end
    Async(function()
        CollisionShape.DisableAll(placeholder)
    end)
    Async(function()
        PhysicsObject.SetEnabled(placeholder, false)
    end)
    Async(function()
        Entity.SetPhysicsEnabled(placeholder, false)
    end)
    placeholder:setPosition(state.position)
    placeholder:setRotation(state.rotation)
    placeholder:setScaling(state.scaling)
    if table.find(L.text_types, type) then
        if state.text ~= nil then
            placeholder.text = state.text
        else
            placeholder.text = ""
        end
    end

    local step_exponent = 2
    local screen = 1
    local collision_enabled = true
    local physics_enabled = true
    local always_active_enabled = true
    local complete = false

    local function up()
        M.focus = M.focus + Vector3.New(0, 5 ^ step_exponent)
    end
    local function down()
        M.focus = M.focus + Vector3.New(0, -5 ^ step_exponent)
    end
    local function left()
        M.focus = M.focus + Vector3.New(-5 ^ step_exponent)
    end
    local function right()
        M.focus = M.focus + Vector3.New(5 ^ step_exponent)
    end
    local function forward()
        M.focus = M.focus + Vector3.New(0, 0, 5 ^ step_exponent)
    end
    local function backward()
        M.focus = M.focus + Vector3.New(0, 0, -5 ^ step_exponent)
    end

    local function clockwise()
        placeholder:setRotation(placeholder:rotation() + (-5 ^ step_exponent))
    end
    local function anti_clockwise()
        placeholder:setRotation(placeholder:rotation() + (5 ^ step_exponent))
    end

    local function bigger()
        placeholder:setScaling(placeholder:scaling() + (5 ^ step_exponent) / 25)
    end
    local function smaller()
        placeholder:setScaling(placeholder:scaling() + (-5 ^ step_exponent) / 25)
    end

    local function jump_last()
        if M.last_placement ~= nil then
            placeholder:setPosition(M.last_placement)
        end
    end
    local function reset()
        placeholder:setScaling(1)
        placeholder:setRotation(0)
    end

    local function step_increase()
        if step_exponent < 5 then
            step_exponent = step_exponent + 1
        end
    end
    local function step_decrease()
        if step_exponent > 0 then
            step_exponent = step_exponent - 1
        end
    end
    local function steprs()
        step_exponent = 2
    end

    local function more()
        screen = 2
    end
    local function main()
        screen = 1
    end

    local function collision_toggle()
        collision_enabled = not collision_enabled
    end
    local function physics_toggle()
        physics_enabled = not physics_enabled
    end
    local function allways_active_toggle()
        always_active_enabled = not always_active_enabled
    end
    local function set_text()
        local uin = Keys("Set Text for " .. type)
        if type == "overlaytext" then
            placeholder.texts = { uin }
        else
            local text_list = Util.Split(uin, "::")
            placeholder.texts = text_list
        end
    end

    local function place()
        local obj_def = {
            type = type,
            position = { M.focus:x(), M.focus:y(), M.focus:z() },
            scaling = placeholder:scaling(),
            axis = { 0, 0, 0 },
            angle = placeholder:rotation(),
            collision = collision_enabled,
            physics = physics_enabled,
            always_active = always_active_enabled,
        }
        if placeholder.texts ~= nil then
            obj_def["texts"] = placeholder.texts
        end
        World.Add(obj_def)
    end

    local function back()
        complete = true
        placeholder:destroy()
        if last_menu ~= nil then
            last_menu()
        else
            M.Select(selection_state.category, selection_state.list, selection_state.num, false)
        end
    end

    local function exit()
        complete = true
        placeholder:destroy()
        Mini.SetControlsHidden(false)
        Camera.ResetFocus()
        M.busy = false
    end

    while not complete do
        local coords_string = "x:"
            .. Math.Floor(placeholder:position():x(), 0.1)
            .. "\n"
            .. "y:"
            .. Math.Floor(placeholder:position():y(), 0.1)
            .. "\n"
            .. "z:"
            .. Math.Floor(placeholder:position():z(), 0.1)

        local rotscale_string = "r:"
            .. Math.Floor(placeholder:rotation(), 0.1)
            .. "\n"
            .. "s:"
            .. Math.Floor(placeholder:scaling(), 0.01)

        local buttons
        local step = 5 ^ step_exponent

        -- if screen == 1 then
        --     buttons = {
        --         { C.up_arrow, { 0.86, 0.85 }, up },
        --         { C.down_arrow, { 0.95, 0.85 }, down },
        --         { C.left_arrow, { 0.86, 0.70 }, left },
        --         { C.right_arrow, { 0.95, 0.70 }, right },
        --         { C.forward_arrow, { 0.86, 0.55 }, forward },
        --         { C.backward_arrow, { 0.95, 0.55 }, backward },

        --         { C.rot_acw, { 0.86, 0.30 }, anti_clockwise },
        --         { C.rot_cw, { 0.95, 0.30 }, clockwise },
        --         { C.scale_down, { 0.86, 0.15 }, smaller },
        --         { C.scale_up, { 0.95, 0.15 }, bigger },

        --         { "+", { 0.45, 0.05 }, step_increase },
        --         { "-", { 0.40, 0.05 }, step_decrease },
        --         { "More", { 0.52, 0.05 }, more },
        --         { "Place", { 0.02, 0.50 }, place },
        --         { "Back", { 0.02, 0.77 }, back },
        --         { "X", { 0.02, 0.90 }, exit },

        --         { "Step: " .. step, { 0.25, 0.05 }, steprs },
        --         { coords_string, { 0.10, 0.05 }, jump_last },
        --         { rotscale_string, { 0.03, 0.05 }, reset },
        --     }
        -- elseif screen == 2 then
        --     buttons = {
        --         { tostring(collision_enabled), { 0.55, 0.20 } },
        --         { tostring(physics_enabled), { 0.55, 0.35 } },
        --         { tostring(always_active_enabled), { 0.55, 0.50 } },
        --         { "Toggle Collisions", { 0.65, 0.20 }, collision_toggle },
        --         { "Toggle Physics", { 0.65, 0.35 }, physics_toggle },
        --         { "Toggle Always Active", { 0.65, 0.50 }, allways_active_toggle },
        --         { "Back", { 0.02, 0.72 }, main },
        --         { "X", { 0.02, 0.85 }, exit },
        --     }
        --     if placeholder.text ~= nil then
        --         table.insert(buttons, { "Set Text", { 0.65, 0.65 }, set_text, hold_for_child = true })
        --     end
        -- end

        Program.Wait(0.01)
        placeholder:setPosition(M.focus)
        Camera.FocusAtPoint(M.focus)
        if not db.opts.smooth_camera then
            Camera.JumpToFocus()
        end
        -- if not Opts.smooth_camera then Camera.JumpToFocus() end

        Button.Menu(buttons, M.focus:z() + 500)
        Program.Wait(0.01)
    end
end
