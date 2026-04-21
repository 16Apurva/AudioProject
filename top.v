`timescale 1ns / 1ps

module top(
    input clk,
    input rx,
    output tx,

    output [31:0] debug_sample,
    output valid_out
);

// ---------------- UART RX ----------------
wire [7:0] rx_data;
wire rx_valid;

uart_rx uart0 (
    .clk(clk),
    .rx(rx),
    .data(rx_data),
    .valid(rx_valid)
);

// ---------------- PACKET PARSER ----------------
wire [31:0] sample;
wire valid_sample;

uart_packet_rx parser (
    .clk(clk),
    .rx_data(rx_data),
    .rx_valid(rx_valid),
    .sample(sample),
    .valid_sample(valid_sample)
);

// ---------------- LMS ----------------
wire [31:0] e_out;

lms_q31_hls lms_inst (
    .clk(clk),
    .rst(0),
    .valid_in(valid_sample),
    .x_in(sample),
    .d_in(sample),   // loopback for testing(can check by providing 32'h12345678)so output must be  AA 12 34 56 78 
    .e_out(e_out),
    .valid_out(valid_out)
);
// ---------------- UART TX (32-bit) ----------------
uart_tx_32 tx_inst (
    .clk(clk),
    .start(valid_out),   // send when LMS output ready
    .data_in(e_out),
    .tx(tx),
    .busy()
);

// Debug
assign debug_sample = sample;

endmodule