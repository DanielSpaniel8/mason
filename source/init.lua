Log("start of init", "init", "init.lua")
local hero = Scene.Find("hero")

do
    local b0 = 0x40
    local b1 = 0x09
    local b2 = 0x21
    local b3 = 0xfb
    local b4 = 0x54
    local b5 = 0x44
    local b6 = 0x2d
    local b7 = 0x18
    -- High 32 bits (contains sign, exponent, and upper 20 bits of mantissa)
    local hi = b0 * 0x1000000 + b1 * 0x10000 + b2 * 0x100 + b3
    -- Low 32 bits (remaining 32 bits of mantissa)
    local lo = b4 * 0x1000000 + b5 * 0x10000 + b6 * 0x100 + b7

    local sign = math.floor(hi / 0x80000000)
    local exponent = math.floor(hi / 0x100000) % 0x800
    local mant_hi = hi % 0x100000 -- upper 20 bits of mantissa
    local mant_lo = lo -- lower 32 bits of mantissa

    if exponent == 0x7FF then
        if mant_hi ~= 0 or mant_lo ~= 0 then
            return 0 / 0
        else
            return sign == 0 and math.huge or -math.huge
        end
    end

    -- Combine mantissa halves: mant_hi * 2^32 + mant_lo
    -- Done via ldexp to avoid precision loss
    ---@diagnostic disable-next-line: deprecated
    local mantissa = math.ldexp(mant_hi, 32) + mant_lo

    local value
    if exponent == 0 then
        -- Subnormal
        ---@diagnostic disable-next-line: deprecated
        value = math.ldexp(mantissa, -1074)
    else
        -- Normal: implicit leading 1 bit (2^52 = 0x10000000000000)
        ---@diagnostic disable-next-line: deprecated
        value = math.ldexp(mantissa + math.ldexp(1, 52), exponent - 1075)
    end

    Game.ShowNotification(sign == 0 and value or -value)
end

fs.mkdir("/ExternalFiles/mason")
Log("made mason dir")

Opts.Init()
Log("initialized options")
db("world_name", "")
db("state")
db("pins")
Pin.Setup()
db.state("resume_pos", false)
db.state("inf_mana", false)
db.state("immune", false)
db.state("show_coords", false)
Log("initialized db")

if db.world_name == "" then
    local saved_worlds = World.List()
    if #saved_worlds ~= 0 then
        M.world_name = saved_worlds[1]
        World.Load(M.world_name)
        M.Load(M.world)
    else
        M.world_name = "none"
        return
    end
else
    M.world_name = db.world_name
    World.Load(M.world_name)
    M.Load(M.world)
end
Log("world load done")

if db.state.resume_pos then
    if M.scene.resume_pos ~= nil then
        db.state.resume_pos = false
        local pos = M.scene.resume_pos
        hero:setPosition(Vector3.New(pos[1], pos[2], pos[3]))
        Camera.FocusAtShape(hero)
        Camera.JumpToFocus()
        Camera.ResetFocus()
    end
end
Log("resome pos tested")

Async(function()
    if db.state.inf_mana then
        while db.state.inf_mana do
            Program.Wait(0.01)
            Health.SetCurrentMana(hero, Health.MaxMana(hero))
        end
    end
end)
Async(function()
    if db.state.immune then
        while db.state.immune do
            Program.Wait(1)
            Health.SetImmunityTime(hero, 2)
        end
    end
end)
Async(function()
    if db.state.show_coords then
        local disp = Scene.CreateObject("overlaytext", "coords_disp")
        while db.state.show_coords do
            Program.Wait(0.1)
            disp:setPosition(hero:position() + Vector3.New(0, 60))
            OverlayText.SetText(disp, "")
            Program.Wait(0.005)
            OverlayText.SetText(
                disp,
                Math.Floor(hero:position():x(), 0.01) .. "\n" .. Math.Floor(hero:position():y(), 0.01)
            )
        end
        disp:destroy()
    end
end)
Log("async cheats done")

-- only unlock selma when players have visited the grave
if Character.HasFlag("mason_unlock_selma") then
    local entities_list = L.types.entities
    for _, v in pairs(entities_list) do
        if v.name == "Plains and Forest" then
            v.items[#v.items + 1] = { "selma", "Selma" }
        end
    end
end
Log("selma test done")

-- this check prevents Game._SetCinematicMode being set to the patched Game.SetCinematicMode
if Game._SetCinematicMode == nil then
    Game._SetCinematicMode = Game.SetCinematicMode
    ---@diagnostic disable-next-line: duplicate-set-field
    function Game.SetCinematicMode(enabled, animate)
        M.busy = enabled
        Game._SetCinematicMode(enabled, animate)
    end
    Log("set up cine function")
end

Scene.CreateObject("escape", "escape")
Log("generated escape object")

Scene.CreateObject("worklight", "worklight")
Log("generated worklight")

Log("init complete, await hiro ontouch", "init", "init")
