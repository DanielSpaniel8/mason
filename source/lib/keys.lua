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
            { title,         { .10, .10 } },
            { "",            { .10, .20 } },
            { "q",           { .05, .50 }, append, "q" },
            { "w",           { .15, .50 }, append, "w" },
            { "e",           { .25, .50 }, append, "e" },
            { "r",           { .35, .50 }, append, "r" },
            { "t",           { .45, .50 }, append, "t" },
            { "y",           { .55, .50 }, append, "y" },
            { "u",           { .65, .50 }, append, "u" },
            { "i",           { .75, .50 }, append, "i" },
            { "o",           { .85, .50 }, append, "o" },
            { "p",           { .95, .50 }, append, "p" },
            { "a",           { .05, .65 }, append, "a" },
            { "s",           { .15, .65 }, append, "s" },
            { "d",           { .25, .65 }, append, "d" },
            { "f",           { .35, .65 }, append, "f" },
            { "g",           { .45, .65 }, append, "g" },
            { "h",           { .55, .65 }, append, "h" },
            { "j",           { .65, .65 }, append, "j" },
            { "k",           { .75, .65 }, append, "k" },
            { "l",           { .85, .65 }, append, "l" },
            { "z",           { .05, .80 }, append, "z" },
            { "x",           { .15, .80 }, append, "x" },
            { "c",           { .25, .80 }, append, "c" },
            { "v",           { .35, .80 }, append, "v" },
            { "b",           { .45, .80 }, append, "b" },
            { "n",           { .55, .80 }, append, "n" },
            { "m",           { .65, .80 }, append, "m" },
            { ",",           { .75, .80 }, append, "," },
            { ".",           { .85, .80 }, append, "." },
            { "/",           { .95, .80 }, append, "/" },
            { "shift",       { .05, .90 }, change, "upper" },
            { "space",       { .20, .90 }, append, " " },
            { "12!#",        { .65, .90 }, change, "numsym" },
            { "back",        { .75, .90 }, back },
            { "enter",       { .85, .90 }, enter },
            { C.right_arrow, { .95, .91 }, enter },
        },
        upper = {
            { title,         { .10, .10 } },
            { "",            { .10, .20 } },
            { "Q",           { .05, .50 }, append, "Q" },
            { "W",           { .15, .50 }, append, "W" },
            { "E",           { .25, .50 }, append, "E" },
            { "R",           { .35, .50 }, append, "R" },
            { "T",           { .45, .50 }, append, "T" },
            { "Y",           { .55, .50 }, append, "Y" },
            { "U",           { .65, .50 }, append, "U" },
            { "I",           { .75, .50 }, append, "I" },
            { "O",           { .85, .50 }, append, "O" },
            { "P",           { .95, .50 }, append, "P" },
            { "A",           { .05, .65 }, append, "A" },
            { "S",           { .15, .65 }, append, "S" },
            { "D",           { .25, .65 }, append, "D" },
            { "F",           { .35, .65 }, append, "F" },
            { "G",           { .45, .65 }, append, "G" },
            { "H",           { .55, .65 }, append, "H" },
            { "J",           { .65, .65 }, append, "J" },
            { "K",           { .75, .65 }, append, "K" },
            { "L",           { .85, .65 }, append, "L" },
            { "Z",           { .05, .80 }, append, "Z" },
            { "X",           { .15, .80 }, append, "X" },
            { "C",           { .25, .80 }, append, "C" },
            { "V",           { .35, .80 }, append, "V" },
            { "B",           { .45, .80 }, append, "B" },
            { "N",           { .55, .80 }, append, "N" },
            { "M",           { .65, .80 }, append, "M" },
            { ",",           { .75, .80 }, append, "<" },
            { ".",           { .85, .80 }, append, ">" },
            { "?",           { .95, .80 }, append, "?" },
            { "shift",       { .05, .90 }, change, "lower" },
            { "space",       { .20, .90 }, append, " " },
            { "12!#",        { .65, .90 }, change, "numsym" },
            { "back",        { .75, .90 }, back },
            { "enter",       { .85, .90 }, enter },
            { C.right_arrow, { .95, .91 }, enter },
        },
        numsym = {
            { title,         { .10, .10 } },
            { "",            { .10, .20 } },
            { "1",           { .05, .50 }, append, "1" },
            { "2",           { .15, .50 }, append, "2" },
            { "3",           { .25, .50 }, append, "3" },
            { "4",           { .35, .50 }, append, "4" },
            { "5",           { .45, .50 }, append, "5" },
            { "6",           { .55, .50 }, append, "6" },
            { "7",           { .65, .50 }, append, "7" },
            { "8",           { .75, .50 }, append, "8" },
            { "9",           { .85, .50 }, append, "9" },
            { "0",           { .95, .50 }, append, "0" },
            { "-",           { .05, .65 }, append, "-" },
            { "=",           { .15, .65 }, append, "=" },
            { "+",           { .25, .65 }, append, "+" },
            { "_",           { .35, .65 }, append, "_" },
            { "|",           { .45, .65 }, append, "|" },
            { "[",           { .55, .65 }, append, "[" },
            { "]",           { .65, .65 }, append, "]" },
            { "{",           { .75, .65 }, append, "{" },
            { "}",           { .85, .65 }, append, "}" },
            { "'",           { .95, .65 }, append, "'" },
            { ",",           { .05, .80 }, append, "," },
            { ".",           { .15, .80 }, append, "." },
            { "/",           { .25, .80 }, append, "/" },
            { "#",           { .35, .80 }, append, "#" },
            { "%",           { .45, .80 }, append, "%" },
            { "(",           { .55, .80 }, append, "(" },
            { ")",           { .65, .80 }, append, ")" },
            { "?",           { .75, .80 }, append, "?" },
            { "!",           { .85, .80 }, append, "!" },
            { "$",           { .95, .80 }, append, "$" },
            { "space",       { .20, .90 }, append, " " },
            { "12!#",        { .65, .90 }, change, "lower" },
            { "back",        { .75, .90 }, back },
            { "enter",       { .85, .90 }, enter },
            { C.right_arrow, { .95, .91 }, enter },
        }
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
