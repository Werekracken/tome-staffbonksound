-- Staff Bonk Sound
-- Swaps the melee hit sound of the base staves for a wooden bonk, without
-- replacing the game's own staves.lua.

local class = require "engine.class"

local STAVES_FILE = "/data/general/objects/staves.lua"
local BONK = {"actions/wk_bonk", pitch=0.8, vol=1.2}

-- Every staff copies BASE_STAFF's fields when it is defined, so patching
-- BASE_STAFF alone would miss the elm, ash, yew, ... staves defined in the
-- same file. Patch each staff that file just added. Staves defined in later
-- files (artifacts) inherit the patched BASE_STAFF.
class:bindHook("Entity:loadList", function(self, data)
	if data.file ~= STAVES_FILE then return end
	for i = data.first_add_index, data.last_add_index do
		local e = data.res[i]
		if e and e.subtype == "staff" and e.combat then
			e.combat.sound = table.clone(BONK)
		end
	end
end)
