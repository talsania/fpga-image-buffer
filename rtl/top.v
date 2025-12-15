`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer: 
// Krishang Talsania
// Create Date: 14.12.2025 18:29:42 
// Description: 
// Wrapper module
// Revision:
// Revision 0.01 - File Created
// Revision 0.02 - added fb
//////////////////////////////////////////////////////////////////////////////////


module top (
    input wire clk,           // 100 MHz clock from Nexys A7
    input wire rst,           // Reset button
    
    // UART interface (for future use)
    input wire uart_rx,
    
    // VGA outputs
    output wire vga_hs,
    output wire vga_vs,
    output wire [3:0] vga_r,
    output wire [3:0] vga_g,
    output wire [3:0] vga_b
);

    // Clock enable signal (NOT a clock!)
    wire clk_25;
    
    // VGA timing signals
    wire hsync, vsync, active;
    wire [9:0] x, y;
    
    // UART write interface (tied off for now)
    wire uart_wr_en = 1'b0;
    wire [12:0] uart_addr = 13'd0;
    wire [11:0] uart_data = 12'd0;
    
    // Instantiate clock enable generator
    clk_25 clk_gen (
        .clk(clk),
        .clk_25(clk_25)     // This is a clock ENABLE, not a clock
    );
    
    // Instantiate VGA timing generator
    vga_timing timing (
        .clk(clk),          // 100 MHz clock
        .clk_25(clk_25),    // 25 MHz enable
        .hsync(hsync),
        .vsync(vsync),
        .active(active),
        .x(x),
        .y(y)
    );
    
    // Instantiate framebuffer
    framebuffer_bram fb (
        .clk(clk),          // 100 MHz clock
        .clk_25(clk_25),    // 25 MHz enable
        .x(x),
        .y(y),
        .active(active),
        .uart_wr_en(uart_wr_en),
        .uart_addr(uart_addr),
        .uart_data(uart_data),
        .vga_r(vga_r),
        .vga_g(vga_g),
        .vga_b(vga_b)
    );
    
    // Output sync signals
    assign vga_hs = hsync;
    assign vga_vs = vsync;

endmodule