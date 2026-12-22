
/* 
al_bullet.sv
controls the bullets coming from the alien mothership
    whether a bullet is on or off, its random spawn position, 
    movement, and despawn logic
called from mover.sv
*/

module al_bullet (
    input logic clk,
    input logic counter,
    input logic [9:0] x_pos, // random column to have the bullet spawn on
    input logic [9:0] location,
    input logic [9:0] column,
    input logic fire,
    input logic reset,
    input logic hit,
    input logic [3:0] speed,
    input logic stop,
    output logic on
);

logic active = 1'b0;
// x and y positions of the bullet
logic [9:0] x;
logic [9:0] y;

always_ff @(posedge clk) begin 

    // Always check to make a new shot, or progress position on screen
    if (fire) begin 
        active <= 1'b1;
        x <= x_pos; // always spawns in a random column
        y <= 10'd4; // always spawns at the top row
    end else if (counter && active) begin
        // Checks whether it is offscreen to despawn, otherwise move down
        if (y > 10'd480) active <= 1'b0;
        else y <= y + 10'd1 + speed;
    end 

    // Logic for when the bullet should disappear (hit the ship or the game is stopped or reset)
    if (reset || stop || (hit && on)) active <= 1'b0;
end 

// returns when to render the bullet
assign on = active && column >= x && column < x + 10'd4 && location >= y && location < y + 10'd12;

endmodule 
