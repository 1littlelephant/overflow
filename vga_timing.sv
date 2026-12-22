/* 
vga.sv
first implemented during Micah's lab 7
logic for VGA display timing sync
called from vga.sv
*/

// 640x480, about 60 Hz, with a 25.125 MHz pixel clock
module vga_timing(
    input  logic       clk,
    output logic       hsync,
    output logic       vsync,
    output logic       valid,
    output logic [9:0] row,
    output logic [9:0] col
);
    always_ff @(posedge clk) begin
        if (col == 10'd799) begin
            col <= 10'd0;
            row <= (row == 10'd524) ? 10'd0 : row + 10'd1;
        end else begin
            col <= col + 10'd1;
        end
    end

    // sync pulses are active-low
    assign hsync = !(col >= 10'd656 && col < 10'd752);
    assign vsync = !(row >= 10'd490 && row < 10'd492);
    assign valid = col < 10'd640 && row < 10'd480;
endmodule
