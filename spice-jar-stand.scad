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
// MODULES
// ============================================

// Create solid base block
module base_block() {
    cube([base_width, base_depth, base_height]);
}

// Create base with rounded top edges
module rounded_base() {
    // Minkowski with a sphere rounds edges while translate keeps bottom flat
    // Reduced cube dimensions and vertical offset ensure only top edges are rounded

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

// Create a row of pockets positioned correctly
module pocket_row() {
    for (i = [0 : jars_per_row - 1]) {
        // Each pocket starts after: wall + (i * (pocket_width + wall))
        x_pos = wall_thickness + (i * (pocket_width + wall_thickness));
        y_pos = wall_thickness;
        z_pos = edge_fillet_radius;  // Match the rounded_base vertical offset

        translate([x_pos, y_pos, z_pos]) {
            single_pocket();
        }
    }
}

// ============================================
// MAIN ASSEMBLY
// ============================================

// Final stand - base with pockets carved out
difference() {
    rounded_base();
    pocket_row();
}
