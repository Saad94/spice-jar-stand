# Spice Jar Stand Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a parametric OpenSCAD model for a 3D-printable single-row spice jar stand holding 5 rectangular jars with three-sided pockets and rounded top edges.

**Architecture:** Single OpenSCAD file with parameters section, reusable pocket module, and main assembly. Uses difference() to carve pockets from solid base with rounded edges. All dimensions parametric for easy adjustment.

**Tech Stack:** OpenSCAD 2021.01+ (or latest stable)

---

## File Structure

- **Create:** `spice-jar-stand.scad` - Main OpenSCAD model with parameters, modules, and assembly
- **Create:** `.gitignore` - Ignore STL exports and OpenSCAD backups
- **Create:** `README.md` - Basic instructions for opening and rendering the model

---

### Task 1: Project Setup

**Files:**
- Create: `.gitignore`
- Create: `README.md`

- [ ] **Step 1: Create .gitignore file**

```
# OpenSCAD generated files
*.stl
*.off
*.amf
*.3mf

# OpenSCAD backup files
*~
*.backup

# macOS
.DS_Store

# Superpowers
.superpowers/
```

- [ ] **Step 2: Create README.md**

```markdown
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

## Design Documentation

See `docs/superpowers/specs/2026-05-19-spice-jar-stand-design.md` for complete specifications.

## Phase 2

Multi-tier expansion (3-4 rows) planned after Phase 1 validation.
```

- [ ] **Step 3: Commit project setup**

```bash
git add .gitignore README.md
git commit -m "chore: initialize spice jar stand project"
```

---

### Task 2: Parameters and Basic Structure

**Files:**
- Create: `spice-jar-stand.scad`

- [ ] **Step 1: Create OpenSCAD file with parameters section**

```openscad
// Spice Jar Stand - Single Row Prototype
// 2026-05-19

// ============================================
// PARAMETERS - All dimensions in millimeters
// ============================================

// Jar specifications (converted from inches)
jar_width = 2.375 * 25.4;      // 60.325 mm
jar_depth = 2.375 * 25.4;      // 60.325 mm
jar_height = 5 * 25.4;         // 127 mm

// Base dimensions
base_height = 2 * 25.4;        // 50.8 mm
pocket_depth_back = 2 * 25.4;  // 50.8 mm (back and sides)
pocket_depth_front = 1 * 25.4; // 25.4 mm (front lip)
pocket_floor_depth = 0.875 * 25.4; // 22.225 mm (jar sits down)

// Tolerances and structure
fit_clearance = (1/16) * 25.4; // 1.5875 mm per side
wall_thickness = 4;            // 4 mm walls
edge_fillet_radius = 2.5;      // 2.5 mm rounded edges

// Configuration
jars_per_row = 5;

// Calculated dimensions
pocket_width = jar_width + (2 * fit_clearance);  // 63.5 mm
pocket_depth_dim = jar_depth + (2 * fit_clearance); // 63.5 mm

// Overall base dimensions
base_width = (jars_per_row * pocket_width) + ((jars_per_row + 1) * wall_thickness);
base_depth = pocket_depth_dim + (2 * wall_thickness);

// Rendering quality
$fn = 64; // Smooth curves (increase to 128 for final render)

// ============================================
// MAIN ASSEMBLY
// ============================================

// Placeholder for now - we'll build this up
cube([10, 10, 10]);
```

- [ ] **Step 2: Test that file opens and renders**

Open `spice-jar-stand.scad` in OpenSCAD and press F5 (Preview).

Expected: Small 10mm cube appears (placeholder object).

- [ ] **Step 3: Commit parameters setup**

```bash
git add spice-jar-stand.scad
git commit -m "feat: add parameters and basic structure"
```

---

### Task 3: Base Block Module

**Files:**
- Modify: `spice-jar-stand.scad`

- [ ] **Step 1: Create base_block module**

Replace the placeholder `cube([10, 10, 10]);` in the MAIN ASSEMBLY section with:

```openscad
// ============================================
// MODULES
// ============================================

// Create solid base block
module base_block() {
    cube([base_width, base_depth, base_height]);
}

// ============================================
// MAIN ASSEMBLY
// ============================================

base_block();
```

- [ ] **Step 2: Preview the base block**

Press F5 in OpenSCAD.

Expected: Large rectangular block appears. Check dimensions in console output match calculated values (~341mm × 71mm × 50mm).

- [ ] **Step 3: Commit base block**

```bash
git add spice-jar-stand.scad
git commit -m "feat: add base block module"
```

---

### Task 4: Rounded Top Edges

**Files:**
- Modify: `spice-jar-stand.scad`

- [ ] **Step 1: Add rounded_base module using minkowski**

Add this module after `base_block()` in the MODULES section:

```openscad
// Create base with rounded top edges
module rounded_base() {
    // We'll use hull and offset to round just the top edges
    // This is more controlled than minkowski for selective rounding

    translate([0, 0, edge_fillet_radius]) {
        minkowski() {
            // Base block slightly smaller to accommodate rounding
            cube([
                base_width - (2 * edge_fillet_radius),
                base_depth - (2 * edge_fillet_radius),
                base_height - edge_fillet_radius
            ]);

            // Sphere for rounding (creates fillet)
            sphere(r = edge_fillet_radius);
        }
    }
}
```

- [ ] **Step 2: Update main assembly to use rounded base**

Replace `base_block();` in MAIN ASSEMBLY with:

```openscad
rounded_base();
```

- [ ] **Step 3: Preview rounded base**

Press F5 in OpenSCAD.

Expected: Base block now has rounded top edges. Bottom should still be flat. May take longer to render due to minkowski operation.

- [ ] **Step 4: Commit rounded edges**

```bash
git add spice-jar-stand.scad
git commit -m "feat: add rounded top edges to base"
```

---

### Task 5: Single Pocket Module

**Files:**
- Modify: `spice-jar-stand.scad`

- [ ] **Step 1: Add single_pocket module**

Add this module after `rounded_base()` in the MODULES section:

```openscad
// Create a single jar pocket (volume to be subtracted from base)
module single_pocket() {
    // Pocket consists of two parts:
    // 1. Upper pocket (full width, varying depths front-to-back)
    // 2. Lower recess (where jar actually sits)

    pocket_start_depth = base_height - pocket_depth_front;
    pocket_back_start = base_height - pocket_depth_back;
    floor_height = base_height - pocket_floor_depth;

    union() {
        // Front section (1" deep from top)
        translate([0, 0, pocket_start_depth]) {
            cube([pocket_width, pocket_depth_dim, pocket_depth_front + 1]); // +1 for clean boolean
        }

        // Back section (2" deep from top)
        translate([0, 0, pocket_back_start]) {
            cube([pocket_width, pocket_depth_dim, pocket_depth_back + 1]); // +1 for clean boolean
        }

        // Floor recess (where jar sits - carved deeper)
        translate([0, 0, 0]) {
            cube([pocket_width, pocket_depth_dim, floor_height + 1]); // +1 for clean boolean
        }
    }
}
```

- [ ] **Step 2: Test single pocket visualization**

Temporarily replace `rounded_base();` in MAIN ASSEMBLY with:

```openscad
// TEMPORARY - just to visualize pocket
single_pocket();
```

Press F5 in OpenSCAD.

Expected: See the pocket volume (what will be carved out). Should be roughly 63mm × 63mm with varying heights.

- [ ] **Step 3: Restore main assembly**

Change MAIN ASSEMBLY back to:

```openscad
rounded_base();
```

- [ ] **Step 4: Commit single pocket module**

```bash
git add spice-jar-stand.scad
git commit -m "feat: add single pocket module"
```

---

### Task 6: Pocket Row Creation

**Files:**
- Modify: `spice-jar-stand.scad`

- [ ] **Step 1: Add pocket_row module**

Add this module after `single_pocket()` in the MODULES section:

```openscad
// Create a row of pockets positioned correctly
module pocket_row() {
    for (i = [0 : jars_per_row - 1]) {
        // Each pocket starts after: wall + (i * (pocket_width + wall))
        x_pos = wall_thickness + (i * (pocket_width + wall_thickness));
        y_pos = wall_thickness;
        z_pos = 0;

        translate([x_pos, y_pos, z_pos]) {
            single_pocket();
        }
    }
}
```

- [ ] **Step 2: Test pocket row visualization**

Temporarily replace `rounded_base();` in MAIN ASSEMBLY with:

```openscad
// TEMPORARY - visualize pocket positions
pocket_row();
```

Press F5 in OpenSCAD.

Expected: See 5 pockets arranged in a row, properly spaced with walls between them.

- [ ] **Step 3: Restore main assembly**

Change MAIN ASSEMBLY back to:

```openscad
rounded_base();
```

- [ ] **Step 4: Commit pocket row**

```bash
git add spice-jar-stand.scad
git commit -m "feat: add pocket row positioning module"
```

---

### Task 7: Final Assembly with Difference

**Files:**
- Modify: `spice-jar-stand.scad`

- [ ] **Step 1: Create final assembly using difference**

Replace `rounded_base();` in MAIN ASSEMBLY with:

```openscad
// Final stand - base with pockets carved out
difference() {
    rounded_base();
    pocket_row();
}
```

- [ ] **Step 2: Preview complete stand**

Press F5 in OpenSCAD.

Expected: Complete spice jar stand with 5 pockets carved into rounded base. This may take 30-60 seconds to render due to minkowski + difference operations.

- [ ] **Step 3: Verify dimensions and geometry**

In OpenSCAD, check:
- Overall dimensions look correct (~341mm × 71mm × 50mm)
- 5 distinct pockets visible
- Top edges are rounded
- Pockets are open at the top
- Front of pockets appears lower than back

- [ ] **Step 4: Commit final assembly**

```bash
git add spice-jar-stand.scad
git commit -m "feat: complete stand assembly with difference operation"
```

---

### Task 8: Refinement and Optimization

**Files:**
- Modify: `spice-jar-stand.scad`

- [ ] **Step 1: Fix pocket depth transition**

The current `single_pocket()` module creates two overlapping cubes for front/back sections. Let's refine this to create a smooth transition. Replace the `single_pocket()` module with:

```openscad
// Create a single jar pocket (volume to be subtracted from base)
module single_pocket() {
    // This creates a pocket with:
    // - Front wall: 1" tall (pocket_depth_front)
    // - Back/side walls: 2" tall (pocket_depth_back)
    // - Floor: sits pocket_floor_depth below top surface

    floor_z = base_height - pocket_floor_depth;
    front_wall_z = base_height - pocket_depth_front;
    back_wall_z = base_height - pocket_depth_back;

    // Create the pocket as a single polyhedron-like shape
    // using hull to create smooth transitions
    union() {
        // Main pocket volume - from floor to top
        translate([0, 0, floor_z]) {
            cube([pocket_width, pocket_depth_dim, pocket_floor_depth + 1]);
        }

        // Front opening (shorter wall - 1")
        translate([0, 0, front_wall_z]) {
            cube([pocket_width, wall_thickness + 1, pocket_depth_front + 1]);
        }

        // Back wall (taller - 2")
        translate([0, pocket_depth_dim - wall_thickness - 1, back_wall_z]) {
            cube([pocket_width, wall_thickness + 1, pocket_depth_back + 1]);
        }

        // Side walls (taller - 2")
        translate([0, 0, back_wall_z]) {
            cube([wall_thickness + 1, pocket_depth_dim, pocket_depth_back + 1]);
        }

        translate([pocket_width - wall_thickness - 1, 0, back_wall_z]) {
            cube([wall_thickness + 1, pocket_depth_dim, pocket_depth_back + 1]);
        }
    }
}
```

- [ ] **Step 2: Preview refined pockets**

Press F5 in OpenSCAD.

Expected: Stand should look similar but with cleaner pocket geometry. The transition between front (1") and back (2") should be more defined.

- [ ] **Step 3: Commit refinement**

```bash
git add spice-jar-stand.scad
git commit -m "refactor: improve pocket geometry for cleaner walls"
```

---

### Task 9: Full Render and Validation

**Files:**
- Modify: `spice-jar-stand.scad`

- [ ] **Step 1: Add comments and documentation**

Add these comments at the top of the file, right after the initial header:

```openscad
// Spice Jar Stand - Single Row Prototype
// 2026-05-19
//
// USAGE:
//   1. Open in OpenSCAD
//   2. Press F5 for quick preview (faster)
//   3. Press F6 for full render (required before STL export)
//   4. Export STL: File → Export → Export as STL
//
// CUSTOMIZATION:
//   - Adjust parameters below to fit different jar sizes
//   - Increase $fn to 128 or higher for smoother curves in final export
//   - Test print single pocket first if unsure about fit
//
```

- [ ] **Step 2: Increase render quality**

Change the `$fn` parameter:

```openscad
$fn = 128; // High quality for final render
```

- [ ] **Step 3: Full render test**

Press F6 in OpenSCAD (Render, not Preview).

Expected: Full CGAL render completes successfully (may take 2-5 minutes). No errors in console. The "Objects" stats should show 1 object.

- [ ] **Step 4: Verify manifold geometry**

In OpenSCAD, check the console output for any warnings about non-manifold edges or geometry issues.

Expected: No errors or warnings. If there are issues, they typically show as "WARNING: Object may not be a valid 2-manifold".

- [ ] **Step 5: Commit render-ready version**

```bash
git add spice-jar-stand.scad
git commit -m "chore: increase render quality and add usage comments"
```

---

### Task 10: STL Export and Documentation

**Files:**
- Modify: `README.md`
- Create: `spice-jar-stand.stl` (via OpenSCAD export)

- [ ] **Step 1: Export STL file**

In OpenSCAD:
1. Ensure the model is fully rendered (F6)
2. Go to File → Export → Export as STL
3. Save as `spice-jar-stand.stl` in the project root

Expected: STL file created, size should be approximately 1-3 MB.

- [ ] **Step 2: Verify STL is valid**

If you have access to a slicer (Cura, PrusaSlicer, etc.), open the STL and check:
- Model is centered
- No errors or non-manifold warnings
- Dimensions are correct (check slicer measurements)
- Model is oriented correctly (bottom flat on build plate)

Expected: Clean, printable geometry with no errors.

- [ ] **Step 3: Update README with print settings**

Add this section to `README.md` after the Usage section:

```markdown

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

```

- [ ] **Step 4: Add note about STL to README**

Add this line to the end of the Usage section in `README.md`:

```markdown
5. Pre-rendered STL available in repository (`spice-jar-stand.stl`)
```

- [ ] **Step 5: Commit STL and updated README**

```bash
git add spice-jar-stand.stl README.md
git commit -m "feat: export STL and add print settings documentation"
```

---

### Task 11: Final Verification

**Files:**
- Review: all project files

- [ ] **Step 1: Check all files are committed**

```bash
git status
```

Expected: "working tree clean" or only untracked files like `.DS_Store`.

- [ ] **Step 2: Verify file structure**

```bash
ls -la
```

Expected files:
- `spice-jar-stand.scad`
- `spice-jar-stand.stl`
- `README.md`
- `.gitignore`
- `docs/superpowers/specs/2026-05-19-spice-jar-stand-design.md`
- `docs/superpowers/plans/2026-05-19-spice-jar-stand.md`

- [ ] **Step 3: Open OpenSCAD file one final time**

Open `spice-jar-stand.scad` and verify:
- All parameters are clearly documented
- Preview (F5) works without errors
- Model dimensions match spec (13.45" × 2.82" × 2")

- [ ] **Step 4: Review spec coverage**

Check that implementation covers all spec requirements:
- ✓ 5 jars in single row
- ✓ 2.375" square jars with 5" height
- ✓ Base height: 2"
- ✓ Pocket depths: 2" back/sides, 1" front
- ✓ Pocket floor: 0.875" below top
- ✓ Fit clearance: 1/16" per side
- ✓ Wall thickness: 4mm
- ✓ Rounded top edges: 2.5mm radius
- ✓ Parametric design (all values adjustable)
- ✓ 3D printable (no overhangs, support-free)

Expected: All requirements covered.

- [ ] **Step 5: Create summary commit if needed**

If you made any final tweaks, commit them:

```bash
git add -A
git commit -m "chore: final verification and cleanup"
```

---

## Spec Coverage Review

✓ **Jar specifications** - Implemented in parameters section
✓ **Base structure** - 2" height with flat bottom, rounded top edges (2.5mm)
✓ **Pocket design** - Three-sided walls (2" back/sides, 1" front), floor at 0.875" depth
✓ **Fit tolerance** - 1/16" clearance per side (snug fit)
✓ **Wall thickness** - 4mm throughout
✓ **Single row arrangement** - 5 jars side-by-side
✓ **Parametric design** - All dimensions as variables
✓ **Printability** - Support-free geometry, flat bottom
✓ **Phase 1 prototype** - Complete, ready for validation
✓ **Documentation** - README with usage and print settings

All specification requirements have corresponding implementation tasks.

---

## Testing Strategy

**Manual Testing (after each task):**
1. Preview in OpenSCAD (F5) after each module addition
2. Verify no errors in console
3. Check dimensions visually
4. Full render (F6) before STL export
5. Import STL to slicer for validation

**Phase 1 Validation (after implementation):**
1. Print physical prototype
2. Test fit with actual jars
3. Verify jar stability (doesn't tip)
4. Confirm easy insertion/removal
5. Document any adjustments needed

**Success Criteria:**
- OpenSCAD model renders without errors
- STL exports as valid manifold geometry
- Test print fits jars with correct tolerance
- User approves fit and functionality

---

## Notes

- OpenSCAD operations like minkowski() and difference() can be slow. Preview (F5) is much faster than Render (F6) for iterative design.
- The `$fn` parameter controls curve smoothness. Higher values (128+) create smoother curves but slower renders.
- All measurements use millimeters (OpenSCAD default). Inch values are converted via `* 25.4`.
- The STL file is tracked in git for this project, but could be excluded if desired (add to .gitignore).
- If jar measurements vary from 2.375", adjust `jar_width` and `jar_depth` parameters.
- Phase 2 (multi-tier) will reuse this validated design with row stacking logic.
