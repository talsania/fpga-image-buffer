`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer: 
// Krishang Talsania
// Create Date: 14.12.2025 18:44:35
// Module Name: clk_25
// Description: 
// This module generates a 25 MHz clock ENABLE signal from 100 MHz clock.
// It is NOT a clock output - it's an enable signal that pulses every 4 cycles.
// Revision:
// Revision 0.01 - File Created
// Revision 0.02 - FIXED: Changed to clock enable instead of fabric clock
//////////////////////////////////////////////////////////////////////////////////
module clk_25 (
    input  wire clk,
    output reg  clk_25
);
    reg [1:0] count = 0;
    
    always @(posedge clk) begin
        count <= count + 1;
        clk_25 <= (count == 2'b00);  // Pulses high for 1 cycle every 4 cycles
    end
endmodule