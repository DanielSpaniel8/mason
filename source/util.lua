---Utility: utility functions for mason
Util = {}

---justify a number left to three zeros
---@param i number
---@return string padded
function Util.Pad(i)
    return string.format("%03d", i)
end

function Util.Split(str, delimiter)
    delimiter = delimiter or " "
    local r = {}
    for m in (str .. delimiter):gmatch("(.-)" .. delimiter) do
        table.insert(r, m)
    end
    return r
end

---check if an entity type is problematic, e.g. shoots fireballs all the time
---@param type string
---@return boolean
function Util.IsNaughty(type)
    for _, value in pairs(L.naughty_list) do
        if value == type then
            return true
        end
    end
    return false
end

---convert a mason world state table to string
---@param table table
---@return string
function Util.TableToString(table)
    local function serialize(t, i)
        local indent = ""
        for _ = 1, i do
            indent = indent .. "    "
        end
        local result = "{\n"
        for k, v in pairs(t) do
            local key = ""
            if type(k) == "string" then
                key = k .. " = "
            end
            if type(v) == "table" then
                result = result .. indent .. key .. serialize(v, i + 1) .. ",\n"
            elseif type(v) == "string" then
                result = result .. indent .. key .. string.format("%q", v) .. ",\n"
            else
                result = result .. indent .. key .. tostring(v) .. ",\n"
            end
        end
        i = i - 1
        indent = ""
        for _ = 1, i do
            indent = indent .. "    "
        end
        return result .. indent .. "}"
    end
    return serialize(table, 1)
end

---join two tables
---@param t1 table
---@param t2 table
---@return table
function Util.JoinTable(t1, t2)
    for i = 1, #t2 do
        t1[#t1 + 1] = t2[i]
    end
    return t1
end

function Util.Inrange(a, b, radius)
    return (math.abs(a:x() - b:x()) < radius and math.abs(a:y() - b:y()) < radius)
end

---given a list of strings and a function,
---return a table of buttons, mapping each
---string to the function
---comment
---@param t table table of strings
---@param f function
---@param grid table rows, columns
---@param dimensions table width, height
---@param offset table x, y
---@param page number
---@return table page
function Util.Paginate(t, f, grid, dimensions, offset, page)
    -- first find the spacing for each item, then use a loop
    -- to generate the buttons until either the end of the list
    -- or rows*columns is reached
    local output = {}
    local rows = grid.rows
    local columns = grid.columns
    local x_offset = dimensions.width / columns
    local y_offset = dimensions.height / rows
    local max = rows * columns
    local t_offset = max * (page - 1)
    local o = 1
    while o <= max and o <= #t do
        local text = t[t_offset + o]
        output[#output + 1] = {
            text,
            {
                offset.x + (x_offset * ((o - 1) % columns)),
                offset.y + (y_offset * Math.Floor((o - 1) / columns)),
            },
            f,
            text,
        }
        o = o + 1
    end
    return output
end

---@param file string
---@return boolean
function Util.FileExists(file)
    local f = io.open(file, "r")
    if f then
        f:close()
    end
    return f ~= nil
end

---@param file string
---@param default_content? string
function Util.EnsureFileExists(file, default_content)
    local f = io.open(file, "r")
    if f then
        f:close()
    else
        local wf = io.open(file, "w")
        if wf then
            if default_content ~= nil then
                wf:write(default_content)
            end
            wf:close()
        end
    end
end

---simple Debug.Log interface
---@param message string
---@param title? string
---@param file? string
function Log(message, title, file)
    title = title or ""
    file = file or ""
    Debug.Log(file, title, message)
end
