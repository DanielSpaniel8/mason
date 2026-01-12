---@diagnostic disable-next-line: lowercase-global
db = {}
db.__storage = {}
local pid = "default"
if Mini and Mini.GetProfileID then
    pid = Mini.GetProfileID()
    if type(pid) ~= "string" then
        pid = "default"
    end
end

local db_path = "/ExternalFiles/data/" .. pid .. ".lua"
fs.mkdir("/ExternalFiles/data")

local function serialize(tbl, indent)
    indent = indent or 0
    local spacing = string.rep(" ", indent)
    local inner_spacing = string.rep(" ", indent + 4)

    local lines = {}

    local data = tbl.__storage or tbl

    for k, v in pairs(data) do
        if k ~= "__storage" then
            -- Format the key
            local key_str
            if type(k) == "number" then
                key_str = "[" .. k .. "]"
            elseif type(k) == "string" then
                if k:match("^[%a_][%w_]*$") then
                    key_str = k
                else
                    key_str = '["' .. k .. '"]'
                end
            else
                key_str = "[" .. tostring(k) .. "]"
            end

            -- Format the value
            local value_str
            if type(v) == "table" then
                value_str = serialize(v, indent + 4)
            elseif type(v) == "string" then
                value_str = '"' .. v .. '"'
            elseif type(v) == "number" then
                value_str = tostring(v)
            elseif type(v) == "boolean" then
                value_str = tostring(v)
            elseif v == nil then
                value_str = "nil"
            else
                value_str = tostring(v)
            end

            if type(v) ~= "function" and type(v) ~= "userdata" then
                table.insert(lines, inner_spacing .. key_str .. " = " .. value_str)
            end
        end
    end

    if #lines == 0 then
        return "{}"
    end

    return "{\n" .. table.concat(lines, ",\n") .. "\n" .. spacing .. "}"
end

local function read()
    local file = io.open(db_path, "r")
    if file ~= nil then
        local content = file:read("*a")
        if content ~= "" then
            local func = loadstring("return " .. content)
            local success, _ = pcall(function()
                if func ~= nil then
                    ---@diagnostic disable-next-line: lowercase-global
                    db.__storage = func()
                end
            end)
            if not success then
                Game.ShowNotification("load failure")
            end
        end
    end
end
read()

local function write()
    local file = io.open(db_path, "w")
    if file ~= nil then
        file:write(serialize(db))
        file:close()
    end
end

local function watch(t)
    local mt = {}
    mt.__index = function(_, key)
        if key == "__storage" then
            return rawget(t, "__storage")
        end
        return t.__storage[key]
    end
    mt.__newindex = function(_, key, value)
        if type(value) == "table" then
            value.__storage = {}
            value = watch(value)
        end
        rawset(t.__storage, key, value)
        write()
    end
    mt.__call = function(_, key, value)
        -- if the table is called with a string, make a new empty table at that key
        if value == nil then
            if t.__storage[key] == nil then
                local wrapped = watch({ __storage = {} })
                rawset(t.__storage, key, wrapped)
            end
        else
            if t.__storage[key] == nil then
                t.__storage[key] = value
            end
        end
        write()
    end
    rawset(t, "pairs", function(self)
        return pairs(self.__storage)
    end)
    rawset(t, "ipairs", function(self)
        return ipairs(self.__storage)
    end)
    rawset(t, "len", function(self)
        return #self.__storage
    end)
    setmetatable(t, mt)
    for k, v in pairs(t.__storage) do
        if type(v) == "table" then
            local wrapped = watch({ __storage = v })
            rawset(t.__storage, k, wrapped)
        end
    end
    return t
end
---@diagnostic disable-next-line: lowercase-global
db = watch(db)
DB = db
