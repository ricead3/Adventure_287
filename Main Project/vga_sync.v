module vga_sync (
    input wire clk_25mhz,      // 25 MHz pixel clock
    input wire reset,
    output wire hsync,
    output wire vsync,
    output wire video_on,
    output wire [9:0] pixel_x, // Current X coordinate (0-799)
    output wire [9:0] pixel_y  // Current Y coordinate (0-524)
);

    // 640x480 @ 60Hz timing constants
    localparam H_DISPLAY = 640;
    localparam H_FP      = 16;
    localparam H_SYNC    = 96;
    localparam H_BP      = 48;
    localparam H_MAX     = 799; // 640 + 16 + 96 + 48 - 1

    localparam V_DISPLAY = 480;
    localparam V_FP      = 10;
    localparam V_SYNC    = 2;
    localparam V_BP      = 33;
    localparam V_MAX     = 524; // 480 + 10 + 2 + 33 - 1

    reg [9:0] h_count = 0;
    reg [9:0] v_count = 0;

    // Horizontal and Vertical Counters
    always @(posedge clk_25mhz or posedge reset) begin
        if (reset) begin
            h_count <= 0;
            v_count <= 0;
        end else begin
            if (h_count == H_MAX) begin
                h_count <= 0;
                if (v_count == V_MAX)
                    v_count <= 0;
                else
                    v_count <= v_count + 1;
            end else begin
                h_count <= h_count + 1;
            end
        end
    end

    // Active-low sync pulses
    assign hsync = ~((h_count >= (H_DISPLAY + H_FP)) && 
                     (h_count <  (H_DISPLAY + H_FP + H_SYNC)));
                     
    assign vsync = ~((v_count >= (V_DISPLAY + V_FP)) && 
                     (v_count <  (V_DISPLAY + V_FP + V_SYNC)));

    // High only when inside the visible 640x480 area
    assign video_on = (h_count < H_DISPLAY) && (v_count < V_DISPLAY);

    assign pixel_x = h_count;
    assign pixel_y = v_count;

endmodule