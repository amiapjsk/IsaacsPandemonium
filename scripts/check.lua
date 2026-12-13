local mod = RegisterMod("Isaac's Pandemonium", 1);
local game = Game();
local check = Isaac.GetItemIdByName("Check");
local rangeIncrease = 2 * 40;

function mod:useCheck (_,_,player)
    player:GetData().roomRangeBoost = true;
    player:AddCacheFlags(CacheFlag.CACHE_RANGE);
    player:EvaluateItems();
    return{Discharge = true, Remove = false, ShowAnim = true};
end
mod:AddCallback(ModCallbacks.MC_USE_ITEM, mod.useCheck, check);

function mod:EvaluateRange(player, useFlag)
    if useFlag == CacheFlag.CACHE_RANGE and player:GetData().roomRangeBoost
    then
        player.TearRange = player.TearRange + rangeIncrease;
    end
end
mod:AddCallback(ModCallbacks.MC_EVALUATE_CACHE, mod.EvaluateRange);

function mod:ClearRoomBoost()
    for i = 0, game:GetNumPlayers() - 1 do
        local player = Isaac.GetPlayer(i);
        local data = player:GetData();
    
        if data.roomRangeBoost then
        data.roomRangeBoost = false;
        player:AddCacheFlags(CacheFlag.CACHE_RANGE);
        player:EvaluateItems();
        end
    end
end
mod:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, mod.ClearRoomBoost);

