#!/usr/bin/env python3
"""
Interactive Pixel Drawing Script
Draw pixels on VGA display via UART
"""

import serial
import time
import sys

class VGADrawer:
    def __init__(self, port='COM4', baudrate=115200):
        """Initialize connection to FPGA"""
        self.ser = serial.Serial(port, baudrate, timeout=1)
        self.width = 80   # Tiles
        self.height = 60  # Tiles
        time.sleep(0.5)
        print(f"Connected to {port} at {baudrate} baud")
        
    def write_pixel(self, tile_addr, color_rgb):
        """
        Write a single pixel
        tile_addr: 0-4799
        color_rgb: 12-bit color (0xRGB)
        """
        cmd = 0x01
        addr_h = (tile_addr >> 8) & 0xFF
        addr_l = tile_addr & 0xFF
        data_h = (color_rgb >> 8) & 0x0F
        data_l = color_rgb & 0xFF
        
        packet = bytes([cmd, addr_h, addr_l, data_h, data_l])
        self.ser.write(packet)
        time.sleep(0.001)  # 1ms delay
        
    def clear_screen(self, color=0x000):
        """Clear entire screen to color"""
        print(f"Clearing screen to color 0x{color:03X}...")
        for addr in range(4800):
            self.write_pixel(addr, color)
            if addr % 100 == 0:
                print(f"Progress: {(addr/4800)*100:.1f}%", end='\r')
        print("\nDone!")
        
    def draw_line_h(self, row, col_start, col_end, color):
        """Draw horizontal line"""
        for x in range(col_start, col_end + 1):
            if x < self.width:
                addr = row * self.width + x
                self.write_pixel(addr, color)
                
    def draw_line_v(self, col, row_start, row_end, color):
        """Draw vertical line"""
        for y in range(row_start, row_end + 1):
            if y < self.height:
                addr = y * self.width + col
                self.write_pixel(addr, color)
                
    def draw_rect(self, x, y, w, h, color):
        """Draw filled rectangle"""
        for dy in range(h):
            for dx in range(w):
                tile_x = x + dx
                tile_y = y + dy
                if tile_x < self.width and tile_y < self.height:
                    addr = tile_y * self.width + tile_x
                    self.write_pixel(addr, color)
                    
    def close(self):
        """Close serial connection"""
        self.ser.close()

def demo_tests(drawer):
    """Run demonstration tests"""
    
    print("\n" + "="*60)
    print("DEMO: Basic Drawing Tests")
    print("="*60)
    
    # Test 1: Clear to black
    print("\n[1/6] Clear screen to black...")
    drawer.clear_screen(0x000)
    time.sleep(1)
    
    # Test 2: Draw red horizontal line
    print("\n[2/6] Draw RED horizontal line at top...")
    drawer.draw_line_h(0, 0, 79, 0xF00)
    time.sleep(1)
    
    # Test 3: Draw green vertical line
    print("\n[3/6] Draw GREEN vertical line at left...")
    drawer.draw_line_v(0, 0, 59, 0x0F0)
    time.sleep(1)
    
    # Test 4: Draw blue diagonal
    print("\n[4/6] Draw BLUE diagonal line...")
    for i in range(min(60, 80)):
        addr = i * 80 + i
        drawer.write_pixel(addr, 0x00F)
    time.sleep(1)
    
    # Test 5: Draw colored rectangles
    print("\n[5/6] Draw colored rectangles...")
    drawer.draw_rect(10, 10, 10, 10, 0xFF0)  # Yellow
    drawer.draw_rect(30, 10, 10, 10, 0x0FF)  # Cyan
    drawer.draw_rect(50, 10, 10, 10, 0xF0F)  # Magenta
    time.sleep(1)
    
    # Test 6: Draw gradient
    print("\n[6/6] Draw red gradient...")
    for x in range(80):
        intensity = int((x / 80) * 15)
        color = (intensity << 8)  # Red gradient
        drawer.draw_line_v(x, 40, 50, color)
    
    print("\n" + "="*60)
    print("DEMO COMPLETE!")
    print("="*60)

def interactive_mode(drawer):
    """Interactive drawing mode"""
    
    print("\n" + "="*60)
    print("INTERACTIVE MODE")
    print("="*60)
    print("\nCommands:")
    print("  pixel X Y COLOR  - Draw single pixel (X:0-79, Y:0-59, COLOR:0xRGB)")
    print("  line X1 Y1 X2 Y2 COLOR - Draw line")
    print("  rect X Y W H COLOR - Draw rectangle")
    print("  clear COLOR - Clear screen")
    print("  demo - Run demo")
    print("  quit - Exit")
    print()
    
    while True:
        try:
            cmd = input(">>> ").strip().split()
            if not cmd:
                continue
                
            if cmd[0] == 'quit':
                break
                
            elif cmd[0] == 'demo':
                demo_tests(drawer)
                
            elif cmd[0] == 'clear':
                color = int(cmd[1], 16) if len(cmd) > 1 else 0x000
                drawer.clear_screen(color)
                
            elif cmd[0] == 'pixel':
                if len(cmd) < 4:
                    print("Usage: pixel X Y COLOR")
                    continue
                x = int(cmd[1])
                y = int(cmd[2])
                color = int(cmd[3], 16)
                addr = y * 80 + x
                drawer.write_pixel(addr, color)
                print(f"Drew pixel at ({x},{y}) with color 0x{color:03X}")
                
            elif cmd[0] == 'line':
                if len(cmd) < 6:
                    print("Usage: line X1 Y1 X2 Y2 COLOR")
                    continue
                x1, y1, x2, y2 = int(cmd[1]), int(cmd[2]), int(cmd[3]), int(cmd[4])
                color = int(cmd[5], 16)
                
                # Simple line drawing (horizontal or vertical only for now)
                if y1 == y2:  # Horizontal
                    drawer.draw_line_h(y1, min(x1,x2), max(x1,x2), color)
                elif x1 == x2:  # Vertical
                    drawer.draw_line_v(x1, min(y1,y2), max(y1,y2), color)
                else:
                    print("Only horizontal/vertical lines supported")
                print(f"Drew line from ({x1},{y1}) to ({x2},{y2})")
                
            elif cmd[0] == 'rect':
                if len(cmd) < 6:
                    print("Usage: rect X Y W H COLOR")
                    continue
                x, y, w, h = int(cmd[1]), int(cmd[2]), int(cmd[3]), int(cmd[4])
                color = int(cmd[5], 16)
                drawer.draw_rect(x, y, w, h, color)
                print(f"Drew {w}×{h} rectangle at ({x},{y})")
                
            else:
                print(f"Unknown command: {cmd[0]}")
                
        except KeyboardInterrupt:
            print("\nExiting...")
            break
        except Exception as e:
            print(f"Error: {e}")

def main():
    if len(sys.argv) > 1:
        port = sys.argv[1]
    else:
        port = 'COM4'
    
    print("="*60)
    print("VGA PIXEL DRAWER - Stage 5")
    print("="*60)
    print(f"Port: {port}")
    print(f"Display: 80×60 tiles (640×480 pixels)")
    print(f"Colors: 12-bit RGB (0xRGB)")
    print()
    
    try:
        drawer = VGADrawer(port)
        
        print("\nOptions:")
        print("  1. Run demo tests")
        print("  2. Interactive mode")
        print("  3. Quit")
        
        choice = input("\nChoice (1-3): ").strip()
        
        if choice == '1':
            demo_tests(drawer)
        elif choice == '2':
            interactive_mode(drawer)
        
        drawer.close()
        print("\nConnection closed. Goodbye!")
        
    except serial.SerialException as e:
        print(f"\nERROR: Could not open {port}")
        print(f"Details: {e}")
        sys.exit(1)
    except KeyboardInterrupt:
        print("\nInterrupted by user")
        sys.exit(0)

if __name__ == "__main__":
    main()