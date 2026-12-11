module room_router (
	 input  wire        clk_25mhz,
    input  wire        reset,
    input  wire        frame_tick,
    input  wire [9:0]  pixel_x,
    input  wire [9:0]  pixel_y,
    input  wire [3:0]  room_id,      // 0 to 13 in progression order
    input  wire        gate_open,
    output reg  [11:0] wall_color,
    output reg         wall_hit,
    output reg         doorway_hit,
    output reg         gate_hit,
	 input  wire        game_won
);

    wire [11:0] c0, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13;
    wire        w0, w1, w2, w3, w4, w5, w6, w7, w8, w9, w10, w11, w12, w13;
    wire        d0, d1, d2, d3, d4, d5, d6, d7, d8, d9, d10, d11, d12, d13;
    wire        g0, g1, g2, g3, g4, g5, g6, g7, g8, g9, g10, g11, g12, g13;

    // 0: Yellow Castle Exterior
    room_yellow_lower u_r0 (
        .pixel_x(pixel_x), .pixel_y(pixel_y), .gate_open(gate_open),
        .wall_color(c0), .wall_hit(w0), .doorway_hit(d0), .gate_hit(g0)
    );
    // 1: Yellow Upper Room
    room_yellow_upper u_r1 (		  .clk_25mhz(clk_25mhz),
        .reset(reset),
        .frame_tick(frame_tick),
        .pixel_x(pixel_x), .pixel_y(pixel_y), .gate_open(gate_open),
        .wall_color(c1), .wall_hit(w1), .doorway_hit(d1), .gate_hit(g1), .game_won(game_won)
    );
    // 2: Center Green Hall
    room_green_hall_center u_r2 (
        .pixel_x(pixel_x), .pixel_y(pixel_y), .gate_open(gate_open),
        .wall_color(c2), .wall_hit(w2), .doorway_hit(d2), .gate_hit(g2)
    );
    // 3: Right Green Hall
    room_green_hall_right u_r3 (
        .pixel_x(pixel_x), .pixel_y(pixel_y), .gate_open(gate_open),
        .wall_color(c3), .wall_hit(w3), .doorway_hit(d3), .gate_hit(g3)
    );
    // 4: Bottom-Right Orange Room
    room_orange_lower_right u_r4 (
        .pixel_x(pixel_x), .pixel_y(pixel_y), .gate_open(gate_open),
        .wall_color(c4), .wall_hit(w4), .doorway_hit(d4), .gate_hit(g4)
    );
    // 5: Left Green Hall
    room_green_hall_left u_r5 (
        .pixel_x(pixel_x), .pixel_y(pixel_y), .gate_open(gate_open),
        .wall_color(c5), .wall_hit(w5), .doorway_hit(d5), .gate_hit(g5)
    );
	 // 6: Blue Section 1 (Corridor)
    room_blue_section_1 u_r6 (
        .pixel_x(pixel_x), .pixel_y(pixel_y), .gate_open(gate_open),
        .wall_color(c6), .wall_hit(w6), .doorway_hit(d6), .gate_hit(g6)
    );
	 // 7: Blue Section 2 (Mid-Left Maze)
    room_blue_section_2 u_r7 (
        .pixel_x(pixel_x), .pixel_y(pixel_y), .gate_open(gate_open),
        .wall_color(c7), .wall_hit(w7), .doorway_hit(d7), .gate_hit(g7)
    );
    // 8: Blue Section 3 (Upper Blue Maze)
    room_blue_section_3 u_r8 (
        .pixel_x(pixel_x), .pixel_y(pixel_y), .gate_open(gate_open),
        .wall_color(c8), .wall_hit(w8), .doorway_hit(d8), .gate_hit(g8)
    );
    // 9: Blue Section 4 (Lower-Center Blue Maze)
    room_blue_section_4 u_r9 (
        .pixel_x(pixel_x), .pixel_y(pixel_y), .gate_open(gate_open),
        .wall_color(c9), .wall_hit(w9), .doorway_hit(d9), .gate_hit(g9)
    );
    // 10: Blue Section 5 (Lower-Left Blue Maze)
    room_blue_section_5 u_r10 (
        .pixel_x(pixel_x), .pixel_y(pixel_y), .gate_open(gate_open),
        .wall_color(c10), .wall_hit(w10), .doorway_hit(d10), .gate_hit(g10)
    );
    // 11: Black Castle Exterior
    room_black_castle u_r11 (
        .pixel_x(pixel_x), .pixel_y(pixel_y), .gate_open(gate_open),
        .wall_color(c11), .wall_hit(w11), .doorway_hit(d11), .gate_hit(g11)
    );
    // 12: Orange Room
    room_orange_upper u_r12 (
        .pixel_x(pixel_x), .pixel_y(pixel_y), .gate_open(gate_open),
        .wall_color(c12), .wall_hit(w12), .doorway_hit(d12), .gate_hit(g12)
    );
    // 13: Top Purple Room
    room_purple_top u_r13 (
        .pixel_x(pixel_x), .pixel_y(pixel_y), .gate_open(gate_open),
        .wall_color(c13), .wall_hit(w13), .doorway_hit(d13), .gate_hit(g13)
    );


    always @(*) begin
        case (room_id)
            4'd0:  begin wall_color = c0;  wall_hit = w0;  doorway_hit = d0;  gate_hit = g0;  end
            4'd1:  begin wall_color = c1;  wall_hit = w1;  doorway_hit = d1;  gate_hit = g1;  end
            4'd2:  begin wall_color = c2;  wall_hit = w2;  doorway_hit = d2;  gate_hit = g2;  end
            4'd3:  begin wall_color = c3;  wall_hit = w3;  doorway_hit = d3;  gate_hit = g3;  end
            4'd4:  begin wall_color = c4;  wall_hit = w4;  doorway_hit = d4;  gate_hit = g4;  end
            4'd5:  begin wall_color = c5;  wall_hit = w5;  doorway_hit = d5;  gate_hit = g5;  end
            4'd6:  begin wall_color = c6;  wall_hit = w6;  doorway_hit = d6;  gate_hit = g6;  end
            4'd7:  begin wall_color = c7;  wall_hit = w7;  doorway_hit = d7;  gate_hit = g7;  end
            4'd8:  begin wall_color = c8;  wall_hit = w8;  doorway_hit = d8;  gate_hit = g8;  end
            4'd9:  begin wall_color = c9;  wall_hit = w9;  doorway_hit = d9;  gate_hit = g9;  end
            4'd10: begin wall_color = c10; wall_hit = w10; doorway_hit = d10; gate_hit = g10; end
            4'd11: begin wall_color = c11; wall_hit = w11; doorway_hit = d11; gate_hit = g11; end
            4'd12: begin wall_color = c12; wall_hit = w12; doorway_hit = d12; gate_hit = g12; end
            4'd13: begin wall_color = c13; wall_hit = w13; doorway_hit = d13; gate_hit = g13; end
            default: begin wall_color = c0; wall_hit = w0; doorway_hit = d0; gate_hit = g0; end
        endcase
    end

endmodule