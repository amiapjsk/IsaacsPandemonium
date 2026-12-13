local mod = RegisterMod("Isaac's Pandemonium", 1);
local game = Game();
local check = Isaac.GetItemIdByName("Check");
local rangeIncrease = 2 * 40;

function mod:useCheck (_,_,player, useFlags)
    local data = player:GetData();
    data.roomRangeBoostCount = (data.roomRangeBoostCount or 0) +1;
    player:AddCacheFlags(CacheFlag.CACHE_RANGE);
    player:EvaluateItems();
    local isCarBattery = (useFlags & UseFlag.USE_CARBATTERY) ~= 0;
    return {Discharge = true, Remove = false, ShowAnim = not isCarBattery};
end
mod:AddCallback(ModCallbacks.MC_USE_ITEM, mod.useCheck, check);

function mod:EvaluateRange(player, useFlag)
    local count = player:GetData().roomRangeBoostCount or 0;
    if(useFlag & CacheFlag.CACHE_RANGE) ~= 0 and count > 0 then
        player.TearRange = player.TearRange + (rangeIncrease * count);
    end
end
mod:AddCallback(ModCallbacks.MC_EVALUATE_CACHE, mod.EvaluateRange);

function mod:ClearRoomBoost()
    for i = 0, game:GetNumPlayers() - 1 do
        local player = Isaac.GetPlayer(i);
        local data = player:GetData();
    
        if(data.roomRangeBoostCount or 0) > 0 then
        data.roomRangeBoostCount = 0;
        player:AddCacheFlags(CacheFlag.CACHE_RANGE);
        player:EvaluateItems();
        end
    end
end
mod:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, mod.ClearRoomBoost);

