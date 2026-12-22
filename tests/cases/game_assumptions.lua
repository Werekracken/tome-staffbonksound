-- What the addon takes for granted about ToME and staff_sound.lua doesn't cover. Runs in the
-- integration suite only, and fails where the game isn't installed. Run it after every ToME update.

local lu = require "vendor.luaunit"
local gamecode = require "support.gamecode"

local tests = {}

function tests.test_a_hit_plays_the_weapons_combat_sound()
	gamecode.need()
	local attack = gamecode.source(gamecode.tome("mod/class/interface/Combat.lua"), "attackTarget")
	lu.assertStrContains(attack, "if hit and not sound then sound = combat.sound")
	lu.assertStrContains(attack, "game:playSoundNear(self, sound)")
end

return tests
