module playfield_renderer (
	 input  wire        clk_25mhz,
    input  wire        reset,
    input  wire        frame_tick,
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
	 input  wire        show_black_key,
    input  wire [9:0]  black_key_x,
    input  wire [9:0]  black_key_y,
	 input  wire        show_chalice,
    input  wire [9:0]  chalice_x,
    input  wire [9:0]  chalice_y,
	 input  wire        game_won,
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
	 	  .clk_25mhz(clk_25mhz),
        .reset(reset),
        .frame_tick(frame_tick),
        .pixel_x     (pixel_x),
        .pixel_y     (pixel_y),
        .room_id     (room_id),
        .gate_open   (gate_open),
        .wall_color  (room_wall_color),
        .wall_hit    (room_wall_hit),
        .doorway_hit (room_doorway_hit),
        .gate_hit    (room_gate_hit),
		  .game_won    (game_won)
    );

    // Match player color to the active room's wall color
    wire [11:0] player_color = room_wall_color;

    // Key Sprite
    wire in_key_box = (show_key == 1'd1) &&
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

	 
	 // Black Key Sprite
    wire in_black_key_box = (show_black_key == 1'd1) &&
                      (pixel_x >= black_key_x) && (pixel_x < (black_key_x + KEY_SIZE)) &&
                      (pixel_y >= black_key_y) && (pixel_y < (black_key_y + KEY_SIZE));

    wire [9:0] bk_dx = pixel_x - black_key_x;
    wire [9:0] bk_dy = pixel_y - black_key_y;
    wire [3:0] bkx   = bk_dx[4:1];
    wire [3:0] bky   = bk_dy[4:1];

    wire black_key_bow_outer = (bkx >= 4'd7) && (bkx <= 4'd11) && (bky >= 4'd2) && (bky <= 4'd9);
    wire black_key_bow_hole  = (bkx >= 4'd9) && (bkx <= 4'd10) && (bky >= 4'd5) && (bky <= 4'd6);
    wire black_key_bow       = black_key_bow_outer && !black_key_bow_hole;

    wire black_key_shaft     = (bkx >= 4'd1) && (bkx <= 4'd6) && (bky >= 4'd4) && (bky <= 4'd6);

    wire black_key_tooth_1   = (bkx >= 4'd1) && (bkx <= 4'd2) && (bky >= 4'd7) && (bky <= 4'd9);
    wire black_key_tooth_2   = (bkx >= 4'd4) && (bkx <= 4'd5) && (bky >= 4'd7) && (bky <= 4'd9);

    wire is_black_key = in_black_key_box && (black_key_bow || black_key_shaft || black_key_tooth_1 || black_key_tooth_2);
	 
	 // Chalice Sprite
	 wire in_chalice_box = (show_chalice == 1'd1) &&
							(pixel_x >= chalice_x) && (pixel_x < (chalice_x + KEY_SIZE)) &&
							(pixel_y >= chalice_y) && (pixel_y < (chalice_y + KEY_SIZE));
							
	 wire [9:0] c_dx = pixel_x - chalice_x;
    wire [9:0] c_dy = pixel_y - chalice_y;
    wire [3:0] cx   = c_dx[4:1];
    wire [3:0] cy   = c_dy[4:1];
	 
	 wire chalice_bottom = (cx >= 4'd3 && cx <= 4'd8) && (cy == 4'd11);
	 wire chalice_handle = (cx >= 4'd5 && cx <= 5'd6) && (cy <= 4'd10 && cy >= 4'd9);
	 wire chalice_cup = ((cx >= 4'd4 && cx <= 4'd7) && (cy <= 4'd8 && cy >= 4'd6)) ||
							  (((cx == 4'd3) || (cx == 4'd8)) && (cy <= 4'd7 && cy >= 4'd5)) ||
							  (((cx == 4'd2) || (cx == 4'd9)) && (cy <= 4'd6 && cy >= 4'd4));
							  
	 wire is_chalice = in_chalice_box && (chalice_bottom || chalice_handle || chalice_cup);
	 
    // Player square (12x12 pixels)
    wire is_player = (pixel_x >= player_x) && (pixel_x < (player_x + PLAYER_SIZE)) &&
                     (pixel_y >= player_y) && (pixel_y < (player_y + PLAYER_SIZE));
							
	// Cycle rainbow color for chalice
		 reg [2:0] frame_div;
		 reg [2:0] rainbow_idx;

		 always @(posedge clk_25mhz or posedge reset) begin
			  if (reset == 1'b1) begin
					frame_div   <= 3'd0;
					rainbow_idx <= 3'd0;
			  end else if (frame_tick == 1'b1) begin
					if (frame_div == 3'd7) begin
						 frame_div   <= 3'd0;
						 rainbow_idx <= (rainbow_idx == 3'd6) ? 3'd0 : (rainbow_idx + 3'd1);
					end else begin
						 frame_div <= frame_div + 3'd1;
					end
			  end
		 end

		 reg [11:0] chalice_color;
		 always @(*) begin
			  case (rainbow_idx)
					3'd0:    chalice_color = 12'hF00; // Red
					3'd1:    chalice_color = 12'hF80; // Orange
					3'd2:    chalice_color = 12'hFF0; // Yellow
					3'd3:    chalice_color = 12'h0F0; // Green
					3'd4:    chalice_color = 12'h0FF; // Cyan
					3'd5:    chalice_color = 12'h00F; // Blue
					default: chalice_color = 12'hA0F; // Violet
			  endcase
		 end

    // Pixel priority multiplexer
    always @(*) begin
        if (video_on == 1'b0) begin
            rgb = COLOR_BLACK;
        end else if (is_player == 1'b1) begin
            rgb = player_color;
        end else if (is_key == 1'b1) begin
            rgb = COLOR_KEY;
		  end else if (is_black_key == 1'b1) begin
            rgb = COLOR_BLACK;
		  end else if (is_chalice == 1'b1) begin
            rgb = chalice_color;
        end else if ((room_wall_hit == 1'b1) || (room_gate_hit == 1'b1)) begin
            rgb = room_wall_color;
        end else if (room_doorway_hit == 1'b1) begin
            rgb = COLOR_BLACK;
        end else begin
            rgb = COLOR_BG;
        end
    end

endmodule