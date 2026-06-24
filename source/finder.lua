---open the freecam explore to look and around and edit the world
function M.Finder()
    local hero = Scene.Find("hero")
    M.focus = hero:position() + Vector3.New(0, 40)

    local focus = Scene.CreateObject("mason_focus", "mason_focus")

    local complete = false
    local finder_depth = 150
    local zoom = 250
    local finder_speed = 80

    local function up()
        M.focus = M.focus + Vector3.New(0, finder_speed)
    end
    local function down()
        M.focus = M.focus + Vector3.New(0, -finder_speed)
    end
    local function left()
        M.focus = M.focus + Vector3.New(-finder_speed, 0)
    end
    local function right()
        M.focus = M.focus + Vector3.New(finder_speed, 0)
    end

    local function forward()
        M.focus = M.focus + Vector3.New(0, 0, finder_depth)
    end
    local function backward()
        M.focus = M.focus + Vector3.New(0, 0, -finder_depth)
    end

    local function zoom_in()
        zoom = zoom - 40
        if zoom < 50 then
            zoom = 50
        end
        if zoom > 400 then
            M.finder_show_markers = false
        else
            M.finder_show_markers = true
        end
    end
    local function zoom_out()
        zoom = zoom + 40
        if zoom > 400 then
            M.finder_show_markers = false
        else
            M.finder_show_markers = true
        end
    end

    local function back()
        focus:destroy()
        -- Sky.Stop()
        complete = true
        M.finder_target = nil
        M.Main()
    end
    local function exit()
        focus:destroy()
        -- Sky.Stop()
        complete = true
        Mini.SetControlsHidden(false)
        Camera.ResetFocus()
        M.finder_target = nil
        M.busy = false
    end

    Async(function() -- selected object flashing effect
        local time = 0
        while M.busy do
            Program.Wait(0.3)
            if M.finder_last_target ~= nil then
                local target = Scene.Find(M.finder_last_target)
                if time > 1 then
                    target:setHidden(true)
                elseif not target.mason_hidden then
                    target:setHidden(false)
                end
            end
            time = time + 1
            if time > 2 then
                time = 0
            end
        end
    end)

    local main_menu_default = {
        { C.up_arrow, { 0.80, 0.90 }, up },
        { C.down_arrow, { 0.95, 0.90 }, down },
        { C.left_arrow, { 0.80, 0.70 }, left },
        { C.right_arrow, { 0.95, 0.70 }, right },
        { C.forward_arrow, { 0.95, 0.50 }, forward },
        { C.backward_arrow, { 0.95, 0.30 }, backward },
        { "+", { 0.80, 0.30 }, zoom_in },
        { "-", { 0.80, 0.50 }, zoom_out },
        -- { -- TODO more screen
        --     "More",
        --     { 0.85, 0.15 },
        --     function()
        --         screen = 2
        --     end,
        -- },
        { "Back", { 0.02, 0.77 }, back },
        { "X", { 0.02, 0.90 }, exit },
    }

    while not complete do
        focus:setPosition(M.focus)
        finder_speed = zoom / 2
        Camera.FocusAtShape(focus, Rectangle.New(zoom, zoom, zoom, zoom))
        if not db.opts.smooth_camera then
            Camera.JumpToFocus()
        end
        local main_menu = table.copy(main_menu_default)
        addVisibleObjectButtons(main_menu)

        Button.Menu(main_menu, M.focus:z())
    end
end

function addVisibleObjectButtons(menu)
    if (not M.finder_show_markers) or M.finder_clean_mode then
        return
    end
    for _, obj in pairs(M.objs) do
        local pos = obj:position()
        if Camera.IsPointVisible(pos) then
            local left = EdgeTest.Ruler(pos, Vector3.New(-1), 5)
            local right = EdgeTest.Ruler(pos, Vector3.New(1), 5)
            local top = EdgeTest.Ruler(pos, Vector3.New(0, 1), 5)
            local bottom = EdgeTest.Ruler(pos, Vector3.New(0, -1), 5)
            local width = left + right
            local height = top + bottom
            local x = left / width
            local y = top / height
            -- CONTINUE
        end
    end
end
