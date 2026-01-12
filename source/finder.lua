---open the freecam explorer to look around the scene and delete, duplicate and edit objects
function M.Finder()
    local hero = Scene.Find("hero")
    M.focus = hero:position() + Vector3.New(0, 40)

    local focus = Scene.CreateObject("mason_focus", "mason_focus")

    local complete = false
    local screen = 1
    local finder_depth = 150
    local zoom = 250 -- not sure what the Swordigo default zoom is
    local finder_speed = 80

    Async(function()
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
            if time > 2 then time = 0 end
        end
    end)

    M.finder_show_markers = true

    local function up() M.focus = M.focus + Vector3.New(0, finder_speed) end
    local function down() M.focus = M.focus + Vector3.New(0, -finder_speed) end
    local function left() M.focus = M.focus + Vector3.New(-finder_speed, 0) end
    local function right() M.focus = M.focus + Vector3.New(finder_speed, 0) end

    local function forward() M.focus = M.focus + Vector3.New(0, 0, finder_depth) end
    local function backward() M.focus = M.focus + Vector3.New(0, 0, -finder_depth) end

    local function zoom_in()
        zoom = zoom - 40
        if zoom < 50 then zoom = 50 end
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
                if (obj ~= nil
                        and (not obj.mason_hidden)
                        and (not obj.marker)
                    ) then
                    obj.marker = Scene.CreateObject("finder_marker_swordigo", "finder_marker_" .. ident)
                    obj.marker:setPosition(obj:position() + Vector3.New(0, 20, 70))
                    obj.marker.parent = obj
                end
                if (obj ~= nil
                        and obj.mason_hidden
                        and obj.marker
                    ) then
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
        complete = true
        M.finder_target = nil
        M.Main()
    end
    local function exit()
        close_markers()
        focus:destroy()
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
        World.Remove(o)
        M.Add(type,
            state,
            {},
            M.Finder
        )
    end

    ---@param o string
    local function duplicate(o)
        close_markers()
        focus:destroy()
        complete = true
        local obj = Scene.Find(o)
        M.Add(obj.type,
            { position = obj:position(), rotation = obj:rotation(), scaling = obj:scaling() },
            {},
            M.Finder
        )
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

    while not complete do
        focus:setPosition(M.focus)
        finder_speed = zoom / 2
        Camera.FocusAtShape(focus, Rectangle.New(zoom, zoom, zoom, zoom))
        if not db.opts.smooth_camera then Camera.JumpToFocus() end
        -- if not Opts.smooth_camera then Camera.JumpToFocus() end

        refresh_markers()

        local buttons
        local opts = { hold = false, radius = 25 }
        if M.finder_target ~= nil then
            M.finder_last_target = M.finder_target
            local target = Scene.Find(M.finder_target)
            if target.mason then
                buttons = {
                    { target.type,           { .02, .1 } },
                    { target:position():x(), { .02, .2 } },
                    { target:position():y(), { .02, .3 } },
                    { target:position():z(), { .02, .4 } },
                    { target:rotation(),     { .02, .5 } },
                    { target:scaling(),      { .02, .6 } },
                    { "Delete",              { .80, .80 }, delete,    M.finder_target },
                    { "Edit",                { .80, .60 }, edit,      M.finder_target },
                    { "Duplicate",           { .80, .40 }, duplicate, M.finder_target },
                    { "Back", { .02, .77 }, function()
                        M.finder_target = nil
                    end },
                    { "X", { .02, .90 }, exit },
                }
            else
                buttons = {
                    { M.finder_target,       { .02, .1 } },
                    { target:position():x(), { .02, .2 } },
                    { target:position():y(), { .02, .3 } },
                    { target:position():z(), { .02, .4 } },
                    { target:rotation(),     { .02, .5 } },
                    { target:scaling(),      { .02, .6 } },
                    { "Hide",                { .80, .80 }, hide, M.finder_target },
                    { "Back", { .02, .77 }, function()
                        M.finder_target = nil
                    end },
                    { "X", { .02, .90 }, exit },
                }
                if target.mason_hidden then
                    buttons = {
                        { M.finder_target,       { .02, .1 } },
                        { target:position():x(), { .02, .2 } },
                        { target:position():y(), { .02, .3 } },
                        { target:position():z(), { .02, .4 } },
                        { target:rotation(),     { .02, .5 } },
                        { target:scaling(),      { .02, .6 } },
                        { "Unhide",              { .80, .80 }, unhide, M.finder_target },
                        { "Back", { .02, .77 }, function()
                            M.finder_target = nil
                        end },
                        { "X", { .02, .90 }, exit },
                    }
                end
            end
            M.finder_target = nil
        elseif screen == 2 then -- more options screen
            buttons = {
                { "Show Mason: " .. tostring(M.finder_show_mason), { .02, .08 }, function()
                    M.finder_show_mason = not M.finder_show_mason
                    screen = 1
                end },
                { "Show Swordigo: " .. tostring(M.finder_show_swordigo), { .02, .21 }, function()
                    M.finder_show_swordigo = not M.finder_show_swordigo
                    screen = 1
                end },
                { "Show Hidden: " .. tostring(M.finder_show_hidden), { .02, .34 }, function()
                    M.finder_show_hidden = not M.finder_show_hidden
                    screen = 1
                end },
                { "Teleport", { .85, .08 }, function()
                    Scene.Find("hero"):setPosition(M.focus)
                    screen = 1
                end },
                { "Clean Mode", { .02, .5 }, function()
                    M.finder_clean_mode = true
                    screen = 3
                end },
                { "Back", { .02, .77 }, function()
                    screen = 1
                end },
                { "X", { .02, .90 }, exit },
            }
        elseif screen == 3 then -- clean mode
            buttons = {
                { "", { .95, .25 }, up },
                { "", { .95, .75 }, down },
                { "", { .05, .25 }, left },
                { "", { .05, .75 }, right },
                { "", { .25, .85 }, forward },
                { "", { .75, .85 }, backward },
                { "", { .25, .50 }, zoom_out },
                { "", { .75, .50 }, zoom_in },
                { "", { .50, .20 }, function()
                    M.finder_clean_mode = false
                    screen = 1
                end }
            }
            opts = { hold = false, radius = 80 }
        else
            buttons = {
                { C.up_arrow,       { .80, .90 }, up },
                { C.down_arrow,     { .95, .90 }, down },
                { C.left_arrow,     { .80, .70 }, left },
                { C.right_arrow,    { .95, .70 }, right },
                { C.forward_arrow,  { .95, .50 }, forward },
                { C.backward_arrow, { .95, .30 }, backward },
                { "+",              { .80, .30 }, zoom_in },
                { "-",              { .80, .50 }, zoom_out },
                { "More", { .85, .15 }, function()
                    screen = 2
                end },
                { "Back", { .02, .77 }, back },
                { "X",    { .02, .90 }, exit },
            }
        end

        ---@class SceneObject
        local menu = Button.Menu(buttons, M.focus:z(), opts)
        while M.finder_target == nil and not menu.complete do
            Program.Wait(0.05)
        end
        if M.finder_last_target ~= nil then
            Scene.Find(M.finder_last_target):setHidden(false)
        end
        M.finder_last_target = nil
        menu.close = true
        Program.Wait(0.05)
    end
end
