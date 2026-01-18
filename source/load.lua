---load all objects in world
---@param world? table
---@return nil
function M.Load(world)
    if world == nil then
        if M.Debug then
            Game.ShowNotification("no world state")
            Program.Wait(1)
        end
        return
    end
    if not World.Test(world) then
        if M.Debug then
            Game.ShowNotification("world state invalid")
            Program.Wait(1)
        end
        return
    end
    for _, obj in pairs(M.objs) do
        obj.mason_destroy = true
        obj:destroy()
    end
    M.objs = {}
    local scene = world[M.scene_name]
    if scene ~= nil then
        for i, obj_def in pairs(scene) do
            if Scene.Find(i) ~= nil then
                Scene.Find(i):destroy()
                Program.Wait(0.01)
            end
            if type(i) == "number" then
                local groundmesh_translation = table.find(L.groundmesh_translations, obj_def.type)
                if groundmesh_translation ~= nil then
                    obj_def.type = groundmesh_translation
                end
                ---@class SceneObject
                local obj = Scene.CreateObject(obj_def.type, tostring(i))
                local pos = obj_def.position
                obj:setPosition(Vector3.New(pos[1], pos[2], pos[3]))
                obj:setScaling(obj_def.scaling)
                obj:setRotation(obj_def.angle)

                if obj_def.collision == false then
                    CollisionShape.DisableAll(obj)
                end
                if obj_def.physics == false then
                    Async(function()
                        PhysicsObject.SetEnabled(obj, false)
                    end)
                end
                if obj_def.always_active then
                    obj:setAlwaysActive(true)
                end

                if obj_def.texts ~= nil then
                    obj.texts = obj_def.texts
                end

                obj.mason = true
                obj.mason_original_position = Vector3.New(pos[1], pos[2], pos[3])
                obj.type = obj_def.type
                obj.collision = obj_def.collision
                obj.physics = obj_def.physics
                obj.always_active = obj_def.always_active

                M.objs[#M.objs + 1] = obj
            end
        end
        M.count = #M.objs
        for _, ident in pairs(L.all_identifiers) do
            ---@class SceneObject
            local obj = Scene.Find(ident)
            if obj ~= nil then
                if table.find(M.scene.hidden, ident) then
                    obj:setHidden(true)
                    obj.mason_hidden = true
                else
                    obj.mason_hidden = false
                end
            end
        end
        return
    end
end
