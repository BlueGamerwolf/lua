-- radio.lua
-- Encrypted wireless communication layer

local M = {}

-- CONFIG
local CHANNEL = 7357              -- shared team channel
local SHARED_KEY = "PAND0M3N1UM"  -- rotate manually if needed

-- Find modem
local modem = peripheral.find("modem", function(_, m)
    return m.isWireless()
end)

if not modem then
    error("No wireless modem found", 0)
end

modem.open(CHANNEL)

-- Simple XOR cipher
local function xorCrypt(data, key)
    local out = {}
    for i = 1, #data do
        local k = key:byte((i - 1) % #key + 1)
        out[i] = string.char(bit32.bxor(data:byte(i), k))
    end
    return table.concat(out)
end

-- Serialize + encrypt
local function encode(tbl)
    local raw = textutils.serialize(tbl)
    return xorCrypt(raw, SHARED_KEY)
end

-- Decrypt + unserialize
local function decode(msg)
    local raw = xorCrypt(msg, SHARED_KEY)
    local ok, data = pcall(textutils.unserialize, raw)
    if ok then return data end
    return nil
end

-- SEND MESSAGE
function M.send(level, text)
    local packet = {
        t = os.epoch("utc"),
        lvl = level, -- minimum rank required
        msg = text
    }

    modem.transmit(CHANNEL, CHANNEL, encode(packet))
end

-- LISTEN (non-blocking)
function M.listen(myRank, timeout)
    local timer = timeout and os.startTimer(timeout)

    while true do
        local event, side, ch, rch, msg = os.pullEvent()
        if event == "modem_message" and ch == CHANNEL then
            local data = decode(msg)
            if data and myRank >= data.lvl then
                return data
            end
        elseif event == "timer" and timer and side == timer then
            return nil
        end
    end
end

return M
