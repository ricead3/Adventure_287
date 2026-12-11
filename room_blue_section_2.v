module room_blue_section_2 (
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

    // Top border and upper vertical drops
    wire top_walls = ((grid_y <= 5'd1) &&
                      ((grid_x <= 6'd3) ||
                       (grid_x >= 6'd6 && grid_x <= 6'd7) ||
                       (grid_x >= 6'd10 && grid_x <= 6'd17) ||
                       (grid_x >= 6'd22 && grid_x <= 6'd29) ||
                       (grid_x >= 6'd32 && grid_x <= 6'd33) ||
                       (grid_x >= 6'd36))) ||
                     ((grid_y >= 5'd2 && grid_y <= 5'd6) &&
                      ((grid_x >= 6'd6 && grid_x <= 6'd7) ||
                       (grid_x >= 6'd32 && grid_x <= 6'd33)));

    // Upper-mid horizontal bars (y = 7..12)
    wire upper_mid_bars = (grid_y >= 5'd7 && grid_y <= 5'd12) &&
                          ((grid_x <= 6'd11) || (grid_x >= 6'd28));

    // Inner tall vertical pillars flanking the center corridor (x = 14..17 and 22..25)
    wire center_pillars = ((grid_y >= 5'd2 && grid_y <= 5'd21) &&
                           ((grid_x >= 6'd14 && grid_x <= 6'd17) ||
                            (grid_x >= 6'd22 && grid_x <= 6'd25))) ||
                          ((grid_y >= 5'd22) &&
                           ((grid_x >= 6'd14 && grid_x <= 6'd15) ||
                            (grid_x >= 6'd24 && grid_x <= 6'd25)));

    // Mid-lower outer vertical stems and floating side blocks
    wire lower_mid_walls = ((grid_y >= 5'd13 && grid_y <= 5'd29) &&
                            ((grid_x >= 6'd10 && grid_x <= 6'd11) ||
                             (grid_x >= 6'd28 && grid_x <= 6'd29))) ||
                           ((grid_y >= 5'd18 && grid_y <= 5'd21) &&
                            ((grid_x <= 6'd3) ||
                             (grid_x >= 6'd6 && grid_x <= 6'd7) ||
                             (grid_x >= 6'd32 && grid_x <= 6'd33) ||
                             (grid_x >= 6'd36))) ||
                           ((grid_y >= 5'd22 && grid_y <= 5'd27) &&
                            ((grid_x >= 6'd6 && grid_x <= 6'd7) ||
                             (grid_x >= 6'd32 && grid_x <= 6'd33)));

    // Bottom horizontal segments
    wire bottom_walls = (grid_y >= 5'd28) &&
                        ((grid_x <= 6'd7) || (grid_x >= 6'd32));

    assign doorway_hit = 1'b0;
    assign gate_hit    = 1'b0;
    assign wall_hit    = top_walls || upper_mid_bars || center_pillars ||
                         lower_mid_walls || bottom_walls;

    always @(*) begin
        wall_color = COLOR_BLUE;
    end

endmodule