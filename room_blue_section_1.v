module room_blue_section_1 (
    input  wire [9:0]  pixel_x,
    input  wire [9:0]  pixel_y,
    input  wire        gate_open,
    output reg  [11:0] wall_color,
    output wire        wall_hit,
    output wire        doorway_hit,
    output wire        gate_hit
);

    wire [5:0] grid_x = pixel_x[9:4];
    wire [4:0] grid_y = pixel_y[8:4];

    localparam COLOR_BLUE = 12'h24C;


    wire top_walls = (grid_y <= 5'd1) &&
                    ((grid_x <= 6'd7) ||
                     (grid_x >= 6'd10 && grid_x <= 6'd11) ||
                     (grid_x >= 6'd14 && grid_x <= 6'd15) || 
					 (grid_x >= 6'd18 && grid_x <= 6'd21) || 
					 (grid_x >= 6'd24 && grid_x <= 6'd25) ||
					 (grid_x >= 6'd28 && grid_x <= 6'd29) ||
					 (grid_x >= 6'd32));


    wire left_walls = ((grid_x <= 6'd1) && ((grid_y <= 5'd22 && grid_y >= 5'd18) || 
					  (grid_y <= 5'd12 && grid_y >= 5'd7) || (grid_y <= 1))) ||
                     ((grid_x >= 6'd6 && grid_x <= 6'd7) && (grid_y >= 5'd2 && grid_y <= 5'd20)) ||
                     ((grid_x >= 6'd2 && grid_x <= 6'd5) && (grid_y >= 5'd18 && grid_y <= 5'd22));


    wire vert_strips = ((grid_x >= 6'd10 && grid_x <= 6'd11) && (grid_y >= 5'd2 && grid_y <= 5'd22)) ||
                       ((grid_x >= 6'd14 && grid_x <= 6'd15) && (grid_y >= 5'd2 && grid_y <= 5'd13)) ||
                       ((grid_x >= 6'd24 && grid_x <= 6'd25) && (grid_y >= 5'd2 && grid_y <= 5'd13)) ||
                       ((grid_x >= 6'd28 && grid_x <= 6'd29) && (grid_y >= 5'd2 && grid_y <= 5'd22));


    wire center_walls = ((grid_x >= 6'd16 && grid_x <= 6'd23) && (grid_y >= 5'd7 && grid_y <= 5'd13));


    wire right_walls = ((grid_x >= 6'd32 && grid_x <= 6'd33) && (grid_y >= 5'd2 && grid_y <= 5'd20)) ||
                      ((grid_x >= 6'd34 && grid_x <= 6'd37) && (grid_y >= 5'd18 && grid_y <= 5'd22)) ||
                      ((grid_x >= 6'd38) && ((grid_y <= 5'd22 && grid_y >= 5'd18) || 
					  (grid_y <= 5'd12 && grid_y >= 5'd7) || (grid_y <= 1)));


    wire lower_walls  = (grid_y >= 5'd18 && grid_y <= 5'd22) &&
                       ((grid_x >= 6'd2 && grid_x <= 6'd7) ||
                        (grid_x >= 6'd10 && grid_x <= 6'd29) ||
                        (grid_x >= 6'd32 && grid_x <= 6'd37));

    wire bottom_walls = (grid_y >= 5'd28) &&
                       ((grid_x <= 6'd15) || (grid_x >= 6'd24));

    assign doorway_hit = 1'b0;
    assign gate_hit    = 1'b0;
    assign wall_hit    = top_walls || left_walls || vert_strips || center_walls ||
                         right_walls || lower_walls || bottom_walls;

    always @(*) begin
        wall_color = COLOR_BLUE;
    end

endmodule