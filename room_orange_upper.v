// Room 12. North leads toward purple. South leads toward the black castle.
module room_orange_upper (
    input  wire [9:0]  pixel_x,
    input  wire [9:0]  pixel_y,
    input  wire        gate_open,
    output wire [11:0] wall_color,
    output wire        wall_hit,
    output wire        doorway_hit,
    output wire        gate_hit
);
    wire [5:0] grid_x = pixel_x[9:4];
    wire [4:0] grid_y = pixel_y[8:4];
    wire visible = (pixel_x < 640) && (pixel_y < 480);
    wire passage = (grid_x >= 16) && (grid_x <= 23);
    wire side_wall = (grid_x < 2) || (grid_x >= 38);
    wire top_wall = (grid_y < 2) && !passage;
    wire bottom_wall = (grid_y >= 28) && !passage;

    assign wall_color = 12'hC63;
    assign wall_hit = visible && (side_wall || top_wall || bottom_wall);
    assign doorway_hit = 1'b0;
    assign gate_hit = 1'b0;
endmodule
