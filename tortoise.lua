-- Remote Control Turtle Program
-- Run this on the turtle (tortoise, ID 23)

local CONTROLLER_ID = nil  -- Will accept commands from any computer

print("FYI this should run on the turtle!")
-- Find and open the wireless modem
local modem = peripheral.find("modem")
if not modem then
    error("No modem found! Please attach a wireless modem.")
end

if not modem.isWireless() then
    error("Modem is not wireless! Please use a wireless modem.")
end

modem.open(23)  -- Open channel matching turtle ID
print("Turtle remote control active")
print("Listening on channel 23...")
print("Turtle ID: " .. os.getComputerID())

-- Command execution function
local function executeCommand(cmd, args)
    if cmd == "forward" or cmd == "f" then
        return turtle.forward()
    elseif cmd == "back" or cmd == "b" then
        return turtle.back()
    elseif cmd == "up" or cmd == "u" then
        return turtle.up()
    elseif cmd == "down" or cmd == "d" then
        return turtle.down()
    elseif cmd == "turnLeft" or cmd == "tl" then
        return turtle.turnLeft()
    elseif cmd == "turnRight" or cmd == "tr" then
        return turtle.turnRight()
    
    elseif cmd == "dig" then
        return turtle.dig(args[1])
    elseif cmd == "digUp" then
        return turtle.digUp(args[1])
    elseif cmd == "digDown" then
        return turtle.digDown(args[1])
    
    elseif cmd == "place" then
        return turtle.place(args[1])
    elseif cmd == "placeUp" then
        return turtle.placeUp(args[1])
    elseif cmd == "placeDown" then
        return turtle.placeDown(args[1])
    
    elseif cmd == "attack" then
        return turtle.attack(args[1])
    elseif cmd == "attackUp" then
        return turtle.attackUp(args[1])
    elseif cmd == "attackDown" then
        return turtle.attackDown(args[1])
    
    elseif cmd == "select" then
        return turtle.select(args[1])
    elseif cmd == "getItemCount" then
        return true, turtle.getItemCount(args[1])
    elseif cmd == "getFuelLevel" then
        return true, turtle.getFuelLevel()
    elseif cmd == "refuel" then
        return turtle.refuel(args[1])
    
    elseif cmd == "tunnel" then
        -- Tunnel forward: dig, move, dig up, dig down
        local length = args[1] or 1
        for i = 1, length do
            turtle.dig()
            if not turtle.forward() then
                return false, "Blocked at " .. i
            end
            turtle.digUp()
            turtle.digDown()
        end
        return true, "Tunneled " .. length .. " blocks"
    
    elseif cmd == "status" then
        local fuel = turtle.getFuelLevel()
        local slot = turtle.getSelectedSlot()
        return true, {fuel = fuel, slot = slot, id = os.getComputerID()}
    
    else
        return false, "Unknown command: " .. cmd
    end
end

-- Main loop
while true do
    local event, modemSide, senderChannel, replyChannel, message, senderDistance = os.pullEvent("modem_message")
    
    if type(message) == "table" and message.cmd then
        print("Received: " .. message.cmd)
        
        local success, result = executeCommand(message.cmd, message.args or {})
        
        -- Send response back
        modem.transmit(replyChannel, 23, {
            success = success,
            result = result,
            turtle_id = os.getComputerID()
        })
        
        if success then
            print("  Success" .. (result and (": " .. tostring(result)) or ""))
        else
            print("  Failed: " .. tostring(result))
        end
    end
end