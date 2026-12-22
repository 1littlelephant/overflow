/* 
score.sv
logic for keeping track of the player's score
    determines 1s, 10s, and 100s place digit and the location of each place on the screen
    creates bitmaps for each digit 0-9
    draws score on VGA
called from game_run_pattern.sv, game_over.sv
*/

module score #(
    // parameters that hold value of the leftmost column for each digit
    parameter logic [9:0] HUNDO_X = 10'd5,
    parameter logic [9:0] TENS_X = 10'd35,
    parameter logic [9:0] ONES_X = 10'd65,
    // holds the value of the top row for all the digits
    parameter logic [9:0] TOP_Y  = 10'd5
)(
    input logic clk,
    input logic [9:0] row,
    input logic [9:0] col,
    input logic [3:0] score_tens,
    input logic [3:0] score_ones,
    input logic [3:0] score_hundo,
    input logic valid,
    input logic reset,
    output logic [5:0] rgb
);

// logic for the positioning of the three digits in the score on the playing screen
logic in_num_one;
assign in_num_one = valid && (col >= ONES_X) && (col < ONES_X + 10'd20) && (row >= TOP_Y) && (row < TOP_Y + 10'd25);

logic [9:0] one_x;
assign one_x = col - ONES_X;

logic in_num_ten;
assign in_num_ten = valid && (col >= TENS_X) && (col < TENS_X + 10'd20) && (row >= TOP_Y) && (row < TOP_Y + 10'd25);

logic [9:0] ten_x;
assign ten_x = col - TENS_X;

logic in_num_hundo;
assign in_num_hundo = valid && (col >= HUNDO_X) && (col < HUNDO_X + 10'd20) && (row >= TOP_Y) && (row < TOP_Y + 10'd25);


logic [9:0] hundo_x;
assign hundo_x = col - HUNDO_X;

// digit will be the number to display in each digit depending on which digit the screen is rendering
logic [3:0] digit;
// gx becomes col, also called col in game_run_pattern, minus the leftmost column for each digit
// gy is the row, called row in game_run_pattern, minus the top row of the numbers
logic [9:0] gx, gy;                  
always_comb begin
    if (in_num_hundo) begin
        digit = score_hundo;
        gx = col - HUNDO_X;
    end else if (in_num_ten) begin
        digit = score_tens;
        gx = col - TENS_X;
    end else begin
        digit = score_ones;
        gx = col - ONES_X;
    end
    gy = row - TOP_Y;
end

// column in the number, 0 to 3 because there are 4 columns, 20 pixels
logic [1:0] bcol;     
// row in the number, 0 to 4, 5 rows, 25 pixels               
logic [2:0] brow; 

// determines if the screen is rendering inside each digit, using the last five bits of gx and gy
always_comb begin
    if      (gx[4:0] >= 5'd15) bcol = 2'd3;
    else if (gx[4:0] >= 5'd10) bcol = 2'd2;
    else if (gx[4:0] >= 5'd5)  bcol = 2'd1;
    else                       bcol = 2'd0;

    if      (gy[4:0] >= 5'd20) brow = 3'd4;
    else if (gy[4:0] >= 5'd15) brow = 3'd3;
    else if (gy[4:0] >= 5'd10) brow = 3'd2;
    else if (gy[4:0] >= 5'd5)  brow = 3'd1;
    else                       brow = 3'd0;
end

logic [19:0] digit_bits;
always_comb begin
    case (digit)
        // reduced version of bitmaps to save logic cells on the FPGA
        // each bit represents 5 pixels, every 5 bits is a new row in the number
        4'd0: digit_bits = 20'b1111_1001_1001_1001_1111;   // 0
        4'd1: digit_bits = 20'b1100_0100_0100_0100_1110;   // 1
        4'd2: digit_bits = 20'b1111_0001_1111_1000_1111;   // 2
        4'd3: digit_bits = 20'b1111_0001_1111_0001_1111;   // 3
        4'd4: digit_bits = 20'b1001_1001_1111_0001_0001;   // 4
        4'd5: digit_bits = 20'b1111_1000_1111_0001_1111;   // 5
        4'd6: digit_bits = 20'b1111_1000_1111_1001_1111;   // 6
        4'd7: digit_bits = 20'b1111_0001_0001_0001_0001;   // 7
        4'd8: digit_bits = 20'b1111_1001_1111_1001_1111;   // 8
        4'd9: digit_bits = 20'b1111_1001_1111_0001_0001;   // 9
        default: digit_bits = 20'd0;
    endcase
end

logic pixel_on;
// assigns a 1 to pixel_on if the pixel should be, using the row and column determined by gy and gx
// and digit_bits, which is the bitmap for which number should be shown, based on digit, which
// is determined from each digit of the score, and the logic for that is in game_run_pattern
assign pixel_on = digit_bits[5'd19 - {brow, bcol}];

// makes the screen pixels white if they are in the space for any of the digits, 
// and pixel_on is high, which determines which number it should be 
// The score updates on the rising edge of each clock tick
always_ff @(posedge clk) begin
    if ((in_num_one || in_num_ten || in_num_hundo) && pixel_on)
        rgb <= 6'b111111;
    else
        rgb <= 6'b000000;
end

endmodule
