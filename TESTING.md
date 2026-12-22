# Testing

How this addon is tested and why. The approach comes from the [Gnomes addon](https://github.com/Werekracken/tome-gnomes/blob/main/TESTING.md), which also explains how to use it in other Tales of Maj'Eyal (ToME) addons.

## Intent

The most coverage and impact from a small number of tests. This is a small addon, so a handful is plenty.

- **Test behavior:** staves bonk, ToME can play the sound, and no other object changes.
- **Don't test data:** the bonk's pitch and volume are a matter of taste.
- **Leave to playtesting:** how it sounds.

## Running the checks

Run them before committing **and after every ToME update**.

| Check | What it catches | Windows | Linux | CI (Linux) |
|---|---|---|---|---|
| Luacheck | Typos in names, unused code | Yes | Yes | Yes |
| Unit tests | Bugs in the addon's own logic | Yes | Yes | Yes |
| Integration tests | ToME changing something the addon relies on | Yes, needs ToME | No | No |

### Windows

Install LuaJIT with `winget install DEVCOM.LuaJIT`, and put [`luacheck.exe`](https://github.com/lunarmodules/luacheck/releases) in a folder on your PATH. Then this runs everything:

```powershell
powershell -ExecutionPolicy Bypass -File ./Tools/Check.ps1
```

The integration tests look for ToME in the default Steam folder. If yours is elsewhere, set `TOME_DIR` to the folder that contains `t-engine.exe`. If ToME isn't found, they fail. Without the game, add `-SkipIntegration` to run everything else.

### Linux

Install LuaJIT and Luacheck, for example from your distribution's packages or LuaRocks. Then, from the repo's root folder:

```bash
luacheck .
luajit tests/run.lua unit
```

The integration tests are Windows only: `tests/support/gamecode.lua` uses Windows paths and Windows' own `tar`.

## Approach

**Load the real addon files.** `tests/support/engine.lua` runs `init.lua` and `hooks/load.lua` with small stand-ins for what they expect from ToME. Using a global with no stub is an error, not a silent `nil`.

**Run the same tests twice.** The danger with stubs is that ToME changes, they don't, and the tests keep passing. So the tests in `tests/cases/staff_sound.lua` are written once and run on two worlds from `tests/support/worlds.lua`:

- `simple` (unit): a short imitation of how ToME loads objects, with a few made-up objects.
- `real` (integration): ToME's own code for loading objects, running hooks and playing sounds, with the objects its general `objects.lua` loads.

Each world loads the objects without and with the addon, and the tests compare the two. `tests/cases/game_assumptions.lua` checks the one remaining thing the addon takes for granted: that a hit plays the weapon's `combat.sound`.

**Read the game's files, don't start the game.** ToME's archives (`.team`, `.teae`) are zip files. `tests/support/gamecode.lua` reads single files from them with Windows' own `tar`, and can compile individual ToME functions to run in a test. No game code is copied into this repo.

**Fail quickly, and say what broke.** LuaUnit's own text checks, such as `assertStrContains`, put the whole text in the message, and can take minutes to report a failure in a large file. Checks on ToME's text use `gamecode.assertHas` instead, which names only the missing part.

## Decisions

| Decision | Why |
|---|---|
| LuaJIT, not Lua 5.3 or later | ToME embeds LuaJIT 2.0.2 (Lua 5.1). Lua 5.3 and later accept code that breaks in the game. |
| LuaUnit, not busted | LuaUnit is one Lua file, kept in `tests/vendor`. busted needs LuaRocks and compiled modules, which is awkward on Windows. |
| Integration tests don't run on CI | They need ToME, which can't be put on a public server. |
| Integration tests fail, not skip, when ToME isn't found | A check that quietly didn't run looks the same as one that passed. |
| `tests/`, `Tools/` and this file stay out of the released addon | Players don't need them. ToME loads only `init.lua`, `hooks` and `overload`, so copy just those. |

## Adding a test

1. Add it to `tests/cases/staff_sound.lua`, and it runs in both suites. For something ToME's files must contain, add to `tests/cases/game_assumptions.lua` and check it with `gamecode.assertHas`. Put a new test file in `tests/cases`, say at the top which suites it runs in, and add it to them in `tests/run.lua`.
2. If it needs a new stub, keep it to a few lines, and use ToME's real function in `real`.
3. **Break the addon on purpose and check that the test fails** quickly, with a message that says what broke. For a bug fix, check that it fails without the fix.

If an integration test fails after a ToME update and the unit tests still pass, ToME has changed something the addon or the `real` world relies on. Fix the addon or the stub, update `simple` to match, then playtest.
