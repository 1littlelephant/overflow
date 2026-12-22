/* 
bullet.sv
controls the 8 bullets the player can shoot
    whether a bullet is on or off, its spawn position, 
    movement, and despawn logic
called from mover.sv
*/

module bullet (
    input logic clk,
    input logic counter,
    input logic fire,
    input logic [9:0] x_pos,
    input logic [9:0] location,
    input logic [9:0] column,
    input logic hit,
    input logic reset,
    input logic hard,
    input logic stop,
    output logic on
);

logic active = 1'b0;
// x and y positions of the bullet
logic [9:0] x;
logic [9:0] y;

always_ff @(posedge clk) begin 
    // firing from the ship
    if (fire) begin 
        active <= 1'b1;
        x <= x_pos; // x always starts as the x position of the ship when it was fired
        y <= 10'd449; // y is always the same row as the ship
    end else if (counter && active) begin
        // Checks whether it is offscreen to despawn, otherwise move up
        if (y < 10'd4) active <= 1'b0;
        else y <= y - 10'd4;
    end 

    // Logic for when the bullet should disappear (hit an alien or the game is stopped or reset)
    if (on && hit) begin
        active <= 1'b0;
    end
    if (reset) active <= 1'b0;
    if (stop) active <= 1'b0;
end 

// Checking if it is a pixel we want to render
assign on = active && column >= x && column < x + 10'd2 && location >= y && location < y + 10'd6;
endmodule 
