module room_green_hall_center (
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

    localparam COLOR_GREEN = 12'h6A3;

    wire top_wall    = (grid_y <= 5'd1) && ((grid_x < 6'd16) || (grid_x > 6'd23));
    wire left_wall   = (grid_x <= 6'd1) && ((grid_y < 5'd8) || (grid_y > 5'd21));
    wire right_wall  = (grid_x >= 6'd38) && ((grid_y < 5'd8) || (grid_y > 5'd21));
    wire bottom_wall = (grid_y >= 5'd28);

    assign doorway_hit = 1'b0;
    assign gate_hit    = 1'b0;
    assign wall_hit    = top_wall || left_wall || right_wall || bottom_wall;

    always @(*) begin
        wall_color = COLOR_GREEN;
    end

endmodule