Pin = {}

function Pin.Setup()
    local pins = db.pins
    if #pins < 24 then
        for _ = #pins + 1, 24 do
            pins[#pins + 1] = "-"
        end
    end
    db.pins = pins
end

function Pin.Set(pos, type)
    db.pins[pos] = type
end

function Pin.Menu()
    local complete = false
    local pins = db.pins
    local action = "select"

    local function use_pin(pin)
        complete = true
        if pin ~= "-" then
            M.Add(pin, nil, nil, Pin.Menu)
        else
            Pin.Menu()
        end
    end

    local function change(pos)
        M.Select("all", pos, 1, true)
    end

    local function cycle_action()
        if action == "select" then
            action = "change"
        else
            action = "select"
        end
    end

    local function back()
        complete = true
        M.Main()
    end
    local function exit()
        complete = true
        Mini.SetControlsHidden(false)
        Camera.ResetFocus()
        M.busy = false
    end

    local buttons = {
        { "New", { 0.02, 0.60 }, change },
        { "Action: " .. action, { 0.05, 0.10 }, cycle_action },
        { "Back", { 0.02, 0.77 }, back },
        { "X", { 0.02, 0.90 }, exit },
    }

    local page = Util.Paginate(
        pins,
        use_pin,
        { rows = 8, columns = 3 },
        { width = 0.75, height = 0.95 },
        { x = 0.25, y = 0.05 },
        1
    )

    buttons = Util.JoinTable(buttons, page)

    while not complete do
        Button.Menu(buttons)
    end
end
