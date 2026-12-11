module room_blue_section_3 (
    input  wire [9:0]  pixel_x,
    input  wire [9:0]  pixel_y,
    input  wire        gate_open,
    output reg  [11:0] wall_color,
    output wire        wall_hit,
    output wire        doorway_hit,
    output wire        gate_hit
);

    wire [5:0] grid_x = pixel_x[9:4];
    wire [4:0] grid_y = pixel_y[8:4];

    localparam COLOR_BLUE = 12'h24C;

    // Top horizontal caps
    wire top_walls = (grid_y <= 5'd1) &&
                     ((grid_x <= 6'd15) || (grid_x >= 6'd24));

    // Upper outer vertical blocks (x = 0..3 and 36..39)
    wire outer_upper = (grid_y >= 5'd6 && grid_y <= 5'd17) &&
                       ((grid_x <= 6'd3) || (grid_x >= 6'd36));

    // Upper inner vertical stems and U-hooks flanking the top center opening
    wire inner_upper = ((grid_y >= 5'd2 && grid_y <= 5'd11) &&
                        ((grid_x >= 6'd14 && grid_x <= 6'd15) ||
                         (grid_x >= 6'd24 && grid_x <= 6'd25))) ||
                       ((grid_y >= 5'd8 && grid_y <= 5'd11) &&
                        ((grid_x >= 6'd16 && grid_x <= 6'd17) ||
                         (grid_x >= 6'd22 && grid_x <= 6'd23)));

    // Middle horizontal shelf (y = 18-23)
    wire mid_shelf = (grid_y >= 5'd18 && grid_y <= 5'd23) &&
                     ((grid_x <= 6'd17) || (grid_x >= 6'd22));

    // Lower vertical stems and bottom corner blocks
    wire lower_walls = ((grid_y >= 5'd24) &&
                        ((grid_x >= 6'd16 && grid_x <= 6'd17) ||
                         (grid_x >= 6'd22 && grid_x <= 6'd23))) ||
                       ((grid_y >= 5'd28) &&
                        ((grid_x <= 6'd3) ||
                         (grid_x >= 6'd10 && grid_x <= 6'd15) ||
                         (grid_x >= 6'd24 && grid_x <= 6'd29) ||
                         (grid_x >= 6'd36))) || 
						 (((grid_x >= 6'd6 && grid_x <= 6'd7) || (grid_x >= 6'd32 && grid_x <= 6'd33)) && (grid_y >= 5'd24)) || 
						 (((grid_x >= 6'd8 && grid_x <= 6'd9) || (grid_x >= 6'd30 && grid_x <= 6'd31)) && (grid_y >= 5'd1 && grid_y <= 5'd18));

    assign doorway_hit = 1'b0;
    assign gate_hit    = 1'b0;
    assign wall_hit    = top_walls || outer_upper || inner_upper ||
                         mid_shelf || lower_walls;

    always @(*) begin
        wall_color = COLOR_BLUE;
    end

endmodule