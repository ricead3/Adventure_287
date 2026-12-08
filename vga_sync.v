module vga_sync (
    input  wire       clk_25mhz,
    input  wire       reset,
    output reg        hsync,
    output reg        vsync,
    output wire       video_on,
    output reg  [9:0] pixel_x,
    output reg  [9:0] pixel_y
);

    // 640x480 @ 60Hz VGA Timing Parameters
    localparam H_DISPLAY = 640;
    localparam H_FRONT   = 16;
    localparam H_SYNC    = 96;
    localparam H_BACK    = 48;
    localparam H_MAX     = H_DISPLAY + H_FRONT + H_SYNC + H_BACK - 1; // 799

    localparam V_DISPLAY = 480;
    localparam V_FRONT   = 10;
    localparam V_SYNC    = 2;
    localparam V_BACK    = 33;
    localparam V_MAX     = V_DISPLAY + V_FRONT + V_SYNC + V_BACK - 1; // 524

    // Horizontal and vertical pixel counters
    always @(posedge clk_25mhz or posedge reset) begin
        if (reset == 1'b1) begin
            pixel_x <= 10'd0;
            pixel_y <= 10'd0;
        end else begin
            if (pixel_x == H_MAX) begin
                pixel_x <= 10'd0;
                if (pixel_y == V_MAX)
                    pixel_y <= 10'd0;
                else
                    pixel_y <= pixel_y + 10'd1;
            end else begin
                pixel_x <= pixel_x + 10'd1;
            end
        end
    end

    // Active-low sync pulses
    always @(posedge clk_25mhz or posedge reset) begin
        if (reset == 1'b1) begin
            hsync <= 1'b1;
            vsync <= 1'b1;
        end else begin
            hsync <= ~((pixel_x >= (H_DISPLAY + H_FRONT)) &&
                       (pixel_x <  (H_DISPLAY + H_FRONT + H_SYNC)));
            vsync <= ~((pixel_y >= (V_DISPLAY + V_FRONT)) &&
                       (pixel_y <  (V_DISPLAY + V_FRONT + V_SYNC)));
        end
    end

    // High only inside the visible 640x480 region
    assign video_on = (pixel_x < H_DISPLAY) && (pixel_y < V_DISPLAY);

endmodule