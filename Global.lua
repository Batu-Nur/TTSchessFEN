
--[[ The onLoad event is called after the game save finishes loading. --]]
function onLoad()
    all_objects = Global.getObjects()

    --- Cleanup remove all scripting zones
    for k,v in ipairs(all_objects) do
        if v.name == "ScriptingTrigger" then
            v.destruct()
        end
    end
    board_GUID = "55dcd7" --change to your own chessboard guid when using
    board = getObjectFromGUID(board_GUID) 
    zones = spawnScriptZones(board)
    
    Wait.time(function() getFEN(zones) end,4,-1)
end





--[[ The onUpdate event is called once per frame. --]]

function onUpdate()
    
end


--- returns string FEN REP of board given the zones of the board
function getFEN(zones) 
    fenStr =  ""
    conseq_empty = 0

    for n, zone in ipairs(zones) do
        local objects = zone.getObjects()[1]

        type = getPieceType(objects) 
     

        if(type == "?") then
            errormsg = "Unexpected obj AT SQR: " .. n
            log(errormsg) 
            break 
        end

        if(type == ".") then 
            conseq_empty = conseq_empty + 1
        else -- if any chess object
            if(conseq_empty > 0) then
                fenStr = fenStr .. conseq_empty
                conseq_empty = 0
            end
            fenStr = fenStr .. type
        end

        

        if(n % 8 == 0) then 
            if(conseq_empty > 0) then
                fenStr = fenStr .. conseq_empty
                conseq_empty = 0
            end
            fenStr = fenStr.."/"
        end
    end

    print(fenStr)
end

-- spawns and returns a table of scripting zones on top of the chessboard in a grid
function spawnScriptZones(board) 
    zones = {}
    for k, v in ipairs(board.getSnapPoints()) do
       
        zones[k] = spawnObject({
            type = "ScriptingTrigger",
            position = (v["position"] + Vector(1.85,2.5,1.5)),
        })
        zones[k].setName(k)
    end
    return zones
end

-- Returns the string FEN representation of (TTS) chesspiece  or "?" if not chesspiece 
function getPieceType(obj)
    
    if(obj == nil) then
        return "." -- empty
    end

    local c_tbl = {
        ["Chess_Bishop"] = {"B","b"},
        ["Chess_King"] = {"K","k"},
        ["Chess_Knight"] = {"N","n"},
        ["Chess_Pawn"] = {"P","p"},
        ["Chess_Queen"] = {"Q","q"},
        ["Chess_Rook"] = {"R","r"}
    }
    colorNum = 1 --white
    if(isBlackPiece(obj)) then
        colorNum = 2 
    end

    type = ""
    name = c_tbl[obj.name]
  
    if(name) then
        return (name[colorNum])
    else
        return "?" -- non chesss piece detected
    end

end


-- returns true if a black piece
function isBlackPiece(piece)
    if(piece == nil) then 
        print("WHATT???")
    end
    blackCol = Color(1,1,1,1)
    pieceCol = piece.getColorTint()
    return pieceCol:equals(blackCol)
end
