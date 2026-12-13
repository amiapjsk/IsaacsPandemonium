local mod = RegisterMod("Isaac's Pandemonium", 1);
local game = Game();
local doublefist = Isaac.GetItemIdByName("Double Fist");

function mod:useDoubleFist (_,_,player,useFlags)
    local data = player:GetData();
    data.doubleTearCount = (data.doubleTearCount or 0) + 1;
    player:AddCollectible(CollectibleType.COLLECTIBLE_20_20, 0, false);
    player:RemoveCostume(Isaac:GetItemConfig():GetCollectible(CollectibleType.COLLECTIBLE_20_20));
    player:AddCacheFlags(CacheFlag.CACHE_DAMAGE);
    player:EvaluateItems();
    local isCarBattery = (useFlags & UseFlag.USE_CARBATTERY) ~= 0;
    return{Discharge = true, Remove = false, ShowAnim = not isCarBattery};
end
mod:AddCallback(ModCallbacks.MC_USE_ITEM, mod.useDoubleFist, doublefist);

function mod:revertDamageFrom2020(player,cacheFlag)
    local count = player:GetData().doubleTearCount or 0;
    if(cacheFlag & CacheFlag.CACHE_DAMAGE) ~= 0 and count > 0 then
        player.Damage = player.Damage / 0.8;
    end
end
mod:AddCallback(ModCallbacks.MC_EVALUATE_CACHE, mod.revertDamageFrom2020, CacheFlag.CACHE_DAMAGE);
function mod:clearDoubleFist()
    for i = 0, game:GetNumPlayers() - 1 do
        local player = Isaac.GetPlayer(i);
        if player then
            local data = player:GetData();
            local count = data.doubleTearCount or 0;

            if count > 0 then
                for _ = 1, count do
                    player:RemoveCollectible(CollectibleType.COLLECTIBLE_20_20, true);
                end
                data.doubleTearCount = 0;

                player:AddCacheFlags(CacheFlag.CACHE_DAMAGE);
                player:EvaluateItems();
            end
        end
    end
end
mod:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, mod.clearDoubleFist);