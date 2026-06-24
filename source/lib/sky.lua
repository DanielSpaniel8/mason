Sky = {}

Sky.block_left = false
Sky.block_right = false
Sky.block_top = false
Sky.left_count = 0
Sky.right_count = 0
Sky.top_count = 0

Sky.interval = 0.05
Sky.center = Vector3.New(-500, 500)
Sky.hero_platform_pos = Sky.center + Vector3.New(0, 234)
Sky.halt = false

Sky.hero_pos = Vector3.New(0)
Sky.hero_facing = 1

function Sky.Thread(func)
    local thread_obj = Scene.CreateObject("thread_obj", "")
    thread_obj:setAlwaysActive(true)
    thread_obj.func = func
    return thread_obj
end

local sky_left
local sky_right
local sky_top
local sky_act

function Sky.Start()
    local hero = Scene.Find("hero")
    Sky.hero_pos = hero:position()
    Sky.hero_facing = Entity.GetFacingDirection(hero)
    local platform = Scene.CreateObject("sky_platform", "sky_platform")
    platform:setPosition(Sky.center)
    hero:setPosition(Sky.hero_platform_pos)
    -- sky_left = Scene.CreateObject("sky_left", "sky_left")
    -- sky_left:setPosition(Sky.center + Vector3.New(-9.0))
    -- sky_right = Scene.CreateObject("sky_right", "sky_right")
    -- sky_right:setPosition(Sky.center + Vector3.New(39.1))
    sky_top = Scene.CreateObject("sky_top", "sky_top")
    sky_top:setPosition(Sky.center + Vector3.New(0, 290.14))
    sky_act = Scene.CreateObject("sky_act", "sky_act")
    sky_act:setPosition(Sky.center + Vector3.New(0, 200))
    -- the magic numbers
    -- left  -9.0
    -- right 39.1
    -- top   0, 290.18
    -- hero offset -500 734
    Sky.Thread(function()
        while not Sky.halt do
            Program.Wait(0.01)
            hero:setPosition(Sky.hero_platform_pos)
            if hero:velocity():x() < -1 then
                if not Sky.block_left then
                    Game.ShowNotification("left triggered")
                    Sky.Thread(Sky.left_start)
                end
                Sky.Thread(function()
                    Sky.block_left = true
                    Sky.left_count = Sky.left_count + 1
                    local count = Sky.left_count
                    Program.Wait(Sky.interval)
                    if Sky.left_count == count then
                        Sky.block_left = false
                        Sky.left_count = 0
                        Sky.left_end()
                    end
                end)
            end
            if hero:velocity():x() > 1 then
                if not Sky.block_right then
                    Sky.Thread(Sky.right_start)
                end
                Sky.Thread(function()
                    Sky.block_right = true
                    Sky.right_count = Sky.right_count + 1
                    local count = Sky.right_count
                    Program.Wait(Sky.interval)
                    if Sky.right_count == count then
                        Sky.block_right = false
                        Sky.right_count = 0
                        Sky.right_end()
                    end
                end)
            end
        end
    end)
    Sky.halt = false
end

function Sky.Stop()
    local hero = Scene.Find("hero")
    sky_left:destroy()
    sky_right:destroy()
    sky_top:destroy()
    sky_act:destroy()
    hero:setPosition(Sky.hero_pos)
    Entity.SetFacingDirection(hero, Sky.hero_facing)
    Sky.halt = true
end
