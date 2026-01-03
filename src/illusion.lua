-- illusion.lua
-- Fake system UI for unauthorized users

local M = {}

local messages = {
    "Synchronizing web strands",
    "Polling node echoes",
    "Normalizing signal noise",
    "Verifying lattice integrity",
    "Stabilizing relay paths",
    "Scanning local topology",
    "Awaiting upstream response"
}

local function drawBar(y, progress)
    term.setCursorPos(2, y)
    write("[")
    local width = 20
    local filled = math.floor(progress * width)
    for i = 1, width do
        if i <= filled then
            write("#")
        else
            write(" ")
        end
    end
    write("]")
end

local function fakeScan()
    term.clear()
    term.setCursorPos(1,1)

    print("Pandemonium Network Node")
    print("Status: CONNECTED")
    print("Security: ACTIVE\n")

    local msg = messages[math.random(#messages)]
    print(msg .. "...")

    local steps = math.random(8, 16)
    for i = 1, steps do
        drawBar(6, i / steps)
        sleep(math.random(2,5) * 0.15)
    end

    print("\nResult: NO THREATS DETECTED")
    print("Web State: STABLE")
end

function M.run()
    math.randomseed(os.epoch("utc"))

    while true do
        fakeScan()
        sleep(math.random(6, 12))
    end
end

return M
