`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/20/2026 12:06:15 PM
// Design Name: 
// Module Name: uart_packet_rx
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

module uart_packet_rx(
    input clk,
    input [7:0] rx_data,
    input rx_valid,

    output reg [31:0] sample = 0,
    output reg valid_sample = 0
);

reg [2:0] state = 0;

always @(posedge clk)
begin
    valid_sample <= 0;

    if (rx_valid)
    begin
        case(state)

            // WAIT FOR SYNC
            0: if (rx_data == 8'hAA)
                    state <= 1;

            // BYTE 3 (MSB)
            1: begin
                sample[31:24] <= rx_data;
                state <= 2;
            end

            // BYTE 2
            2: begin
                sample[23:16] <= rx_data;
                state <= 3;
            end

            // BYTE 1
            3: begin
                sample[15:8] <= rx_data;
                state <= 4;
            end

            // BYTE 0 (LSB)
            4: begin
                sample[7:0] <= rx_data;
                valid_sample <= 1;
                state <= 0;
            end

        endcase
    end
end

endmodule