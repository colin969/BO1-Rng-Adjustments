require("ui.t6.lobby.lobbymenubuttons_og")

require( "lua.Shared.LobbyData" )
require( "ui_mp.T6.Menus.CACUtility" )

Engine.SetDvar("scr_firstGumFree", 1)

Engine.GetRank = function()
    return 1000
end

Engine.GetRankDisplayLevel = function()
    return 1
end

Engine.IsItemLocked = function()
    return false
end

Engine.IsItemLockedForAll = function()
    return false
end

Engine.IsItemLockedForRank = function()
    return false
end

Engine.IsItemPurchasedFromBuffer = function()
    return true
end

Engine.IsItemPurchased = function()
    return true
end

Engine.IsItemOptionLocked = function()
	return false
end

Engine.IsLootItemUnlockedByPreRequisites = function()
	return true
end

Engine.IsAttachmentLockedInWeaponBuildKits = function()
	return false
end

Engine.IsAttachmentSlotLocked = function()
	return false
end

Engine.IsItemAttachmentLocked = function()
	return false
end

Engine.GetItemUnlockPLevel = function()
	return 0
end

Engine.GetItemUnlockLevel = function()
	return 0
end
	
CoD.LobbyButtons.ZM_BUILD_KITS = {
	stringRef = "MENU_WEAPON_BUILD_KITS_CAPS",
	action = OpenWeaponBuildKits,
	customId = "btnWeaponBuildKits",
	newBreadcrumbFunc = Gunsmith_AnyNewWeaponsOrAttachments,
	starterPack = CoD.LobbyButtons.STARTERPACK_UPGRADE
}