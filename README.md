# Spice Jar Stand

3D-printable organizer for rectangular spice jars (2.375" square base).

## Specifications

- **Phase 1:** Single row, 5 jars
- **Jar size:** 2.375" × 2.375" × 5" tall
- **Dimensions:** 13.45" × 2.82" × 2"
- **Design:** Three-sided pockets with rounded top edges

## Usage

1. Open `spice-jar-stand.scad` in OpenSCAD
2. Press F5 to preview or F6 to render
3. Adjust parameters at top of file if needed
4. Export STL via File → Export → Export as STL
5. Pre-rendered STL available in repository (`spice-jar-stand.stl`)

## Print Settings

### Recommended Settings
- **Layer height:** 0.2mm (0.15mm for smoother curves)
- **Infill:** 15-20% (sufficient for structural integrity)
- **Wall count:** 3-4 perimeters
- **Support:** None required (design is support-free)
- **Orientation:** Print as-is, bottom face down
- **Material:** PLA, PETG, or ABS

### Estimated Print
- **Time:** ~8-12 hours (varies by printer)
- **Material:** ~150-200g filament

### First Print Tips
1. Measure actual jar dimensions (may vary from 2.375")
2. If fit is wrong, adjust `jar_width`/`jar_depth` and `fit_clearance` in `.scad` file
3. Consider printing a single-pocket test piece first
4. Clean up any elephant's foot on the bottom if present

## Design Documentation

See `docs/superpowers/specs/2026-05-19-spice-jar-stand-design.md` for complete specifications.

## Phase 2

Multi-tier expansion (3-4 rows) planned after Phase 1 validation.
