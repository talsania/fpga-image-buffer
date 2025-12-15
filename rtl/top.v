`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer: 
// Krishang Talsania
// Create Date: 14.12.2025 18:29:42 
// Description: 
// Wrapper module
// - Displays framebuffer on VGA monitor
// - Receives pixel data via UART from PC
// - Updates framebuffer in real-time
// Revision:
// Revision 0.01 - File Created
// Revision 0.02 - added fb for debugging
// Revision 0.03 - Full integration
//////////////////////////////////////////////////////////////////////////////////


module top (
    input wire clk,
    input wire rst,
    input wire uart_rx,
    output wire vga_hs,
    output wire vga_vs,
    output wire [3:0] vga_r,
    output wire [3:0] vga_g,
    output wire [3:0] vga_b,
    output wire [7:0] led
);
    wire clk_25;
    wire hsync, vsync, active;
    wire [9:0] x, y;
    wire [7:0] uart_data;
    wire uart_valid;
    wire fb_wr_en;
    wire [12:0] fb_addr;
    wire [11:0] fb_data;
    wire [2:0] protocol_state;
    wire protocol_error;
    
    // clock enable generator
    clk_25 clk_gen (
        .clk(clk),
        .clk_25(clk_25)
    );
    
    // VGA timing generator
    vga_timing timing (
        .clk(clk),
        .clk_25(clk_25),
        .hsync(hsync),
        .vsync(vsync),
        .active(active),
        .x(x),
        .y(y)
    );
    
    // UART receiver
    uart_rx #(
        .CLKS_PER_BIT(868)  // 100MHz / 115200 baud
    ) uart (
        .clk(clk),
        .rst(rst),
        .i_rx_serial(uart_rx),
        .o_rx_dv(uart_valid),
        .o_rx_byte(uart_data)
    );
    
    // protocol handler
    uart_protocol protocol (
        .clk(clk),
        .rst(rst),
        .uart_data(uart_data),
        .uart_valid(uart_valid),
        .fb_wr_en(fb_wr_en),
        .fb_addr(fb_addr),
        .fb_data(fb_data),
        .state_out(protocol_state),
        .error(protocol_error)
    );
    
    // framebuffer
    framebuffer_bram fb (
        .clk(clk),
        .clk_25(clk_25),
        .x(x),
        .y(y),
        .active(active),
        .uart_wr_en(fb_wr_en),
        .uart_addr(fb_addr),
        .uart_data(fb_data),
        .vga_r(vga_r),
        .vga_g(vga_g),
        .vga_b(vga_b)
    );
    
    // Output sync signals
    assign vga_hs = hsync;
    assign vga_vs = vsync;
    
    // Status LEDs (for debugging)
    // LED[2:0] = Protocol state
    // LED[3]   = Write enable
    // LED[4]   = Error
    // LED[5]   = UART activity
    // LED[7:6] = Unused
    // assign led = {2'b00, uart_valid, protocol_error, fb_wr_en, protocol_state};
    
    // debugging
    assign led[0] = clk_25;        // blink rapidly
    assign led[1] = active;        // blink at frame rate
    assign led[2] = hsync;         // blink rapidly
    assign led[3] = vsync;         // blink slowly ~60Hz
    assign led[7:4] = vga_r[3:0];  // red channel value
    
endmodule