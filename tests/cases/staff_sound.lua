-- Which objects get the bonk sound, and that ToME can play it. Runs in both suites: on an imitation of
-- how ToME loads objects (unit) and on ToME's own code and objects (integration). See support/worlds.lua.

local lu = require "vendor.luaunit"

-- Every load makes new functions, so they can't be compared. Neither can they change here.
local function withoutFunctions(value)
	if type(value) == "function" then return "function" end
	if type(value) ~= "table" then return value end
	local copy = {}
	for k, v in pairs(value) do copy[k] = withoutFunctions(v) end
	return copy
end

local function nameOf(e) return e.name or e.define_as end

-- The staves the addon is for: those with a hit sound of their own or from the base staff. ToME's Staff of
-- Absorption, a quest item, has none.
local function isStaff(e) return e.subtype == "staff" and e.combat and e.combat.sound end

--- newWorld: returns a new world from support/worlds.lua.
return function(newWorld)
	local tests = {}

	function tests.test_staves_bonk_and_nothing_else_changes()
		local world = newWorld()
		local bonking = {}
		lu.assertEquals(#world.after, #world.before)
		for i, before in ipairs(world.before) do
			local after, expected = withoutFunctions(world.after[i]), withoutFunctions(before)
			if isStaff(before) then
				lu.assertStrContains(after.combat.sound[1], "bonk")
				expected.combat.sound = after.combat.sound
				bonking[nameOf(before)] = true
			end
			lu.assertEquals(after, expected, nameOf(before))
		end
		-- The base staff, one made from it in the same file, and an artifact made from it in a later file.
		for _, name in ipairs{"BASE_STAFF", "elm staff", "Telos Spire of Power"} do
			lu.assertTrue(bonking[name], name.." isn't among the staves")
		end
	end

	function tests.test_each_staff_has_its_own_copy_of_the_sound()
		local seen = {}
		for _, e in ipairs(newWorld().after) do
			if isStaff(e) then
				lu.assertNil(seen[e.combat.sound], nameOf(e).." shares its sound with another staff")
				seen[e.combat.sound] = true
			end
		end
	end

	function tests.test_the_bonk_can_be_played()
		local world = newWorld()
		lu.assertTrue(world.play(world.after.BASE_STAFF.combat.sound))
		lu.assertFalse(world.play{"actions/no_such_sound"})
	end

	return tests
end
