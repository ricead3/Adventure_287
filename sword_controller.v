module sword_controller (
    input  wire        clk,
    input  wire        reset,
    input  wire        frame_tick,
    input  wire        video_on,
    input  wire [3:0]  room_id,
    input  wire [9:0]  pixel_x, pixel_y,
    input  wire [9:0]  player_x, player_y,
    input  wire [4:0]  atari_in,
    input  wire        item_busy,
    input  wire [11:0] original_rgb,
    output wire [4:0]  player_controls,
    output wire [11:0] final_rgb,
    output wire        dragon_restart
);

    localparam [3:0] YELLOW_UPPER = 4'd1;
    localparam [3:0] GREEN_DRAGON_ROOM = 4'd4;
    localparam [3:0] YELLOW_DRAGON_ROOM = 4'd5;
    localparam [1:0] LEFT = 0, RIGHT = 1, UP = 2, DOWN = 3;

    reg [3:0] sword_room;
    reg [9:0] sword_x, sword_y;
    reg [1:0] facing;
    reg holding_sword, previous_fire;
    reg green_dead, yellow_dead, sword_hit;

    wire in_green_room = (room_id == GREEN_DRAGON_ROOM);
    wire in_yellow_room = (room_id == YELLOW_DRAGON_ROOM);
    wire sword_reset = reset || dragon_restart;
    wire fire_pressed = atari_in[0] && !previous_fire;

    wire near_sword = (room_id == sword_room) &&
                      (player_x + 10'd20 >= sword_x) &&
                      (player_x <= sword_x + 10'd40) &&
                      (player_y + 10'd20 >= sword_y) &&
                      (player_y <= sword_y + 10'd28);

    wire take_sword = !item_busy && !holding_sword && near_sword;
    wire pass_fire = fire_pressed && !holding_sword && !take_sword;
    assign player_controls = {atari_in[4:1], pass_fire};

    always @(posedge clk or posedge sword_reset) begin
        if (sword_reset) begin
            sword_room <= YELLOW_UPPER;
            sword_x <= 10'd124;
            sword_y <= 10'd296;
            holding_sword <= 1'b0;
            previous_fire <= 1'b0;
            facing <= LEFT;
        end else begin
            previous_fire <= atari_in[0];
            if (fire_pressed) begin
                if (holding_sword) begin
                    holding_sword <= 1'b0;
                    sword_room <= room_id;
                    sword_x <= (player_x > 10'd608) ? 10'd608 : player_x;
                    sword_y <= (player_y > 10'd460) ? 10'd460 : player_y;
                end else if (take_sword) begin
                    holding_sword <= 1'b1;
                end
            end

            if (frame_tick) begin
                if      (atari_in[4]) facing <= UP;
                else if (atari_in[3]) facing <= DOWN;
                else if (atari_in[2]) facing <= LEFT;
                else if (atari_in[1]) facing <= RIGHT;
            end
        end
    end

    reg [9:0] u, v;
    always @(*) begin
        u = pixel_x - sword_x;
        v = pixel_y - sword_y;
        if (holding_sword) begin
            case (facing)
                LEFT: begin
                    u = pixel_x + 10'd32 - player_x;
                    v = pixel_y + 10'd4 - player_y;
                end
                RIGHT: begin
                    u = player_x + 10'd43 - pixel_x;
                    v = pixel_y + 10'd4 - player_y;
                end
                UP: begin
                    u = pixel_y + 10'd32 - player_y;
                    v = pixel_x + 10'd4 - player_x;
                end
                DOWN: begin
                    u = player_y + 10'd43 - pixel_y;
                    v = pixel_x + 10'd4 - player_x;
                end
            endcase
        end
    end

    wire sword_shape =
        (u < 32 && v >= 8 && v < 12) ||
        (u >= 4 && u < 22 && v >= 7 && v < 13) ||
        (u >= 22 && u < 26 && v >= 1 && v < 19) ||
        (u >= 30 && u < 32 && v >= 6 && v < 14);
    wire sword_pixel = video_on && sword_shape &&
                       (holding_sword || room_id == sword_room);

    wire [11:0] green_rgb, yellow_rgb;
    wire green_restart, yellow_restart;
    wire [11:0] dragon_rgb = in_green_room ? green_rgb :
                             in_yellow_room ? yellow_rgb : 12'h000;
    wire dragon_pixel = (dragon_rgb != 12'h000);
    wire contact = holding_sword && sword_pixel && dragon_pixel;

   
    wire freeze_green = green_dead || (in_green_room && sword_hit);
    wire freeze_yellow = yellow_dead || (in_yellow_room && sword_hit);

    always @(posedge clk or posedge sword_reset) begin
        if (sword_reset) begin
            green_dead <= 1'b0;
            yellow_dead <= 1'b0;
            sword_hit <= 1'b0;
        end else if (frame_tick) begin
            if (sword_hit && in_green_room)
                green_dead <= 1'b1;
            if (sword_hit && in_yellow_room)
                yellow_dead <= 1'b1;
            sword_hit <= 1'b0;
        end else if (contact) begin
            sword_hit <= 1'b1;
        end
    end

   
    dragon_controller green_dragon (
        .clk(clk), .reset(reset),
        .frame_tick(frame_tick && !freeze_green),
        .video_on(video_on && in_green_room),
        .room_id((in_green_room || green_dead) ? GREEN_DRAGON_ROOM : 4'd0),
        .pixel_x(pixel_x), .pixel_y(pixel_y),
        .player_x(player_x), .player_y(player_y),
        .original_rgb(12'h000), .final_rgb(green_rgb),
        .dragon_restart(green_restart)
    );

    dragon_controller yellow_dragon (
        .clk(clk), .reset(reset),
        .frame_tick(frame_tick && !freeze_yellow),
        .video_on(video_on && in_yellow_room),
        .room_id((in_yellow_room || yellow_dead) ? YELLOW_DRAGON_ROOM : 4'd0),
        .pixel_x(pixel_x), .pixel_y(pixel_y),
        .player_x(player_x), .player_y(player_y),
        .original_rgb(12'h000), .final_rgb(yellow_rgb),
        .dragon_restart(yellow_restart)
    );

    assign dragon_restart = green_restart || yellow_restart;
    wire player_pixel = (pixel_x >= player_x && pixel_x < player_x + 10'd12 &&
                         pixel_y >= player_y && pixel_y < player_y + 10'd12);
    assign final_rgb = sword_pixel ? 12'hDD3 :
                       player_pixel ? original_rgb :
                       dragon_pixel ? dragon_rgb : original_rgb;
endmodule