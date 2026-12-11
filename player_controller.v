module player_controller (
    input  wire       clk_25mhz,
    input  wire       reset,
    input  wire       frame_tick,       // 1-clock pulse once per 60Hz frame
    input  wire [4:0] atari_in,         // [4:1] = {Up, Down, Left, Right}, [0] = A
    input  wire       sw_gate_override, // Optional manual gate switch
    output reg  [3:0] room_id,          // IDs of the rooms (0..13)
    output reg  [9:0] player_x,         // Top-left X of 12x12 player square
    output reg  [9:0] player_y,         // Top-left Y of 12x12 player square
    output reg  [3:0] key_room,         // Room where the yellow key is located
    output reg  [9:0] key_x,            // Top-left X of key
    output reg  [9:0] key_y,            // Top-left Y of key
	 output reg  [3:0] black_key_room,         // Room where the black key is located
    output reg  [9:0] black_key_x,            // Top-left X of black key
    output reg  [9:0] black_key_y,            // Top-left Y of black key
	 output reg  [3:0] chalice_room,         // Room where the yellow key is located
    output reg  [9:0] chalice_x,            // Top-left X of key
    output reg  [9:0] chalice_y,            // Top-left Y of key
    output reg  	    carrying_key,    // 1 (yellow key), 2 (sword), 3 (black key), 4 (chalice)
	 output reg  	    carrying_black_key,
	 output reg			 carrying_chalice,
    output reg  [1:0] gate_unlocked,    // [0] = yellow gate unlocked, [1] = black gate unlocked
    output wire       gate_open,         // Active room's gate state for collision & rendering
	 output reg       game_won
);

    // Room IDs (0-13 in progression order)
    localparam [3:0] R_YELLOW_LOWER = 4'd0;
    localparam [3:0] R_YELLOW_UPPER = 4'd1;
    localparam [3:0] R_GREEN_CENTER = 4'd2;
    localparam [3:0] R_GREEN_RIGHT  = 4'd3;
    localparam [3:0] R_ORANGE_LR    = 4'd4;
    localparam [3:0] R_GREEN_LEFT   = 4'd5;
    localparam [3:0] R_BLUE_SEC_1   = 4'd6;
    localparam [3:0] R_BLUE_SEC_2   = 4'd7;
    localparam [3:0] R_BLUE_SEC_3   = 4'd8;
    localparam [3:0] R_BLUE_SEC_4   = 4'd9;
    localparam [3:0] R_BLUE_SEC_5   = 4'd10;
    localparam [3:0] R_BLACK_CASTLE = 4'd11;
    localparam [3:0] R_ORANGE_UPPER = 4'd12;
    localparam [3:0] R_PURPLE_TOP   = 4'd13;

    localparam [9:0] PLAYER_SIZE = 10'd12;
    localparam [9:0] MOVE_SPEED  = 10'd2;

    // Spawn offsets just inside destination screen edges (avoids immediate re-trigger)
    localparam [9:0] SPAWN_LEFT   = 10'd16;
    localparam [9:0] SPAWN_RIGHT  = 10'd612; // 640 - 12 - 16
    localparam [9:0] SPAWN_TOP    = 10'd16;
    localparam [9:0] SPAWN_BOTTOM = 10'd452; // 480 - 12 - 16

    wire move_up    = atari_in[4];
    wire move_down  = atari_in[3];
    wire move_left  = atari_in[2];
    wire move_right = atari_in[1];
    wire fire_btn   = atari_in[0];

    wire active_gate_unlocked = (room_id == R_BLACK_CASTLE) ? gate_unlocked[1] : gate_unlocked[0];
    assign gate_open = active_gate_unlocked || sw_gate_override;

    // Edge detector for Fire button (A) on clk_25mhz
    reg fire_prev;
    wire fire_pressed = (fire_btn == 1'b1) && (fire_prev == 1'b0);

    always @(posedge clk_25mhz or posedge reset) begin
        if (reset == 1'b1)
            fire_prev <= 1'b0;
        else
            fire_prev <= fire_btn;
    end

    // Candidate player position
    reg [9:0] cand_x;
    reg [9:0] cand_y;

    always @(*) begin
        cand_x = player_x;
        if ((move_left == 1'b1) && (move_right == 1'b0)) begin
            if (player_x >= MOVE_SPEED)
                cand_x = player_x - MOVE_SPEED;
            else
                cand_x = 10'd0;
        end else if ((move_right == 1'b1) && (move_left == 1'b0)) begin
            if (player_x <= (10'd640 - PLAYER_SIZE - MOVE_SPEED))
                cand_x = player_x + MOVE_SPEED;
            else
                cand_x = 10'd640 - PLAYER_SIZE;
        end

        cand_y = player_y;
        if ((move_up == 1'b1) && (move_down == 1'b0)) begin
            if (player_y >= MOVE_SPEED)
                cand_y = player_y - MOVE_SPEED;
            else
                cand_y = 10'd0;
        end else if ((move_down == 1'b1) && (move_up == 1'b0)) begin
            if (player_y <= (10'd480 - PLAYER_SIZE - MOVE_SPEED))
                cand_y = player_y + MOVE_SPEED;
            else
                cand_y = 10'd480 - PLAYER_SIZE;
        end
    end

    wire x_blocked;
    wire [9:0] resolved_x = (x_blocked == 1'b0) ? cand_x : player_x;
    wire y_blocked;
    wire [9:0] resolved_y = (y_blocked == 1'b0) ? cand_y : player_y;

    collision_check u_x_check (
        .bx        (cand_x),
        .by        (player_y),
        .size      (PLAYER_SIZE),
        .room_id   (room_id),
        .gate_open (gate_open),
        .blocked   (x_blocked)
    );

    collision_check u_y_check (
        .bx        (resolved_x),
        .by        (cand_y),
        .size      (PLAYER_SIZE),
        .room_id   (room_id),
        .gate_open (gate_open),
        .blocked   (y_blocked)
    );

    // Key proximity and castle gate proximity
    wire near_key = (room_id == key_room) &&
                    (player_x + 10'd24 >= key_x) && (key_x + 10'd24 >= player_x) &&
                    (player_y + 10'd24 >= key_y) && (key_y + 10'd24 >= player_y);
						  
    wire near_black_key = (room_id == black_key_room) &&
                    (player_x + 10'd24 >= black_key_x) && (black_key_x + 10'd24 >= player_x) &&
                    (player_y + 10'd24 >= black_key_y) && (black_key_y + 10'd24 >= player_y);
						  
	 wire near_chalice = (room_id == chalice_room) &&
                    (player_x + 10'd24 >= chalice_x) && (chalice_x + 10'd24 >= player_x) &&
                    (player_y + 10'd24 >= chalice_y) && (chalice_y + 10'd24 >= player_y);

    wire near_yellow_gate = (room_id == R_YELLOW_LOWER) &&
                            (player_x + 10'd24 >= 10'd288) && (player_x <= 10'd352) &&
                            (player_y + 10'd24 >= 10'd192) && (player_y <= 10'd288);

    wire near_black_gate  = (room_id == R_BLACK_CASTLE) &&
                            (player_x + 10'd24 >= 10'd288) && (player_x <= 10'd352) &&
                            (player_y + 10'd24 >= 10'd192) && (player_y <= 10'd288);

    // Fire button pickup / drop and yellow key carrying
    always @(posedge clk_25mhz or posedge reset) begin
        if (reset == 1'b1) begin
            carrying_key <= 1'd0;
            key_room      <= R_YELLOW_LOWER;
            key_x         <= 10'd190;
            key_y         <= 10'd210;
        end else begin
            if (fire_pressed == 1'b1) begin
                if ((carrying_key == 1'd0) && (near_key == 1'b1) && (carrying_black_key == 1'b0) && (carrying_chalice == 1'b0)) begin
                    carrying_key <= 1'd1;
                end else if (carrying_key == 1'd1) begin
                    carrying_key <= 1'd0;
                    key_room      <= room_id;
                    key_x         <= player_x;
                    key_y         <= player_y;
                end
            end else if (carrying_key == 1'd1) begin
                key_room <= room_id;
                key_x    <= (player_x >= 10'd28) ? (player_x - 10'd28) : (player_x + 10'd16);
                key_y    <= player_y;
            end
        end
    end
	 
    // Fire button pickup / drop and black key carrying
    always @(posedge clk_25mhz or posedge reset) begin
        if (reset == 1'b1) begin
            carrying_black_key <= 1'd0;
            black_key_room      <= R_ORANGE_LR;
            black_key_x         <= 10'd190;
            black_key_y         <= 10'd210;
        end else begin
            if (fire_pressed == 1'b1) begin
                if ((carrying_black_key == 1'd0) && (near_black_key == 1'b1) && (carrying_key == 1'b0) && (carrying_chalice == 1'b0)) begin
                    carrying_black_key <= 1'd1;
                end else if (carrying_black_key == 1'd1) begin
                    carrying_black_key <= 1'd0;
                    black_key_room      <= room_id;
                    black_key_x         <= player_x;
                    black_key_y         <= player_y;
                end
            end else if (carrying_black_key == 1'd1) begin
                black_key_room <= room_id;
                black_key_x    <= (player_x >= 10'd28) ? (player_x - 10'd28) : (player_x + 10'd16);
                black_key_y    <= player_y;
            end
        end
    end	 

	 // Fire button pickup / drop and chalice carrying
    always @(posedge clk_25mhz or posedge reset) begin
        if (reset == 1'b1) begin
            carrying_chalice <= 1'd0;
            chalice_room      <= R_PURPLE_TOP;
            chalice_x         <= 10'd230;
            chalice_y         <= 10'd310;
        end else begin
            if (fire_pressed == 1'b1) begin
                if ((carrying_chalice == 1'd0) && (near_chalice == 1'b1) && (carrying_black_key == 1'b0) && (carrying_key == 1'b0)) begin
                    carrying_chalice <= 1'd1;
                end else if (carrying_chalice == 1'd1) begin
                    carrying_chalice <= 1'd0;
                    chalice_room      <= room_id;
                    chalice_x         <= player_x;
                    chalice_y         <= player_y;
                end
            end else if (carrying_chalice == 1'd1) begin
                chalice_room <= room_id;
                chalice_x    <= (player_x >= 10'd28) ? (player_x - 10'd28) : (player_x + 10'd16);
                chalice_y    <= player_y;
            end
        end
    end

	 // Trigger win when bringing the chalice into R_YELLOW_UPPER (or placing it there)
    always @(posedge clk_25mhz or posedge reset) begin
        if (reset == 1'b1) begin
            game_won <= 1'b0;
        end else if ((room_id == R_YELLOW_UPPER) &&
                   ((carrying_chalice == 1'b1) || (chalice_room == R_YELLOW_UPPER))) begin
            game_won <= 1'b1;
        end
    end
	 
    // Unlock castle gates when carrying matching key near gate
    always @(posedge clk_25mhz or posedge reset) begin
        if (reset == 1'b1) begin
            gate_unlocked <= 2'b00;
        end else begin
            if ((carrying_key == 1'd1) && (near_yellow_gate == 1'b1))
                gate_unlocked[0] <= 1'b1;
            if ((carrying_black_key == 1'd1) && (near_black_gate == 1'b1))
                gate_unlocked[1] <= 1'b1;
        end
    end

    // Grid coordinates of player center for path/edge detection
    wire [9:0] p_cx = resolved_x + 10'd6;
    wire [9:0] p_cy = resolved_y + 10'd6;
    wire [5:0] pgx  = p_cx[9:4]; // 0-39
    wire [4:0] pgy  = p_cy[8:4]; // 0-29

    // Screen edge boundary flags
    wire at_top    = (resolved_y <= MOVE_SPEED);
    wire at_bottom = (resolved_y >= 10'd480 - PLAYER_SIZE - MOVE_SPEED);
    wire at_left   = (resolved_x <= MOVE_SPEED);
    wire at_right  = (resolved_x >= 10'd640 - PLAYER_SIZE - MOVE_SPEED);

    // Movement and room-to-room transitions on 60Hz frame_tick
    always @(posedge clk_25mhz or posedge reset) begin
        if (reset == 1'b1) begin
            room_id  <= R_YELLOW_LOWER;
            player_x <= 10'd320;
            player_y <= 10'd352;
        end else if (frame_tick == 1'b1) begin
            case (room_id)
                // ---------------------------------------------------------
                // 0: Yellow Lower (Castle Exterior)
                // ---------------------------------------------------------
                R_YELLOW_LOWER: begin
                    if (at_top && (pgx >= 6'd16 && pgx <= 6'd23)) begin
                        room_id <= R_YELLOW_UPPER; player_x <= resolved_x; player_y <= SPAWN_BOTTOM;
                    end else if (at_bottom && (pgx >= 6'd16 && pgx <= 6'd23)) begin
                        room_id <= R_GREEN_CENTER; player_x <= resolved_x; player_y <= SPAWN_TOP;
                    end else begin
                        player_x <= resolved_x; player_y <= resolved_y;
                    end
                end

                // ---------------------------------------------------------
                // 1: Yellow Upper
                // ---------------------------------------------------------
                R_YELLOW_UPPER: begin
                    if (at_bottom && (pgx >= 6'd16 && pgx <= 6'd23)) begin
                        room_id <= R_YELLOW_LOWER; player_x <= resolved_x; player_y <= SPAWN_TOP;
                    end else begin
                        player_x <= resolved_x; player_y <= resolved_y;
                    end
                end

                // ---------------------------------------------------------
                // 2: Green Hall Center
                // ---------------------------------------------------------
                R_GREEN_CENTER: begin
                    if (at_top && (pgx >= 6'd16 && pgx <= 6'd23)) begin
                        room_id <= R_YELLOW_LOWER; player_x <= resolved_x; player_y <= SPAWN_BOTTOM;
                    end else if (at_left && (pgy >= 5'd8 && pgy <= 5'd21)) begin
                        room_id <= R_GREEN_LEFT;   player_x <= SPAWN_RIGHT; player_y <= resolved_y;
                    end else if (at_right && (pgy >= 5'd8 && pgy <= 5'd21)) begin
                        room_id <= R_GREEN_RIGHT;  player_x <= SPAWN_LEFT;  player_y <= resolved_y;
                    end else begin
                        player_x <= resolved_x; player_y <= resolved_y;
                    end
                end

                // ---------------------------------------------------------
                // 3: Green Hall Right
                // ---------------------------------------------------------
                R_GREEN_RIGHT: begin
                    if (at_left && (pgy >= 5'd8 && pgy <= 5'd21)) begin
                        room_id <= R_GREEN_CENTER; player_x <= SPAWN_RIGHT; player_y <= resolved_y;
                    end else if (at_bottom && (pgx >= 6'd28 && pgx <= 6'd33)) begin
                        room_id <= R_ORANGE_LR;    player_x <= resolved_x;  player_y <= SPAWN_TOP;
                    end else begin
                        player_x <= resolved_x; player_y <= resolved_y;
                    end
                end

                // ---------------------------------------------------------
                // 4: Orange Lower-Right
                // ---------------------------------------------------------
                R_ORANGE_LR: begin
                    if (at_top && (pgx >= 6'd28 && pgx <= 6'd33)) begin
                        room_id <= R_GREEN_RIGHT;  player_x <= resolved_x; player_y <= SPAWN_BOTTOM;
                    end else begin
                        player_x <= resolved_x; player_y <= resolved_y;
                    end
                end

                // ---------------------------------------------------------
                // 5: Green Hall Left
                // ---------------------------------------------------------
                R_GREEN_LEFT: begin
                    if (at_right && (pgy >= 5'd8 && pgy <= 5'd21)) begin
                        room_id <= R_GREEN_CENTER; player_x <= SPAWN_LEFT;  player_y <= resolved_y;
                    end else if (at_top && (pgx >= 6'd16 && pgx <= 6'd23)) begin
                        room_id <= R_BLUE_SEC_1;   player_x <= resolved_x;  player_y <= SPAWN_BOTTOM;
                    end else begin
                        player_x <= resolved_x; player_y <= resolved_y;
                    end
                end

                // ---------------------------------------------------------
                // 6: Blue Section 1 (Corridor + Paths A, B, C, D..I)
                // ---------------------------------------------------------
                R_BLUE_SEC_1: begin
                    // Bottom exit -> Green Hall Left
                    if (at_bottom && (pgx >= 6'd16 && pgx <= 6'd23)) begin
                        room_id <= R_GREEN_LEFT;   player_x <= resolved_x;  player_y <= SPAWN_TOP;
                    // Left edge -> direct connection to Blue Section 2 right edge
                    end else if (at_left && ((pgy >= 5'd2 && pgy <= 5'd6) ||
                                             (pgy >= 5'd13 && pgy <= 5'd17) ||
                                             (pgy >= 5'd23 && pgy <= 5'd27))) begin
                        room_id <= R_BLUE_SEC_2;   player_x <= SPAWN_RIGHT; player_y <= resolved_y;
                    // Right edge -> Letter Paths C (top), B (mid), A (bottom) -> Blue Section 2 left edge
                    end else if (at_right && ((pgy >= 5'd2 && pgy <= 5'd6) ||
                                              (pgy >= 5'd13 && pgy <= 5'd17) ||
                                              (pgy >= 5'd23 && pgy <= 5'd27))) begin
                        room_id <= R_BLUE_SEC_2;   player_x <= SPAWN_LEFT;  player_y <= resolved_y;
                    // Top edge -> Letter Paths I, H, G, F, E, D -> Blue Section 5 bottom edge
                    end else if (at_top && (pgx >= 6'd8 && pgx <= 6'd9)) begin
                        // Path I
                        room_id <= R_BLUE_SEC_5;   player_x <= 10'd134;     player_y <= SPAWN_BOTTOM;
                    end else if (at_top && (pgx >= 6'd12 && pgx <= 6'd13)) begin
                        // Path H
                        room_id <= R_BLUE_SEC_5;   player_x <= 10'd198;     player_y <= SPAWN_BOTTOM;
                    end else if (at_top && (pgx >= 6'd16 && pgx <= 6'd17)) begin
                        // Path G
                        room_id <= R_BLUE_SEC_5;   player_x <= 10'd262;     player_y <= SPAWN_BOTTOM;
                    end else if (at_top && (pgx >= 6'd22 && pgx <= 6'd23)) begin
                        // Path F
                        room_id <= R_BLUE_SEC_5;   player_x <= 10'd358;     player_y <= SPAWN_BOTTOM;
                    end else if (at_top && (pgx >= 6'd26 && pgx <= 6'd27)) begin
                        // Path E
                        room_id <= R_BLUE_SEC_5;   player_x <= 10'd422;     player_y <= SPAWN_BOTTOM;
                    end else if (at_top && (pgx >= 6'd30 && pgx <= 6'd31)) begin
                        // Path D
                        room_id <= R_BLUE_SEC_5;   player_x <= 10'd486;     player_y <= SPAWN_BOTTOM;
                    end else begin
                        player_x <= resolved_x; player_y <= resolved_y;
                    end
                end

                // ---------------------------------------------------------
                // 7: Blue Section 2 (Mid-Left Maze + Paths A, B, C)
                // ---------------------------------------------------------
                R_BLUE_SEC_2: begin
                    // Right edge -> direct connection to Blue Section 1 left edge
                    if (at_right && ((pgy >= 5'd2 && pgy <= 5'd6) ||
                                     (pgy >= 5'd13 && pgy <= 5'd17) ||
                                     (pgy >= 5'd23 && pgy <= 5'd27))) begin
                        room_id <= R_BLUE_SEC_1;   player_x <= SPAWN_LEFT;  player_y <= resolved_y;
                    // Left edge -> Letter Paths C (top), B (mid), A (bottom) -> Blue Section 1 right edge
                    end else if (at_left && ((pgy >= 5'd2 && pgy <= 5'd6) ||
                                             (pgy >= 5'd13 && pgy <= 5'd17) ||
                                             (pgy >= 5'd23 && pgy <= 5'd27))) begin
                        room_id <= R_BLUE_SEC_1;   player_x <= SPAWN_RIGHT; player_y <= resolved_y;
                    // Top edge -> direct connection to Blue Section 3 bottom edge
                    end else if (at_top && ((pgx >= 6'd4 && pgx <= 6'd5) ||
                                            (pgx >= 6'd8 && pgx <= 6'd9) ||
                                            (pgx >= 6'd18 && pgx <= 6'd21) ||
                                            (pgx >= 6'd30 && pgx <= 6'd31) ||
                                            (pgx >= 6'd34 && pgx <= 6'd35))) begin
                        room_id <= R_BLUE_SEC_3;   player_x <= resolved_x;  player_y <= SPAWN_BOTTOM;
                    // Bottom edge -> direct connection to Blue Section 4 top edge
                    end else if (at_bottom && ((pgx >= 6'd8 && pgx <= 6'd9) ||
                                               (pgx >= 6'd12 && pgx <= 6'd13) ||
                                               (pgx >= 6'd16 && pgx <= 6'd23) ||
                                               (pgx >= 6'd26 && pgx <= 6'd27) ||
                                               (pgx >= 6'd30 && pgx <= 6'd31))) begin
                        room_id <= R_BLUE_SEC_4;   player_x <= resolved_x;  player_y <= SPAWN_TOP;
                    end else begin
                        player_x <= resolved_x; player_y <= resolved_y;
                    end
                end

                // ---------------------------------------------------------
                // 8: Blue Section 3 (Upper Blue Maze + Paths J, K, L, M)
                // ---------------------------------------------------------
                R_BLUE_SEC_3: begin
                    // Top center exit -> Black Castle
                    if (at_top && (pgx >= 6'd16 && pgx <= 6'd23)) begin
                        room_id <= R_BLACK_CASTLE; player_x <= resolved_x;  player_y <= SPAWN_BOTTOM;
                    // Bottom edge -> direct connection to Blue Section 2 top edge
                    end else if (at_bottom && ((pgx >= 6'd4 && pgx <= 6'd5) ||
                                               (pgx >= 6'd8 && pgx <= 6'd9) ||
                                               (pgx >= 6'd18 && pgx <= 6'd21) ||
                                               (pgx >= 6'd30 && pgx <= 6'd31) ||
                                               (pgx >= 6'd34 && pgx <= 6'd35))) begin
                        room_id <= R_BLUE_SEC_2;   player_x <= resolved_x;  player_y <= SPAWN_TOP;
                    // Left edge -> Letter Paths J (upper) & K (lower) -> Blue Section 4 right edge
                    end else if (at_left && ((pgy >= 5'd2 && pgy <= 5'd5) ||
                                             (pgy >= 5'd24 && pgy <= 5'd27))) begin
                        room_id <= R_BLUE_SEC_4;   player_x <= SPAWN_RIGHT; player_y <= resolved_y;
                    // Right edge -> Letter Paths L (upper) & M (lower) -> Blue Section 5 left edge
                    end else if (at_right && ((pgy >= 5'd2 && pgy <= 5'd5) ||
                                              (pgy >= 5'd24 && pgy <= 5'd27))) begin
                        room_id <= R_BLUE_SEC_5;   player_x <= SPAWN_LEFT;  player_y <= resolved_y;
                    end else begin
                        player_x <= resolved_x; player_y <= resolved_y;
                    end
                end

                // ---------------------------------------------------------
                // 9: Blue Section 4 (Lower-Center Blue Maze + Paths J, K)
                // ---------------------------------------------------------
                R_BLUE_SEC_4: begin
                    // Top edge -> direct connection to Blue Section 2 bottom edge
                    if (at_top && ((pgx >= 6'd8 && pgx <= 6'd9) ||
                                   (pgx >= 6'd12 && pgx <= 6'd13) ||
                                   (pgx >= 6'd16 && pgx <= 6'd23) ||
                                   (pgx >= 6'd26 && pgx <= 6'd27) ||
                                   (pgx >= 6'd30 && pgx <= 6'd31))) begin
                        room_id <= R_BLUE_SEC_2;   player_x <= resolved_x;  player_y <= SPAWN_BOTTOM;
                    // Left edge -> direct connection to Blue Section 5 right edge
                    end else if (at_left && ((pgy >= 5'd2 && pgy <= 5'd5) ||
                                             (pgy >= 5'd24 && pgy <= 5'd27))) begin
                        room_id <= R_BLUE_SEC_5;   player_x <= SPAWN_RIGHT; player_y <= resolved_y;
                    // Right edge -> Letter Paths J (upper) & K (lower) -> Blue Section 3 left edge
                    end else if (at_right && ((pgy >= 5'd2 && pgy <= 5'd5) ||
                                              (pgy >= 5'd24 && pgy <= 5'd27))) begin
                        room_id <= R_BLUE_SEC_3;   player_x <= SPAWN_LEFT;  player_y <= resolved_y;
                    end else begin
                        player_x <= resolved_x; player_y <= resolved_y;
                    end
                end

                // ---------------------------------------------------------
                // 10: Blue Section 5 (Lower-Left Blue Maze + Paths L, M, D..I)
                // ---------------------------------------------------------
                R_BLUE_SEC_5: begin
                    // Right edge -> direct connection to Blue Section 4 left edge
                    if (at_right && ((pgy >= 5'd2 && pgy <= 5'd5) ||
                                     (pgy >= 5'd24 && pgy <= 5'd27))) begin
                        room_id <= R_BLUE_SEC_4;   player_x <= SPAWN_LEFT;  player_y <= resolved_y;
                    // Left edge -> Letter Paths L (upper) & M (lower) -> Blue Section 3 right edge
                    end else if (at_left && ((pgy >= 5'd2 && pgy <= 5'd5) ||
                                             (pgy >= 5'd24 && pgy <= 5'd27))) begin
                        room_id <= R_BLUE_SEC_3;   player_x <= SPAWN_RIGHT; player_y <= resolved_y;
                    // Bottom edge -> Letter Paths I, H, G, F, E, D -> Blue Section 1 top edge
                    end else if (at_bottom && (pgx >= 6'd6 && pgx <= 6'd9)) begin
                        // Path I
                        room_id <= R_BLUE_SEC_1;   player_x <= 10'd134;     player_y <= SPAWN_TOP;
                    end else if (at_bottom && (pgx >= 6'd12 && pgx <= 6'd13)) begin
                        // Path H
                        room_id <= R_BLUE_SEC_1;   player_x <= 10'd198;     player_y <= SPAWN_TOP;
                    end else if (at_bottom && (pgx >= 6'd16 && pgx <= 6'd17)) begin
                        // Path G
                        room_id <= R_BLUE_SEC_1;   player_x <= 10'd262;     player_y <= SPAWN_TOP;
                    end else if (at_bottom && (pgx >= 6'd22 && pgx <= 6'd23)) begin
                        // Path F
                        room_id <= R_BLUE_SEC_1;   player_x <= 10'd358;     player_y <= SPAWN_TOP;
                    end else if (at_bottom && (pgx >= 6'd26 && pgx <= 6'd27)) begin
                        // Path E
                        room_id <= R_BLUE_SEC_1;   player_x <= 10'd422;     player_y <= SPAWN_TOP;
                    end else if (at_bottom && (pgx >= 6'd30 && pgx <= 6'd33)) begin
                        // Path D
                        room_id <= R_BLUE_SEC_1;   player_x <= 10'd486;     player_y <= SPAWN_TOP;
                    end else begin
                        player_x <= resolved_x; player_y <= resolved_y;
                    end
                end

                // ---------------------------------------------------------
                // 11: Black Castle Exterior
                // ---------------------------------------------------------
                R_BLACK_CASTLE: begin
                    if (at_bottom && (pgx >= 6'd16 && pgx <= 6'd23)) begin
                        room_id <= R_BLUE_SEC_3;   player_x <= resolved_x;  player_y <= SPAWN_TOP;
                    end else if (at_top && (pgx >= 6'd16 && pgx <= 6'd23)) begin
                        room_id <= R_ORANGE_UPPER; player_x <= resolved_x;  player_y <= SPAWN_BOTTOM;
                    end else begin
                        player_x <= resolved_x; player_y <= resolved_y;
                    end
                end

                // ---------------------------------------------------------
                // 12: Orange Upper
                // ---------------------------------------------------------
                R_ORANGE_UPPER: begin
                    if (at_bottom && (pgx >= 6'd16 && pgx <= 6'd23)) begin
                        room_id <= R_BLACK_CASTLE; player_x <= resolved_x;  player_y <= SPAWN_TOP;
                    end else if (at_top && (pgx >= 6'd16 && pgx <= 6'd23)) begin
                        room_id <= R_PURPLE_TOP;   player_x <= resolved_x;  player_y <= SPAWN_BOTTOM;
                    end else begin
                        player_x <= resolved_x; player_y <= resolved_y;
                    end
                end

                // ---------------------------------------------------------
                // 13: Top Purple Room
                // ---------------------------------------------------------
                R_PURPLE_TOP: begin
                    if (at_bottom && (pgx >= 6'd16 && pgx <= 6'd23)) begin
                        room_id <= R_ORANGE_UPPER; player_x <= resolved_x;  player_y <= SPAWN_TOP;
                    end else begin
                        player_x <= resolved_x; player_y <= resolved_y;
                    end
                end

                default: begin
                    player_x <= resolved_x; player_y <= resolved_y;
                end
            endcase
        end
    end

endmodule