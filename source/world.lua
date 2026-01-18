---@diagnostic disable: deprecated
---World: functions for loading and editing mason worlds
World = {}

---load a world table from disk for the given world name
---@param name string
function World.Load(name)
    local filename = "/ExternalFiles/mason/" .. name .. ".mw"
    if name == "" then
        return
    end
    Util.EnsureFileExists(filename, "return {}")
    WORLD_FUNC = nil
    -- local world_func = loadstring(file:read("*all"))
    Async(function()
        local file = io.open(filename)
        if file ~= nil then
            WORLD_FUNC = loadstring(file:read("*all"))
        end
    end)
    Program.Wait(0.02)
    local world
    if WORLD_FUNC ~= nil then
        world = WORLD_FUNC()
    elseif M.Debug then
        Game.ShowNotification("could not load world: " .. name)
        Program.Wait(1)
    end
    Debug.Log("world", "test", "1")
    M.world = world or {}
    M.scene = M.world[M.scene_name] or {}
    M.scene.hidden = M.scene.hidden or {}
    if M.scene.resume_pos == nil then
        Debug.Log("world", "resume", "resume pos not found")
    else
        Debug.Log("world", "resume", "resume pos found")
    end
    M.hidden_objs = M.scene.hidden or {}
end

---remove all mason objects
function World.Unload()
    for _, obj in pairs(M.objs) do
        obj.mason_destroy = true
        obj:destroy()
    end
    M.world_name = "none"
    -- Opts.Set("world_name", "")
    db.world_name = ""
end

---menu to select a world or make a new one
function World.Select()
    local complete = false
    local page = 1
    local action = "load"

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

    local function cycle_action()
        -- action = action == "load" and "delete" or "load"
        action = "load"
    end

    local function select_world(name)
        if action == "load" then
            M.world_name = name
            -- Opts.Set("world_name", name)
            db.world_name = name
            World.Load(M.world_name)
            M.Load(M.world)
            complete = true
            Mini.SetControlsHidden(false)
            Camera.ResetFocus()
            M.busy = false
        elseif action == "delete" then
            World.Delete(name)
        end
    end

    local function new()
        complete = true
        local name = Keys("Enter a name for your new world")
        if name == "" then
            exit()
        end
        while name == "none" do
            Game.ShowNotification('sorry, you can\'t use "none" as a world name')
            name = Keys("Enter a name for your new world")
        end
        World.New(name)
        Mini.SetControlsHidden(false)
        Camera.ResetFocus()
        M.busy = false
    end

    while not complete do
        local saved_worlds = World.List()
        local grid = { rows = 5, columns = 2 }
        local max_page = Math.Ceil(#saved_worlds / (grid.rows * grid.columns))
        local buttons = {
            {
                C.left_arrow,
                { 0.80, 0.90 },
                function()
                    page = page - 1
                    if page < 1 then
                        page = 1
                    end
                end,
            },
            {
                C.right_arrow,
                { 0.90, 0.90 },
                function()
                    page = page + 1
                    if page > max_page then
                        page = max_page
                    end
                end,
            },
            { "New", { 0.02, 0.60 }, new },
            { "Back", { 0.02, 0.77 }, back },
            { "X", { 0.02, 0.90 }, exit },
            { "Action: " .. action, { 0.05, 0.10 }, cycle_action },
            { "Loaded: " .. M.world_name, { 0.15, 0.90 } },
            { "Page " .. page, { 0.65, 0.90 } },
        }
        if action == "delete" then
            buttons[#buttons + 1] = { "Your world file\nmay be lost", { 0.05, 0.20 } }
        end
        local p = Util.Paginate(
            saved_worlds,
            select_world,
            grid,
            { width = 0.6, height = 0.8 },
            { x = 0.4, y = 0.1 },
            page
        )
        buttons = Util.JoinTable(buttons, p)
        Button.Menu(buttons, M.focus:z() + 500)
        Program.Wait(0.03)
    end
end

function World.Options()
    local complete = false

    local function reload_world()
        World.Load(M.world_name)
        M.Load(M.world)
    end

    local function reload_scene(scene_name)
        db.state.resume_pos = true
        local pos = Scene.Find("hero"):position()
        M.scene.resume_pos = { pos:x(), pos:y(), pos:z() }
        M.world[M.scene_name] = M.scene
        World.Save()
        Game.EnterPortal(scene_name, "spawn_default")
    end

    local function exit()
        complete = true
        Mini.SetControlsHidden(false)
        Camera.ResetFocus()
        M.busy = false
    end

    local function back()
        complete = true
        M.Main()
    end

    -- local function copy_fr()
    --     local copy_str = ""
    --     for k, obj in pairs(M.scene) do
    --         if type(k) == "number" then
    --             local pos = obj.position
    --             local obj_str = "$obj["
    --                 .. obj.type .. ";" .. k .. ";"
    --                 .. pos[1] .. ";" .. pos[2] .. ";" .. pos[3]
    --                 .. ";" .. obj.angle .. "d;" .. obj.scaling .. "]\\n"
    --             copy_str = copy_str .. obj_str
    --         end
    --     end
    --     if #M.objs == 0 then
    --         -- print("\127LNI:Copy(\"FileRift Objects\", \"But nobody came.\");")
    --         LNI.CopyToClipboard("FileRift Objects", "no objects in scene")
    --     else
    --         -- print("\127LNI:Copy(\"FileRift Objects\", \"" .. copy_str .. "\");")
    --         LNI.CopyToClipboard("FileRift Objects", copy_str)
    --     end
    -- end

    -- local function copy_mason()
    --     local copy_str = ""
    --     for k, obj in pairs(M.scene) do
    --         if type(k) == "number" then
    --             local pos = obj.position
    --             local o = 0
    --             if obj.collision then o = o + 1 end
    --             if obj.physics then o = o + 2 end
    --             if obj.always_active then o = o + 4 end
    --             local obj_str = obj.type
    --                 .. " x" .. pos[1] .. " y" .. pos[2] .. " d" .. pos[3]
    --                 .. " r" .. obj.angle .. " s" .. obj.scaling .. " o" .. o .. " \\n"
    --             copy_str = copy_str .. obj_str
    --         end
    --     end
    --     if #M.objs == 0 then
    --         -- print("\127LNI:Copy(\"Mason Objects\", \"But nobody came.\");")
    --         LNI.CopyToClipboard("FileRift Objects", "no objects in scene")
    --     else
    --         -- print("\127LNI:Copy(\"Mason Objects\", \"" .. copy_str .. "\");")
    --         LNI.CopyToClipboard("FileRift Objects", copy_str)
    --     end
    -- end

    local edited_scenes = 0
    for _, world in pairs(M.world) do
        if #world > 0 then
            edited_scenes = edited_scenes + 1
        end
    end

    local buttons = {
        { "Mason World: " .. M.world_name, { 0.05, 0.10 } },
        -- { "Copy FR Templates",                { .05, .35 }, copy_fr },
        -- { "Copy Mason Parser",                { .05, .45 }, copy_mason },
        { "Reload World", { 0.05, 0.25 }, reload_world },
        { "Objects: " .. #M.objs, { 0.25, 0.90 } },

        { "Swordigo Scene: " .. M.scene_name, { 0.55, 0.10 } },
        { "Reload Scene", { 0.55, 0.25 }, reload_scene, M.scene_name },
        { "Edited Scenes: " .. edited_scenes, { 0.55, 0.90 } },

        { "Back", { 0.02, 0.77 }, back },
        { "X", { 0.02, 0.90 }, exit },
    }
    while not complete do
        Button.Menu(buttons)
    end
end

function World.New(name)
    Util.EnsureFileExists(name .. ".mw")
    M.world_name = name
    db.world_name = name
    World.Load(M.world_name)
    M.Load(M.world)
end

function World.List()
    local list = {}
    for world_file in fs.dir("/ExternalFiles/mason") do
        if world_file:match("%.mw") then
            list[#list + 1] = world_file:sub(1, -4)
        end
    end
    return list
end

---delete a world from the world list
---@param name string
function World.Delete(name)
    local saved_worlds = World.List()
    local world_num = table.find(saved_worlds, name)
    if world_num == nil then
        return
    end
    table.remove(saved_worlds, world_num)
    os.remove("/ExternalFiles/mason/" .. name .. ".mw")
    if M.world_name == name then
        World.Unload()
    end
end

function World.Save()
    if not World.Test(M.world) then
        return
    end
    local filename = "/ExternalFiles/mason/" .. M.world_name .. ".mw"
    local file = io.open(filename, "w")
    if file ~= nil then
        file:write("return " .. Util.TableToString(M.world))
        file:close()
    elseif M.Debug then
        Game.ShowNotification("could not save world: " .. M.world_name)
    end
end

---test if the given world has any errors
---@param world table
---@return boolean passed
function World.Test(world)
    for name, scene in pairs(world) do
        if not table.find(L.scenes, name) then
            if M.Debug then
                Game.ShowNotification("world state invalid code: " .. name)
                Program.Wait(1)
            end
            return false
        end
        if #scene > 999 then
            if M.Debug then
                Game.ShowNotification("too many objects in world state")
                Program.Wait(1)
            end
            return false
        end
        for i, object in pairs(scene) do
            if type(i) == "number" then
                for k, v in pairs({
                    type = "string",
                    position = "table",
                    scaling = "number",
                    axis = "table",
                    angle = "number",
                    collision = "boolean",
                    physics = "boolean",
                    always_active = "boolean",
                }) do
                    if object[k] == nil then
                        if M.Debug then
                            Game.ShowNotification(v .. " missing from world state")
                            Program.Wait(1)
                        end
                        return false
                    end
                    if type(object[k]) ~= v then
                        if M.Debug then
                            Game.ShowNotification("wrong type in world state: " .. type(object[k]))
                            Program.Wait(1)
                        end
                        return false
                    end
                end
            end
        end
    end
    return true
end

---add an object table to the world state
---@param obj table
function World.Add(obj)
    M.scene[M.count + 1] = obj
    M.world[M.scene_name] = M.scene
    World.Save()
    M.Load(M.world)
end

---remove an object from the world state given the identifier
---@param i string
function World.Remove(i)
    local n = tonumber(i)
    if n == nil then
        return
    end
    table.remove(M.scene, n)
    M.world[M.scene_name] = M.scene
    World.Save()
    M.Load(M.world)
end

---hide a swordigo object
---@param o string
function World.Hide(o)
    M.scene.hidden[#M.scene.hidden + 1] = o
    M.world[M.scene_name] = M.scene
    World.Save()
    M.Load(M.world)
end

---unhide a swordigo object
---@param o string
function World.Unhide(o)
    for i, v in pairs(M.scene.hidden) do
        if v == o then
            table.remove(M.scene.hidden, i)
            break
        end
    end
    M.world[M.scene_name] = M.scene
    World.Save()
    M.Load(M.world)
    print()
end
