local mod = RegisterMod("Isaac's Pandemonium", 1);
local game = Game();
local hellquila = Isaac.GetItemIdByName("Hellquila");

function useHellquila(player)
    
end
mod:AddCallback(ModCallbacks.MC_PLACEHOLDER, useHellquila())
