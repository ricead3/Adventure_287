module room_blue_section_5 (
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

    // Solid top ceiling (y = 0..1)
    wire top_walls = (grid_y <= 5'd1);

    // Upper T-bar and flanking horizontal ledges (y = 6..9)
    wire upper_bars = (grid_y >= 5'd6 && grid_y <= 5'd9) &&
                      ((grid_x <= 6'd9) ||
                       (grid_x >= 6'd12 && grid_x <= 6'd27) ||
                       (grid_x >= 6'd30));

    // Outer side pillars and center vertical stem of the T
    wire vertical_pillars = ((grid_y >= 5'd10 && grid_y <= 5'd23) &&
                             ((grid_x <= 6'd3) || (grid_x >= 6'd36))) ||
                            ((grid_y >= 5'd10) &&
                             (grid_x >= 6'd18 && grid_x <= 6'd21));

    // Lower inverted-U arches with interior center posts
    wire lower_arches = ((grid_y >= 5'd20 && grid_y <= 5'd23) &&
                         ((grid_x >= 6'd6 && grid_x <= 6'd15) ||
                          (grid_x >= 6'd24 && grid_x <= 6'd33))) ||
                        ((grid_y >= 5'd24) &&
                         ((grid_x >= 6'd6 && grid_x <= 6'd7) ||
                          (grid_x >= 6'd14 && grid_x <= 6'd15) ||
                          (grid_x >= 6'd24 && grid_x <= 6'd25) ||
                          (grid_x >= 6'd32 && grid_x <= 6'd33))) ||
                        ((grid_y >= 5'd28) &&
                         ((grid_x <= 6'd5) ||
                          (grid_x >= 6'd10 && grid_x <= 6'd11) ||
                          (grid_x >= 6'd28 && grid_x <= 6'd29) ||
                          (grid_x >= 6'd34)));

    assign doorway_hit = 1'b0;
    assign gate_hit    = 1'b0;
    assign wall_hit    = top_walls || upper_bars || vertical_pillars || lower_arches;

    always @(*) begin
        wall_color = COLOR_BLUE;
    end

endmodule