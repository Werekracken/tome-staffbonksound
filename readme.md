# Staff Bonk Sound

- [Staff Bonk Sound](#staff-bonk-sound)
  - [Packaging](#packaging)
  - [Changelog](#changelog)

---

This addon for [Tales of Maj'Eyal](https://te4.org/) adds a wooden bonk sound to melee hits when using a staff. That's all this addon does. Really, that's it. It's dumb.

[Download](https://te4.org/games/addons/tome/staffbonksound)

## Packaging

Build the `.teaa` from the repository with `git archive`. Files used only for development (`.github/`, `.luacheckrc`, `readme.md` and so on) are left out by `.gitattributes`.

```sh
git archive --format=zip -o tome-staffbonksound.teaa HEAD
```

## Changelog

v1.0.1
Change the sound with a load hook instead of replacing the whole staves.lua, so game updates to staves are kept and other addons that change staves do not conflict.
Update for ToME 1.7.6.

v1.0.0
Initial release
