-----  Math --



-- Powering, Rooting.

function Math.Square(n)
    return Math.Pow(n, 2)
end

function Math.Sqrt(n)
    return Math.Pow(n, 0.5)
end

function Math.Pow(n, to)
    return Math.Floor(n ^ to)
end

Math.Power = Math.Pow

-- Rounding

function Math.Floor(x, y)
    y = y or 1
    return x - (x % y)
end

function Math.Ceil(x, y)
    y = y or 1
    if x % y == 0 then
        return x
    else
        return (x + 1) - (x % y)
    end
end

function Math.Cos(x)
    return math.sin((3.1415926535897932384626433832795 / 2) - x)
end

function Math.Rad(degrees)
    return degrees * (3.1415926535897931 / 180)
end
