long_name = "Staff Bonk Sound"
short_name = "staffbonksound"
for_module = "tome"
version = {1,7,6}
addon_version = {1,0,1}
weight = 2000
author = {"Werekracken"}
tags = {"staff", "bonk", "sound"}
homepage = "https://te4.org/user/102798/addons"
description = [[Adds a wooden bonk sound to melee hits when using a staff. That's all this addon does. Really, that's it. It's dumb.

https://github.com/Werekracken/tome-staffbonksound

---Changelog
v1.0.1
Change the sound with a load hook instead of replacing the whole staves.lua, so game updates to staves are kept and other addons that change staves do not conflict.
Update for ToME 1.7.6.

v1.0.0
Initial release
]]
overload = true -- only adds the bonk sound; no game files are replaced
superload = false
hooks = true
data = false
