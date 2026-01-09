-- Remote Control Controller Program
-- Run this on the computer (tortoisecontroller)

local TURTLE_ID = 23  -- ID of the turtle to control
local TIMEOUT = 3     -- Seconds to wait for response

-- Find and open the wireless modem
local modem = peripheral.find("modem")
if not modem then
    error("No modem found! Please attach a wireless modem.")
end

if not modem.isWireless() then
    error("Modem is not wireless! Please use a wireless modem.")
end

local controllerID = os.getComputerID()
modem.open(controllerID)  -- Open channel for responses

print("Turtle Remote Controller")
print("Controlling turtle ID: " .. TURTLE_ID)
print("Controller ID: " .. controllerID)
print("")

-- Send command to turtle
local function sendCommand(cmd, ...)
    local args = {...}
    
    modem.transmit(TURTLE_ID, controllerID, {
        cmd = cmd,
        args = args
    })
    
    -- Wait for response
    local timer = os.startTimer(TIMEOUT)
    while true do
        local event, p1, p2, p3, p4 = os.pullEvent()
        
        if event == "modem_message" then
            local modemSide, senderChannel, replyChannel, message, distance = p1, p2, p3, p4, os.pullEvent()
            
            if type(message) == "table" and message.turtle_id == TURTLE_ID then
                os.cancelTimer(timer)
                return message.success, message.result
            end
        elseif event == "timer" and p1 == timer then
            return false, "Timeout - no response from turtle"
        end
    end
end

-- Command help
local function showHelp()
    print("Available commands:")
    print("  Movement: f/forward, b/back, u/up, d/down, tl/turnLeft, tr/turnRight")
    print("  Mining: dig, digUp, digDown")
    print("  Placing: place, placeUp, placeDown")
    print("  Combat: attack, attackUp, attackDown")
    print("  Inventory: select <slot>, refuel [amount]")
    print("  Special: tunnel <length>, status")
    print("  Other: help, exit")
    print("")
end

-- Main command loop
showHelp()

while true do
    write("> ")
    local input = read()
    
    if input == "exit" or input == "quit" then
        print("Exiting controller...")
        break
    elseif input == "help" or input == "?" then
        showHelp()
    else
        -- Parse command and arguments
        local parts = {}
        for part in input:gmatch("%S+") do
            table.insert(parts, part)
        end
        
        if #parts > 0 then
            local cmd = parts[1]
            local args = {}
            
            -- Convert numeric arguments
            for i = 2, #parts do
                local num = tonumber(parts[i])
                args[i-1] = num or parts[i]
            end
            
            print("Sending: " .. cmd .. "...")
            local success, result = sendCommand(cmd, table.unpack(args))
            
            if success then
                if result then
                    if type(result) == "table" then
                        print("Success:")
                        for k, v in pairs(result) do
                            print("  " .. k .. ": " .. tostring(v))
                        end
                    else
                        print("Success: " .. tostring(result))
                    end
                else
                    print("Success!")
                end
            else
                print("Failed: " .. tostring(result))
            end
        end
    end
    print("")
end