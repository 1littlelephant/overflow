/* 
win.sv
logic for the win screen
    displays the words and trophy in memory
    determines the right color for each pixel
called from vga.sv
*/

// called from vga
module win(
    input  logic       clk,
    input  logic       valid,
    input  logic [9:0] row,
    input  logic [9:0] col,
    output logic [5:0] rgb
);

// implement a counter for x and y instead of multiplying the size of each 
// pixel from the pixel art image to fit the size of the VGA

// there are 5 pixels on the VGA for every 1 pixel in the image, in both directions
logic [2:0] xs = 3'd0;
logic [2:0] ys = 3'd0;     

// there are 128 columns in the pixel art and 96 rows
logic [6:0] x  = 7'd0;
logic [6:0] y  = 7'd0;  

// logic that holds the value of valid from the previous clock cycle
logic valid_q = 1'b0;

always_ff @(posedge clk) begin
    // on each rising edge of the clock, valid is saved as the previous value for valid, in valid_q
    valid_q <= valid;

    // logic for traversing across the screen to draw the image, using the x, xs, and valid
    if (!valid) begin
        xs <= 3'd0;
        x  <= 7'd0;
    end else if (xs == 3'd4) begin
        xs <= 3'd0;
        x  <= x + 7'd1;
    end else begin
        xs <= xs + 3'd1;
    end

    // logic for traversing down the screen to draw the image, using y, ys, and valid/ valid_q
    if (row >= 10'd480) begin
        ys <= 3'd0;
        y  <= 7'd0;
    end else if (valid_q && !valid) begin
        if (ys == 3'd4) begin
            ys <= 3'd0;
            y  <= y + 7'd1;
        end else begin
            ys <= ys + 3'd1;
        end
    end
end

// the pixel art image exists in block RAM instead of as a bitmap built from the logic cells on the FPGA

// each word holds 16 art pixels of one row, with the most significant bit being the leftmost pixel in the row

// a column in the pixel art image is chunk x[6:4], bit x[3:0]

// there are 2 layers of the image, the white text that says YOU WIN
// and the cyan trophy, with a black cutout for the number 120


// the white text is in the pixel art rows 10 to 25
// this matches with address = {y[4:0], x[6:4]} (256 words)
// the layer is switched off unless y[6:5] = 0
logic [15:0] rom_w [0:255];

// the cyan trophy is in pixel art rows 35 to 90, so address = (y - 32) * 8 + chunk
// which is {y[6], y[4:0], x[6:4]} (512 words)
// it is switched off unless y = 32 to 95, which is when y[6] and y[5] differ
logic [15:0] rom_c [0:511];

integer i, r;
initial begin
    for (i = 0; i < 256; i = i + 1) rom_w[i] = 16'd0;
    for (i = 0; i < 512; i = i + 1) rom_c[i] = 16'd0;
    // white, row 10
    rom_w[10*8 + 1] = 16'h0060;
    rom_w[10*8 + 2] = 16'h61f8;
    rom_w[10*8 + 3] = 16'h6060;
    rom_w[10*8 + 4] = 16'h1999;
    rom_w[10*8 + 5] = 16'hff9c;
    rom_w[10*8 + 6] = 16'h1800;
    // white, row 11
    rom_w[11*8 + 1] = 16'h0060;
    rom_w[11*8 + 2] = 16'h63fc;
    rom_w[11*8 + 3] = 16'h6060;
    rom_w[11*8 + 4] = 16'h1999;
    rom_w[11*8 + 5] = 16'hff9c;
    rom_w[11*8 + 6] = 16'h1800;
    // white, row 12
    rom_w[12*8 + 1] = 16'h0060;
    rom_w[12*8 + 2] = 16'h670e;
    rom_w[12*8 + 3] = 16'h6060;
    rom_w[12*8 + 4] = 16'h1998;
    rom_w[12*8 + 5] = 16'h181e;
    rom_w[12*8 + 6] = 16'h1800;
    // white, row 13
    rom_w[13*8 + 1] = 16'h0060;
    rom_w[13*8 + 2] = 16'h6606;
    rom_w[13*8 + 3] = 16'h6060;
    rom_w[13*8 + 4] = 16'h1998;
    rom_w[13*8 + 5] = 16'h181e;
    rom_w[13*8 + 6] = 16'h1800;
    // white, row 14
    rom_w[14*8 + 1] = 16'h0060;
    rom_w[14*8 + 2] = 16'h6606;
    rom_w[14*8 + 3] = 16'h6060;
    rom_w[14*8 + 4] = 16'h1998;
    rom_w[14*8 + 5] = 16'h181f;
    rom_w[14*8 + 6] = 16'h1800;
    // white, row 15
    rom_w[15*8 + 1] = 16'h0070;
    rom_w[15*8 + 2] = 16'he606;
    rom_w[15*8 + 3] = 16'h6060;
    rom_w[15*8 + 4] = 16'h1998;
    rom_w[15*8 + 5] = 16'h181b;
    rom_w[15*8 + 6] = 16'h1800;
    // white, row 16
    rom_w[16*8 + 1] = 16'h003f;
    rom_w[16*8 + 2] = 16'hc606;
    rom_w[16*8 + 3] = 16'h6060;
    rom_w[16*8 + 4] = 16'h1998;
    rom_w[16*8 + 5] = 16'h181b;
    rom_w[16*8 + 6] = 16'h1800;
    // white, row 17
    rom_w[17*8 + 1] = 16'h001f;
    rom_w[17*8 + 2] = 16'h8606;
    rom_w[17*8 + 3] = 16'h6060;
    rom_w[17*8 + 4] = 16'h1998;
    rom_w[17*8 + 5] = 16'h181b;
    rom_w[17*8 + 6] = 16'h9800;
    // white, rows 18 to 19
    for (r = 18; r <= 19; r = r + 1) begin
        rom_w[r*8 + 1] = 16'h0006;
        rom_w[r*8 + 2] = 16'h0606;
        rom_w[r*8 + 3] = 16'h6060;
        rom_w[r*8 + 4] = 16'h1998;
        rom_w[r*8 + 5] = 16'h1819;
        rom_w[r*8 + 6] = 16'h9800;
    end
    // white, row 20
    rom_w[20*8 + 1] = 16'h0006;
    rom_w[20*8 + 2] = 16'h0606;
    rom_w[20*8 + 3] = 16'h6060;
    rom_w[20*8 + 4] = 16'h1998;
    rom_w[20*8 + 5] = 16'h1818;
    rom_w[20*8 + 6] = 16'hd800;
    // white, row 21
    rom_w[21*8 + 1] = 16'h0006;
    rom_w[21*8 + 2] = 16'h0606;
    rom_w[21*8 + 3] = 16'h6060;
    rom_w[21*8 + 4] = 16'h1998;
    rom_w[21*8 + 5] = 16'h1818;
    rom_w[21*8 + 6] = 16'hf800;
    // white, row 22
    rom_w[22*8 + 1] = 16'h0006;
    rom_w[22*8 + 2] = 16'h0606;
    rom_w[22*8 + 3] = 16'h6060;
    rom_w[22*8 + 4] = 16'h1ff8;
    rom_w[22*8 + 5] = 16'h1818;
    rom_w[22*8 + 6] = 16'hf800;
    // white, row 23
    rom_w[23*8 + 1] = 16'h0006;
    rom_w[23*8 + 2] = 16'h070e;
    rom_w[23*8 + 3] = 16'h70e0;
    rom_w[23*8 + 4] = 16'h0ff0;
    rom_w[23*8 + 5] = 16'h1818;
    rom_w[23*8 + 6] = 16'h7800;
    // white, row 24
    rom_w[24*8 + 1] = 16'h0006;
    rom_w[24*8 + 2] = 16'h03fc;
    rom_w[24*8 + 3] = 16'h3fc0;
    rom_w[24*8 + 4] = 16'h0661;
    rom_w[24*8 + 5] = 16'hff98;
    rom_w[24*8 + 6] = 16'h3800;
    // white, row 25
    rom_w[25*8 + 1] = 16'h0006;
    rom_w[25*8 + 2] = 16'h01f8;
    rom_w[25*8 + 3] = 16'h1f80;
    rom_w[25*8 + 4] = 16'h0661;
    rom_w[25*8 + 5] = 16'hff98;
    rom_w[25*8 + 6] = 16'h3800;
    // cyan, rows 35 to 38
    for (r = 3; r <= 6; r = r + 1) begin
        rom_c[r*8 + 2] = 16'h0003;
        rom_c[r*8 + 3] = 16'hffff;
        rom_c[r*8 + 4] = 16'hffff;
        rom_c[r*8 + 5] = 16'hc000;
    end
    // cyan, rows 39 to 40
    for (r = 7; r <= 8; r = r + 1) begin
        rom_c[r*8 + 2] = 16'h00f3;
        rom_c[r*8 + 3] = 16'hffff;
        rom_c[r*8 + 4] = 16'hffff;
        rom_c[r*8 + 5] = 16'hcf00;
    end
    // cyan, row 41
    rom_c[9*8 + 2] = 16'h030f;
    rom_c[9*8 + 3] = 16'hf9e0;
    rom_c[9*8 + 4] = 16'h0c03;
    rom_c[9*8 + 5] = 16'hf0c0;
    // cyan, row 42
    rom_c[10*8 + 2] = 16'h030f;
    rom_c[10*8 + 3] = 16'he1e0;
    rom_c[10*8 + 4] = 16'h0c03;
    rom_c[10*8 + 5] = 16'hf0c0;
    // cyan, row 43
    rom_c[11*8 + 2] = 16'h0303;
    rom_c[11*8 + 3] = 16'he1ff;
    rom_c[11*8 + 4] = 16'hccf3;
    rom_c[11*8 + 5] = 16'hc0c0;
    // cyan, rows 44 to 46
    for (r = 12; r <= 14; r = r + 1) begin
        rom_c[r*8 + 2] = 16'h0303;
        rom_c[r*8 + 3] = 16'hf9ff;
        rom_c[r*8 + 4] = 16'hccf3;
        rom_c[r*8 + 5] = 16'hc0c0;
    end
    // cyan, rows 47 to 48
    for (r = 15; r <= 16; r = r + 1) begin
        rom_c[r*8 + 2] = 16'h0303;
        rom_c[r*8 + 3] = 16'hf9e0;
        rom_c[r*8 + 4] = 16'h0cf3;
        rom_c[r*8 + 5] = 16'hc0c0;
    end
    // cyan, rows 49 to 51
    for (r = 17; r <= 19; r = r + 1) begin
        rom_c[r*8 + 2] = 16'h0303;
        rom_c[r*8 + 3] = 16'hf9e7;
        rom_c[r*8 + 4] = 16'hfcf3;
        rom_c[r*8 + 5] = 16'hc0c0;
    end
    // cyan, row 52
    rom_c[20*8 + 2] = 16'h00c3;
    rom_c[20*8 + 3] = 16'hf9e7;
    rom_c[20*8 + 4] = 16'hfcf3;
    rom_c[20*8 + 5] = 16'hc300;
    // cyan, rows 53 to 54
    for (r = 21; r <= 22; r = r + 1) begin
        rom_c[r*8 + 2] = 16'h00c3;
        rom_c[r*8 + 3] = 16'hc060;
        rom_c[r*8 + 4] = 16'h0c03;
        rom_c[r*8 + 5] = 16'hc300;
    end
    // cyan, row 55
    rom_c[23*8 + 2] = 16'h00c3;
    rom_c[23*8 + 3] = 16'hffff;
    rom_c[23*8 + 4] = 16'hffff;
    rom_c[23*8 + 5] = 16'hc300;
    // cyan, rows 56 to 57
    for (r = 24; r <= 25; r = r + 1) begin
        rom_c[r*8 + 2] = 16'h003c;
        rom_c[r*8 + 3] = 16'hffff;
        rom_c[r*8 + 4] = 16'hfffe;
        rom_c[r*8 + 5] = 16'h3c00;
    end
    // cyan, rows 58 to 59
    for (r = 26; r <= 27; r = r + 1) begin
        rom_c[r*8 + 3] = 16'hffff;
        rom_c[r*8 + 4] = 16'hfffe;
    end
    // cyan, rows 60 to 61
    for (r = 28; r <= 29; r = r + 1) begin
        rom_c[r*8 + 3] = 16'h1fff;
        rom_c[r*8 + 4] = 16'hfff8;
    end
    // cyan, rows 62 to 63
    for (r = 30; r <= 31; r = r + 1) begin
        rom_c[r*8 + 3] = 16'h07ff;
        rom_c[r*8 + 4] = 16'hffe0;
    end
    // cyan, rows 64 to 65
    for (r = 32; r <= 33; r = r + 1) begin
        rom_c[r*8 + 3] = 16'h01ff;
        rom_c[r*8 + 4] = 16'hff80;
    end
    // cyan, rows 66 to 67
    for (r = 34; r <= 35; r = r + 1) begin
        rom_c[r*8 + 3] = 16'h001f;
        rom_c[r*8 + 4] = 16'hf800;
    end
    // cyan, rows 68 to 73
    for (r = 36; r <= 41; r = r + 1) begin
        rom_c[r*8 + 3] = 16'h0007;
        rom_c[r*8 + 4] = 16'he000;
    end
    // cyan, rows 74 to 75
    for (r = 42; r <= 43; r = r + 1) begin
        rom_c[r*8 + 3] = 16'h001f;
        rom_c[r*8 + 4] = 16'hf800;
    end
    // cyan, rows 76 to 78
    for (r = 44; r <= 46; r = r + 1) begin
        rom_c[r*8 + 3] = 16'h007f;
        rom_c[r*8 + 4] = 16'hfe00;
    end
    // cyan, rows 79 to 80
    for (r = 47; r <= 48; r = r + 1) begin
        rom_c[r*8 + 3] = 16'h01ff;
        rom_c[r*8 + 4] = 16'hff80;
    end
    // cyan, rows 81 to 82
    for (r = 49; r <= 50; r = r + 1) begin
        rom_c[r*8 + 3] = 16'h1fff;
        rom_c[r*8 + 4] = 16'hfff8;
    end
    // cyan, rows 83 to 90
    for (r = 51; r <= 58; r = r + 1) begin
        rom_c[r*8 + 3] = 16'hffff;
        rom_c[r*8 + 4] = 16'hfffe;
    end
end

logic [15:0] w_word, c_word;
logic [3:0]  bit_q;
logic        w_q, c_q;

// block RAM is read on the clock's rising edge, so the pixel number and the layer
// flags are delayed by one clock to match
always_ff @(posedge clk) begin
    w_word <= rom_w[{y[4:0], x[6:4]}];
    c_word <= rom_c[{y[6], y[4:0], x[6:4]}];
    bit_q  <= x[3:0];
    w_q    <= valid && (y[6:5] == 2'b00);
    c_q    <= valid && (y[6] ^ y[5]);
end

// block that renders the image on the screen
always_comb begin
    rgb = 6'd0;
    if (valid) begin
        // cyan trophy
        if (c_q && c_word[~bit_q])      rgb = 6'b001111;   

        // white text
        else if (w_q && w_word[~bit_q]) rgb = 6'b111111;   
    end
end

endmodule