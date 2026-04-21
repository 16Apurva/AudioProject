//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/20/2026 12:03:17 PM
// Design Name: 
// Module Name: uart_rx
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

module uart_rx #
(
    parameter CLK_FREQ = 100_000_000,
    parameter BAUD_RATE = 921600
)
(
    input clk,
    input rx,

    output reg [7:0] data = 0,
    output reg valid = 0
);

localparam CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

reg [31:0] clk_count = 0;
reg [3:0] bit_index = 0;
reg [7:0] rx_shift = 0;

reg receiving = 0;

always @(posedge clk)
begin
    valid <= 0;

    // Detect START bit (rx goes LOW)
    if (!receiving && rx == 0)
    begin
        receiving <= 1;
        clk_count <= CLKS_PER_BIT/2; // sample middle
        bit_index <= 0;
    end

    else if (receiving)
    begin
        if (clk_count < CLKS_PER_BIT-1)
        begin
            clk_count <= clk_count + 1;
        end
        else
        begin
            clk_count <= 0;

            // Read bits
            if (bit_index < 8)
            begin
                rx_shift[bit_index] <= rx;
                bit_index <= bit_index + 1;
            end
            else
            begin
                // STOP bit
                receiving <= 0;
                data <= rx_shift;
                valid <= 1;
            end
        end
    end
end

endmodule
