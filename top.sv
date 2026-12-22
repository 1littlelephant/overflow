// Must run the command $env:YOSYS_MAX_THREADS = "1" in terminal before uploading code

/* 
top.sv
    creates buttons and clk used by the rest of the modules
calls nes_reader.sv, vag.sv
*/

module top(
    input logic M_clk,

    // for the controller
    input logic nes_data,
    output logic nes_latch, 
    output logic nes_clock,

    // For the vga
    output logic hsync,
    output logic vsync,
    output logic [5:0] rgb

);

    logic clk;
    logic [7:0] buttons;

    SB_HFOSC #(.CLKHF_DIV("0b01")) hf_osc (
        .CLKHFPU(1'b1),
        .CLKHFEN(1'b1),
        .CLKHF(clk)
    );


    nes_reader reader (
        .clk(clk),
        .nes_data(nes_data),
        .nes_latch(nes_latch),
        .nes_clock(nes_clock),
        .buttons(buttons)
    ); 

    vga vga (
        .clk(M_clk),
        .buttons(buttons),
        .hsync(hsync),
        .vsync(vsync),
        .rgb(rgb)
    );
    

    
endmodule