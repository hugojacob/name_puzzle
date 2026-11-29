// ============================================================================
// Toddler-Safe Customizable Name Puzzle (Single-Line, <= 22 cm Board)
// ============================================================================
// Design Highlights:
// - Single-line layout that automatically fits within max_board_width (218 mm,
//   safely under 22 cm) for any name, while keeping short names chunky.
// - Zero sharp edges anywhere:
//   * Rounded font (Arial Rounded MT Bold) with softened 2D corners.
//   * Smooth quarter-circle fillet on all top edges.
//   * Smooth 45-degree bevel on all bottom edges (3D-printer friendly,
//     zero supports required).
//   * Smooth flared funnel on the top rim of every pocket.
//   * Generous rounded outer board corners.
//   * Small fragile inner islands inside A, R, P, B pockets are removed.
// - Easy for small hands: letters are 16 mm thick and protrude 8.5 mm above
//   the board (no small breakable peg knobs).
// ============================================================================

/* [Export Selection] */
// Select what to render: "assembly", "board", "letters"
part = "assembly"; // [assembly, board, letters]

/* [Word & Typography] */
word = "NAME";
font_name = "Arial Rounded MT Bold";
max_board_width = 218.0;   // Maximum board length in mm (<= 220 mm / 22 cm)
max_letter_size = 42.0;    // Maximum nominal letter height for short names (mm)
letter_y_scale = 1.12;     // Gentle vertical stretch for chunky toddler grip

/* [Dimensions & Ergonomics] */
letter_height = 16.0;      // Total thickness of each letter piece (mm)
board_height = 12.0;       // Total thickness of the base tray (mm)
pocket_depth = 7.5;        // Pocket depth (letters protrude 8.5 mm above tray)
board_margin_y = 14.0;     // Top/bottom border around the word (mm)
board_corner_r = 15.0;     // Large rounded outer corners of the board (mm)

/* [Quality] */
fillet_steps = 8;          // Vertical smoothness of rounded top fillets
bevel_steps = 4;           // Vertical smoothness of bottom bevel
$fn = 24;

// ============================================================================
// Layout Math (Auto-Fits Any Word Within max_board_width)
// ============================================================================
letters_list = [ for (i = [0 : len(word) - 1]) word[i] ];
num_letters = len(letters_list);

// Width factors for Arial Rounded MT Bold capitals (A-Z)
function char_width_factor(c) =
    c == "A" ? 0.80 :
    c == "B" ? 0.76 :
    c == "C" ? 0.76 :
    c == "D" ? 0.78 :
    c == "E" ? 0.72 :
    c == "F" ? 0.68 :
    c == "G" ? 0.80 :
    c == "H" ? 0.78 :
    c == "I" ? 0.36 :
    c == "J" ? 0.62 :
    c == "K" ? 0.78 :
    c == "L" ? 0.66 :
    c == "M" ? 0.92 :
    c == "N" ? 0.78 :
    c == "O" ? 0.82 :
    c == "P" ? 0.74 :
    c == "Q" ? 0.84 :
    c == "R" ? 0.78 :
    c == "S" ? 0.74 :
    c == "T" ? 0.70 :
    c == "U" ? 0.78 :
    c == "V" ? 0.78 :
    c == "W" ? 1.00 :
    c == "X" ? 0.76 :
    c == "Y" ? 0.76 :
    c == "Z" ? 0.72 :
    c == " " ? 0.45 :
    0.76;

function sum_list(arr, i = 0) =
    i >= len(arr) ? 0 : arr[i] + sum_list(arr, i + 1);

width_factors = [ for (c = letters_list) char_width_factor(c) ];
total_factor = sum_list(width_factors);

// Adaptive horizontal margins & inter-letter spacing based on word length
board_margin_x = num_letters <= 5 ? 15.0 : 9.5;
letter_gap = num_letters <= 5 ? 10.5 : 6.8;

// Compute largest letter_size that keeps board_w <= max_board_width
avail_word_w = max_board_width - 2 * board_margin_x - (num_letters - 1) * letter_gap;
letter_size = min(max_letter_size, avail_word_w / total_factor);

// Scale rounding/clearance proportionally to letter_size so edges stay smooth
// and walls remain sturdy for both short and long names
size_ratio = letter_size / 40.0;
stroke_thicken   = max(0.5, 0.9 * size_ratio);
inner_corner_r   = max(1.0, 1.6 * size_ratio);
clearance        = max(0.85, 1.1 * size_ratio);
top_fillet_r     = min(2.8, max(1.8, 2.6 * size_ratio));
bottom_bevel     = min(1.5, max(1.1, 1.4 * size_ratio));
pocket_rim_flare = min(1.8, max(1.1, 1.6 * size_ratio));

widths = [ for (f = width_factors) f * letter_size ];

function sum_before(arr, idx) =
    idx <= 0 ? 0 : arr[idx - 1] + letter_gap + sum_before(arr, idx - 1);

total_word_w = sum_before(widths, len(widths)) - letter_gap;

function letter_x(i) =
    -total_word_w / 2 + sum_before(widths, i) + widths[i] / 2;

board_w = total_word_w + 2 * board_margin_x;
board_h = letter_size * letter_y_scale + 2 * board_margin_y;

assert(board_w <= 220.01, str("Board width (", board_w, " mm) exceeds 220 mm limit!"));

letter_colors = [
    "#E63946", // Red
    "#F4A261", // Orange
    "#E9C46A", // Yellow
    "#2A9D8F", // Teal
    "#457B9D", // Blue
    "#8338EC", // Purple
    "#FF006E"  // Pink
];

// ============================================================================
// 2D Base Shapes
// ============================================================================

// Softened 2D letter with no sharp convex or concave corners
module letter_2d(ch, extra_offset = 0) {
    offset(r = extra_offset)
    offset(r = -inner_corner_r)
    offset(r = inner_corner_r)
    offset(r = inner_corner_r)
    offset(r = -inner_corner_r)
    offset(r = stroke_thicken)
    scale([1, letter_y_scale])
        text(
            ch,
            size = letter_size,
            font = font_name,
            halign = "center",
            valign = "center"
        );
}

// 2D pocket shape: removes small fragile inner islands inside A, R, P, B
// so no tiny peg can snap off
module pocket_2d(ch, extra_offset = 0) {
    if (ch == "A") {
        offset(r = extra_offset)
        union() {
            letter_2d(ch, extra_offset = 0);
            translate([0, 0.10 * letter_size * letter_y_scale])
                circle(r = 0.14 * letter_size);
        }
    } else if (ch == "R" || ch == "P") {
        offset(r = extra_offset)
        union() {
            letter_2d(ch, extra_offset = 0);
            translate([-0.02 * letter_size, 0.20 * letter_size * letter_y_scale])
                circle(r = 0.16 * letter_size);
        }
    } else if (ch == "B") {
        offset(r = extra_offset)
        union() {
            letter_2d(ch, extra_offset = 0);
            translate([-0.02 * letter_size, 0.22 * letter_size * letter_y_scale])
                circle(r = 0.14 * letter_size);
            translate([-0.02 * letter_size, -0.20 * letter_size * letter_y_scale])
                circle(r = 0.15 * letter_size);
        }
    } else {
        letter_2d(ch, extra_offset = extra_offset);
    }
}

// 2D rounded rectangle for the puzzle board
module board_2d(extra_offset = 0) {
    offset(r = board_corner_r + extra_offset)
        square(
            [board_w - 2 * board_corner_r, board_h - 2 * board_corner_r],
            center = true
        );
}

// ============================================================================
// Watertight 3D Smooth Extrusion (Zero Sharp Edges)
// ============================================================================
module smooth_letter(ch) {
    eps = 0.02;
    mid_h = letter_height - top_fillet_r - bottom_bevel;

    union() {
        // Bottom 45-degree bevel (no sharp bottom edge, 3D-printer friendly)
        dz_b = bottom_bevel / bevel_steps;
        for (i = [0 : bevel_steps - 1]) {
            z0 = i * dz_b;
            off = -(bottom_bevel - (i + 0.5) * dz_b);
            translate([0, 0, z0])
                linear_extrude(height = dz_b + eps)
                    letter_2d(ch, extra_offset = off);
        }

        // Straight middle body
        translate([0, 0, bottom_bevel])
            linear_extrude(height = mid_h + eps)
                letter_2d(ch, extra_offset = 0);

        // Top quarter-circle fillet
        for (i = [0 : fillet_steps - 1]) {
            a0 = 90 * i / fillet_steps;
            a1 = 90 * (i + 1) / fillet_steps;
            am = 0.5 * (a0 + a1);
            z0 = (letter_height - top_fillet_r) + top_fillet_r * sin(a0);
            z1 = (letter_height - top_fillet_r) + top_fillet_r * sin(a1);
            off = -top_fillet_r * (1 - cos(am));
            translate([0, 0, z0])
                linear_extrude(height = (z1 - z0) + eps)
                    letter_2d(ch, extra_offset = off);
        }
    }
}

module smooth_board_body() {
    eps = 0.02;
    mid_h = board_height - top_fillet_r - bottom_bevel;

    union() {
        // Bottom bevel
        dz_b = bottom_bevel / bevel_steps;
        for (i = [0 : bevel_steps - 1]) {
            z0 = i * dz_b;
            off = -(bottom_bevel - (i + 0.5) * dz_b);
            translate([0, 0, z0])
                linear_extrude(height = dz_b + eps)
                    board_2d(extra_offset = off);
        }

        // Straight middle body
        translate([0, 0, bottom_bevel])
            linear_extrude(height = mid_h + eps)
                board_2d(extra_offset = 0);

        // Top quarter-circle fillet
        for (i = [0 : fillet_steps - 1]) {
            a0 = 90 * i / fillet_steps;
            a1 = 90 * (i + 1) / fillet_steps;
            am = 0.5 * (a0 + a1);
            z0 = (board_height - top_fillet_r) + top_fillet_r * sin(a0);
            z1 = (board_height - top_fillet_r) + top_fillet_r * sin(a1);
            off = -top_fillet_r * (1 - cos(am));
            translate([0, 0, z0])
                linear_extrude(height = (z1 - z0) + eps)
                    board_2d(extra_offset = off);
        }
    }
}

// Pocket cutout with a smooth rounded funnel at the top rim
module letter_pocket_cutout(ch) {
    z_bottom = board_height - pocket_depth;
    flare_steps = 6;

    // Straight pocket cavity (with toddler-friendly clearance)
    translate([0, 0, z_bottom])
        linear_extrude(height = pocket_depth + 1)
            pocket_2d(ch, extra_offset = clearance);

    // Smooth quarter-circle flared rim at the top of the pocket
    for (i = [0 : flare_steps - 1]) {
        a0 = 90 * i / flare_steps;
        a1 = 90 * (i + 1) / flare_steps;
        am = 0.5 * (a0 + a1);
        z0 = (board_height - pocket_rim_flare) + pocket_rim_flare * sin(a0);
        z1 = (board_height - pocket_rim_flare) + pocket_rim_flare * sin(a1);
        extra = clearance + pocket_rim_flare * (1 - cos(am));
        translate([0, 0, z0])
            linear_extrude(height = (z1 - z0) + 1.0)
                pocket_2d(ch, extra_offset = extra);
    }
}

// ============================================================================
// Complete Parts
// ============================================================================

module puzzle_board() {
    difference() {
        smooth_board_body();
        for (i = [0 : num_letters - 1]) {
            if (letters_list[i] != " ") {
                translate([letter_x(i), 0, 0])
                    letter_pocket_cutout(letters_list[i]);
            }
        }
    }
}

module all_letters(in_board = true) {
    z_pos = in_board ? (board_height - pocket_depth) : 0;
    for (i = [0 : num_letters - 1]) {
        if (letters_list[i] != " ") {
            color(letter_colors[i % len(letter_colors)])
            translate([letter_x(i), 0, z_pos])
                smooth_letter(letters_list[i]);
        }
    }
}

echo(str("Word: ", word, " | Letter size: ", letter_size, " mm"));
echo(str("Board dimensions: ", board_w, " mm x ", board_h, " mm x ", board_height, " mm"));
echo(str("Letter height: ", letter_height, " mm (protrudes ", letter_height - pocket_depth, " mm above board)"));

if (part == "assembly") {
    color("#E6CCB2") puzzle_board();
    all_letters(in_board = true);
} else if (part == "board") {
    color("#E6CCB2") puzzle_board();
} else if (part == "letters") {
    all_letters(in_board = false);
}
