`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer: 
// Krishang Talsania
// Create Date: 14.12.2025 20:29:17
// Module Name: framebuffer_bram
// Description: 
// This module implements a dual-port block RAM framebuffer.
// Port A: write port (disabled for now)
// Port B: read port used by VGA
// Each address stores one grayscale pixel (8-bit)
// The BRAM is initialized with a simple gradient so we can verify correctness.
// Revision:
// Revision 0.01 - File Created
// Revision 0.02 - Separate the read into its own always block 
//////////////////////////////////////////////////////////////////////////////////


module framebuffer_bram (
    input wire clk,
    input wire clk_25,
    input wire rst,
    input wire [9:0] x,
    input wire [9:0] y,
    input wire active,
    
    input wire uart_wr_en,
    input wire [12:0] uart_addr,
    input wire [11:0] uart_data,
    
    output reg [3:0] vga_r,
    output reg [3:0] vga_g,
    output reg [3:0] vga_b
);
    // Tile addressing (80×60 tiles, 8×8 pixels each)
    wire [6:0] tile_x = x[9:3];  // x / 8
    wire [5:0] tile_y = y[9:3];  // y / 8
    wire [12:0] tile_addr = tile_y * 7'd80 + tile_x;
    
    // BRAM storage: 4800 tiles × 12 bits
    reg [11:0] bram [0:4799];
    
    // Initialize with test pattern
    integer i;
    initial begin
        for (i = 0; i < 4800; i = i + 1)
            bram[i] = 12'h000;  // Black background
        
        // Rainbow in top-left corner
        bram[9]  = 12'hF00;  // Red
        bram[10] = 12'h0F0;  // Green
        bram[11] = 12'h00F;  // Blue
        bram[12] = 12'hFF0;  // Yellow
        bram[13] = 12'h0FF;  // Cyan
        bram[14] = 12'hF0F;  // Magenta
        bram[15] = 12'hFFF;  // White
        
        // Corner markers
        bram[0]    = 12'hFFF;  // Top-left
        bram[79]   = 12'hFFF;  // Top-right
        bram[4720] = 12'hFFF;  // Bottom-left (row 59 × 80)
        bram[4799] = 12'hFFF;  // Bottom-right
    end
    
    // BRAM read 1 pixel ahead
    reg [12:0] read_addr;
    reg [11:0] bram_out;
    reg active_d1, active_d2;  // Pipeline active signal
    
    always @(posedge clk_25) begin
        read_addr <= tile_addr;
        bram_out <= bram[read_addr];
        active_d1 <= active;
        active_d2 <= active_d1;  // Match BRAM latency
    end
    
    // UART write port
    always @(posedge clk_25) begin
        if (uart_wr_en)
            bram[uart_addr] <= uart_data;
    end
    
    // Output
    always @(posedge clk_25 or posedge rst) begin
        if (rst) begin
            vga_r <= 4'h0;
            vga_g <= 4'h0;
            vga_b <= 4'h0;
        end else begin
            if (active_d2) begin
                vga_r <= bram_out[11:8];
                vga_g <= bram_out[7:4];
                vga_b <= bram_out[3:0];
            end else begin
                vga_r <= 4'h0;
                vga_g <= 4'h0;
                vga_b <= 4'h0;
            end
        end
    end
    
endmodule