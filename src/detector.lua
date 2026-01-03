-- detector.lua
-- Player awareness / spider sense system

local M = {}

-- CONFIG
local SCAN_INTERVAL = 5        -- seconds
local ALERT_COOLDOWN = 30      -- seconds per player
local MIN_RANK = 2             -- BROODMOTHER+

-- Dependencies (loaded lazily)
local radio
local detector

-- State
local lastSeen = {} -- uuid -> timestamp

-- Ally whitelist (UUIDs)
local allies = {
    -- ["uuid-here"] = true,
}

local function isAlly(uuid)
    return allies[uuid] == true
end

local function init()
    detector = peripheral.find("playerDetector")
    if not detector then
        return false, "NO_DETECTOR"
    end

    radio = require("radio")
    return true
end

-- Direction approximation (no coords)
local function approxDirection(dx, dz)
    if math.abs(dx) > math.abs(dz) then
        return dx > 0 and "EAST" or "WEST"
    else
        return dz > 0 and "SOUTH" or "NORTH"
    end
end

function M.run(myRank)
    if myRank < MIN_RANK then
        return -- not allowed to use spider sense
    end

    local ok, err = init()
    if not ok then
        return
    end

    while true do
        local now = os.epoch("utc")
        local players = detector.getPlayers()

        for _, p in ipairs(players) do
            if not isAlly(p.uuid) then
                local last = lastSeen[p.uuid] or 0

                if now - last > ALERT_COOLDOWN * 1000 then
                    lastSeen[p.uuid] = now

                    local dir = approxDirection(p.x or 0, p.z or 0)
                    local msg = "Web disturbance detected (" .. dir .. ")"

                    -- Rank 2 message
                    radio.send(2, msg)
                end
            end
        end

        sleep(SCAN_INTERVAL)
    end
end

return M
