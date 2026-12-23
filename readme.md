# Staff Bonk Sound

- [Staff Bonk Sound](#staff-bonk-sound)
  - [Testing](#testing)
  - [AI disclosure](#ai-disclosure)
  - [License](#license)
  - [Changelog](#changelog)

---

This addon for [Tales of Maj'Eyal](https://te4.org/) adds a wooden bonk sound to melee hits when using a staff. That's all this addon does. Really, that's it. It's dumb.

[Download](https://te4.org/games/addons/tome/staffbonksound)

## Testing

See [TESTING.md](TESTING.md) for how the addon is tested and how to run the checks.

## AI disclosure

Sometimes AI assistance is used for code and documentation, but not for art or audio.

## License

The code is licensed under the [GNU GPL v3](LICENSE), the same license as ToME's.

## Changelog

v1.0.1
Change the sound with a load hook instead of replacing the whole staves.lua, so game updates to staves are kept and other addons that change staves do not conflict.
Update for ToME 1.7.6.

v1.0.0
Initial release
