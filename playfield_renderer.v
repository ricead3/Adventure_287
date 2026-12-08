module playfield_renderer (
    input  wire        video_on,
    input  wire [9:0]  pixel_x,
    input  wire [9:0]  pixel_y,
    input  wire [3:0]  room_id,
    input  wire        gate_open,
    input  wire [9:0]  player_x,
    input  wire [9:0]  player_y,
    input  wire        show_key,
    input  wire [9:0]  key_x,
    input  wire [9:0]  key_y,
    output reg  [11:0] rgb
);

    localparam [9:0] PLAYER_SIZE = 10'd12;
    localparam [9:0] KEY_SIZE    = 10'd24; // 12x12 sprite scaled 2x

    localparam COLOR_BLACK = 12'h000;
    localparam COLOR_BG    = 12'hBBB;
    localparam COLOR_KEY   = 12'hEC0;

    // Retrieve current room geometry & color from room_router
    wire [11:0] room_wall_color;
    wire        room_wall_hit;
    wire        room_doorway_hit;
    wire        room_gate_hit;

    room_router u_room_router (
        .pixel_x     (pixel_x),
        .pixel_y     (pixel_y),
        .room_id     (room_id),
        .gate_open   (gate_open),
        .wall_color  (room_wall_color),
        .wall_hit    (room_wall_hit),
        .doorway_hit (room_doorway_hit),
        .gate_hit    (room_gate_hit)
    );

    // Match player color to the active room's wall color
    wire [11:0] player_color = room_wall_color;

    // Key Sprite
    wire in_key_box = show_key &&
                      (pixel_x >= key_x) && (pixel_x < (key_x + KEY_SIZE)) &&
                      (pixel_y >= key_y) && (pixel_y < (key_y + KEY_SIZE));

    wire [9:0] k_dx = pixel_x - key_x;
    wire [9:0] k_dy = pixel_y - key_y;
    wire [3:0] kx   = k_dx[4:1];
    wire [3:0] ky   = k_dy[4:1];

    wire key_bow_outer = (kx >= 4'd7) && (kx <= 4'd11) && (ky >= 4'd2) && (ky <= 4'd9);
    wire key_bow_hole  = (kx >= 4'd9) && (kx <= 4'd10) && (ky >= 4'd5) && (ky <= 4'd6);
    wire key_bow       = key_bow_outer && !key_bow_hole;

    wire key_shaft     = (kx >= 4'd1) && (kx <= 4'd6) && (ky >= 4'd4) && (ky <= 4'd6);

    wire key_tooth_1   = (kx >= 4'd1) && (kx <= 4'd2) && (ky >= 4'd7) && (ky <= 4'd9);
    wire key_tooth_2   = (kx >= 4'd4) && (kx <= 4'd5) && (ky >= 4'd7) && (ky <= 4'd9);

    wire is_key = in_key_box && (key_bow || key_shaft || key_tooth_1 || key_tooth_2);

    // Player square (12x12 pixels)
    wire is_player = (pixel_x >= player_x) && (pixel_x < (player_x + PLAYER_SIZE)) &&
                     (pixel_y >= player_y) && (pixel_y < (player_y + PLAYER_SIZE));

    // Pixel priority multiplexer
    always @(*) begin
        if (video_on == 1'b0) begin
            rgb = COLOR_BLACK;
        end else if (is_player == 1'b1) begin
            rgb = player_color;
        end else if (is_key == 1'b1) begin
            rgb = COLOR_KEY;
        end else if ((room_wall_hit == 1'b1) || (room_gate_hit == 1'b1)) begin
            rgb = room_wall_color;
        end else if (room_doorway_hit == 1'b1) begin
            rgb = COLOR_BLACK;
        end else begin
            rgb = COLOR_BG;
        end
    end

endmodule