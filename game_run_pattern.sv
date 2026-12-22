/* 
game_run_pattern.sv
logic for the run screen (when the game is being played)
    draws the ship and aliens and determines which have been hit
    keeps track of how many aliens are alive, where they are, and how they move
    draws the hearts and ends the game if all lives are gone
    contains reset functionality
calls mover.sv, lives.sv, score.sv
called from vga.sv
*/


module game_run_pattern(
    // 25.175 MHz frequency clk
    input logic clk,
    // Whether pixel will be on the VGA or not
    input logic valid,
    input logic [9:0] row,
    input logic [9:0] col,

    // variable to pass into mover module
    input logic [7:0] buttons,

    input logic reset,
    input logic hard_reset,

    input logic hard,
    input logic stop,

    output logic [5:0] rgb,
    output logic dead,
    output logic [3:0] score_hundo = 4'd0,
    output logic [3:0] score_tens = 4'd0,
    output logic [3:0] score_ones = 4'd0,
    output logic game_win = 0
);

// dead because of lives or dead because of alien
logic dead_lives;
logic dead_alien;
assign dead = (dead_lives || dead_alien);

// initial setup of the block, (which way it will move, starting position)
logic [9:0] block_pos_x = 10'd64;
logic [9:0] block_pos_y = 10'd6;
logic [24:0] timer = 25'd0;

// Determines whether the aliens should be moving left or right
// 1 means it should move right, 0 means it should move left
logic move_side = 1;

// Initial ship position 
logic [9:0] y_pos = 10'd455;
logic [9:0] x_pos;

// The current highest row beaten
logic [2:0] row_alien = 0;

//alien's position relative to the screen
logic [9:0] al_rel_x;
logic [9:0] al_rel_y;
assign al_rel_x = (col - block_pos_x);
assign al_rel_y = (row - block_pos_y);

// which pixel inside the alien
logic [4:0] al_pix_x;
logic [4:0] al_pix_y;
assign al_pix_x = al_rel_x [4:0];
assign al_pix_y = al_rel_y [4:0];

// alien's position in the block
logic [3:0] al_num_in_row;
logic [2:0] al_num_col;
assign al_num_in_row = al_rel_x [8:5];
assign al_num_col = al_rel_y [7:5];

// number of aliens alive
logic [79:0] alive = {16'hFFFF, 16'h7FFE, 16'h3FFC, 16'h1FF8, 16'h0FF0} ;

//if in the alien spot, not the space in between aliens
logic in_box;
assign in_box = valid && 
 ((col >= block_pos_x) && (col < block_pos_x + 10'd512)
 && (row >= block_pos_y) && (row < block_pos_y + 10'd160))
 && ((al_pix_x < 25) && (al_pix_y < 20));

logic ship_bullet_on;
logic al_bullet_on;

logic alien_hit;

// invincibility timer and blinker
logic [23:0] invincible = 24'd0;
logic blink_on;
assign blink_on = (invincible == 0) || invincible[21];

// always start with 3 lives
logic [1:0] num_lives = 2'b11; 
logic [5:0] heart_rgb_3;
logic [5:0] heart_rgb_2;
logic [5:0] heart_rgb_1;

// alternating alien logic
logic alien_type;
assign alien_type = al_num_in_row[0] ^ al_num_col[0];
logic alien_pixel;
assign alien_pixel = alien_type ? alien_x2[al_pix_x] : alien_x[al_pix_x];

// Takes care of most things that move
mover mover_inst(
    .clk(clk),
    .buttons(buttons),
    .reset(reset),
    .column(col),
    .location(row),
    .score_hundo(score_hundo),
    .score_tens(score_tens),
    .score_ones(score_ones),
    .hard_speed(hard_speed),
    .hard(hard),
    .x_pos(x_pos),
    .ship_bullet_on(ship_bullet_on),
    .alien_hit(alien_hit),
    .ship_hit(ship_hit),
    .al_bullet_on(al_bullet_on),
    .stop(stop)
);

// takes care of logic for losing lives
lives lives(
    .clk(clk),
    .hit(ship_hit),
    .valid(valid),
    .row(row),
    .col(col),
    .rgb_3(heart_rgb_3),
    .rgb_2(heart_rgb_2),
    .rgb_1(heart_rgb_1),
    .reset(reset),
    .dead(dead_lives)
);

// calculates and displays the score
logic [5:0] rgb_score;
score score (
    .clk(clk),
    .row(row),
    .col(col),
    .score_hundo(score_hundo),
    .score_tens(score_tens),
    .score_ones(score_ones),
    .valid(valid),
    .reset(reset),
    .rgb(rgb_score)
);

// spaceship bitmap, reduced to save logic cells
logic [24:0] spaceship;
always_comb begin
    case (row)
        10'd455, 10'd456, 10'd457, 10'd458, 10'd459: spaceship = 25'b0000000000111110000000000;
        10'd460, 10'd461, 10'd462, 10'd463, 10'd464: spaceship = 25'b0000011111111111111100000;
        10'd465, 10'd466, 10'd467, 10'd468, 10'd469: spaceship = 25'b1111111111111111111111111;
        10'd470, 10'd471, 10'd472, 10'd473, 10'd474: spaceship = 25'b1111100000000000000011111;
        default: spaceship = 25'd0;
    endcase
end 

// bullet bitmap based on ship's position when fired
logic [5:0] bullet;
always_comb begin
    case (row)
        x_pos, (x_pos + 1), (x_pos + 2), (x_pos + 3), (x_pos + 4): bullet = 6'b11111;
        default: bullet = 6'b00000;
    endcase
end 

//first alien bitmap, reduced to save logic cells
logic [24:0] alien_x;
always_comb begin
    case (al_pix_y)
        5'd00, 5'd01, 5'd02, 5'd03, 5'd04, 5'd15, 5'd16, 5'd17, 5'd18, 5'd19: alien_x = 25'b1111100000000000000011111;
        5'd05, 5'd06, 5'd07, 5'd08, 5'd09, 5'd10, 5'd11, 5'd12, 5'd13, 5'd14: alien_x = 25'b0000011111111111111100000;
        default: alien_x = 25'd0;
    endcase
end

//second alien bitmap, reduced to save logic cells
logic [24:0] alien_x2;
always_comb begin
    case (al_pix_y)
        5'd00, 5'd01, 5'd02, 5'd03, 5'd04: alien_x2 = 25'b0000011111111111111100000;
        5'd05, 5'd06, 5'd07, 5'd08, 5'd09, 5'd15, 5'd16, 5'd17, 5'd18, 5'd19: alien_x2 = 25'b1111111111111111111111111;
        5'd10, 5'd11, 5'd12, 5'd13, 5'd14: alien_x2 = 25'b0000000000111110000000000;
        default: alien_x2 = 25'd0;
    endcase
end

// high when a ship bullet shares a pixel with an alive alien
assign alien_hit = in_box && alien_pixel && alive[{al_num_col, al_num_in_row}];

logic [4:0] spaceship_count;
assign spaceship_count = (col - x_pos);

// Rendering ship pixels
logic ship_pixel;
assign ship_pixel = valid && (row >= y_pos) && (row < y_pos + 20) && (col >= x_pos) && (col < x_pos + 25) && spaceship[spaceship_count];

// Logic for getting hit
logic ship_touch;
assign ship_touch = ship_pixel && al_bullet_on;
logic ship_hit;
assign ship_hit = ship_touch && (invincible == 0);

logic [4:0] alien_count;
assign alien_count = col - 10'd308;

always_comb begin
    rgb = 6'd0;
    if (in_box && alien_pixel && alive[{al_num_col, al_num_in_row}]) begin
        rgb = 6'b111111;
    end
    
    // Rendering aliens
    if(row < 480 && (row >= y_pos) && (row < (y_pos + 20)) && valid == 1) begin
        if ((col >= x_pos) && (col < (x_pos+25))) begin
            if((spaceship[spaceship_count] == 1) && blink_on) begin
                rgb = 6'b111111;
            end else begin
                rgb = 6'd0;
            end
        end  
    end

    // turns on correct number of hearts for lives
    if (heart_rgb_3 != 6'd0) rgb = heart_rgb_3;
    if (heart_rgb_2 != 6'd0) rgb = heart_rgb_2;
    if (heart_rgb_1 != 6'd0) rgb = heart_rgb_1;

    if (rgb_score != 6'd0) rgb = rgb_score;
    
    // assigns colors to ship and alien bullets
    if (ship_bullet_on && valid) begin
        rgb = 6'b001111; // teal
    end
    if (al_bullet_on && valid) begin
        rgb = 6'b110000; // red
    end
end

// A variable to keep track of the variables that will always reset
logic always_reset;
assign always_reset = reset || hard_reset;

// Logic for how fast the aliens will move based on the difficulty of the game
// in hard mode
logic [2:0] hard_speed;
logic [24:0] alien_period;
always_comb begin
    case (hard_speed)
        3'd0: alien_period = 25'd18874366;
        3'd1: alien_period = 25'd15000000;
        3'd2: alien_period = 25'd11000000;
        3'd3: alien_period = 25'd9000000;
        3'd4: alien_period = 25'd7000000;
        3'd5: alien_period = 25'd4000000;
        default: alien_period = 25'd6000000;
    endcase
end

always_ff @(posedge clk) begin

    // Logic for alien movement
    if ((timer == alien_period) && (stop == 0)) begin 
        // reset timer on move
        timer <= 25'd0;

        // start by going right until block hits the edge, 
        // then go down and move left until edge, go down, repeat

        // if statment controls the alien block's speed
        if (move_side == 1) begin
            if (block_pos_x >= 10'd128) begin
                move_side <= 0;
                block_pos_y <= block_pos_y + 10'd32;
            end else begin
                block_pos_x <= block_pos_x + 10'd8;
            end 
        end else begin
            if (block_pos_x <= 10'd0) begin
                move_side <= 1;
                block_pos_y <= block_pos_y + 10'd32;
            end else begin
                block_pos_x <= block_pos_x - 10'd8;
            end 
        end 
    end else begin
        // timer increments by 1 each clock cycle
        timer <= timer + 25'd1;
    end 

    // Conditions for winning the game
    if (((score_tens == 4'd6) && (hard == 0)) || ((score_tens == 4'd2) && (hard == 1))) begin
        game_win <= 1;
    end else begin
        game_win <= 0;
    end

    //game ends game when aliens on same line as ship
    if (block_pos_y >= 10'd313 + ((row_alien) * 32)) begin 
        dead_alien <= 1;
    end 

    // Killing an alien and increasing score
    if (ship_bullet_on && alien_hit) begin
        alive[{al_num_col, al_num_in_row}] <= 1'b0;
        if ((score_tens == 4'd9) && (score_ones == 4'd9)) begin
            score_hundo <= score_hundo + 4'd1;
            score_tens <= 4'd0;
            score_ones <= 4'd0;
        end else if (score_ones == 4'd9) begin
            score_tens <= score_tens + 4'd1;
            score_ones <= 4'd0;
        end else begin
            score_ones <= score_ones + 4'd1;
        end
    end

    // ship blinks and becomes invincible when hit for a short period of time
    if (ship_hit) invincible <= 24'd16_000_000;
    else if (invincible != 0) invincible <= invincible - 24'd1;

    // Things that reset when switching from easy to hard, and from hard to easy
    if (always_reset) begin
        move_side <= 1;
        block_pos_x <= 10'd64;
        block_pos_y <= 10'd6;
        timer <= 25'd0;
        y_pos <= 10'd455;
        alive <= {16'hFFFF, 16'h7FFE, 16'h3FFC, 16'h1FF8, 16'h0FF0};
        game_win <= 0;
        invincible <= 0;
        dead_alien <= 0;
        row_alien <= 5;
    end

    // Things that reset when going from hard to easy
    if (reset) begin
        score_hundo <= 0;
        score_tens <= 0;
        score_ones <= 0;
    end

    // Logic for the furthest/deepest enemy line killed, to help with determining
    // when the player loses to aliens being on the same row
    if (alive[79:0] == '0) begin
        row_alien <= 0;
    end else if (alive [63:0] == '0) begin
        row_alien <= 1;
    end else if (alive[47:0] == '0) begin
        row_alien <= 2;
    end else if (alive[31:0] == '0) begin
        row_alien <= 3;
    end else if (alive[15:0] == '0) begin
        row_alien <= 4;
    end 

end 

endmodule
