function M.Teleport()
    local complete = false
    local center = M.focus + Vector3.New(-600, -180)
    local page = 1
    local rotation = 0
    local regions = {
        { "Cairnwood Village",     "tpgm_1",  "statue_knight",             2,  55, 1 },
        { "Great Plains",          "tpgm_2",  "bush",                      -1, 29, .7 },
        { "Forgotten Keep",        "tpgm_3",  "item_key_yellow",           0,  40, 1 },
        { "Evernight Forest",      "tpgm_4",  "tombstone_small",           2,  28, .7 },
        { "Outskirt of Florennum", "tpgm_5",  "golden_knight",             -1, 65, 1 },
        { "Florennum",             "tpgm_6",  "torch",                     0,  50, 1.1 },
        { "Wastelands",            "tpgm_7",  "statue_shieldknight",       -2, 25, 1 },
        { "Great Caves",           "tpgm_8",  "chest_right",               0,  42, .7 },
        { "Fiery Depths",          "tpgm_9",  "dragonkin_statue_scripted", 2,  30, 1 },
        { "Snowy Slopes",          "tpgm_10", "goldboulder",               0,  37, .8 },
        { "Frozen Temple",         "tpgm_11", "dropping_groundpiece",      -2, 65, .8 },
        { "World's End Keep",      "tpgm_12", "grabbable",                 0,  40, .5 },
    }
    local region = 1
    for i, set in pairs(regions) do
        if table.find(L.tele_list[set[1]], M.scene_name) then
            region = i
            rotation = (i - 1) * 30
        end
    end
    for i, set in pairs(regions) do
        local groundmesh = Scene.CreateObject(set[2], set[2])
        local decoration = Scene.CreateObject(set[3], "tele_" .. set[3])
        local angle_offset = set[4]
        local radius_offset = set[5]
        local scaling = set[6]
        local angle = (-i + 2) * 30 + rotation
        local offset = Vector3.FromAngle(angle) * 380
        local decoration_offset = Vector3.FromAngle(angle + angle_offset) * (380 + radius_offset)

        groundmesh:setAlwaysActive(true)
        groundmesh:setPosition(center + offset + Vector3.New(0, 0, 150))
        groundmesh:setRotation(angle - 90)
        groundmesh:setScaling(.6)
        CollisionShape.DisableAll(groundmesh)

        decoration:setAlwaysActive(true)
        decoration:setPosition(center + decoration_offset + Vector3.New(0, 0, 150))
        decoration:setRotation(angle - 90)
        decoration:setScaling(scaling)
        CollisionShape.DisableAll(decoration)
        Async(function() PhysicsObject.SetEnabled(decoration, false) end)
    end

    local function clean()
        for _, set in pairs(regions) do
            local groundmesh = Scene.Find(set[2])
            if groundmesh ~= nil then
                groundmesh:destroy()
            end
            local decoration = Scene.Find("tele_" .. set[3])
            if decoration ~= nil then
                decoration:destroy()
            end
        end
    end

    local function teleport(scene_name)
        db.state.resume_pos = true
        local pos = Scene.Find("hero"):position()
        M.scene.resume_pos = { pos:x(), pos:y(), pos:z() }
        M.world[M.scene_name] = M.scene
        World.Save()
        Game.EnterPortal(scene_name, "spawn_default")
    end

    local function back()
        complete = true
        clean()
        M.Main()
    end

    local function exit()
        complete = true
        clean()
        Mini.SetControlsHidden(false)
        Camera.ResetFocus()
        M.busy = false
    end

    local function rotate()
        for i, set in pairs(regions) do
            local angle = (rotation - ((i - 2) * 30))
            local groundmesh = Scene.Find(set[2])
            local decoration = Scene.Find("tele_" .. set[3])
            local angle_offset = set[4]
            local radius_offset = set[5]
            local offset = Vector3.FromAngle(angle) * 380
            local decoration_offset = Vector3.FromAngle(angle + angle_offset) * (380 + radius_offset)
            TransformController.TranslateTo(groundmesh, center + offset + Vector3.New(0, 0, 150), 0.5)
            TransformController.RotateTo(groundmesh, angle - 90, 0.5)
            TransformController.TranslateTo(decoration, center + decoration_offset + Vector3.New(0, 0, 150), 0.5)
            TransformController.RotateTo(decoration, angle - 90, 0.5)
        end
    end

    while not complete do
        local set = regions[region]
        local buttons = {
            { set[1], { .20, .20 } },
            { C.left_arrow, { .15, .90 }, function()
                region = ((region - 2) % 12) + 1
                rotation = rotation - 30
                page = 1
            end },
            { C.right_arrow, { .35, .90 }, function()
                region = (region % 12) + 1
                rotation = rotation + 30
                page = 1
            end },
            { C.left_arrow, { .70, .90 }, function()
                if page > 1 then
                    page = page - 1
                end
            end },
            { C.right_arrow, { .95, .90 }, function()
                if (page) * 5 < #L.tele_list[regions[region][1]] then
                    page = page + 1
                end
                -- if (tele_page + 1) * 5 < #tele_list[tele_regions[tele_zone][1]] then
                --     tele_page = tele_page + 1
                -- end
            end },
            { "Back", { .02, .77 }, back },
            { "X",    { .02, .90 }, exit },

            -- { right_arrow,                { .30, .80 }, next_zone },
            -- { left_arrow,                 { .20, .80 }, prev_zone },
            -- { tele_regions[tele_zone][1], { .20, .20 } },
            -- { right_arrow,                { .95, .85 }, next_page },
            -- { left_arrow,                 { .95, .65 }, prev_page },
        }

        local pages = Util.Paginate(
            L.tele_list[set[1]], teleport,
            { rows = 5, columns = 1 },
            { width = .1, height = .8 },
            { x = .65, y = .07 },
            page
        )

        buttons = Util.JoinTable(buttons, pages)
        Button.Menu(buttons)
        rotate()
    end
end
