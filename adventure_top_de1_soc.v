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

    wire [1:0]  room_id;
    wire [9:0]  player_x;
    wire [9:0]  player_y;
    wire [1:0]  key_room;
    wire [9:0]  key_x;
    wire [9:0]  key_y;
    wire        carrying_key;
    wire        gate_unlocked;
    wire        gate_open;

    always @(posedge CLOCK_50 or posedge reset) begin
        if (reset == 1'b1)
            clk_25mhz <= 1'b0;
        else
            clk_25mhz <= ~clk_25mhz;
    end

    wire frame_tick = (pixel_x == 10'd0) && (pixel_y == 10'd0);

    wire [4:0] joystick_in;

issp_ctrl u_issp (
    .source(joystick_in)
);

button_control u_buttons (
    .clk(clk_25mhz),
    .reset(reset),
    .frame_tick(frame_tick),
    .keys_n(KEY[3:1]),
    .joystick_in(joystick_in),
    .atari_in(atari_in)
);

    assign LEDR[4:0] = atari_in;
    assign LEDR[6:5] = room_id;
    assign LEDR[7]   = carrying_key;
    assign LEDR[8]   = gate_unlocked;
    assign LEDR[9]   = gate_open;

    vga_sync u_vga_sync (
        .clk_25mhz (clk_25mhz),
        .reset     (reset),
        .hsync     (VGA_HS),
        .vsync     (VGA_VS),
        .video_on  (video_on),
        .pixel_x   (pixel_x),
        .pixel_y   (pixel_y)
    );

    player_controller u_player (
        .clk_25mhz        (clk_25mhz),
        .reset            (reset),
        .frame_tick       (frame_tick),
        .atari_in         (atari_in),
        .sw_gate_override (SW[0]),
        .room_id          (room_id),
        .player_x         (player_x),
        .player_y         (player_y),
        .key_room         (key_room),
        .key_x            (key_x),
        .key_y            (key_y),
        .carrying_key     (carrying_key),
        .gate_unlocked    (gate_unlocked),
        .gate_open        (gate_open)
    );

    playfield_renderer u_playfield (
        .video_on  (video_on),
        .pixel_x   (pixel_x),
        .pixel_y   (pixel_y),
        .room_id   (room_id),
        .gate_open (gate_open),
        .player_x  (player_x),
        .player_y  (player_y),
        .show_key  (key_room == room_id),
        .key_x     (key_x),
        .key_y     (key_y),
        .rgb       (rgb_444)
    );

    assign VGA_R       = {rgb_444[11:8], rgb_444[11:8]};
    assign VGA_G       = {rgb_444[7:4],  rgb_444[7:4]};
    assign VGA_B       = {rgb_444[3:0],  rgb_444[3:0]};
    assign VGA_CLK     = clk_25mhz;
    assign VGA_BLANK_N = video_on;
    assign VGA_SYNC_N  = 1'b0;

endmodule