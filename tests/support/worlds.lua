-- ToME's objects, loaded without and with the addon, in two versions:
--   simple()         a short imitation of how ToME loads objects and plays sounds, with a few made-up
--                    objects, for the unit tests
--   real(gamecode)   ToME's own code and all of its general objects, for the integration tests
-- Both run the same tests (cases/staff_sound.lua), so the imitation can't drift from the game without a
-- test failing. Each returns a world with:
--   before, after    the same objects in the same order, without and with the addon
--   play(sound)      whether ToME can play the sound

local engine = require "support.engine"

local M = {}

local FOLDER = "/data/general/objects/"

-- ToME looks for sounds in /data/sound, and adds the contents of the addon's overload folder to its own files.
local function soundExists(path)
	local f = io.open("overload"..path, "rb")
	if f then f:close() end
	return f ~= nil
end

--- newClass: returns a new class with bindHook and loadList.
local function newWorld(newClass, lib, play)
	local function load(class)
		return class:loadList(FOLDER.."objects.lua") -- it loads all the others
	end
	local modded = newClass()
	engine.loadAddon(modded, lib)
	return {before = load(newClass()), after = load(modded), play = play}
end

function M.simple()
	local lib = setmetatable({}, {__index = table})
	function lib.clone(t)
		local copy = {}
		for k, v in pairs(t) do copy[k] = v end
		return copy
	end

	local function sound() return {"actions/melee", pitch = 0.6} end
	local function objects(file, load, new)
		if file == FOLDER.."objects.lua" then
			load(FOLDER.."maces.lua")
			load(FOLDER.."staves.lua")
			load(FOLDER.."quest-artifacts.lua")
			load(FOLDER.."special-artifacts.lua")
		elseif file == FOLDER.."maces.lua" then
			new{name = "iron mace", subtype = "mace", combat = {dam = 12, sound = sound()}}
		elseif file == FOLDER.."staves.lua" then
			new{define_as = "BASE_STAFF", subtype = "staff", combat = {sound = sound(), sound_miss = sound()}}
			-- ToME has nothing like these two in this file, but another addon could add them.
			new{name = "staff without combat", subtype = "staff"}
			new{name = "walking stick", subtype = "mace", combat = {dam = 1, sound = sound()}}
			new{base = "BASE_STAFF", name = "elm staff", combat = {dam = 10}}
		elseif file == FOLDER.."quest-artifacts.lua" then
			-- Not based on the other staves. It's already in the list when staves.lua is loaded again.
			new{name = "Staff of Absorption", subtype = "staff", combat = {dam = 30}}
		elseif file == FOLDER.."special-artifacts.lua" then
			load(FOLDER.."staves.lua")
			new{base = "BASE_STAFF", name = "Telos Spire of Power", combat = {dam = 37}}
		end
	end

	local function newClass()
		local class, hooks = {}, {}
		function class:bindHook(name, f) hooks[name] = f end -- luacheck: ignore 212
		function class:loadList(file, _, res)
			res = res or {}
			local first = #res + 1
			objects(file, function(f) self:loadList(f, nil, res) end, function(e)
				local base = e.base and res[e.base]
				if base then
					e.base, e.subtype = nil, base.subtype
					for k, v in pairs(base.combat) do
						if e.combat[k] == nil then e.combat[k] = lib.clone(v) end
					end
				end
				res[#res+1] = e
				if e.define_as then res[e.define_as] = e end
			end)
			local hook = hooks["Entity:loadList"]
			if hook then hook(self, {file = file, res = res, first_add_index = first, last_add_index = #res}) end
			return res
		end
		return class
	end

	return newWorld(newClass, lib, function(sound_) return soundExists("/data/sound/"..sound_[1]..".ogg") end)
end

--- gamecode is support/gamecode.lua.
function M.real(gamecode)
	-- ToME's own additions to the table library, which its object loading and the addon use.
	local lib = setmetatable({}, {__index = table})
	local utils = gamecode.engine("engine/utils.lua")
	for _, name in ipairs{"clone", "merge", "mergeAppendArray"} do
		local source = assert(utils:match("\n(function table%."..name.."%(.-\nend)\n"), "ToME no longer defines table."..name)
		setfenv(assert(loadstring(source)), engine.env{table = lib})()
	end

	local entity, hooks = gamecode.engine("engine/Entity.lua"), gamecode.engine("engine/class.lua")
	local importBase = assert(entity:match("\nlocal (function importBase%(.-\nend)\n"), "ToME no longer defines importBase")

	local function newClass()
		local anything = setmetatable({}, {__index = function() return {} end})
		local env = engine.env{
			table = lib, colors = anything, _t = function(s) return s end,
			-- Resolvers fill in random details when an object is made, which is after loading.
			resolvers = setmetatable({}, {__index = function() return function() end end}),
			-- The object files use the modules they require only for the ids in them.
			require = function(name)
				return setmetatable({}, {__index = function(_, id)
					if name == "engine.Zone" then return function() end end
					return id
				end})
			end,
			fs = {exists = function() return true end}, -- gamecode fails if the file is missing
			loadfile = function(path) return loadstring(gamecode.tome(path:sub(2)), "="..path) end,
			entity_mod = false, -- loadList was given none
			game = {state = {getWorldArtifacts = function() return {} end}}, -- artifacts made during play
			rng = {table = function(t) return t[1] end},
			entities_load_functions = {}, _hooks = {hooks = {}, list = {}}, _current_hook_dir = false,
		}
		env._G = env -- the object files get their globals from ToME's _G
		setfenv(assert(loadstring(importBase)), env)()

		local class = gamecode.functions(entity, {"loadList"}, env)
		for name, f in pairs(gamecode.functions(hooks, {"bindHook", "triggerHook"}, env)) do class[name] = f end
		function class.new(t) return t end
		return class
	end

	local function play(sound)
		local source = setmetatable({}, {__index = function() return function() end end})
		local env = engine.env{
			fs = {exists = soundExists},
			core = {sound = {load = function() return {use = function() return source end} end}},
			config = {settings = {audio = {effects_volume = 100}}},
		}
		local player = gamecode.functions(gamecode.engine("engine/interface/GameSound.lua"), {"playSound"}, env)
		player.loaded_sounds, player.playing_sounds = {}, {}
		return player:playSound(sound) ~= nil
	end

	return newWorld(newClass, lib, play)
end

return M
