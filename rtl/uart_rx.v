`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer: 
// Krishang Talsania
// Create Date: 15.12.2025 11:02:44
// Module Name: uart_rx
// Description: 
// UART receiver with proper reset and metastability protection
// Revision:
// Revision 0.01 - Modified File from previous project
// Revision 0.02 - Updated for 115200 baud at 100 MHz clock
//////////////////////////////////////////////////////////////////////////////////


module uart_rx #(parameter CLKS_PER_BIT = 868) ( // 100MHz/115200baud = 868
    input clk,              // 100 MHz clock
    input rst,              // Active high reset
    input i_rx_serial,      // UART RX pin
    output o_rx_dv,         // Data valid (1-cycle pulse)
    output [7:0] o_rx_byte  // Received byte
);
    
    parameter s_IDLE         = 3'b000;
    parameter s_RX_START_BIT = 3'b001;
    parameter s_RX_DATA_BITS = 3'b010;
    parameter s_RX_STOP_BIT  = 3'b011;
    parameter s_CLEANUP      = 3'b100;
    
    reg r_rx_data_r = 1'b1;
    reg r_rx_data = 1'b1;
    reg [9:0] r_clk_count = 0;  // 10 bits for count up to 868 (2^10=1024)
    reg [2:0] r_bit_index = 0;
    reg [7:0] r_rx_byte = 0;
    reg r_rx_dv = 0;
    reg [2:0] r_main = 0;
    
    // Double-flop synchronizer
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            r_rx_data_r <= 1'b1;
            r_rx_data <= 1'b1;
        end else begin
            r_rx_data_r <= i_rx_serial;
            r_rx_data <= r_rx_data_r;
        end
    end
    
    // Main FSM
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            r_main <= s_IDLE;
            r_clk_count <= 0;
            r_bit_index <= 0;
            r_rx_byte <= 0;
            r_rx_dv <= 0;
        end else begin
            case(r_main)
                s_IDLE: begin
                    r_rx_dv <= 1'b0;
                    r_clk_count <= 0;
                    r_bit_index <= 0;
                    
                    if(r_rx_data == 1'b0)       // Start bit detected
                        r_main <= s_RX_START_BIT;
                    else
                        r_main <= s_IDLE;
                end
                
                s_RX_START_BIT: begin
                    if(r_clk_count == (CLKS_PER_BIT-1)/2) begin
                        if(r_rx_data == 1'b0) begin  // Verify start bit at middle
                            r_clk_count <= 0;
                            r_main <= s_RX_DATA_BITS;
                        end else
                            r_main <= s_IDLE;  // False start
                    end else begin
                        r_clk_count <= r_clk_count + 1;
                        r_main <= s_RX_START_BIT;
                    end
                end
                
                s_RX_DATA_BITS: begin
                    if(r_clk_count < CLKS_PER_BIT-1) begin
                        r_clk_count <= r_clk_count + 1;
                        r_main <= s_RX_DATA_BITS;
                    end else begin
                        r_clk_count <= 0;
                        r_rx_byte[r_bit_index] <= r_rx_data;  // Sample data bit
                        
                        if(r_bit_index < 7) begin
                            r_bit_index <= r_bit_index + 1;
                            r_main <= s_RX_DATA_BITS;
                        end else begin
                            r_bit_index <= 0;
                            r_main <= s_RX_STOP_BIT;
                        end
                    end
                end
                
                s_RX_STOP_BIT: begin
                    if(r_clk_count < CLKS_PER_BIT-1) begin
                        r_clk_count <= r_clk_count + 1;
                        r_main <= s_RX_STOP_BIT;
                    end else begin
                        r_rx_dv <= 1'b1;      // Signal byte received
                        r_clk_count <= 0;
                        r_main <= s_CLEANUP;
                    end
                end
                
                s_CLEANUP: begin
                    r_main <= s_IDLE;
                    r_rx_dv <= 1'b0;  // Clear valid flag
                end
                
                default:
                    r_main <= s_IDLE;
            endcase
        end
    end
    
    assign o_rx_dv = r_rx_dv;
    assign o_rx_byte = r_rx_byte;
    
endmodule