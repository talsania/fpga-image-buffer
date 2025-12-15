`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer: 
// Krishang Talsania
// Create Date: 14.12.2025 18:48:01
// Module Name: vga_timing
// Description: 
// This module generates VGA synchronization signals and pixel coordinates for
// 640×480@60Hz using clock enable signal.
// Revision:
// Revision 0.01 - File Created
// Revision 0.02 - Updated to use clock enable properly
//////////////////////////////////////////////////////////////////////////////////
module vga_timing (
    input wire clk,
    input wire clk_25,      // Clock enable signal
    output reg hsync,
    output reg vsync,
    output wire active,
    output reg [9:0] x,
    output reg [9:0] y
);
    always @(posedge clk) begin
        if(clk_25) begin
            if(x==799) begin
                x<=0;
                if(y==524)
                    y<=0;
                else
                    y<=y+1;
            end else begin
                x<=x+1;
            end
        end
    end
    
    always @(posedge clk) begin
        if(clk_25) begin
            hsync <= ~(x >= 656 && x < 752);
            vsync <= ~(y >= 490 && y < 492);
        end
    end
    
    assign active=(x<640)&&(y<480);
endmodule