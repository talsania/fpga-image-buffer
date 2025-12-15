`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer: Krishang Talsania
// Module Name: uart_protocol
// Create Date: 15.12.2025 13:36:52
// Description: 
// Parses 5-byte packets from UART to write pixels to framebuffer
// Packet format: [CMD][ADDR_H][ADDR_L][DATA_H][DATA_L]
// CMD = 0x01: Write pixel
// Revision:
// Revision 0.01 - File Created
//////////////////////////////////////////////////////////////////////////////////


module uart_protocol (
    input wire clk,
    input wire rst,
    
    input wire [7:0] uart_data,
    input wire uart_valid,
    
    output reg fb_wr_en,
    output reg [12:0] fb_addr,
    output reg [11:0] fb_data,
    
    output wire [2:0] state_out,
    output reg error
);
    localparam IDLE = 3'd0;
    localparam CMD = 3'd1;
    localparam ADDR_H = 3'd2;
    localparam ADDR_L = 3'd3;
    localparam DATA_H = 3'd4;
    localparam DATA_L = 3'd5;
    localparam EXECUTE = 3'd6;
    
    reg [2:0] state;
    reg [7:0] cmd_byte;
    reg [7:0] addr_high;
    reg [7:0] addr_low;
    reg [7:0] data_high;
    
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            fb_wr_en <= 0;
            fb_addr <= 0;
            fb_data <= 0;
            error <= 0;
            cmd_byte <= 0;
            addr_high <= 0;
            addr_low <= 0;
            data_high <= 0;
        end else begin
            fb_wr_en <= 0;  // Default: write enable is 1-cycle pulse
            
            case (state)
                IDLE: begin
                    error <= 0;
                    if (uart_valid) begin
                        cmd_byte <= uart_data;
                        state <= CMD;
                    end
                end
                
                CMD: begin
                    if (uart_valid) begin
                        if (cmd_byte == 8'h01) begin  // Write pixel command
                            addr_high <= uart_data;
                            state <= ADDR_H;
                        end else begin
                            error <= 1;  // Unknown command
                            state <= IDLE;
                        end
                    end
                end
                
                ADDR_H: begin
                    if (uart_valid) begin
                        addr_low <= uart_data;
                        state <= ADDR_L;
                    end
                end
                
                ADDR_L: begin
                    if (uart_valid) begin
                        data_high <= uart_data;
                        state <= DATA_H;
                    end
                end
                
                DATA_H: begin
                    if (uart_valid) begin
                        // Assemble complete packet
                        fb_addr <= {addr_high[4:0], addr_low};  // 13-bit address
                        fb_data <= {data_high[3:0], uart_data};  // 12-bit color
                        state <= EXECUTE;
                    end
                end
                
                EXECUTE: begin
                    // Check address bounds (0 to 4799)
                    if (fb_addr < 13'd4800) begin
                        fb_wr_en <= 1;  // Pulse write enable
                        error <= 0;
                    end else begin
                        error <= 1;  // Address out of range
                    end
                    state <= IDLE;
                end
                
                default: state <= IDLE;
            endcase
        end
    end
    
    assign state_out = state;  // For LED debugging
    
endmodule