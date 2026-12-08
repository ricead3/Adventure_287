module room_orange_lower_right (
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

    localparam COLOR_ORANGE = 12'hD62;

    wire top_wall    = (grid_y <= 5'd1) && ((grid_x < 6'd28) || (grid_x > 6'd33));
    wire side_wall   = (grid_x <= 6'd1) || (grid_x >= 6'd38);
    wire bottom_wall = (grid_y >= 5'd28);

    assign doorway_hit = 1'b0;
    assign gate_hit    = 1'b0;
    assign wall_hit    = top_wall || side_wall || bottom_wall;

    always @(*) begin
        wall_color = COLOR_ORANGE;
    end

endmodule