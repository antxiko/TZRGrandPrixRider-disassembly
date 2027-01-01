# TZR Grand Prix Rider - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **TZR Grand Prix Rider** (ASCII, 1986) for the MSX, a 32 KB cartridge.

- **100 %** of the binary explained: 20,818 bytes of code and 11,950 of named data; not one byte unassigned.
- **42.9 %** of the instructions commented, 811 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The nine circuits drawn, with their passwords: [THE CIRCUITS](docs/THE-CIRCUITS.md).
- The circuit missing from the selection screen and other hidden things: [SECRETS](docs/SECRETS.md).
- Every picture and sound comes from reading the ROM or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/TZRGrandPrixRider-disassembly/>
(in Spanish: <https://antxiko.github.io/TZRGrandPrixRider-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `tzr.rom` (sha1 `f3c0c1f0...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
