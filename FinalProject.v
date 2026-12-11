module FinalProject (
    output [4:0] LEDR // Connect to 5 LEDs on your FPGA board
);

    wire [4:0] atari_in;

    // 1. The Quartus ISSP IP core you generated
    issp_ctrl u_issp (
        .source (atari_in)
    );

    // 2. Drive your board's LEDs directly to test the controller inputs
    assign LEDR = atari_in;

endmodule