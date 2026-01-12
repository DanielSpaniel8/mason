function M.Cheats()
    local complete = false
    local screen = "main"
    local hero_display
    local sword
    local left_weapon
    local right_weapon
    local fire_trinket
    local ice_trinket
    local shadow_trinket
    local key
    local mainshard
    local shards = {}

    local hero = Scene.Find("hero")

    local weapons = {
        "brasssword",
        "ironsword",
        "needle",
        "broadsword",
        "thorn",
        "magicsword",
        "legendsword",
    }

    local weapon_placeholders = {
        "mason_brasssword",
        "mason_ironsword",
        "mason_needle",
        "mason_broadsword",
        "mason_thorn",
        "mason_magicsword",
        "mason_legendsword",
    }

    local armours = {
        "platearmor",
        "magicarmor",
    }

    ---find the item in the inventory with the hightest value
    ---@param list table
    ---@return string|nil
    local function GetBestItem(list)
        local best = nil
        for i = 1, #list do
            if Character.HasItem(list[i]) then
                best = list[i]
            end
        end
        return best
    end

    local weapon_num = table.find(weapons, GetBestItem(weapons)) or 0
    local armour = GetBestItem(armours) or "noarmor"

    local function next_weapon()
        weapon_num = weapon_num + 1
        if weapon_num > #weapons then
            weapon_num = #weapons
        end
        for _, v in pairs(weapons) do
            if Character.HasItem(v) then
                Character.RemoveItem(v)
            end
        end
        Character.AddItem(weapons[weapon_num])
    end

    local function prev_weapon()
        weapon_num = weapon_num - 1
        for _, v in pairs(weapons) do
            if Character.HasItem(v) then
                Character.RemoveItem(v)
            end
        end
        if weapon_num < 0 then
            weapon_num = 0
        end
        if weapon_num == 0 then
            return
        end
        Character.AddItem(weapons[weapon_num])
    end

    local function cycle_armour()
        if armour == "noarmor" then
            Character.RemoveItem("magicamor")
            Character.AddItem("platearmor")
        elseif armour == "platearmor" then
            armour = "magicarmor"
            Character.RemoveItem("platearmor")
            Character.AddItem("magicarmor")
        elseif armour == "magicarmor" then
            armour = "noarmor"
            Character.RemoveItem("platearmor")
            Character.RemoveItem("magicarmor")
        end
    end

    local function toggle_item(i)
        if Character.HasItem(i) then
            Character.RemoveItem(i)
        else
            Character.AddItem(i)
        end
    end

    local function add_coins(n)
        Character.SetNumCoins(Character.NumCoins() + n)
    end
    local function rm_coins(n)
        local target = Character.NumCoins() - n
        if target < 0 then
            target = 0
        end
        Character.SetNumCoins(target)
    end

    local function refresh_displays()
        weapon_num = table.find(weapons, GetBestItem(weapons)) or 0
        if left_weapon ~= nil then
            left_weapon:destroy()
        end
        if right_weapon ~= nil then
            right_weapon:destroy()
        end
        if weapon_num > 1 then
            left_weapon = Scene.CreateObject(weapon_placeholders[weapon_num - 1], "left_weapon")
            left_weapon:setPosition(EdgeTest.World(0.3, 0.6, M.focus:z() + 750))
            left_weapon:setRotation(45)
            ModelTransformController.SetRotationAngle(left_weapon, 45)
        end
        if weapon_num ~= #weapons then
            right_weapon = Scene.CreateObject(weapon_placeholders[weapon_num + 1], "right_weapon")
            right_weapon:setPosition(EdgeTest.World(0.6, 0.6, M.focus:z() + 750))
            right_weapon:setRotation(45)
            ModelTransformController.SetRotationAngle(right_weapon, 45)
        end
        armour = GetBestItem(armours) or "noarmor"
        if hero_display ~= nil then
            hero_display:destroy()
        end
        hero_display = Scene.CreateObject("hiro_" .. armour, "hero_display")
        hero_display:setPosition(EdgeTest.World(0.5, 0.5, M.focus:z() + 750))
        ModelTransformController.SetRotationAngle(hero_display, -60)
        if sword ~= nil then
            sword:destroy()
        end
        if weapon_num > 0 then
            sword = Scene.CreateObject("mason_" .. GetBestItem(weapons), "sword")
            sword:setPosition(hero:position() + Vector3.New(50))
            ObjectLinkController.LinkToBone(sword, hero_display, "BoneRightWeapon")
        end
        if fire_trinket ~= nil then
            fire_trinket:destroy()
        end
        if Character.HasItem("firetrinket") then
            fire_trinket = Scene.CreateObject("mason_item_firetrinket", "fire_trinket")
        else
            fire_trinket = Scene.CreateObject("mason_item_firetrinket_off", "fire_trinket")
        end
        fire_trinket:setPosition(EdgeTest.World(0.1, 0.2, M.focus:z() + 750))
        fire_trinket:setScaling(0.4)
        if ice_trinket ~= nil then
            ice_trinket:destroy()
        end
        if Character.HasItem("icetrinket") then
            ice_trinket = Scene.CreateObject("mason_item_icetrinket", "ice_trinket")
        else
            ice_trinket = Scene.CreateObject("mason_item_icetrinket_off", "ice_trinket")
        end
        ice_trinket:setPosition(EdgeTest.World(0.1, 0.4, M.focus:z() + 750))
        ice_trinket:setScaling(0.4)
        if shadow_trinket ~= nil then
            shadow_trinket:destroy()
        end
        if Character.HasItem("shadowtrinket") then
            shadow_trinket = Scene.CreateObject("mason_item_shadowtrinket", "shadow_trinket")
        else
            shadow_trinket = Scene.CreateObject("mason_item_shadowtrinket_off", "shadow_trinket")
        end
        shadow_trinket:setPosition(EdgeTest.World(0.1, 0.6, M.focus:z() + 750))
        shadow_trinket:setScaling(0.4)
        if key == nil then
            key = Scene.CreateObject("mason_item_key_yellow", "key")
            key:setPosition(EdgeTest.World(0.86, 0.20, M.focus:z() + 750))
            key:setScaling(0.4)
        end
        for k, v in pairs({
            blue = { 0.03, -0.10 },
            red = { 0.05, 0 },
            yellow = { 0.03, 0.10 },
        }) do
            if shards[k .. "shard_left"] == nil then
                local shard = Scene.CreateObject("mason_sshard_" .. k, k .. "shard_left")
                shards[k .. "shard_left"] = shard
            end
            local sl = shards[k .. "shard_left"]
            ---@diagnostic disable-next-line: need-check-nil
            sl:setPosition(EdgeTest.World(0.90 - v[1], 0.70 + v[2], M.focus:z() + 750))
            ---@diagnostic disable-next-line: need-check-nil
            sl:setScaling(0.4)
            ---@diagnostic disable-next-line: redefined-local
            if shards[k .. "shard_right"] == nil then
                local shard = Scene.CreateObject("mason_sshard_" .. k, k .. "shard_right")
                shards[k .. "shard_right"] = shard
            end
            local sr = shards[k .. "shard_right"]
            ---@diagnostic disable-next-line: need-check-nil
            sr:setPosition(EdgeTest.World(0.90 + v[1], 0.70 + v[2], M.focus:z() + 750))
            ---@diagnostic disable-next-line: need-check-nil
            sr:setScaling(0.4)
        end
        if mainshard ~= nil then
            mainshard:destroy()
        end
        local mainshard_type = "blue"
        if Character.NumCoins() >= 200 then
            mainshard_type = "red"
        end
        if Character.NumCoins() >= 500 then
            mainshard_type = "yellow"
        end
        mainshard = Scene.CreateObject("mason_sshard_" .. mainshard_type, "mainshard")
        mainshard:setPosition(EdgeTest.World(0.90, 0.70, M.focus:z() + 750))
        mainshard:setScaling(0.7)
    end

    local function remove_displays()
        if hero_display ~= nil then
            hero_display:destroy()
        end
        if left_weapon ~= nil then
            left_weapon:destroy()
        end
        if right_weapon ~= nil then
            right_weapon:destroy()
        end
        if sword ~= nil then
            sword:destroy()
        end
        if fire_trinket ~= nil then
            fire_trinket:destroy()
        end
        if ice_trinket ~= nil then
            ice_trinket:destroy()
        end
        if shadow_trinket ~= nil then
            shadow_trinket:destroy()
        end
        if key ~= nil then
            key:destroy()
        end
        for _, v in pairs({
            "blueshard_left",
            "blueshard_right",
            "redshard_left",
            "redshard_right",
            "yellowshard_left",
            "yellowshard_right",
        }) do
            if shards[v] ~= nil then
                shards[v]:destroy()
                shards[v] = nil
            end
        end
        if mainshard ~= nil then
            mainshard:destroy()
        end
    end

    local function back()
        complete = true
        remove_displays()
        hero:setHidden(false)
        M.Main()
    end

    local function exit()
        complete = true
        remove_displays()
        Mini.SetControlsHidden(false)
        Camera.ResetFocus()
        hero:setHidden(false)
        M.busy = false
    end

    Camera.JumpToFocus()

    while not complete do
        local buttons
        if screen == "main" then
            buttons = {
                {
                    "Inventory",
                    { 0.03, 0.10 },
                    function()
                        screen = "inventory"
                        hero:setHidden(true)
                    end,
                },
                { "Fill Health", { 0.20, 0.10 }, Health.SetCurrentHealth, hero, Health.MaxHealth(hero) },
                { "Fill Mana", { 0.40, 0.10 }, Health.SetCurrentMana, hero, Health.MaxMana(hero) },
                {
                    "Immunity",
                    { 0.60, 0.10 },
                    Async,
                    function()
                        if db.state.immune then
                            db.state.immune = false
                            return
                        end
                        db.state.immune = true
                        while db.state.immune do
                            Program.Wait(1)
                            Health.SetImmunityTime(Scene.Find("hero"), 2)
                        end
                    end,
                },
                {
                    "Inf Mana",
                    { 0.80, 0.10 },
                    Async,
                    function()
                        if db.state.inf_mana then
                            db.state.inf_mana = false
                            return
                        end
                        db.state.inf_mana = true
                        while db.state.inf_mana do
                            Program.Wait(0.01)
                            Health.SetCurrentMana(hero, Health.MaxMana(hero))
                        end
                    end,
                },
                {
                    "Level Up",
                    { 0.20, 0.30 },
                    function()
                        ---@class SceneObject
                        local sack = Scene.CreateObject("xp_sack", "sack")
                        sack.cheated = true
                        sack:setPosition(hero:position())
                        Mini.SetControlsHidden(false)
                        Program.Wait(0.4)
                        Mini.SetControlsHidden(true)
                    end,
                },
                {
                    "Coords",
                    { 0.40, 0.30 },
                    function()
                        if db.state.show_coords then
                            db.state.show_coords = false
                            return
                        end
                        db.state.show_coords = true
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
                    end,
                },
                { "Get:", { 0.15, 0.70 } },
                { "Magic Bolt", { 0.30, 0.70 }, Character.AddSkill, "bolt" },
                { "Magic Bomb", { 0.60, 0.70 }, Character.AddSkill, "bomb" },
                { "Dragon's Grasp", { 0.30, 0.90 }, Character.AddSkill, "hookshot" },
                { "Dimensional Rift", { 0.60, 0.90 }, Character.AddSkill, "dimension" },
                { "Back", { 0.02, 0.77 }, back },
                { "X", { 0.02, 0.90 }, exit },
            }
        elseif screen == "inventory" then
            refresh_displays()
            buttons = {
                { "", { 0.30, 0.60 }, prev_weapon, radius = 40 },
                { "", { 0.60, 0.60 }, next_weapon, radius = 40 },
                { "", { 0.50, 0.50 }, cycle_armour, radius = 40 },
                { "", { 0.10, 0.20 }, toggle_item, "firetrinket" },
                { "", { 0.10, 0.40 }, toggle_item, "icetrinket" },
                { "", { 0.10, 0.60 }, toggle_item, "shadowtrinket" },
                {
                    "-",
                    { 0.80, 0.20 },
                    function()
                        if Character.HasItem("key_yellow") then
                            Character.RemoveItem("key_yellow")
                        end
                    end,
                },
                {
                    "+",
                    { 0.90, 0.20 },
                    function()
                        Character.AddItem("key_yellow")
                    end,
                },
                { Character.ItemCount("key_yellow"), { 0.85, 0.30 } },
                { "", { 0.87, 0.60 }, rm_coins, 1, radius = 15 },
                { "", { 0.85, 0.70 }, rm_coins, 5, radius = 15 },
                { "", { 0.87, 0.80 }, rm_coins, 20, radius = 15 },
                { "", { 0.93, 0.60 }, add_coins, 1, radius = 15 },
                { "", { 0.95, 0.70 }, add_coins, 5, radius = 15 },
                { "", { 0.93, 0.80 }, add_coins, 20, radius = 15 },
                { "-", { 0.87, 0.90 }, rm_coins, 50, radius = 15 },
                { "+", { 0.93, 0.90 }, add_coins, 50, radius = 15 },
                { Character.NumCoins(), { 0.87, 0.50 } },
                {
                    "Back",
                    { 0.02, 0.77 },
                    function()
                        screen = "main"
                        remove_displays()
                        hero:setHidden(false)
                    end,
                },
                { "X", { 0.02, 0.90 }, exit },
            }
        end
        Button.Menu(buttons, M.focus:z())
    end
end
