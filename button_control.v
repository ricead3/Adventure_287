module button_control (
    input  wire       clk,
    input  wire       reset,
    input  wire       frame_tick,
    input  wire [3:1] keys_n,
    input  wire [4:0] joystick_in,
    output wire [4:0] atari_in
);
    reg [3:1] key_meta, pressed;
    reg [4:0] joy_meta, joy;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            key_meta <= 3'b000;
            pressed  <= 3'b000;
            joy_meta <= 5'b00000;
            joy      <= 5'b00000;
        end else begin
            key_meta <= ~keys_n;
            pressed  <= key_meta;
            joy_meta <= joystick_in;
            joy      <= joy_meta;
        end
    end

   
    reg [3:1] last_frame, prior_frame;
    reg action_held;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            last_frame  <= 3'b000;
            prior_frame <= 3'b000;
            action_held <= 1'b0;
        end else if (frame_tick) begin
            prior_frame <= last_frame;
            last_frame  <= pressed;
            // One pickup/drop per press. Releasing fingers one at a time
            // must not move the player or cause a second pickup.
            if (pressed == 3'b111)
                action_held <= 1'b1;
            else if (pressed == 3'b000)
                action_held <= 1'b0;
        end
    end

    wire stable = (pressed == last_frame) && (pressed == prior_frame);
    reg [4:0] buttons;
    always @(*) begin
        buttons = 5'b00000;
        if (action_held)
            buttons = 5'b00001;
        else if (stable) begin
            case (pressed)
                3'b100: buttons = 5'b00100; // KEY3 left
                3'b010: buttons = 5'b10000; // KEY2 up
                3'b001: buttons = 5'b00010; // KEY1 right
                3'b101: buttons = 5'b01000; // KEY3 + KEY1 down
                3'b110: buttons = 5'b10100; // KEY3 + KEY2 up-left
                3'b011: buttons = 5'b10010; // KEY2 + KEY1 up-right
                default: buttons = 5'b00000;
            endcase
        end
    end

    wire [4:0] both = buttons | joy;
    assign atari_in[4] = both[4] & ~both[3];
    assign atari_in[3] = both[3] & ~both[4];
    assign atari_in[2] = both[2] & ~both[1];
    assign atari_in[1] = both[1] & ~both[2];
    assign atari_in[0] = both[0];
endmodule
