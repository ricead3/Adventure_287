module dragon_controller (
    input wire clk,
    input wire reset,
    input wire frame_tick,
    input wire video_on,

    input wire [3:0] room_id,
    input wire [9:0] pixel_x,
    input wire [9:0] pixel_y,
    input wire [9:0] player_x,
    input wire [9:0] player_y,

    input wire [11:0] original_rgb,

    output wire [11:0] final_rgb,
    output reg dragon_restart
);

    localparam GREEN_ROOM = 4'd4;
    localparam YELLOW_ROOM = 4'd5;

    localparam GREEN_COLOR = 12'h5B5;
    localparam YELLOW_COLOR = 12'hDD4;

    reg [9:0] dragon_x;
    reg [9:0] dragon_y;

    reg [3:0] previous_room;
    reg hit_this_frame;

    wire green_active;
    wire yellow_active;
    wire dragon_active;

    wire [9:0] dx;
    wire [9:0] dy;

    wire [7:0] sprite_row;

    wire dragon_pixel;
    wire player_pixel;
    wire collision;

    wire [11:0] dragon_color;

    assign green_active = (room_id == GREEN_ROOM);
    assign yellow_active = (room_id == YELLOW_ROOM);

    assign dragon_active =
        green_active || yellow_active;

    // Dragon pixel coordinates
    assign dx = pixel_x - dragon_x;
    assign dy = pixel_y - dragon_y;

    // Dragon sprite
    assign sprite_row =
        (dy < 10'd5)   ? 8'b00000110 :
        (dy < 10'd10)  ? 8'b00001111 :
        (dy < 10'd15)  ? 8'b11110011 :
        (dy < 10'd20)  ? 8'b11111110 :
        (dy < 10'd25)  ? 8'b00001110 :
        (dy < 10'd30)  ? 8'b00000100 :
        (dy < 10'd35)  ? 8'b00000100 :
        (dy < 10'd40)  ? 8'b00011110 :
        (dy < 10'd45)  ? 8'b00111111 :
        (dy < 10'd50)  ? 8'b01111111 :
        (dy < 10'd55)  ? 8'b11100011 :
        (dy < 10'd60)  ? 8'b11000011 :
        (dy < 10'd65)  ? 8'b11000011 :
        (dy < 10'd70)  ? 8'b11000111 :
        (dy < 10'd75)  ? 8'b11111111 :
        (dy < 10'd80)  ? 8'b00111100 :
        (dy < 10'd85)  ? 8'b00001000 :
        (dy < 10'd90)  ? 8'b10001111 :
        (dy < 10'd95)  ? 8'b11100001 :
        (dy < 10'd100) ? 8'b00111111 :
                         8'b00000000;

    // Draw dragon
    assign dragon_pixel =
        video_on &&
        dragon_active &&
        (room_id == previous_room) &&
        (dx < 10'd32) &&
        (dy < 10'd100) &&
        sprite_row[7 - dx[4:2]];

    // Select dragon color
    assign dragon_color =
        yellow_active ? YELLOW_COLOR : GREEN_COLOR;

    // Display dragon over existing game
    assign final_rgb =
        dragon_pixel ? dragon_color : original_rgb;

    // Player collision detection
    assign player_pixel =
        (pixel_x >= player_x) &&
        (pixel_x < player_x + 10'd12) &&
        (pixel_y >= player_y) &&
        (pixel_y < player_y + 10'd12);

    assign collision = dragon_pixel && player_pixel;

    // Dragon movement and game restart
    always @(posedge clk or posedge reset) begin

        if (reset) begin

            dragon_x <= 10'd324;
            dragon_y <= 10'd257;
            previous_room <= 4'd0;
            dragon_restart <= 1'b0;
            hit_this_frame <= 1'b0;

        end

        else begin

            previous_room <= room_id;
            dragon_restart <= 1'b0;

            // Reset dragon position when entering room
            if (room_id != previous_room) begin

                dragon_x <= 10'd324;
                hit_this_frame <= 1'b0;

                if (yellow_active)
                    dragon_y <= 10'd348;
                else
                    dragon_y <= 10'd257;

            end

            else if (dragon_active) begin

                // Remember collision during current frame
                if (collision)
                    hit_this_frame <= 1'b1;

                if (frame_tick) begin

                    // Restart game upon death
                    if (hit_this_frame)
                        dragon_restart <= 1'b1;

                    hit_this_frame <= 1'b0;

                    // Move horizontally toward player
                    if ((player_x + 10'd6 > dragon_x + 10'd16)
                        && (dragon_x < 10'd576))

                        dragon_x <= dragon_x + 10'd1;

                    else if ((player_x + 10'd6 < dragon_x + 10'd16)
                             && (dragon_x > 10'd32))

                        dragon_x <= dragon_x - 10'd1;

                    // Move vertically toward player
                    if ((player_y + 10'd6 > dragon_y + 10'd50)
                        && (dragon_y < 10'd348))

                        dragon_y <= dragon_y + 10'd1;

                    else if ((player_y + 10'd6 < dragon_y + 10'd50)
                             && (dragon_y > 10'd32))

                        dragon_y <= dragon_y - 10'd1;

                end

            end

            else begin
                hit_this_frame <= 1'b0;
            end

        end

    end

endmodule