-- Studio test axes. Both owners run the same push and release sequence.
return function(key, elapsed)
    if key == "B" or key == "island" then
        if elapsed < 1.95 then return 1, false end
        return 0, true
    end
    if key == "G" then
        if elapsed < 3.05 then return 1, false end
        return 0, true
    end
    if key == "duel" then
        if elapsed < 0.9 then return 0.65, false, 0.5 end
        if elapsed < 1.6 then return 0, true, -0.8 end
        return 0, true, 0
    end
    if key == "V" then
        if elapsed < 1 then return 0, false end
        if elapsed < 3.8 then return 1, false end
        if elapsed < 4.6 then return -1, false end
        return 0, true
    end
    if key ~= "P" and key ~= "localH" then return 0, false end
    if elapsed < 2.5 then return 1, false end
    if elapsed < 3.65 then return -1, false end
    return 0, true
end
