function M.Import()
    local save = {}
    for code, area_name in pairs(L.old_area_codes) do
        local area = {}
        for obj_num = 1, 999 do
            local n = Util.Pad(obj_num)
            local ivn = code .. n

            if Character.HasItem(ivn .. "t") then
                local t = IV.Get(ivn .. "t")
                local x = IV.GetS(ivn .. "x")
                local y = IV.GetS(ivn .. "y")
                local z = IV.GetS(ivn .. "z")
                local r = IV.GetS(ivn .. "r")
                local s = IV.GetS(ivn .. "s")
                local o = IV.Get(ivn .. "o")

                local type_num = (t % 100)
                local type_list = (t - type_num) / 100
                local new_type = L.old_types[type_list][type_num]

                if s == 0 then s = 1 end

                -- new_obj:setPosition(Vector3.New(x, y, z))
                -- new_obj:setRotation(r)
                -- new_obj:setScaling(s)

                -- if not (o % 2 >= 1) then CollisionShape.DisableAll(new_obj) end
                -- if not (o % 4 >= 2) then Thread.New("phys_dis", disable_physics, new_obj) end
                -- if (o % 8 >= 4) then new_obj:setAlwaysActive(true) end
                local obj = {
                    type = new_type,
                    position = {
                        x,
                        y,
                        z
                    },
                    angle = r,
                    axis = { 0, 0, 0, },
                    scaling = s,
                    collision = (o % 2 >= 1),
                    physics = (o % 4 >= 2),
                    always_active = (o % 8 >= 4),
                }
                table.insert(area, obj)
            end
        end
        if #area > 0 then
            save[area_name] = area
        end
    end
    local export_num = 1
    local worlds = World.List()
    while table.find(worlds, "import" .. export_num) do
        export_num = export_num + 1
    end
    local world_name = "import" .. export_num
    local file = io.open("/ExternalFiles/mason/" .. world_name .. ".mw", "w")
    if file ~= nil then
        file:write("return " .. Util.TableToString(save))
        file:close()
        Game.ShowNotification("saved to " .. world_name)
        M.world_name = world_name
        -- Opts.Set("world_name", world_name)
        db.world_name = world_name
        World.Load(M.world_name)
        M.Load(M.world)
    elseif M.Debug then
        Game.ShowNotification("could not save world: " .. M.world_name)
    end
end
