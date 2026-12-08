module player_controller (
    input  wire       clk_25mhz,
    input  wire       reset,
    input  wire       frame_tick,       // 1-clock pulse once per 60Hz frame
    input  wire [4:0] atari_in,         // [4:1] = {Up, Down, Left, Right}, [0] = A
    input  wire       sw_gate_override, // Optional manual gate switch
    output reg  [3:0] room_id,          // IDs of the rooms
    output reg  [9:0] player_x,         // Top-left X of 12x12 player square
    output reg  [9:0] player_y,         // Top-left Y of 12x12 player square
    output reg  [3:0] key_room,         // Room where the key is located
    output reg  [9:0] key_x,            // Top-left X of 12x12 key
    output reg  [9:0] key_y,            // Top-left Y of 12x12 key
    output reg        carrying_key,     // 1 = player holds key
    output reg        gate_unlocked,    // 1 = unlocked by key
    output wire       gate_open         // If gate is open or not for collision detection and rendering
);

    // Room IDs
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

    wire move_up    = atari_in[4];
    wire move_down  = atari_in[3];
    wire move_left  = atari_in[2];
    wire move_right = atari_in[1];
    wire fire_btn   = atari_in[0];

    assign gate_open = gate_unlocked || sw_gate_override;

    // Edge detector for Fire button (A) on clk_25mhz
    reg fire_prev;
    wire fire_pressed = (fire_btn == 1'b1) && (fire_prev == 1'b0);

    always @(posedge clk_25mhz or posedge reset) begin
        if (reset == 1'b1)
            fire_prev <= 1'b0;
        else
            fire_prev <= fire_btn;
    end

    // Player next position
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

    // Key proximity and castle gate proximity in castle room
    wire near_key = (room_id == key_room) &&
                    (player_x + 10'd24 >= key_x) && (key_x + 10'd24 >= player_x) &&
                    (player_y + 10'd24 >= key_y) && (key_y + 10'd24 >= player_y);

    wire near_gate = (room_id == R_YELLOW_LOWER) &&
                     (player_x + 10'd24 >= 10'd288) && (player_x <= 10'd352) &&
                     (player_y + 10'd24 >= 10'd192) && (player_y <= 10'd288);

    // Fire button pickup / drop and key carrying
    always @(posedge clk_25mhz or posedge reset) begin
        if (reset == 1'b1) begin
            carrying_key <= 1'b0;
            key_room     <= R_GREEN_CENTER;
            key_x        <= 10'd320;
            key_y        <= 10'd360;
        end else begin
            if (fire_pressed == 1'b1) begin
                if ((carrying_key == 1'b0) && (near_key == 1'b1)) begin
                    carrying_key <= 1'b1;
                end else if (carrying_key == 1'b1) begin
                    carrying_key <= 1'b0;
                    key_room     <= room_id;
                    key_x        <= player_x;
                    key_y        <= player_y;
                end
            end else if (carrying_key == 1'b1) begin
                key_room <= room_id;
                key_x    <= (player_x >= 10'd28) ? (player_x - 10'd28) : (player_x + 10'd16);
                key_y    <= player_y;
            end
        end
    end

    // Unlock castle gate when carrying key near gate in castle room
    always @(posedge clk_25mhz or posedge reset) begin
        if (reset == 1'b1) begin
            gate_unlocked <= 1'b0;
        end else if ((carrying_key == 1'b1) && (near_gate == 1'b1)) begin
            gate_unlocked <= 1'b1;
        end
    end

    // Grid coordinates of player center for path/edge detection
    wire [9:0] p_cx = resolved_x + 10'd6;
    wire [9:0] p_cy = player_y + 10'd6;
    wire [5:0] pgx  = p_cx[9:4]; 
    wire [4:0] pgy  = p_cy[8:4]; 


    // Movement and room-to-room transitions on 60Hz frame_tick
    always @(posedge clk_25mhz or posedge reset) begin
        if (reset == 1'b1) begin
            room_id  <= R_YELLOW_LOWER;
            player_x <= 10'd320;
            player_y <= 10'd352;
        end else if (frame_tick == 1'b1) begin
            // room-to-room edge transitions
            if ((room_id == R_YELLOW_LOWER) && (pgx >= 6'd16 && pgx <= 6'd23) && (player_y <= MOVE_SPEED)) begin
                room_id <= R_YELLOW_UPPER; player_x <= resolved_x; player_y <= 10'd428;
            end else if ((room_id == R_YELLOW_LOWER) && (pgx >= 6'd16 && pgx <= 6'd23) && (player_y >= 10'd480 - PLAYER_SIZE - MOVE_SPEED)) begin
                room_id <= R_GREEN_CENTER; player_x <= resolved_x; player_y <= 10'd36;
            end else if ((room_id == R_YELLOW_UPPER) && (pgx >= 6'd16 && pgx <= 6'd23) && (player_y >= 10'd480 - PLAYER_SIZE - MOVE_SPEED)) begin
                room_id <= R_YELLOW_LOWER; player_x <= resolved_x; player_y <= 10'd36;
					 
            end else if ((room_id == R_GREEN_CENTER) && (pgx >= 6'd18 && pgx <= 6'd23) && (player_y <= MOVE_SPEED)) begin
                room_id <= R_YELLOW_LOWER; player_x <= resolved_x; player_y <= 10'd428;
            end else if ((room_id == R_GREEN_CENTER) && (pgy >= 5'd8 && pgy <= 5'd21) && (resolved_x <= MOVE_SPEED)) begin
                room_id <= R_GREEN_LEFT; player_x <= 10'd592; player_y <= player_y;
            end else if ((room_id == R_GREEN_CENTER) && (pgy >= 5'd8 && pgy <= 5'd21) && (resolved_x >= 10'd640 - PLAYER_SIZE - MOVE_SPEED)) begin
                room_id <= R_GREEN_RIGHT; player_x <= 10'd36; player_y <= player_y;

            end else if ((room_id == R_GREEN_RIGHT) && (pgy >= 5'd8 && pgy <= 5'd21) && (resolved_x <= MOVE_SPEED)) begin
                room_id <= R_GREEN_CENTER; player_x <= 10'd592; player_y <= player_y;
            end else if ((room_id == R_GREEN_RIGHT) && (pgx >= 6'd28 && pgx <= 6'd33) && (player_y >= 10'd480 - PLAYER_SIZE - MOVE_SPEED)) begin
                room_id <= R_ORANGE_LR; player_x <= resolved_x; player_y <= 10'd36;
            end else if ((room_id == R_ORANGE_LR) && (pgx >= 6'd28 && pgx <= 6'd33) && (player_y <= MOVE_SPEED)) begin
                room_id <= R_GREEN_RIGHT; player_x <= resolved_x; player_y <= 10'd428;

            end else if ((room_id == R_GREEN_LEFT) && (pgy >= 5'd8 && pgy <= 5'd21) && (resolved_x >= 10'd640 - PLAYER_SIZE - MOVE_SPEED)) begin
                room_id <= R_GREEN_CENTER; player_x <= 10'd36; player_y <= player_y;
            end else if ((room_id == R_GREEN_LEFT) && (pgx >= 6'd7 && pgx <= 6'd12) && (player_y <= MOVE_SPEED)) begin
                room_id <= R_BLUE_SEC_1; player_x <= resolved_x; player_y <= 10'd428;

            // Movement collision enforcing
            end else begin
                if (x_blocked == 1'b0)
                    player_x <= cand_x;
                if (y_blocked == 1'b0)
                    player_y <= cand_y;
            end
        end
    end

endmodule