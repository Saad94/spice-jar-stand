# Spice Jar Stand Design

**Date:** 2026-05-19
**Status:** Phase 1 - Single Row Prototype
**Technology:** OpenSCAD

## Overview

A 3D-printable spice jar organizer stand designed to hold rectangular spice jars in a tiered configuration. The project will be developed in two phases: first, a single row prototype to validate dimensions and fit, then expansion to a 3-4 row tiered design.

## Requirements

### Jar Specifications
- **Base dimensions:** 2.375" × 2.375" square
- **Height:** 5" tall
- **Shape:** Rectangular with flat bottom

### Phase 1: Single Row Stand
- **Capacity:** 5 jars in a single row
- **Arrangement:** Linear, side-by-side configuration
- **Purpose:** Validate pocket dimensions and jar fit before scaling to multi-tier design

### Phase 2: Multi-Tier Stand (Future)
- **Rows:** 3-4 tiers
- **Jars per row:** 5 jars
- **Total capacity:** 15-20 jars
- **Configuration:** Each row elevated/stepped above the previous
- **Elevation amount:** TBD after Phase 1 validation

## Design Specifications

### Base Structure
- **Total height:** 2" (50.8mm)
- **Material:** Solid base with pockets carved into it
- **Bottom surface:** Flat for stable table placement
- **Top edges:** Rounded with 2.5mm fillet radius (safety and comfort)

### Pocket Design

Each jar sits in an individual pocket with three-sided walls:

**Wall Heights (measured from top surface):**
- **Back wall:** 2" deep (full depth of base)
- **Side walls:** 2" deep (full depth of base)
- **Front wall:** 1" deep (half depth - lower lip for easy access)

**Pocket Floor:**
- **Position:** 0.875" (22mm) below top surface
- **Purpose:** Jar nestles down into base for stability
- **Result:** Jar sits securely, can't tip backward, easy to slide in/out from front

**Wall Thickness:**
- **All walls:** 4mm (0.16")
- **Rationale:** Provides structural strength while minimizing material use and print time

### Fit Tolerance
- **Clearance:** 1/16" (1.6mm) per side
- **Total pocket width:** 2.375" + 2×(1/16") = 2.5" (63.5mm)
- **Fit characteristic:** Snug - jars stay put without wobbling, but easy to slide in/out

### Overall Dimensions (Single Row)

**Calculated dimensions:**
- **Width:** (5 pockets × 63.5mm) + (6 walls × 4mm) = 317.5mm + 24mm = 341.5mm (13.45")
- **Depth:** (jar 60.3mm) + (clearance 3.2mm) + (2 walls × 4mm) = 71.5mm (2.82")
- **Height:** 50.8mm (2")

## Architecture

### Modular OpenSCAD Design

**File Structure:**
- Single `.scad` file with clear section organization
- All dimensions defined as parameters at top (easy adjustment)
- Modular functions for reusability

**Component Hierarchy:**
1. **Parameters section** - All configurable dimensions
2. **Pocket module** - Single jar pocket geometry
3. **Row assembly** - Repeat pocket module N times
4. **Base platform** - Solid foundation
5. **Main assembly** - Combine all components

### Parametric Design

All dimensions stored as variables for easy modification:

```openscad
// Jar dimensions (inches converted to mm)
jar_width = 2.375 * 25.4;
jar_depth = 2.375 * 25.4;
jar_height = 5 * 25.4;

// Base dimensions
base_height = 2 * 25.4;
pocket_depth_back = 2 * 25.4;
pocket_depth_front = 1 * 25.4;
pocket_floor_depth = 0.875 * 25.4;  // 7/8" = 22mm

// Tolerances and structure
fit_clearance = (1/16) * 25.4;  // 1.6mm per side
wall_thickness = 4;  // 4mm walls
edge_fillet_radius = 2.5;  // 2.5mm rounded edges

// Configuration
jars_per_row = 5;
```

### Construction Approach

**Build sequence:**

1. **Create base block**
   - Calculate total dimensions from jar count and wall thickness
   - Generate solid rectangular block

2. **Apply edge rounding**
   - Use `minkowski()` with small sphere for smooth fillets
   - Apply to top edges only (keep bottom flat)
   - Radius: 2-3mm

3. **Carve pockets**
   - Use `difference()` to subtract pocket volumes
   - Loop through 5 positions with `for` loop and `translate()`
   - Each pocket: 3-sided walls (back + both sides) + front lip

4. **Pocket geometry**
   - Recessed floor at specified depth
   - Back/side walls extend full 2" from top
   - Front wall only 1" from top
   - Clearance space around jar

### OpenSCAD Techniques

**Key operations:**
- `difference()` - Carve pockets from solid base
- `translate()` - Position multiple pockets
- `for` loop - Repeat pocket creation
- `minkowski()` - Round top edges
- `hull()` - Alternative rounding method if needed
- `cube()` - Basic geometry building blocks

**Quality settings:**
- `$fn = 64` - Smooth curves (or higher for final render)
- All dimensions in millimeters (OpenSCAD standard)
- Proper manifold geometry (no holes or internal faces)

## Printability Considerations

### 3D Print Optimization

**Orientation:**
- Print with bottom face down (as used)
- No supports required (pockets carved down, not bridging)

**Geometry constraints:**
- All vertical walls (no overhangs >45°)
- Flat bottom for bed adhesion
- 4mm walls thick enough for strength
- Rounded edges won't cause print issues

**Material efficiency:**
- Single-piece design (no assembly)
- Hollow pockets reduce material use
- Estimated print time: TBD after model creation
- Estimated material: TBD after model creation

### Post-Processing

- Minimal post-processing required
- May need to clean up bottom layer/brim
- Rounded edges eliminate need for sanding/deburring

## Testing & Validation

### Phase 1 Success Criteria

Before moving to Phase 2, validate:

1. **Fit tolerance** - Jars slide in/out smoothly with 1/16" clearance
2. **Stability** - Jars don't tip or wobble when inserted
3. **Accessibility** - Front lip allows easy jar removal
4. **Print quality** - No warping, layer adhesion issues, or dimensional problems
5. **Structural integrity** - Base and walls strong enough for repeated use

### Adjustment Process

If dimensions need tweaking:
1. Measure actual jar dimensions (may vary from spec)
2. Test fit with printed prototype
3. Adjust parameters in OpenSCAD file
4. Re-render and print small test section
5. Validate before printing full stand

## Future Expansion (Phase 2)

### Multi-Tier Design

**Approach:**
- Reuse validated single-row design
- Stack 3-4 rows with elevation between each
- Each row identical (5 jars)

**Design questions for Phase 2:**
- Row elevation height (ensure back jars visible/accessible)
- Stair-step vs continuous slope design
- Single print vs modular rows
- Overall stability with height
- Base dimensions to prevent tipping

**Benefits of phased approach:**
- Avoid wasting material on full stand if fit is wrong
- Test print time and material usage
- Validate dimensions before committing to large print
- Can use Phase 1 stand immediately while designing Phase 2

## Design Rationale

### Key Design Decisions

**Three-sided walls with low front:**
- Back/side walls prevent tipping
- Low front enables easy access
- Jars can't fall out backward but slide out forward easily

**Snug fit tolerance (1/16"):**
- Balance between stability and accessibility
- Prevents rattling or shifting
- Still easy to insert/remove jars
- Standard tolerance for functional prints

**Recessed pocket floor:**
- Jars nestle down into base (not just sitting on top)
- Increased stability
- More secure hold
- Professional appearance

**4mm wall thickness:**
- Strong enough for repeated handling
- Not overly thick (material/time efficient)
- Typical for functional prints
- Tested in similar organizer designs

**Rounded top edges:**
- Safety (no sharp corners)
- Comfortable to handle
- Professional finish
- Minimal impact on geometry/printability

**Parametric design:**
- Easy to adjust if jars are slightly different size
- Can quickly test different tolerances
- Reusable for Phase 2 expansion
- Future-proof for design changes

## Success Metrics

### Phase 1 Completion

Phase 1 is complete when:
- OpenSCAD model renders without errors
- STL exports cleanly (manifold geometry)
- Test print completes successfully
- All 5 jars fit with correct tolerance
- User validates fit and accessibility
- No structural or quality issues observed

### Phase 2 Planning Trigger

Begin Phase 2 design when:
- Phase 1 validated and approved
- Multi-tier elevation height determined
- Overall dimensions/configuration decided
- Print capacity/time constraints understood

## Open Questions

*To be resolved during implementation:*

1. Print orientation testing (confirm no supports needed)
2. Actual print time and material usage
3. Color/material choice for final print
4. Fine-tuning of fit tolerance if actual jars vary from spec

## References

- Jar specifications: 2 3/8" square base, 5" tall
- OpenSCAD documentation: https://openscad.org/documentation.html
- 3D printing best practices for functional parts
