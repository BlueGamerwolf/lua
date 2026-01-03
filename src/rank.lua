-- rank.lua
-- Pandemonium Node: Rank definitions

local rank = {}

-- Rank IDs (numeric)
-- 0 = Guest / Unauthorized
-- 1 = Initiate
-- 2 = Broodmother
-- 3 = Spider Queen
-- 4 = Administrator / Owner

rank.names = {
    [0] = "Guest",
    [1] = "Initiate",
    [2] = "Broodmother",
    [3] = "Spider Queen",
    [4] = "Administrator"
}

-- Map UUIDs to rank IDs
-- Replace with your team members
rank.uuids = {
    ["832a368d-ab79-467e-9f46-419ec8172bb8D"]          = 4, 
    ["a1bc8320-401b-43ff-a73f-581ea979e506"]         = 3,
    ["uuid3"]        = 2,
    ["uuid2"]     = 2,
    ["uuid1"]      = 1,
    -- Add more members here
}

-- Get numeric rank
function rank.get(uuid)
    return rank.uuids[uuid] or 0
end

-- Get rank name
function rank.getName(uuid)
    local r = rank.get(uuid)
    return rank.names[r] or "Unknown"
end

-- Check if user meets minimum rank
function rank.check(uuid, minRank)
    local r = rank.get(uuid)
    return r >= minRank
end

return rank
