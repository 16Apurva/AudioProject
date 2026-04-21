`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/21/2026 12:09:09 PM
// Design Name: 
// Module Name: uart_tx_32
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


`timescale 1ns / 1ps

module uart_tx_32 #
(
    parameter CLK_FREQ = 100_000_000,
    parameter BAUD_RATE = 921600
)
(
    input clk,
    input start,
    input [31:0] data_in,

    output tx,
    output reg busy
);

// ---------------- UART TX ----------------
reg send = 0;
reg [7:0] tx_data;
wire uart_busy;

uart_tx #(
    .CLK_FREQ(CLK_FREQ),
    .BAUD_RATE(BAUD_RATE)
) uart_inst (
    .clk(clk),
    .send(send),
    .data(tx_data),
    .tx(tx),
    .busy(uart_busy)
);

// ---------------- FSM ----------------
reg [2:0] state = 0;
reg [31:0] data_reg;

always @(posedge clk)
begin
    send <= 0;

    case(state)

        // IDLE
        0: begin
            busy <= 0;
            if(start)
            begin
                busy <= 1;
                data_reg <= data_in;
                state <= 1;
            end
        end

        // SYNC BYTE
        1: if(!uart_busy) begin
                send <= 1;
                tx_data <= 8'hAA;
                state <= 2;
           end

        // BYTE 3 (MSB)
        2: if(!uart_busy) begin
                send <= 1;
                tx_data <= data_reg[31:24];
                state <= 3;
           end

        // BYTE 2
        3: if(!uart_busy) begin
                send <= 1;
                tx_data <= data_reg[23:16];
                state <= 4;
           end

        // BYTE 1
        4: if(!uart_busy) begin
                send <= 1;
                tx_data <= data_reg[15:8];
                state <= 5;
           end

        // BYTE 0 (LSB)
        5: if(!uart_busy) begin
                send <= 1;
                tx_data <= data_reg[7:0];
                state <= 0;
           end

    endcase
end

endmodule
