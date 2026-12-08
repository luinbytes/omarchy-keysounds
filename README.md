# Key Sounds

An Omarchy shell plugin that plays a keyswitch sample or an osu! hitsound on every key pulse.

![Key Sounds settings popup](preview.png)

- 13 keyswitch packs (press and release samples) and 8 osu! packs.
- Bar button: left click opens the settings, right click turns the sounds on or off.
- Settings are kept in `~/.config/omarchy/lu.keysounds.json`.

## Install

```bash
omarchy plugin add https://github.com/luinbytes/omarchy-keysounds --enable
omarchy bar put lu.keysounds --section right
```

Needs `python3` and read access to `/dev/input` (membership of the `input` group). The settings popup says so when access is missing.

## Pulses, not keys

The plugin never learns which key was pressed. `pulse.py` reads the input devices and prints only `d` (a key went down) or `u` (a key came up). The event code is used once, to tell a keyboard key from a mouse or gamepad button, and is then dropped: it is not printed, stored or sent anywhere. The helper runs only while sounds are on.

Anything else can send pulses too:

```bash
omarchy-shell lu.keysounds pulse
omarchy-shell lu.keysounds release
omarchy-shell lu.keysounds toggle
```

## Sound credits

- Keyswitch samples: [kbsim](https://github.com/tplai/kbsim) by Thomas Lai, MIT.
- osu! sounds (Argon Pro and Argon hitsounds, legacy hitsounds and menu click, typing): [osu-resources](https://github.com/ppy/osu-resources) by ppy Pty Ltd, CC BY-NC 4.0. Non-commercial use only.
- osu! Bubble: sample supplied by the user from an osu! skin; source and licence unknown, personal use only.

All samples were converted to WAV with leading silence trimmed. Each pack is levelled to the same loudness (loudest 100 ms, K-weighted, about -33 dB) with peaks at or below -9 dBFS, and given a 1 ms fade-in and a 3 ms fade-out where a sample started or stopped mid-wave. The osu! Bubble sample was clipped; its flattened peaks were rebuilt by cubic-spline interpolation before levelling. Every sound has at least three variants so repeated keys do not sound identical: single-sample osu! packs and the single keyswitch release sample are also carried pitched about 4.5% down and up.

## License

The code is MIT licensed, see [LICENSE](LICENSE). The samples in `sounds/` are not covered by it: they keep the licences listed under Sound credits.
