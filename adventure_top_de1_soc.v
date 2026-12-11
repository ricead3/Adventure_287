module adventure_top_de1_soc (
    input  wire       CLOCK_50,
    input  wire [3:0] KEY,        // KEY[0] is active-low reset
    input  wire [9:0] SW,         // SW[0] manual gate override
    output wire [9:0] LEDR,       // LEDR[4:0] Atari ISSP, LEDR[6:5] room_id, LEDR[7] carrying_key, LEDR[8] gate_unlocked
    output wire       VGA_CLK,
    output wire       VGA_HS,
    output wire       VGA_VS,
    output wire       VGA_BLANK_N,
    output wire       VGA_SYNC_N,
    output wire [7:0] VGA_R,
    output wire [7:0] VGA_G,
    output wire [7:0] VGA_B
);

    wire        reset = ~KEY[0];
    reg         clk_25mhz;
    wire        video_on;
    wire [9:0]  pixel_x;
    wire [9:0]  pixel_y;
    wire [11:0] rgb_444;
    wire [4:0]  atari_in;

    wire [3:0]  room_id;
    wire [9:0]  player_x;
    wire [9:0]  player_y;
    wire [3:0]  key_room;
    wire [9:0]  key_x;
    wire [9:0]  key_y;
    wire [3:0]  black_key_room;
    wire [9:0]  black_key_x;
    wire [9:0]  black_key_y;
	 wire [3:0]  chalice_room;
    wire [9:0]  chalice_x;
    wire [9:0]  chalice_y;
    wire 		 carrying_key;
	 wire 		 carrying_black_key;
	 wire			 carrying_chalice;
    wire [1:0]  gate_unlocked;
    wire        gate_open;

    always @(posedge CLOCK_50 or posedge reset) begin
        if (reset == 1'b1)
            clk_25mhz <= 1'b0;
        else
            clk_25mhz <= ~clk_25mhz;
    end

    wire frame_tick = (pixel_x == 10'd0) && (pixel_y == 10'd0);

    issp_ctrl u_issp (
        .source (atari_in)
    );

    assign LEDR[4:0] = atari_in;
    assign LEDR[9:5] = room_id;
    //assign LEDR[7]   = carrying_key;
    //assign LEDR[8]   = gate_unlocked;
    //assign LEDR[9]   = gate_open;

    vga_sync u_vga_sync (
        .clk_25mhz (clk_25mhz),
        .reset     (reset),
        .hsync     (VGA_HS),
        .vsync     (VGA_VS),
        .video_on  (video_on),
        .pixel_x   (pixel_x),
        .pixel_y   (pixel_y)
    );
    wire [11:0] original_rgb;
    wire [4:0] player_controls;
    wire dragon_restart;
    wire game_reset;
	 wire game_won;

    assign game_reset = reset | dragon_restart;

    sword_controller u_sword (
        .clk(clk_25mhz),
        .reset(reset),
        .frame_tick(frame_tick),
        .video_on(video_on),

        .room_id(room_id),
        .pixel_x(pixel_x),
        .pixel_y(pixel_y),

        .player_x(player_x),
        .player_y(player_y),

        .atari_in(atari_in),
        .item_busy(carrying_item != 3'd0),

        .original_rgb(original_rgb),
        .player_controls(player_controls),
        .final_rgb(rgb_444),

        .dragon_restart(dragon_restart)
    );

    // Player controller
    player_controller u_player (
        .clk_25mhz(clk_25mhz),
        .reset(game_reset),
        .frame_tick(frame_tick),
        .atari_in(atari_in),
        .sw_gate_override(SW[0]),
        .room_id(room_id),
        .player_x(player_x),
        .player_y(player_y),
        .key_room(key_room),
        .key_x(key_x),
        .key_y(key_y),
		  .black_key_room(black_key_room),
        .black_key_x(black_key_x),
        .black_key_y(black_key_y),
		  .chalice_room(chalice_room),
        .chalice_x(chalice_x),
        .chalice_y(chalice_y),
        .carrying_key(carrying_key),
		  .carrying_black_key(carrying_black_key),
		  .carrying_chalice(carrying_chalice),
        .gate_unlocked(gate_unlocked),
        .gate_open(gate_open),
		  .game_won(game_won)
    );

    // Playfield renderer
    playfield_renderer u_playfield (
		  .clk_25mhz(clk_25mhz),
        .reset(reset),
        .frame_tick(frame_tick),
        .video_on(video_on),
        .pixel_x(pixel_x),
        .pixel_y(pixel_y),
        .room_id(room_id),
        .gate_open(gate_open),
        .player_x(player_x),
        .player_y(player_y),
        .show_key(key_room == room_id),
        .key_x(key_x),
        .key_y(key_y),
		  .show_black_key(black_key_room == room_id),
        .black_key_x(black_key_x),
        .black_key_y(black_key_y),
		  .show_chalice(chalice_room == room_id),
        .chalice_x(chalice_x),
        .chalice_y(chalice_y),
		  .game_won(game_won),
        .rgb(original_rgb)
    );

    // VGA outputs
    assign VGA_R = {rgb_444[11:8], rgb_444[11:8]};
    assign VGA_G = {rgb_444[7:4], rgb_444[7:4]};
    assign VGA_B = {rgb_444[3:0], rgb_444[3:0]};

    assign VGA_CLK = clk_25mhz;
    assign VGA_BLANK_N = video_on;
    assign VGA_SYNC_N = 1'b0;

endmodule