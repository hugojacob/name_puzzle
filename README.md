# Toddler-Safe Name Puzzle

[![Open in 3D Viewer](https://img.shields.io/badge/3D_Viewer-OpenSCAD_WASM-blue?logo=openscad)](https://hugojacob.github.io/openscad-viewer/?repo=hugojacob/name_puzzle&file=name_puzzle.scad)

A parametric OpenSCAD single-line name puzzle designed with rounded, smooth edges for toddlers and sized to fit in one piece on a standard 22 cm (`220 × 220 mm`) 3D printer bed.

**[Interact, Type Any Name & Download STL in 3D (Browser WebAssembly)](https://hugojacob.github.io/openscad-viewer/?repo=hugojacob/name_puzzle&file=name_puzzle.scad)**

![Assembly Preview](preview_assembly.png)
![Board Preview](preview_board.png)

## Design Highlights

- **Customizable single-line name:** Defaults to `NAME` and auto-scales any uppercase name to fit within `218 mm` (under 22 cm) in one piece.
- **No sharp edges:**
  - Chunky `Arial Rounded MT Bold` lettering with softened 2D corners
  - Smooth circular top fillet + 45° printable bottom bevel (zero supports needed)
  - Flared funnel rim on every pocket + toddler-friendly clearance
  - Large rounded outer board corners (`15 mm` radius)
  - Small inner islands inside `A`, `R`, `P`, and `B` pockets removed so no fragile nubs can snap off
- **Easy to grasp:** Letters are `16 mm` thick and protrude `8.5 mm` above the `7.5 mm` pockets (no small breakable peg knobs).

> **Safety Note:** For longer names scaled into a single 22 cm line, narrower letters may be smaller in cross-section than the `31.7 mm` CPSC/EN-71 small-parts cylinder for children under 3. Supervise play with young toddlers, or increase `letter_height` in `name_puzzle.scad` for extra bulk.

## Generating STLs

```bash
# Generate board.stl and letters.stl for the default word ("NAME")
make

# Generate for a custom name
make WORD=ALICE

# Generate individual targets
make board WORD=ALICE
make letters WORD=ALICE

# Render preview PNGs
make previews WORD=ALICE

# Override OpenSCAD path if installed elsewhere
make OPENSCAD=openscad
```

## Files

- `name_puzzle.scad` — Parametric OpenSCAD source
- `Makefile` — Build targets for STLs and previews
- `preview_assembly.png`, `preview_board.png` — Rendered previews

Pre-generated watertight STL files (`board.stl` and `letters.stl`) for the default `NAME` puzzle are available on the [Releases](https://github.com/hugojacob/name_puzzle/releases) page, or can be built locally for any name with `make`.

## License

This project is licensed under the [MIT License](LICENSE).
