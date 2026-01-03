-- startup.lua
-- Pandemonium Node bootstrap

term.clear()
term.setCursorPos(1,1)

print("Pandemonium Node v1.0")
print("Initializing...\n")

-- =================
-- AUTH SYSTEM
-- =================
local auth = require("auth")

local ok, status = auth.init()
if not ok then
    print("AUTH INIT FAILED:", status)
    sleep(2)
end

local verified, vstatus = auth.check()

-- =========================
-- UNAUTHORIZED / DECOY PATH
-- =========================
if not verified then
    local illusion = require("illusion")

    term.clear()
    term.setCursorPos(1,1)
    print("Pandemonium Node v1.0")
    print("Status: CONNECTED")
    print("Access Level: LIMITED\n")

    -- Never returns
    illusion.run()
    return
end

-- =================
-- AUTHORIZED PATH
-- =================
term.clear()
term.setCursorPos(1,1)

print("Pandemonium Node v1.0")
print("Status: CONNECTED")
print("Access Level: AUTHORIZED")

local rank = auth.getRank()
print("Rank:", rank)

-- =================
-- MODULES
-- =================
local radio    = require("radio")
local detector = require("detector")
local panic    = require("panic")

print("\nEncrypted channel online.")
print("Spider sense active.")
print("Listening...\n")

-- =========================
-- PARALLEL SYSTEMS
-- =========================
parallel.waitForAny(

    -- RADIO + COMMAND LISTENER
    function()
        while true do
            local packet = radio.listen(rank)

            if packet then
                if packet.cmd == "PANIC" then
                    panic.trigger("Remote command")
                elseif packet.msg then
                    print("[WEB] " .. packet.msg)
                end
            end

            sleep(0.1)
        end
    end,

    -- PLAYER DETECTOR (SPIDER SENSE)
    function()
        detector.run(rank)
    end
)
