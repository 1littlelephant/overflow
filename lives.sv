/* 
lives.sv
logic for keeping track of how many lives the player has
    creates the heart bitmap and the location of each heart on the screen
    tracks player's lives and "dead" logic
called from game_run_pattern.sv
*/

module lives(
    input logic clk,
    input logic hit,
    input logic [9:0] row,
    input logic [9:0] col,
    input logic valid,
    input logic reset,
    output logic [5:0] rgb_3,
    output logic [5:0] rgb_2,
    output logic [5:0] rgb_1,
    output logic dead,
);

// num_lives is 2 bits to store values 0 to 3
logic [1:0] num_lives;

// position of pixels for heart 3, the one that is lost if all the lives are gone
logic [9:0] heart_y_3;
assign heart_y_3 = col - 10'd610;
logic in_heart_3;
assign in_heart_3 = valid && (col >= 10'd610) && (col < 10'd635) && (row >= 10'd5) && (row < 10'd25);

// position of pixels for heart 2
logic [9:0] heart_y_2;
assign heart_y_2 = col - 10'd580;
logic in_heart_2;
assign in_heart_2 = valid && (col >= 10'd580) && (col < 10'd605) && (row >= 10'd5) && (row < 10'd25);

// position of pixels for heart 3, the first heart lost
logic [9:0] heart_y_1;
assign heart_y_1 = col - 10'd550;
logic in_heart_1;
assign in_heart_1 = valid && (col >= 10'd550) && (col < 10'd575) && (row >= 10'd5) && (row < 10'd25);

// bit map for the heart, all three look the same on the screen
logic [24:0] heart_sprite;
always_comb begin
    case (row)
    5'd05: heart_sprite = 25'b1111111111000001111111111;
    5'd06: heart_sprite = 25'b1111111111000001111111111;
    5'd07: heart_sprite = 25'b1111111111000001111111111;
    5'd08: heart_sprite = 25'b1111111111000001111111111;
    5'd09: heart_sprite = 25'b1111111111000001111111111;
    5'd10: heart_sprite = 25'b1111111111111111111111111;
    5'd11: heart_sprite = 25'b1111111111111111111111111;
    5'd12: heart_sprite = 25'b1111111111111111111111111;
    5'd13: heart_sprite = 25'b1111111111111111111111111;
    5'd14: heart_sprite = 25'b1111111111111111111111111;
    5'd15: heart_sprite = 25'b0000011111111111111100000;
    5'd16: heart_sprite = 25'b0000011111111111111100000;
    5'd17: heart_sprite = 25'b0000011111111111111100000;
    5'd18: heart_sprite = 25'b0000011111111111111100000;
    5'd19: heart_sprite = 25'b0000011111111111111100000;
    5'd20: heart_sprite = 25'b0000000000111110000000000;
    5'd21: heart_sprite = 25'b0000000000111110000000000;
    5'd22: heart_sprite = 25'b0000000000111110000000000;
    5'd23: heart_sprite = 25'b0000000000111110000000000;
    5'd24: heart_sprite = 25'b0000000000111110000000000;
    default: heart_sprite = 25'd0;
    endcase
end

// Returns signals based on whether the heart has a pixel to be rendered
always_comb begin
    if (in_heart_3 && heart_sprite[5'd24 - heart_y_3[4:0]] && (num_lives >= 2'b01)) begin
        // makes the pixels on the screen red if they are inside the heart and it is still on
        rgb_3 = 6'b110000;
    end else begin
        rgb_3 = 6'b000000;
    end

    if (in_heart_2 && heart_sprite[5'd24 - heart_y_2[4:0]] && (num_lives >= 2'b10)) begin
        rgb_2 = 6'b110000;
    end else begin
        rgb_2 = 6'b000000;
    end
    
    if (in_heart_1 && heart_sprite[5'd24 - heart_y_1[4:0]] && (num_lives >= 2'b11)) begin
        rgb_1 = 6'b110000;
    end else begin
        rgb_1 = 6'b000000;
    end

end

always_ff @(posedge clk) begin

    // changes the lives based on the hit logic, determining whether the ship has been 
    // hit by an alien bullet
    // game_run_pattern calls this logic ship_hit, and makes it on if the ship gets hit by an enemy bullet
    if (hit && (num_lives > 0)) begin
        num_lives <= num_lives - 2'd1;
    end

    // when the game needs to reset (when game over or the player wins) the lives are reset to 3
    if (reset) num_lives <= 2'b11;
end

// dead happens when the number of lives is 0, game_run_pattern calls this dead_lives
assign dead = (num_lives == 2'b00);

endmodule