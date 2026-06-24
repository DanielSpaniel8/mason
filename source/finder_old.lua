---open the freecam explorer to look around the scene and delete, duplicate and edit objects
function M.FinderOld()
    local hero = Scene.Find("hero")
    M.focus = hero:position() + Vector3.New(0, 40)

    local focus = Scene.CreateObject("mason_focus", "mason_focus")

    local complete = false
    local screen = 1
    local finder_depth = 150
    local zoom = 250
    local finder_speed = 80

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

    M.finder_show_markers = true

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

    local function close_markers()
        for _, obj in pairs(M.objs) do
            if obj ~= nil and obj.marker then
                obj.marker:destroy()
                obj.marker = nil
            end
        end
        for _, ident in pairs(L.all_identifiers) do
            local obj = Scene.Find(ident)
            if obj ~= nil and obj.marker then
                obj.marker:destroy()
                obj.marker = nil
            end
        end
    end

    local function refresh_markers()
        if M.finder_show_mason then
            for _, obj in pairs(M.objs) do
                ---@class SceneObject
                if not obj.marker then
                    ---@class SceneObject
                    obj.marker = Scene.CreateObject("finder_marker", "finder_marker_" .. obj:identifier())
                    obj.marker:setPosition(obj:position() + Vector3.New(0, 20, 70))
                    obj.marker.parent = obj
                end
            end
        else
            for _, obj in pairs(M.objs) do
                if obj.marker then
                    obj.marker:destroy()
                    obj.marker = nil
                end
            end
        end
        if M.finder_show_swordigo then
            for _, ident in pairs(L.all_identifiers) do
                ---@class SceneObject
                local obj = Scene.Find(ident)
                if obj ~= nil and not obj.mason_hidden and not obj.marker then
                    obj.marker = Scene.CreateObject("finder_marker_swordigo", "finder_marker_" .. ident)
                    obj.marker:setPosition(obj:position() + Vector3.New(0, 20, 70))
                    obj.marker.parent = obj
                end
                if obj ~= nil and obj.mason_hidden and obj.marker then
                    obj.marker:destroy()
                    obj.marker = nil
                end
            end
        else
            for _, ident in pairs(L.all_identifiers) do
                local obj = Scene.Find(ident)
                if obj ~= nil and obj.marker then
                    obj.marker:destroy()
                    obj.marker = nil
                end
            end
        end
        if M.finder_show_hidden then
            for _, ident in pairs(M.scene.hidden) do
                ---@class SceneObject
                local obj = Scene.Find(ident)
                if obj ~= nil and not obj.marker then
                    obj.marker = Scene.CreateObject("finder_marker_hidden", "finder_marker_hidden_" .. ident)
                    obj.marker:setPosition(obj:position() + Vector3.New(0, 20, 70))
                    obj.marker.parent = obj
                end
            end
        else
            for _, ident in pairs(M.scene.hidden) do
                local obj = Scene.Find(ident)
                if obj ~= nil and obj.marker then
                    obj.marker:destroy()
                    obj.marker = nil
                end
            end
        end
    end

    local function back()
        close_markers()
        focus:destroy()
        -- Sky.Stop()
        complete = true
        M.finder_target = nil
        M.Main()
    end
    local function exit()
        close_markers()
        focus:destroy()
        -- Sky.Stop()
        complete = true
        Mini.SetControlsHidden(false)
        Camera.ResetFocus()
        M.finder_target = nil
        M.busy = false
    end

    ---@param o string
    local function delete(o)
        close_markers()
        World.Remove(o)
        refresh_markers()
    end

    ---@param o string
    local function edit(o)
        close_markers()
        focus:destroy()
        complete = true
        local obj = Scene.Find(o)
        local type = obj.type
        local state = {
            position = obj:position(),
            rotation = obj:rotation(),
            scaling = obj:scaling(),
        }
        if obj.text ~= nil then
            state["text"] = obj.text
        end
        World.Remove(o)
        M.Add(type, state, {}, M.FinderOld)
    end

    ---@param o string
    local function duplicate(o)
        close_markers()
        focus:destroy()
        complete = true
        local obj = Scene.Find(o)
        local state = {
            position = obj:position(),
            rotation = obj:rotation(),
            scaling = obj:scaling(),
        }
        if obj.text ~= nil then
            state["text"] = obj.text
        end
        M.Add(obj.type, state, {}, M.FinderOld)
    end

    local function hide(o)
        close_markers()
        World.Hide(o)
        screen = 1
    end

    local function unhide(o)
        -- World.Hide hides the object when the world reloads,
        -- but objects are not unhidden on world load so we do it here
        local obj = Scene.Find(o)
        if obj ~= nil then
            obj:setHidden(false)
        end
        close_markers()
        World.Unhide(o)
        screen = 1
    end

    -- Mini.SetControlsHidden(false)
    -- Sky.left_start = left
    -- Sky.right_start = right
    -- Sky.top_start = up
    -- Sky.act = down
    -- Sky.Start()

    while not complete do
        focus:setPosition(M.focus)
        finder_speed = zoom / 2
        Camera.FocusAtShape(focus, Rectangle.New(zoom, zoom, zoom, zoom))
        if not db.opts.smooth_camera then
            Camera.JumpToFocus()
        end

        refresh_markers()

        local buttons
        local opts = { hold = false, radius = 30 }
        if M.finder_target ~= nil then
            Log("finder_target found", "finder")
            M.finder_last_target = M.finder_target
            local target = Scene.Find(M.finder_target)
            if target.mason then
                buttons = {
                    { target.type, { 0.02, 0.1 } },
                    { target:position():x(), { 0.02, 0.2 } },
                    { target:position():y(), { 0.02, 0.3 } },
                    { target:position():z(), { 0.02, 0.4 } },
                    { target:rotation(), { 0.02, 0.5 } },
                    { target:scaling(), { 0.02, 0.6 } },
                    { "Delete", { 0.80, 0.80 }, delete, M.finder_target },
                    { "Edit", { 0.80, 0.60 }, edit, M.finder_target },
                    { "Duplicate", { 0.80, 0.40 }, duplicate, M.finder_target },
                    {
                        "Back",
                        { 0.02, 0.77 },
                        function()
                            M.finder_target = nil
                        end,
                    },
                    { "X", { 0.02, 0.90 }, exit },
                }
            else
                buttons = {
                    { M.finder_target, { 0.02, 0.1 } },
                    { target:position():x(), { 0.02, 0.2 } },
                    { target:position():y(), { 0.02, 0.3 } },
                    { target:position():z(), { 0.02, 0.4 } },
                    { target:rotation(), { 0.02, 0.5 } },
                    { target:scaling(), { 0.02, 0.6 } },
                    { "Hide", { 0.80, 0.80 }, hide, M.finder_target },
                    {
                        "Back",
                        { 0.02, 0.77 },
                        function()
                            M.finder_target = nil
                        end,
                    },
                    { "X", { 0.02, 0.90 }, exit },
                }
                if target.mason_hidden then
                    buttons = {
                        { M.finder_target, { 0.02, 0.1 } },
                        { target:position():x(), { 0.02, 0.2 } },
                        { target:position():y(), { 0.02, 0.3 } },
                        { target:position():z(), { 0.02, 0.4 } },
                        { target:rotation(), { 0.02, 0.5 } },
                        { target:scaling(), { 0.02, 0.6 } },
                        { "Unhide", { 0.80, 0.80 }, unhide, M.finder_target },
                        {
                            "Back",
                            { 0.02, 0.77 },
                            function()
                                M.finder_target = nil
                            end,
                        },
                        { "X", { 0.02, 0.90 }, exit },
                    }
                end
            end
            M.finder_target = nil
        elseif screen == 2 then -- more options screen
            buttons = {
                {
                    "Show Mason: " .. tostring(M.finder_show_mason),
                    { 0.02, 0.08 },
                    function()
                        M.finder_show_mason = not M.finder_show_mason
                        screen = 1
                    end,
                },
                {
                    "Show Swordigo: " .. tostring(M.finder_show_swordigo),
                    { 0.02, 0.21 },
                    function()
                        M.finder_show_swordigo = not M.finder_show_swordigo
                        screen = 1
                    end,
                },
                {
                    "Show Hidden: " .. tostring(M.finder_show_hidden),
                    { 0.02, 0.34 },
                    function()
                        M.finder_show_hidden = not M.finder_show_hidden
                        screen = 1
                    end,
                },
                {
                    "Teleport",
                    { 0.85, 0.08 },
                    function()
                        Scene.Find("hero"):setPosition(M.focus)
                        screen = 1
                    end,
                },
                {
                    "Clean Mode",
                    { 0.02, 0.5 },
                    function()
                        M.finder_clean_mode = true
                        screen = 3
                    end,
                },
                {
                    "Back",
                    { 0.02, 0.77 },
                    function()
                        screen = 1
                    end,
                },
                { "X", { 0.02, 0.90 }, exit },
            }
        elseif screen == 3 then -- clean mode
            buttons = {
                { "", { 0.95, 0.25 }, up },
                { "", { 0.95, 0.75 }, down },
                { "", { 0.05, 0.25 }, left },
                { "", { 0.05, 0.75 }, right },
                { "", { 0.25, 0.85 }, forward },
                { "", { 0.75, 0.85 }, backward },
                { "", { 0.25, 0.50 }, zoom_out },
                { "", { 0.75, 0.50 }, zoom_in },
                {
                    "",
                    { 0.50, 0.20 },
                    function()
                        M.finder_clean_mode = false
                        screen = 1
                    end,
                },
            }
            opts = { hold = false, radius = 80 }
        else
            buttons = {
                { C.up_arrow, { 0.80, 0.90 }, up },
                { C.down_arrow, { 0.95, 0.90 }, down },
                { C.left_arrow, { 0.80, 0.70 }, left },
                { C.right_arrow, { 0.95, 0.70 }, right },
                { C.forward_arrow, { 0.95, 0.50 }, forward },
                { C.backward_arrow, { 0.95, 0.30 }, backward },
                { "+", { 0.80, 0.30 }, zoom_in },
                { "-", { 0.80, 0.50 }, zoom_out },
                {
                    "More",
                    { 0.85, 0.15 },
                    function()
                        screen = 2
                    end,
                },
                { "Back", { 0.02, 0.77 }, back },
                { "X", { 0.02, 0.90 }, exit },
            }
        end

        ---@class SceneObject
        local menu = Button.Menu(buttons, M.focus:z(), opts)
        while M.finder_target == nil and not menu.complete do
            Program.Wait(0.05)
            if M.finder_target == nil then
                Log(">>nil", "finder")
            else
                Log(">>" .. tostring(M.finder_target), "finder")
            end
        end
        Log("finder_target:" .. tostring(M.finder_target))
        if M.finder_last_target ~= nil then
            Scene.Find(M.finder_last_target):setHidden(false)
        end
        M.finder_last_target = nil
        menu.close = true
        Program.Wait(0.05)
    end
end
