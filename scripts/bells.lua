local mod = RegisterMod("Isaac's Pandemonium'", 1);
local game = Game();
local bells = Isaac.GetItemIdByName("Bells of Confusion");
local charmLength = 900;
local charmChance = 0.5;

function mod:useBells(_,rng,player, useFlags)
    if(useFlags & UseFlag.USE_CARBATTERY) ~= 0 then
        return{Discharge = false, Remove = false, ShowAnim = false};
    end
    if rng:RandomFloat()  < charmChance then
        for _, entity in ipairs(Isaac.GetRoomEntities()) do
            local npc = entity:ToNPC();
            if npc and npc:IsActiveEnemy() and not npc:HasEntityFlags(EntityFlag.FLAG_FRIENDLY) then
                npc:AddCharmed(EntityRef(player), charmLength);
            end
        end
    end
    return {Discharge = true, Remove = false, ShowAnim = true};
end
mod:AddCallback(ModCallbacks.MC_USE_ITEM, mod.useBells, bells);