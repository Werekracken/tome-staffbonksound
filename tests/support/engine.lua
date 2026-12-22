-- The few pieces of ToME that the addon's files need in order to load outside the game.
-- Keep it small: anything that needs ToME's own rules belongs in worlds.lua, where the same tests also
-- run on ToME's own code.

local M = {}

--- An environment for addon and game files. Using a global that is neither standard Lua nor in
-- stubs is an error, so a missing stub fails loudly instead of acting as nil.
function M.env(stubs)
	stubs.print = function() end -- ToME prints to the game's log
	return setmetatable(stubs, {__index = function(_, name)
		local value = _G[name]
		if value == nil then error("the tests have no stub for the global '"..tostring(name).."'", 2) end
		return value
	end})
end

--- Load the addon as ToME does: init.lua says which folders to use, and hooks/load.lua adds its hook.
-- class is what the addon gets from require "engine.class". lib is the table library with ToME's additions.
function M.loadAddon(class, lib)
	local init = {}
	setfenv(assert(loadfile("init.lua")), init)()
	-- ToME ignores a folder that init.lua doesn't turn on, without any error.
	assert(init.hooks, "init.lua doesn't turn on hooks, so the addon does nothing")
	assert(init.overload, "init.lua doesn't turn on overload, so ToME can't find the bonk sound")
	setfenv(assert(loadfile("hooks/load.lua")), M.env{
		table = lib,
		require = function(name)
			return name == "engine.class" and class or error("module '"..name.."' not found (no stub)", 2)
		end,
	})()
end

return M
