module collision_check (
    input  wire [9:0] bx,
    input  wire [9:0] by,
    input  wire [9:0] size,
    input  wire [3:0] room_id,
    input  wire       gate_open,
    output wire       blocked
);

    wire [9:0] x_mid   = bx + (size >> 1);
    wire [9:0] x_right = bx + size - 10'd1;
    wire [9:0] y_mid   = by + (size >> 1);
    wire [9:0] y_bot   = by + size - 10'd1;

    wire w_tl, g_tl, w_tr, g_tr, w_bl, g_bl, w_br, g_br, w_c, g_c;

    room_router u_c_tl (.pixel_x(bx),      .pixel_y(by),    .room_id(room_id), .gate_open(gate_open), .wall_color(), .wall_hit(w_tl), .doorway_hit(), .gate_hit(g_tl));
    room_router u_c_tr (.pixel_x(x_right), .pixel_y(by),    .room_id(room_id), .gate_open(gate_open), .wall_color(), .wall_hit(w_tr), .doorway_hit(), .gate_hit(g_tr));
    room_router u_c_bl (.pixel_x(bx),      .pixel_y(y_bot), .room_id(room_id), .gate_open(gate_open), .wall_color(), .wall_hit(w_bl), .doorway_hit(), .gate_hit(g_bl));
    room_router u_c_br (.pixel_x(x_right), .pixel_y(y_bot), .room_id(room_id), .gate_open(gate_open), .wall_color(), .wall_hit(w_br), .doorway_hit(), .gate_hit(g_br));
    room_router u_c_ct (.pixel_x(x_mid),   .pixel_y(y_mid), .room_id(room_id), .gate_open(gate_open), .wall_color(), .wall_hit(w_c),  .doorway_hit(), .gate_hit(g_c));

    assign blocked = w_tl || g_tl || w_tr || g_tr || w_bl || g_bl || w_br || g_br || w_c || g_c;

endmodule