---@diagnostic disable duplicate-set-field
--[[
    The Table Library
    This is a library replicating Lua's table library, porting it to Swordigo.

    Contributers: NeverTrolls, ItsJustSomeDude
--]]

table = {}

---insert an item into t
---@param t table
---@param v any
function table.insert(t, v)
    t[#t + 1] = v
end

---unpack tbl
---@param t table
---@param i number
function table.unpack(t, i)
    i = i or 1
    if #t == i then
        return t[i]
    else
        return t[i], table.unpack(t, i + 1)
    end
end

---remove an item from t
---@param t table
---@param i number
---@return any
function table.remove(t, i)
    local v = t[i]
    for j = i, #t - 1 do
        t[j] = t[j + 1]
    end
    t[#t] = nil
    return v
end

function table.concat(t, join)
    -- Make a shallow copy to avoid modifying the original table
    local temp = {}
    for i = 1, #t do
        temp[i] = tostring(t[i])
    end

    local hasJoin = (join ~= nil)

    local n = #temp
    while n > 1 do
        local new_n = 0
        local i = 1
        while i <= n do
            if i < n then
                new_n = new_n + 1
                if hasJoin then
                    temp[new_n] = temp[i] .. join .. temp[i + 1]
                else
                    temp[new_n] = temp[i] .. temp[i + 1]
                end
                i = i + 2
            else
                new_n = new_n + 1
                temp[new_n] = temp[i]
                i = i + 1
            end
        end
        n = new_n
    end

    return temp[1] or ""
end

function table.sort(t, f)
    local n = #t
    for i = 1, n - 1 do
        for j = i + 1, n do
            if f(t[j], t[i]) then
                t[i], t[j] = t[j], t[i]
            end
        end
    end
end

function table.forEach(t, f)
    for _, v in pairs(t) do
        f(v)
    end
end

function table.forEachPairs(t, f)
    for k, v in pairs(t) do
        f(k, v)
    end
end

function table.map(t, f)
    local new = {}
    for k, v in pairs(t) do
        new[k] = f(v)
    end
    return new
end

function table.filter(t, f)
    local new = {}
    for k, v in pairs(t) do
        if f(v) then
            new[k] = v
        end
    end
    return new
end

---return the key of the first value in t that is equal to v or nil
---@param t table
---@param v any
---@return any key the key of the found value or nil
function table.find(t, v)
    for k, val in pairs(t) do
        if val == v then
            return k
        end
    end
    return nil
end

function table.contains(t, v)
    return table.find(t, v) ~= nil
end

function table.values(t)
    local values = {}
    for _, v in pairs(t) do
        table.insert(values, v)
    end
    return values
end

function table.keys(t)
    local keys = {}
    for k, _ in pairs(t) do
        table.insert(keys, k)
    end
    return keys
end

function table.copy(t)
    local new = {}
    for k, v in pairs(t) do
        new[k] = v
    end
    return new
end

function table.toString(tbl)
    local function serialize(t)
        local result = "{"
        for k, v in pairs(t) do
            local key = type(k) == "string" and string.format("[%q]=", k) or "[" .. k .. "]="
            if type(v) == "table" then
                result = result .. key .. serialize(v) .. ","
            elseif type(v) == "string" then
                result = result .. key .. string.format("%q", v) .. ","
            else
                result = result .. key .. tostring(v) .. ","
            end
        end
        return result .. "}"
    end
    return serialize(tbl)
end

table.stringify = table.toString
table.serialize = table.toString

function table.fromString(str)
    local f, err = load("return " .. str)
    return f and f() or Game.ShowNotification("error!\n" .. err)
end

table.parse = table.fromString
table.deserialize = table.fromString
