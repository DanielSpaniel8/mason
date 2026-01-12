-- library for working with itemvars

IV = {}

---check if an IV is defined in gamedata.gdata
---@param var string
---@return boolean found
function IV.Check(var)
    Character.AddItem(var)
    if Character.HasItem(var) then
        Character.RemoveItem(var)
        return true
    end
    return false
end

---get the value of an IV
---@param var string
---@return number value
function IV.Get(var)
    if not Character.HasItem(var) then
        return 0
    end
    return Character.ItemCount(var)
end

---set an IV to some value
---@param var string
---@param num number
function IV.Set(var, num)
    local v = IV.Get(var)
    num = Math.Floor(num)

    if v == num then return end

    if v > num then -- subtract
        for _ = 1, v - num do
            if Character.HasItem(var) then
                Character.RemoveItem(var)
            end
        end
    end

    if v < num then -- add
        for _ = 1, num - v do
            Character.AddItem(var)
        end
    end
end

---increment an IV
---@param var string
function IV.Inc(var)
    Character.AddItem(var)
end

---decrement an IV
---@param var string
function IV.Dec(var)
    if Character.HasItem(var) then
        Character.RemoveItem(var)
    end
end

---add some number to an IV
---@param var string
---@param num number
function IV.Add(var, num)
    IV.Set(var, IV.Get(var) + num)
end

---subtract some number from an IV
---@param var string
---@param num number
function IV.Sub(var, num)
    local v = IV.Get(var)
    if v - num < 0 then
        IV.Set(var, 0)
    else
        IV.Set(var, v - num)
    end
end

---get the value of a signed IV
---@param var string
---@return number
function IV.GetS(var)
    if not Character.HasItem(var) then
        return 0
    end
    local v = Character.ItemCount(var)
    local sign = v % 2
    v = (v - sign) / 2
    if sign > 0 then
        return 0 - v
    end
    return v
end

---set an IV to some value using 2's complement signing
---@param var string
---@param num number
function IV.SetS(var, num)
    num = Math.Floor(num)
    if num == 0 then
        IV.Set(var, 0)
    end
    if num > 0 then
        IV.Set(var, num * 2)
    end
    if num < 0 then
        IV.Set(var, (Math.Abs(num) * 2) + 1)
    end
end

---increment a signed IV
---@param var string
function IV.IncS(var)
    local v = IV.GetS(var)
    IV.SetS(var, v + 1)
end

---decrement a signed IV
---@param var string
function IV.DecS(var)
    local v = IV.GetS(var)
    if not Character.HasItem(var) then
        return
    else
        IV.SetS(var, v - 1)
    end
end

---add some number to a signed IV
---@param var string
---@param num number
function IV.AddS(var, num)
    IV.SetS(var, IV.GetS(var) + num)
end

---subtract some number from a signed IV
---@param var string
---@param num number
function IV.SubS(var, num)
    local v = IV.GetS(var)
    IV.SetS(var, v - num)
end
