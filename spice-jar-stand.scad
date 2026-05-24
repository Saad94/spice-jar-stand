// Spice Jar Stand - Multi-Tier Design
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

// ============================================
// PARAMETERS - All dimensions in millimeters
// ============================================

// Jar specifications (converted from inches)
jar_width = 2.375 * 25.4;      // 60.325 mm
jar_depth = 2.375 * 25.4;      // 60.325 mm
jar_height = 5 * 25.4;         // 127 mm

// Base dimensions
base_height = 1 * 25.4;        // 50.8 mm
pocket_depth_back = 1 * 25.4;  // 50.8 mm (back and sides)
pocket_depth_front = 0.5 * 25.4; // 25.4 mm (front wall is 1" tall)
pocket_floor_depth = 0.875 * 25.4; // 22.225 mm (jar sits down)

// Tolerances and structure
fit_clearance = (1/32) * 25.4; // 1.5875 mm per side
wall_thickness = 0;            // 4 mm walls
edge_fillet_radius = 2.5;      // 2.5 mm rounded edges

// Configuration
jars_per_row = 11;
jar_spacing = 0.62 * 25.4;      // 12.7 mm (0.5") between jars
row_spacing = 1.09375 * 25.4;   // mm gap between rows (depth direction)
back_wall_extension = 0.5 * 25.4; // 38.1 mm (1.5") extra depth on back
side_extension = jar_spacing;   // 17.78 mm (0.7") extra on each side
num_rows = 3;                  // Number of tiered rows
row_height_offset = 1.5 * 25.4; // 38.1 mm (1.5") elevation between rows

// Calculated dimensions
pocket_width = jar_width + (2 * fit_clearance);  // 63.5 mm
pocket_depth_dim = jar_depth + (2 * fit_clearance); // 63.5 mm

// Overall base dimensions
base_width = (jars_per_row * pocket_width) + ((jars_per_row - 1) * jar_spacing) + (2 * wall_thickness) + (2 * side_extension);
base_depth = (num_rows * pocket_depth_dim) + ((num_rows - 1) * row_spacing) + wall_thickness + back_wall_extension;
total_height = base_height + ((num_rows - 1) * row_height_offset);

// Rendering quality
$fn = 128; // High quality for final render

// ============================================
// MODULES
// ============================================

// Create solid base block
module base_block() {
    cube([base_width, base_depth, base_height]);
}

// Create stepped/tiered base with rounded top edges
module rounded_base() {
    // Create a stepped base where each tier is at a different height
    translate([0, 0, edge_fillet_radius]) {
        minkowski() {
            union() {
                for (row = [0 : num_rows - 1]) {
                    // Each tier is a separate block at increasing height
                    translate([
                        0,
                        row * (pocket_depth_dim + row_spacing),
                        row * row_height_offset
                    ]) {
                        cube([
                            base_width - (2 * edge_fillet_radius),
                            pocket_depth_dim + wall_thickness + (row == num_rows - 1 ? back_wall_extension : 0),
                            base_height - edge_fillet_radius
                        ]);
                    }
                }
            }
            // Sphere for rounding (creates fillet)
            sphere(r = edge_fillet_radius);
        }
    }
}

// Create a single jar pocket (volume to be subtracted from base)
module single_pocket() {
    // Main uniform pocket for jar, plus cut to lower front outer wall

    floor_z = base_height - pocket_floor_depth;
    front_wall_z = base_height - pocket_depth_front;
    back_wall_z = base_height - pocket_depth_back;

    union() {
        // Main uniform pocket where jar sits (full pocket dimensions)
        translate([0, 0, floor_z]) {
            cube([pocket_width, pocket_depth_dim, pocket_floor_depth + 1]);
        }

        // Extend back section down to full depth (2")
        translate([0, 0, back_wall_z]) {
            cube([pocket_width, pocket_depth_dim, pocket_depth_back + 1]);
        }

        // Additional cut to remove upper portion of front outer wall
        // This extends backward from pocket edge to cut the wall material
        translate([0, -(wall_thickness + edge_fillet_radius), front_wall_z]) {
            cube([pocket_width, wall_thickness + edge_fillet_radius + 0.1, pocket_depth_back - pocket_depth_front + 1]);
        }
    }
}

// Create all tiered rows of pockets
module pocket_rows() {
    for (row = [0 : num_rows - 1]) {
        for (i = [0 : jars_per_row - 1]) {
            // Each pocket starts after: side_extension + wall + (i * (pocket_width + spacing))
            x_pos = side_extension + wall_thickness - edge_fillet_radius + (i * (pocket_width + jar_spacing));
            // Each row is positioned further back
            y_pos = wall_thickness + (row * (pocket_depth_dim + row_spacing));
            // Each row is elevated higher
            z_pos = edge_fillet_radius + (row * row_height_offset);

            translate([x_pos, y_pos, z_pos]) {
                single_pocket();
            }
        }
    }
}

// ============================================
// MAIN ASSEMBLY
// ============================================

// Final stand - base with pockets carved out
difference() {
    rounded_base();
    pocket_rows();
}
