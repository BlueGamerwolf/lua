-- auth.lua
-- Handles UUID binding & verification

local AUTH_FILE = "/auth.dat"

local auth = {}

-- Load auth data if exists
local function loadAuth()
    if fs.exists(AUTH_FILE) then
        local f = fs.open(AUTH_FILE, "r")
        auth = textutils.unserialize(f.readAll())
        f.close()
        return true
    end
    return false
end

-- Save auth data
local function saveAuth()
    local f = fs.open(AUTH_FILE, "w")
    f.write(textutils.serialize(auth))
    f.close()
end

-- Attempt to find player detector
local function getDetector()
    return peripheral.find("playerDetector")
end

-- Attempt automatic UUID bind
local function autoBind()
    local detector = getDetector()
    if not detector then
        return false, "NO_DETECTOR"
    end

    print("Stand still. Scanning for nearby players...")
    sleep(3)

    local players = detector.getPlayers()
    if #players ~= 1 then
        return false, "AMBIGUOUS_PLAYERS"
    end

    auth.owner = players[1].uuid
    auth.rank = 1 -- default WEAVER
    saveAuth()

    return true, "BOUND"
end

-- Manual bind fallback
local function manualBind()
    print("Player detector unavailable.")
    print("Manual bind required.")
    print("Type CONFIRM to bind this device to YOU.")

    write("> ")
    local input = read()

    if input ~= "CONFIRM" then
        return false, "CANCELLED"
    end

    auth.owner = "MANUAL_LOCK"
    auth.rank = 1
    saveAuth()

    return true, "MANUAL_BOUND"
end

-- Verify current user
local function verify()
    local detector = getDetector()
    if not detector then
        -- Cannot verify UUID → restrict later
        return false, "UNVERIFIED"
    end

    local players = detector.getPlayers()
    for _, p in ipairs(players) do
        if p.uuid == auth.owner then
            return true, "AUTHORIZED"
        end
    end

    return false, "UNAUTHORIZED"
end

-- Public API
local M = {}

function M.init()
    if loadAuth() then
        return true, "EXISTS"
    end

    print("No owner bound.")
    local ok, reason = autoBind()
    if ok then return true, reason end

    return manualBind()
end

function M.check()
    return verify()
end

function M.getRank()
    return auth.rank or 0
end

return M
