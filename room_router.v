module room_router (
    input  wire [9:0]  pixel_x,
    input  wire [9:0]  pixel_y,
    input  wire [3:0]  room_id,      // 0 to 13 in progression order
    input  wire        gate_open,
    output reg  [11:0] wall_color,
    output reg         wall_hit,
    output reg         doorway_hit,
    output reg         gate_hit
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
    room_yellow_upper u_r1 (
        .pixel_x(pixel_x), .pixel_y(pixel_y), .gate_open(gate_open),
        .wall_color(c1), .wall_hit(w1), .doorway_hit(d1), .gate_hit(g1)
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