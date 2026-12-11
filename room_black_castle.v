module room_black_castle (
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

    localparam COLOR_BLACK_WALL = 12'h111;
    localparam COLOR_GATE       = 12'h444;

    wire top_wall    = (grid_y <= 5'd1) && ((grid_x < 6'd16) || (grid_x > 6'd23));
    wire side_wall   = (grid_x <= 6'd1) || (grid_x >= 6'd38);
    wire bottom_wall = (grid_y >= 5'd28) && ((grid_x < 6'd16) || (grid_x > 6'd23));

    wire is_turrets = (grid_y >= 5'd1 && grid_y <= 5'd8) &&
                      ((grid_x == 6'd12) || (grid_x == 6'd15) ||
                       //(grid_x == 6'd18) || (grid_x == 6'd21) ||
                       (grid_x == 6'd24) || (grid_x == 6'd27));
    wire is_parapet = (grid_y >= 5'd7 && grid_y <= 5'd9) &&
                      ((grid_x >= 6'd12 && grid_x <= 6'd17) ||
							 (grid_x >= 6'd22 && grid_x <= 6'd27));
    wire is_towers  = (grid_y >= 5'd10 && grid_y <= 5'd17) &&
                      ((grid_x >= 6'd14 && grid_x <= 6'd17) ||
                       (grid_x >= 6'd22 && grid_x <= 6'd25));

    assign doorway_hit = (grid_x >= 6'd18 && grid_x <= 6'd21) &&
                         (grid_y >= 5'd12 && grid_y <= 5'd17);
    assign gate_hit    = doorway_hit && (gate_open == 1'b0) && (pixel_y[2:0] < 3'd3);
    assign wall_hit    = top_wall || side_wall || bottom_wall ||
                         is_turrets || is_parapet || is_towers;

    always @(*) begin
        if (gate_hit == 1'b1)
            wall_color = COLOR_GATE;
        else
            wall_color = COLOR_BLACK_WALL;
    end

endmodule