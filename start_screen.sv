/* 
start_screen.sv
logic for the start screen
    displays the words in memory from a hex file 
    determines the right color for each pixel
called from vga.sv
*/

module start_screen(
    input  logic       clk,
    input  logic       valid,
    input  logic [9:0] row,
    input  logic [9:0] col,
    output logic [5:0] rgb
);

// one entry per bitmap pixel; each row reserves 256 entries, of which the first 160 are used
logic [1:0] rom [0:30719];
initial $readmemh("title_screen.hex", rom);

logic [14:0] addr;
assign addr = {row[8:2], col[9:2]};     // {row / 4, col / 4}

// block RAM reads are clocked, so the pixel arrives one clock late (one screen pixel to the right)
logic [1:0] pix;
logic       vq;
always_ff @(posedge clk) begin
    pix <= rom[addr];
    vq  <= valid;
end

always_comb begin
    rgb = 6'd0;
    if (vq) begin
        case (pix)
            2'd1:    rgb = 6'b001111;   // cyan
            2'd2:    rgb = 6'b000101;   // dark teal
            2'd3:    rgb = 6'b111111;   // white
            default: rgb = 6'd0;
        endcase
    end
end

endmodule