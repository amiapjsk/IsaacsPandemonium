local mod = RegisterMod("Isaac's Pandemonium", 1);
local game = Game();
local hellmouth = Isaac.GetItemIdByName("Hellmouth");
local roomRadius = 2;

local playerItemCounts = {};

-- Offsets from a room's top-left GridIndex for each RoomShape
local SHAPE_OFFSETS = {
    [RoomShape.ROOMSHAPE_1x1] = { {0, 0} },
    [RoomShape.ROOMSHAPE_IH]  = { {0, 0} },
    [RoomShape.ROOMSHAPE_IV]  = { {0, 0} },
    [RoomShape.ROOMSHAPE_1x2] = { {0, 0}, {0, 1} },
    [RoomShape.ROOMSHAPE_IIV] = { {0, 0}, {0, 1} },
    [RoomShape.ROOMSHAPE_2x1] = { {0, 0}, {1, 0} },
    [RoomShape.ROOMSHAPE_IIH] = { {0, 0}, {1, 0} },
    [RoomShape.ROOMSHAPE_2x2] = { {0, 0}, {1, 0}, {0, 1}, {1, 1} },
    [RoomShape.ROOMSHAPE_LTL] = { {1, 0}, {0, 1}, {1, 1} }, -- Missing top-left
    [RoomShape.ROOMSHAPE_LTR] = { {0, 0}, {0, 1}, {1, 1} }, -- Missing top-right
    [RoomShape.ROOMSHAPE_LBL] = { {0, 0}, {1, 0}, {1, 1} }, -- Missing bottom-left
    [RoomShape.ROOMSHAPE_LBR] = { {0, 0}, {1, 0}, {0, 1} }, -- Missing bottom-right
};

local function GetRoomTiles(roomDesc)
    local baseIndex = roomDesc.GridIndex;
    if baseIndex < 0 or roomDesc.Data == nil then
        return {};
    end

    local bx = baseIndex % 13;
    local by = math.floor(baseIndex / 13);
    local offsets = SHAPE_OFFSETS[roomDesc.Data.Shape] or { {0, 0} };

    local tiles = {};
    for _, offset in ipairs(offsets) do
        tiles[#tiles + 1] = { x = bx + offset[1], y = by + offset[2] };
    end
    return tiles;
end

local function GetMinTileDistance(tilesA, tilesB)
    local minDist = math.huge;
    for _, a in ipairs(tilesA) do
        for _, b in ipairs(tilesB) do
            local dist = math.abs(a.x - b.x) + math.abs(a.y - b.y);
            if dist < minDist then
                minDist = dist;
            end
        end
    end
    return minDist;
end

function mod:RevealNearbyRooms()
    local ownsItem = false;
    for i = 0, game:GetNumPlayers() - 1 do
        if Isaac.GetPlayer(i):HasCollectible(hellmouth) then
            ownsItem = true;
            break;
        end
    end

    if not ownsItem then return end

    local level = game:GetLevel();
    local current = level:GetCurrentRoomDesc();
    if not current or current.Data == nil then return end

    local currentTiles = GetRoomTiles(current);
    if #currentTiles == 0 then return end

    local rooms = level:GetRooms();
    for i = 0, rooms.Size - 1 do
        local room = rooms:Get(i);
        if room.Data ~= nil and room.GridIndex >= 0 then
            local roomType = room.Data.Type;
            local isSecret = roomType == RoomType.ROOM_SECRET
                or roomType == RoomType.ROOM_SUPERSECRET
                or roomType == RoomType.ROOM_ULTRASECRET;

            if not isSecret then
                local targetTiles = GetRoomTiles(room);
                if GetMinTileDistance(currentTiles, targetTiles) <= roomRadius then
                    -- Show room outline without forcing the icon flag (1 << 2)
                    room.DisplayFlags = (room.DisplayFlags | (1 << 0)) & ~(1 << 2);
                end
            end
        end
    end

    level:UpdateVisibility();
end

function mod:OnPlayerUpdate(player)
    local index = player:GetPlayerIndex();
    local currentCount = player:GetCollectibleNum(hellmouth);
    local previousCount = playerItemCounts[index] or 0;

    if currentCount > previousCount then
        mod:RevealNearbyRooms();
    end

    playerItemCounts[index] = currentCount;
end

function mod:OnGameStarted()
    playerItemCounts = {};
end

mod:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, mod.RevealNearbyRooms);
mod:AddCallback(ModCallbacks.MC_POST_PEFFECT_UPDATE, mod.OnPlayerUpdate);
mod:AddCallback(ModCallbacks.MC_POST_GAME_STARTED, mod.OnGameStarted);
