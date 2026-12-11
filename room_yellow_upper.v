module room_yellow_upper (
	 input  wire        clk_25mhz,
    input  wire        reset,
    input  wire        frame_tick,
    input  wire [9:0]  pixel_x,
    input  wire [9:0]  pixel_y,
    input  wire        gate_open,
    output reg  [11:0] wall_color,
    output wire        wall_hit,
    output wire        doorway_hit,
    output wire        gate_hit,
	 input  wire        game_won
);

    wire [5:0] grid_x = pixel_x[9:4];
    wire [4:0] grid_y = pixel_y[8:4];

    localparam COLOR_YELLOW = 12'hEC0;

    wire top_wall    = (grid_y <= 5'd1);
    wire side_wall   = (grid_x <= 6'd1) || (grid_x >= 6'd38);
    wire bottom_wall = (grid_y >= 5'd28) && ((grid_x < 6'd16) || (grid_x > 6'd23));

    assign doorway_hit = 1'b0;
    assign gate_hit    = 1'b0;
    assign wall_hit    = top_wall || side_wall || bottom_wall;
	 
	 // Cycle rainbow color for win
		 reg [2:0] frame_div;
		 reg [2:0] rainbow_idx;

		 always @(posedge clk_25mhz or posedge reset) begin
			  if (reset == 1'b1) begin
					frame_div   <= 3'd0;
					rainbow_idx <= 3'd0;
			  end else if (frame_tick == 1'b1) begin
					if (frame_div == 3'd7) begin
						 frame_div   <= 3'd0;
						 rainbow_idx <= (rainbow_idx == 3'd6) ? 3'd0 : (rainbow_idx + 3'd1);
					end else begin
						 frame_div <= frame_div + 3'd1;
					end
			  end
		 end

		 reg [11:0] room_color;
		 always @(*) begin
			  case (rainbow_idx)
					3'd0:    room_color = 12'hF00; // Red
					3'd1:    room_color = 12'hF80; // Orange
					3'd2:    room_color = 12'hFF0; // Yellow
					3'd3:    room_color = 12'h0F0; // Green
					3'd4:    room_color = 12'h0FF; // Cyan
					3'd5:    room_color = 12'h00F; // Blue
					default: room_color = 12'hA0F; // Violet
			  endcase
		 end

	 

    always @(*) begin
	     if (game_won == 1'b1) begin
		  wall_color = room_color;
		  end if (game_won == 1'b0) begin
        wall_color = COLOR_YELLOW;
		  end
    end

endmodule