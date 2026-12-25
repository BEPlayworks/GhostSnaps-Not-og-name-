# BeamShot

A stand-alone demo. The photographer fires a beam of light from the camera, the view follows it through the zones, it hits a ghost, and the ghost is revealed. DEV-1 asked for it and chose the reference video it follows. It is not part of DEV 4.

## Watch it

- `BeamShot-v2.mp4`: long shot, 6120 studs, Golden Ghost King
- `BeamShot-v2-short-distance.mp4`: short shot, 560 studs, Sugar Queen

On GitHub, open a video and use the download button if it does not play in the page.

## Try it

Open `BeamShot.rbxlx` in Roblox Studio, press Play, then press SHOOT!

## Files

| File | What it does |
|---|---|
| `BeamShot.client.lua` | The animation, camera moves and screen text |
| `Cast.lua` | Photographer, camera and ghosts |
| `World.lua` | 21 zones, props, gates and the start plaza |
| `Kit.lua` | Smooth shapes and stud textures, all made in code |
| `v1-code/` | The first version, code and place only |

The place file already contains the four scripts. The `.lua` files are copies for reading and comparing.

## Not done

- Not connected to the real shoot button, aim or ghosts. It has three set shots.
- Distance, coins, odds and rarities are placeholders.
- Sound is only in the videos, not in the place file.
- Ghost faces do not change, and there is no motion blur.
- Not tested on a phone or with two players.
- In a published game, the code-made shapes need "Enable Mesh / Image" turned on in the Creator Dashboard.
