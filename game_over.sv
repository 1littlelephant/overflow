/* 
game_over.sv
logic for the game over screen
    displays the words and score in memory
    displays 2 rows of aliens from bitmaps
calls score.sv
called from vga.sv
*/

module game_over(
    input logic clk,
    input logic valid,
    input logic [9:0] row,
    input logic [9:0] col,
    input logic [3:0] score_hundo,
    input logic [3:0] score_tens,
    input logic [3:0] score_ones,
    output logic [5:0] rgb
);

logic [7:0] x, y;

// divides col by 4
assign x = col[9:2];
// divides row by 4
assign y = row[9:2]; 


// the text on the screen: (GAME OVER, SCORE:, PRESS B TO, and RESET) is in block RAM

// there are 512 words of 16 bits and each word holds 16 pixels of one text row

// address = {y[5:0], x[6:4]} and the most significant bit is the leftmost pixel

// the block of text only covers 64 rows: y = 28 to 91, so the low 6 bits of y are 
// used to tell the rows apart
logic [15:0] rom [0:511];
integer i;
initial begin
    for (i = 0; i < 512; i = i + 1) rom[i] = 16'd0;
    rom[34] = 16'b0000000000000111;
    rom[35] = 16'b1100011110000011;
    rom[36] = 16'b1110000111000001;
    rom[37] = 16'b1100000001111100;
    rom[38] = 16'b0000011111100011;
    rom[39] = 16'b1100000000000000;
    rom[42] = 16'b0000000000000111;
    rom[43] = 16'b1110011111000111;
    rom[44] = 16'b1110001111100011;
    rom[45] = 16'b1110000001111110;
    rom[46] = 16'b0000011111100111;
    rom[47] = 16'b1110000000000000;
    rom[50] = 16'b0000000000000110;
    rom[51] = 16'b0110011011100110;
    rom[52] = 16'b0000011001100110;
    rom[53] = 16'b0110000001100110;
    rom[54] = 16'b0000000110000110;
    rom[55] = 16'b0110000000000000;
    rom[58] = 16'b0000000000000110;
    rom[59] = 16'b0110011001100110;
    rom[60] = 16'b0000011000000110;
    rom[61] = 16'b0000000001100110;
    rom[62] = 16'b0000000110000110;
    rom[63] = 16'b0110000000000000;
    rom[66] = 16'b0000000000000111;
    rom[67] = 16'b1110011011000111;
    rom[68] = 16'b1110001110000011;
    rom[69] = 16'b1000000001111100;
    rom[70] = 16'b0000000110000110;
    rom[71] = 16'b0110000000000000;
    rom[74] = 16'b0000000000000111;
    rom[75] = 16'b1100011110000111;
    rom[76] = 16'b1110000111000001;
    rom[77] = 16'b1100000001111100;
    rom[78] = 16'b0000000110000110;
    rom[79] = 16'b0110000000000000;
    rom[82] = 16'b0000000000000110;
    rom[83] = 16'b0000011111000110;
    rom[84] = 16'b0000000001100000;
    rom[85] = 16'b0110000001100110;
    rom[86] = 16'b0000000110000110;
    rom[87] = 16'b0110000000000000;
    rom[90] = 16'b0000000000000110;
    rom[91] = 16'b0000011011100110;
    rom[92] = 16'b0000011001100110;
    rom[93] = 16'b0110000001100110;
    rom[94] = 16'b0000000110000110;
    rom[95] = 16'b0110000000000000;
    rom[98] = 16'b0000000000000110;
    rom[99] = 16'b0000011001100111;
    rom[100] = 16'b1110011111000111;
    rom[101] = 16'b1100000001111110;
    rom[102] = 16'b0000000110000111;
    rom[103] = 16'b1110000000000000;
    rom[106] = 16'b0000000000000110;
    rom[107] = 16'b0000011001100011;
    rom[108] = 16'b1110001110000011;
    rom[109] = 16'b1000000001111100;
    rom[110] = 16'b0000000110000011;
    rom[111] = 16'b1100000000000000;
    rom[147] = 16'b0000000000000111;
    rom[148] = 16'b1000011111000011;
    rom[149] = 16'b1000011111001111;
    rom[150] = 16'b1100000000000000;
    rom[155] = 16'b0000000000000111;
    rom[156] = 16'b1100111111000111;
    rom[157] = 16'b1100111111001111;
    rom[158] = 16'b1100000000000000;
    rom[163] = 16'b0000000000000110;
    rom[164] = 16'b1110110000001100;
    rom[165] = 16'b1100110000000011;
    rom[171] = 16'b0000000000000110;
    rom[172] = 16'b0110110000001100;
    rom[173] = 16'b0000110000000011;
    rom[179] = 16'b0000000000000110;
    rom[180] = 16'b1100111111000111;
    rom[181] = 16'b0000111111000011;
    rom[187] = 16'b0000000000000111;
    rom[188] = 16'b1000111111000011;
    rom[189] = 16'b1000111111000011;
    rom[195] = 16'b0000000000000111;
    rom[196] = 16'b1100110000000000;
    rom[197] = 16'b1100110000000011;
    rom[203] = 16'b0000000000000110;
    rom[204] = 16'b1110110000001100;
    rom[205] = 16'b1100110000000011;
    rom[211] = 16'b0000000000000110;
    rom[212] = 16'b0110111111001111;
    rom[213] = 16'b1000111111000011;
    rom[219] = 16'b0000000000000110;
    rom[220] = 16'b0110011111000111;
    rom[221] = 16'b0000011111000011;
    rom[227] = 16'b1111000001100010;
    rom[228] = 16'b0000100011111000;
    rom[229] = 16'b0000111100011001;
    rom[230] = 16'b1000111110011110;
    rom[234] = 16'b0000000000000001;
    rom[235] = 16'b1111100011110011;
    rom[236] = 16'b0001100111111000;
    rom[237] = 16'b0001111110011001;
    rom[238] = 16'b1001111110011111;
    rom[242] = 16'b0000000000000001;
    rom[243] = 16'b1001100110011011;
    rom[244] = 16'b1011100110000000;
    rom[245] = 16'b0001100110011001;
    rom[246] = 16'b1001100000011011;
    rom[247] = 16'b1000000000000000;
    rom[250] = 16'b0000000000000001;
    rom[251] = 16'b1001100110011011;
    rom[252] = 16'b1111100110000000;
    rom[253] = 16'b0001100110011001;
    rom[254] = 16'b1001100000011001;
    rom[255] = 16'b1000000000000000;
    rom[258] = 16'b0000000000000001;
    rom[259] = 16'b1000000110011011;
    rom[260] = 16'b0101100111111000;
    rom[261] = 16'b0001100110011001;
    rom[262] = 16'b1001111110011011;
    rom[266] = 16'b0000000000000001;
    rom[267] = 16'b1011100111111011;
    rom[268] = 16'b0001100111111000;
    rom[269] = 16'b0001100110011001;
    rom[270] = 16'b1001111110011110;
    rom[274] = 16'b0000000000000001;
    rom[275] = 16'b1011100111111011;
    rom[276] = 16'b0001100110000000;
    rom[277] = 16'b0001100110011001;
    rom[278] = 16'b1001100000011111;
    rom[282] = 16'b0000000000000001;
    rom[283] = 16'b1001100110011011;
    rom[284] = 16'b0001100110000000;
    rom[285] = 16'b0001100110011001;
    rom[286] = 16'b1001100000011011;
    rom[287] = 16'b1000000000000000;
    rom[290] = 16'b0000000000000001;
    rom[291] = 16'b1111100110011011;
    rom[292] = 16'b0001100111111000;
    rom[293] = 16'b0001111110001111;
    rom[294] = 16'b0001111110011001;
    rom[295] = 16'b1000000000000000;
    rom[299] = 16'b1111000110011011;
    rom[300] = 16'b0001100011111000;
    rom[301] = 16'b0000111100000110;
    rom[302] = 16'b0000111110011001;
    rom[303] = 16'b1000000000000000;
    rom[387] = 16'b1110000111110001;
    rom[388] = 16'b1110001111000001;
    rom[389] = 16'b1111000000000000;
    rom[394] = 16'b0000000000000001;
    rom[395] = 16'b1111001111110011;
    rom[396] = 16'b1111001111100011;
    rom[397] = 16'b1111000000000000;
    rom[402] = 16'b0000000000000011;
    rom[403] = 16'b0011001100000011;
    rom[404] = 16'b0011001101110011;
    rom[405] = 16'b0000001100000000;
    rom[410] = 16'b0000000000000011;
    rom[411] = 16'b0000001100000011;
    rom[412] = 16'b0011001100110011;
    rom[413] = 16'b0000001100000000;
    rom[418] = 16'b0000000000000001;
    rom[419] = 16'b1100001100000011;
    rom[420] = 16'b0011001101100011;
    rom[421] = 16'b1111000000000000;
    rom[427] = 16'b1110001100000011;
    rom[428] = 16'b0011001111000011;
    rom[429] = 16'b1111000000000000;
    rom[435] = 16'b0011001100000011;
    rom[436] = 16'b0011001111100011;
    rom[437] = 16'b0000001100000000;
    rom[442] = 16'b0000000000000011;
    rom[443] = 16'b0011001100000011;
    rom[444] = 16'b0011001101110011;
    rom[445] = 16'b0000001100000000;
    rom[450] = 16'b0000000000000011;
    rom[451] = 16'b1110001111110011;
    rom[452] = 16'b1111001100110011;
    rom[453] = 16'b1111000000000000;
    rom[458] = 16'b0000000000000001;
    rom[459] = 16'b1100000111110001;
    rom[460] = 16'b1110001100110001;
    rom[461] = 16'b1111000000000000;
end

// rows outside of the 64 row window where the text is stay black
logic row_ok;
// on when the rows are part of the 64-row window, so the words become white on the screen
assign row_ok = (y >= 8'd28) && (y <= 8'd91);

// the block RAM is read on the rising edge of the clock, so the pixel number and the
// flag determining if the pixels are inside the 64 row text window are delayed by one clock to match
logic [15:0] word;
logic [3:0]  bit_q;
logic        show_q;

always_ff @(posedge clk) begin
    word   <= rom[{y[5:0], x[6:4]}];
    bit_q  <= x[3:0];
    show_q <= valid && row_ok;
end

logic text_on;
assign text_on = show_q && word[~bit_q];

logic [5:0] rgb_score;

// score is instantiated but given the name final_score and the parameters are rewritten
// so that the score is written in the right position on the screen
score #(
    .HUNDO_X(10'd380),
    .TENS_X (10'd408),
    .ONES_X (10'd436),
    .TOP_Y  (10'd199)     
) final_score (
    .clk(clk),
    .row(row),
    .col(col),
    .score_hundo(score_hundo),
    .score_tens(score_tens),
    .score_ones(score_ones),
    .valid(valid),
    // reset tied to logic 0 because game_over doesn't need it
    .reset(1'b0),
    .rgb(rgb_score)
);

// bit maps for certain parts of the aliens
localparam [24:0] X_LEG   = 25'b1111100000000000000011111;
localparam [24:0] X_MID   = 25'b0000011111111111111100000;
localparam [24:0] S_MID   = 25'b1111111111111111111111111;
localparam [24:0] S_STEM  = 25'b0000000000111110000000000;


// creates correct rows for the top and bottom sections of aliens
logic in_top, in_bot;
assign in_top = (row >= 10'd10)  && (row < 10'd30);
assign in_bot = (row >= 10'd450) && (row < 10'd470);

// gives each alien a spot in the top or bottom row
logic [9:0] al_py;
assign al_py = in_top ? (row - 10'd10) : (row - 10'd450);

// drawing the two types of aliens using combinations of bitmaps made above
logic [24:0] sprite_x, sprite_s;
assign sprite_x = (al_py[4:0] < 5'd5 || al_py[4:0] >= 5'd15) ? X_LEG : X_MID;
assign sprite_s = (al_py[4:0] < 5'd5)  ? X_MID  :
                  (al_py[4:0] < 5'd10) ? S_MID  :
                  (al_py[4:0] < 5'd15) ? S_STEM : S_MID;


// al_on delayed one clock cycle so the aliens line up with the text
// because it comes out of the block RAM one clock cycle later
logic al_on, al_q;
assign al_on = valid && (in_top || in_bot) && (col[4:0] < 5'd25)
            && (col[5] ? sprite_s[col[4:0]] : sprite_x[col[4:0]]);

always_ff @(posedge clk) al_q <= al_on;

// render the image on the screen, the words and aliens are white
// and the the score on the screen uses rgb_score and is written on top of the other images
always_comb begin
    rgb = 6'd0;
    if (text_on || al_q)        rgb = 6'b111111;
    if (rgb_score != 6'd0)      rgb = rgb_score;
end

endmodule