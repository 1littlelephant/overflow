/* 
next_level.sv
logic for the next level screen
    displays the words and ship in memory
    determines the right color for each pixel
called from vga.sv
*/

module next_level (
    input logic clk,
    input logic valid,
    input logic [9:0] row,
    input logic [9:0] col,
    output logic [5:0] rgb
);

logic [7:0] x, y;
assign x = col[9:2];   // col / 4
assign y = row[9:2];   // row / 4

// The picture lives in block RAM instead of logic cells.
// 1024 words of 16 bits: each word holds 16 pixels of one row.
// Address = {y[6:0], chunk[2:0]}. Bit 15 is the leftmost pixel of a chunk.
// The art only uses x = 16 to 143, so chunk = x[6:4] - 1 covers it exactly
// (chunk 0 is x = 16 to 31 ... chunk 7 is x = 128 to 143).
logic [15:0] rom [0:1023];
integer i, r;
initial begin
    for (i = 0; i < 1024; i = i + 1) rom[i] = 16'd0;
    rom[15*8 + 0] = 16'h0180;
    rom[15*8 + 1] = 16'hf998;
    rom[15*8 + 2] = 16'hf980;
    rom[15*8 + 3] = 16'h1c03;
    rom[15*8 + 4] = 16'he3c4;
    rom[15*8 + 5] = 16'h13e3;
    rom[15*8 + 6] = 16'h01f3;
    rom[15*8 + 7] = 16'hf1f0;
    rom[16*8 + 0] = 16'h0181;
    rom[16*8 + 1] = 16'hf999;
    rom[16*8 + 2] = 16'hf980;
    rom[16*8 + 3] = 16'h1c07;
    rom[16*8 + 4] = 16'he7e6;
    rom[16*8 + 5] = 16'h33f3;
    rom[16*8 + 6] = 16'h03f3;
    rom[16*8 + 7] = 16'hf3f0;
    rom[17*8 + 0] = 16'h0181;
    rom[17*8 + 1] = 16'h8199;
    rom[17*8 + 2] = 16'h8180;
    rom[17*8 + 3] = 16'h0c06;
    rom[17*8 + 4] = 16'h0667;
    rom[17*8 + 5] = 16'h7333;
    rom[17*8 + 6] = 16'h0300;
    rom[17*8 + 7] = 16'hc300;
    rom[18*8 + 0] = 16'h0181;
    rom[18*8 + 1] = 16'h8199;
    rom[18*8 + 2] = 16'h8180;
    rom[18*8 + 3] = 16'h0c06;
    rom[18*8 + 4] = 16'h0667;
    rom[18*8 + 5] = 16'hf333;
    rom[18*8 + 6] = 16'h0300;
    rom[18*8 + 7] = 16'hc300;
    rom[19*8 + 0] = 16'h0181;
    rom[19*8 + 1] = 16'hf999;
    rom[19*8 + 2] = 16'hf980;
    rom[19*8 + 3] = 16'h0c06;
    rom[19*8 + 4] = 16'h0666;
    rom[19*8 + 5] = 16'hb3f3;
    rom[19*8 + 6] = 16'h03f0;
    rom[19*8 + 7] = 16'hc3f0;
    rom[20*8 + 0] = 16'h0181;
    rom[20*8 + 1] = 16'hf999;
    rom[20*8 + 2] = 16'hf980;
    rom[20*8 + 3] = 16'h0c06;
    rom[20*8 + 4] = 16'h0666;
    rom[20*8 + 5] = 16'h33e3;
    rom[20*8 + 6] = 16'h03f0;
    rom[20*8 + 7] = 16'hc3f0;
    for (r = 21; r <= 22; r = r + 1) begin
        rom[r*8 + 0] = 16'h0181;
        rom[r*8 + 1] = 16'h8199;
        rom[r*8 + 2] = 16'h8180;
        rom[r*8 + 3] = 16'h0c06;
        rom[r*8 + 4] = 16'h0666;
        rom[r*8 + 5] = 16'h3303;
        rom[r*8 + 6] = 16'h0300;
        rom[r*8 + 7] = 16'hc300;
    end
    rom[23*8 + 0] = 16'h01f9;
    rom[23*8 + 1] = 16'hf8f1;
    rom[23*8 + 2] = 16'hf9f8;
    rom[23*8 + 3] = 16'h1e07;
    rom[23*8 + 4] = 16'he7e6;
    rom[23*8 + 5] = 16'h3303;
    rom[23*8 + 6] = 16'hf3f0;
    rom[23*8 + 7] = 16'hc3f0;
    rom[24*8 + 0] = 16'h01f8;
    rom[24*8 + 1] = 16'hf860;
    rom[24*8 + 2] = 16'hf9f8;
    rom[24*8 + 3] = 16'h1e03;
    rom[24*8 + 4] = 16'he3c6;
    rom[24*8 + 5] = 16'h3303;
    rom[24*8 + 6] = 16'hf1f0;
    rom[24*8 + 7] = 16'hc1f0;
    rom[30*8 + 1] = 16'h01f1;
    rom[30*8 + 2] = 16'he0f8;
    rom[30*8 + 3] = 16'h7070;
    rom[30*8 + 4] = 16'h038f;
    rom[30*8 + 5] = 16'hc30f;
    rom[30*8 + 6] = 16'h0fc0;
    rom[31*8 + 1] = 16'h01f9;
    rom[31*8 + 2] = 16'hf1f8;
    rom[31*8 + 3] = 16'hf8f8;
    rom[31*8 + 4] = 16'h07cf;
    rom[31*8 + 5] = 16'hc78f;
    rom[31*8 + 6] = 16'h8fc0;
    rom[32*8 + 1] = 16'h0199;
    rom[32*8 + 2] = 16'hb981;
    rom[32*8 + 3] = 16'h9998;
    rom[32*8 + 4] = 16'h0cc3;
    rom[32*8 + 5] = 16'h0ccd;
    rom[32*8 + 6] = 16'hc300;
    rom[33*8 + 1] = 16'h0199;
    rom[33*8 + 2] = 16'h9981;
    rom[33*8 + 3] = 16'h8180;
    rom[33*8 + 4] = 16'h0c03;
    rom[33*8 + 5] = 16'h0ccc;
    rom[33*8 + 6] = 16'hc300;
    rom[34*8 + 1] = 16'h01f9;
    rom[34*8 + 2] = 16'hb1f8;
    rom[34*8 + 3] = 16'he0e0;
    rom[34*8 + 4] = 16'h0703;
    rom[34*8 + 5] = 16'h0ccd;
    rom[34*8 + 6] = 16'h8300;
    rom[35*8 + 1] = 16'h01f1;
    rom[35*8 + 2] = 16'he1f8;
    rom[35*8 + 3] = 16'h7070;
    rom[35*8 + 4] = 16'h0383;
    rom[35*8 + 5] = 16'h0fcf;
    rom[35*8 + 6] = 16'h0300;
    rom[36*8 + 1] = 16'h0181;
    rom[36*8 + 2] = 16'hf180;
    rom[36*8 + 3] = 16'h1818;
    rom[36*8 + 4] = 16'h00c3;
    rom[36*8 + 5] = 16'h0fcf;
    rom[36*8 + 6] = 16'h8300;
    rom[37*8 + 1] = 16'h0181;
    rom[37*8 + 2] = 16'hb981;
    rom[37*8 + 3] = 16'h9998;
    rom[37*8 + 4] = 16'h0cc3;
    rom[37*8 + 5] = 16'h0ccd;
    rom[37*8 + 6] = 16'hc300;
    rom[38*8 + 1] = 16'h0181;
    rom[38*8 + 2] = 16'h99f9;
    rom[38*8 + 3] = 16'hf1f0;
    rom[38*8 + 4] = 16'h0f83;
    rom[38*8 + 5] = 16'h0ccc;
    rom[38*8 + 6] = 16'hc300;
    rom[39*8 + 1] = 16'h0181;
    rom[39*8 + 2] = 16'h98f8;
    rom[39*8 + 3] = 16'he0e0;
    rom[39*8 + 4] = 16'h0703;
    rom[39*8 + 5] = 16'h0ccc;
    rom[39*8 + 6] = 16'hc300;
    rom[45*8 + 0] = 16'h000f;
    rom[45*8 + 1] = 16'hc780;
    rom[45*8 + 2] = 16'h7cc0;
    rom[45*8 + 3] = 16'h30cc;
    rom[45*8 + 4] = 16'h0603;
    rom[45*8 + 5] = 16'he663;
    rom[45*8 + 6] = 16'he600;
    rom[45*8 + 7] = 16'h7c00;
    rom[46*8 + 0] = 16'h000f;
    rom[46*8 + 1] = 16'hcfc0;
    rom[46*8 + 2] = 16'h7ec0;
    rom[46*8 + 3] = 16'h78cc;
    rom[46*8 + 4] = 16'h0607;
    rom[46*8 + 5] = 16'he667;
    rom[46*8 + 6] = 16'he600;
    rom[46*8 + 7] = 16'h7c00;
    rom[47*8 + 0] = 16'h0003;
    rom[47*8 + 1] = 16'h0cc0;
    rom[47*8 + 2] = 16'h66c0;
    rom[47*8 + 3] = 16'hcccc;
    rom[47*8 + 4] = 16'h0606;
    rom[47*8 + 5] = 16'h0666;
    rom[47*8 + 6] = 16'h0600;
    rom[47*8 + 7] = 16'h0c00;
    rom[48*8 + 0] = 16'h0003;
    rom[48*8 + 1] = 16'h0cc0;
    rom[48*8 + 2] = 16'h66c0;
    rom[48*8 + 3] = 16'hccfc;
    rom[48*8 + 4] = 16'h0606;
    rom[48*8 + 5] = 16'h0666;
    rom[48*8 + 6] = 16'h0600;
    rom[48*8 + 7] = 16'h0c00;
    rom[49*8 + 0] = 16'h0003;
    rom[49*8 + 1] = 16'h0cc0;
    rom[49*8 + 2] = 16'h7ec0;
    rom[49*8 + 3] = 16'hccfc;
    rom[49*8 + 4] = 16'h0607;
    rom[49*8 + 5] = 16'he667;
    rom[49*8 + 6] = 16'he600;
    rom[49*8 + 7] = 16'h7c00;
    rom[50*8 + 0] = 16'h0003;
    rom[50*8 + 1] = 16'h0cc0;
    rom[50*8 + 2] = 16'h7cc0;
    rom[50*8 + 3] = 16'hfc30;
    rom[50*8 + 4] = 16'h0607;
    rom[50*8 + 5] = 16'he667;
    rom[50*8 + 6] = 16'he600;
    rom[50*8 + 7] = 16'h7c00;
    rom[51*8 + 0] = 16'h0003;
    rom[51*8 + 1] = 16'h0cc0;
    rom[51*8 + 2] = 16'h60c0;
    rom[51*8 + 3] = 16'hfc30;
    rom[51*8 + 4] = 16'h0606;
    rom[51*8 + 5] = 16'h0666;
    rom[51*8 + 6] = 16'h0600;
    rom[51*8 + 7] = 16'h6000;
    rom[52*8 + 0] = 16'h0003;
    rom[52*8 + 1] = 16'h0cc0;
    rom[52*8 + 2] = 16'h60c0;
    rom[52*8 + 3] = 16'hcc30;
    rom[52*8 + 4] = 16'h0606;
    rom[52*8 + 5] = 16'h0666;
    rom[52*8 + 6] = 16'h0600;
    rom[52*8 + 7] = 16'h6000;
    rom[53*8 + 0] = 16'h0003;
    rom[53*8 + 1] = 16'h0fc0;
    rom[53*8 + 2] = 16'h60fc;
    rom[53*8 + 3] = 16'hcc30;
    rom[53*8 + 4] = 16'h07e7;
    rom[53*8 + 5] = 16'he3c7;
    rom[53*8 + 6] = 16'he7e0;
    rom[53*8 + 7] = 16'h7c00;
    rom[54*8 + 0] = 16'h0003;
    rom[54*8 + 1] = 16'h0780;
    rom[54*8 + 2] = 16'h60fc;
    rom[54*8 + 3] = 16'hcc30;
    rom[54*8 + 4] = 16'h07e3;
    rom[54*8 + 5] = 16'he183;
    rom[54*8 + 6] = 16'he7e0;
    rom[54*8 + 7] = 16'h7c00;
    for (r = 69; r <= 76; r = r + 1) begin
        rom[r*8 + 3] = 16'h0007;
        rom[r*8 + 4] = 16'hfc00;
    end
    for (r = 77; r <= 85; r = r + 1) begin
        rom[r*8 + 3] = 16'h0fff;
        rom[r*8 + 4] = 16'hfffc;
    end
    for (r = 86; r <= 94; r = r + 1) begin
        rom[r*8 + 2] = 16'h001f;
        rom[r*8 + 3] = 16'hffff;
        rom[r*8 + 4] = 16'hffff;
        rom[r*8 + 5] = 16'hfe00;
    end
    for (r = 95; r <= 103; r = r + 1) begin
        rom[r*8 + 2] = 16'h001f;
        rom[r*8 + 3] = 16'hf000;
        rom[r*8 + 4] = 16'h0003;
        rom[r*8 + 5] = 16'hfe00;
    end
end

// Columns 0 to 15 and 144 to 159 are blank. The chunk number repeats there,
// so those columns must be switched off.
logic col_ok;
assign col_ok = (x[7:4] != 4'd0) && !(x[7] && x[4]);

logic [2:0] chunk;
assign chunk = x[6:4] - 3'd1;

// Block RAM is read on the clock edge, so the pixel number and the
// "inside the picture" flag are delayed by one clock to match.
logic [15:0] word;
logic [3:0]  bit_q;
logic        show_q;

always_ff @(posedge clk) begin
    word   <= rom[{y[6:0], chunk}];
    bit_q  <= x[3:0];
    show_q <= valid && col_ok;
end

assign rgb = (show_q && word[~bit_q]) ? 6'b111111 : 6'd0;

endmodule
