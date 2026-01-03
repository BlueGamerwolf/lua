-- panic.lua
-- Dead-man switch / self-wipe

local panic = {}

local CRITICAL_FILES = {
    "startup.lua",
    "auth.lua",
    "radio.lua",
    "detector.lua",
    "panic.lua",
    "data",
    "keys",
    "logs"
}

local function wipe()
    for _, path in ipairs(CRITICAL_FILES) do
        if fs.exists(path) then
            fs.delete(path)
        end
    end
end

local function writeDecoyStartup()
    local f = fs.open("startup.lua", "w")
    f.write([[
term.clear()
term.setCursorPos(1,1)
print("Pandemonium Node v1.0")
print("Status: CONNECTED")
print("Access Level: LIMITED")

local illusion = require("illusion")
illusion.run()
]])
    f.close()
end

function panic.trigger(reason)
    term.clear()
    term.setCursorPos(1,1)

    print("!!! PANIC TRIGGERED !!!")
    if reason then
        print("Reason:", reason)
    end
    print("Purging node...\n")

    sleep(1)

    wipe()
    writeDecoyStartup()

    sleep(0.5)
    os.reboot()
end

return panic
