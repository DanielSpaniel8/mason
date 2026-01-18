---get user input via a keyboard
---@param title? string
---@return string
function Keys(title)
    title = title or ""

    local layer = "lower"
    local complete = false
    local s = ""

    local function append(char)
        s = s .. char
    end

    local function enter()
        complete = true
    end

    local function change(l)
        layer = l
    end

    local function back()
        s = string.sub(s, 1, -2)
    end

    local keys = {
        lower = {
            { title, { 0.10, 0.10 } },
            { "", { 0.10, 0.20 } },
            { "q", { 0.05, 0.50 }, append, "q" },
            { "w", { 0.15, 0.50 }, append, "w" },
            { "e", { 0.25, 0.50 }, append, "e" },
            { "r", { 0.35, 0.50 }, append, "r" },
            { "t", { 0.45, 0.50 }, append, "t" },
            { "y", { 0.55, 0.50 }, append, "y" },
            { "u", { 0.65, 0.50 }, append, "u" },
            { "i", { 0.75, 0.50 }, append, "i" },
            { "o", { 0.85, 0.50 }, append, "o" },
            { "p", { 0.95, 0.50 }, append, "p" },
            { "a", { 0.05, 0.65 }, append, "a" },
            { "s", { 0.15, 0.65 }, append, "s" },
            { "d", { 0.25, 0.65 }, append, "d" },
            { "f", { 0.35, 0.65 }, append, "f" },
            { "g", { 0.45, 0.65 }, append, "g" },
            { "h", { 0.55, 0.65 }, append, "h" },
            { "j", { 0.65, 0.65 }, append, "j" },
            { "k", { 0.75, 0.65 }, append, "k" },
            { "l", { 0.85, 0.65 }, append, "l" },
            { "z", { 0.05, 0.80 }, append, "z" },
            { "x", { 0.15, 0.80 }, append, "x" },
            { "c", { 0.25, 0.80 }, append, "c" },
            { "v", { 0.35, 0.80 }, append, "v" },
            { "b", { 0.45, 0.80 }, append, "b" },
            { "n", { 0.55, 0.80 }, append, "n" },
            { "m", { 0.65, 0.80 }, append, "m" },
            { ",", { 0.75, 0.80 }, append, "," },
            { ".", { 0.85, 0.80 }, append, "." },
            { "/", { 0.95, 0.80 }, append, "/" },
            { "shift", { 0.05, 0.90 }, change, "upper" },
            { "space", { 0.20, 0.90 }, append, " " },
            { "12!#", { 0.65, 0.90 }, change, "numsym" },
            { "back", { 0.75, 0.90 }, back },
            { "enter", { 0.85, 0.90 }, enter },
            { C.right_arrow, { 0.95, 0.91 }, enter },
        },
        upper = {
            { title, { 0.10, 0.10 } },
            { "", { 0.10, 0.20 } },
            { "Q", { 0.05, 0.50 }, append, "Q" },
            { "W", { 0.15, 0.50 }, append, "W" },
            { "E", { 0.25, 0.50 }, append, "E" },
            { "R", { 0.35, 0.50 }, append, "R" },
            { "T", { 0.45, 0.50 }, append, "T" },
            { "Y", { 0.55, 0.50 }, append, "Y" },
            { "U", { 0.65, 0.50 }, append, "U" },
            { "I", { 0.75, 0.50 }, append, "I" },
            { "O", { 0.85, 0.50 }, append, "O" },
            { "P", { 0.95, 0.50 }, append, "P" },
            { "A", { 0.05, 0.65 }, append, "A" },
            { "S", { 0.15, 0.65 }, append, "S" },
            { "D", { 0.25, 0.65 }, append, "D" },
            { "F", { 0.35, 0.65 }, append, "F" },
            { "G", { 0.45, 0.65 }, append, "G" },
            { "H", { 0.55, 0.65 }, append, "H" },
            { "J", { 0.65, 0.65 }, append, "J" },
            { "K", { 0.75, 0.65 }, append, "K" },
            { "L", { 0.85, 0.65 }, append, "L" },
            { "Z", { 0.05, 0.80 }, append, "Z" },
            { "X", { 0.15, 0.80 }, append, "X" },
            { "C", { 0.25, 0.80 }, append, "C" },
            { "V", { 0.35, 0.80 }, append, "V" },
            { "B", { 0.45, 0.80 }, append, "B" },
            { "N", { 0.55, 0.80 }, append, "N" },
            { "M", { 0.65, 0.80 }, append, "M" },
            { ",", { 0.75, 0.80 }, append, "<" },
            { ".", { 0.85, 0.80 }, append, ">" },
            { "?", { 0.95, 0.80 }, append, "?" },
            { "shift", { 0.05, 0.90 }, change, "lower" },
            { "space", { 0.20, 0.90 }, append, " " },
            { "12!#", { 0.65, 0.90 }, change, "numsym" },
            { "back", { 0.75, 0.90 }, back },
            { "enter", { 0.85, 0.90 }, enter },
            { C.right_arrow, { 0.95, 0.91 }, enter },
        },
        numsym = {
            { title, { 0.10, 0.10 } },
            { "", { 0.10, 0.20 } },
            { "1", { 0.05, 0.50 }, append, "1" },
            { "2", { 0.15, 0.50 }, append, "2" },
            { "3", { 0.25, 0.50 }, append, "3" },
            { "4", { 0.35, 0.50 }, append, "4" },
            { "5", { 0.45, 0.50 }, append, "5" },
            { "6", { 0.55, 0.50 }, append, "6" },
            { "7", { 0.65, 0.50 }, append, "7" },
            { "8", { 0.75, 0.50 }, append, "8" },
            { "9", { 0.85, 0.50 }, append, "9" },
            { "0", { 0.95, 0.50 }, append, "0" },
            { "-", { 0.05, 0.65 }, append, "-" },
            { "=", { 0.15, 0.65 }, append, "=" },
            { "+", { 0.25, 0.65 }, append, "+" },
            { "_", { 0.35, 0.65 }, append, "_" },
            { ":", { 0.45, 0.65 }, append, ":" },
            { "[", { 0.55, 0.65 }, append, "[" },
            { "]", { 0.65, 0.65 }, append, "]" },
            { "{", { 0.75, 0.65 }, append, "{" },
            { "}", { 0.85, 0.65 }, append, "}" },
            { "'", { 0.95, 0.65 }, append, "'" },
            { ",", { 0.05, 0.80 }, append, "," },
            { ".", { 0.15, 0.80 }, append, "." },
            { "/", { 0.25, 0.80 }, append, "/" },
            { "#", { 0.35, 0.80 }, append, "#" },
            { "%", { 0.45, 0.80 }, append, "%" },
            { "(", { 0.55, 0.80 }, append, "(" },
            { ")", { 0.65, 0.80 }, append, ")" },
            { "?", { 0.75, 0.80 }, append, "?" },
            { "!", { 0.85, 0.80 }, append, "!" },
            { "$", { 0.95, 0.80 }, append, "$" },
            { "space", { 0.20, 0.90 }, append, " " },
            { "12!#", { 0.65, 0.90 }, change, "lower" },
            { "back", { 0.75, 0.90 }, back },
            { "enter", { 0.85, 0.90 }, enter },
            { C.right_arrow, { 0.95, 0.91 }, enter },
        },
    }

    while not complete do
        keys.lower[2][1] = s .. "_"
        keys.upper[2][1] = s .. "_"
        keys.numsym[2][1] = s .. "_"
        Button.Menu(keys[layer], M.focus:z() + 500, { radius = 20 })
        Program.Wait(0.01)
    end

    return s
end
