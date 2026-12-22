/* 
mover.sv
logic for anything that moves on screen
    determines how many bullets of each type there can be and which is the next to spawn
    implements spawn rate of alien bullets and their random spawn locations
    calculates the alien bullet speed
    maps player input to ship functionality
    determines the maximum firing rate of player bullets and the ship's speed
calls bullet.sv, al_bullet.sv
called from game_run_pattern.sv
*/

module mover (
    input logic clk,
    input logic [7:0] buttons,
    input logic alien_hit,
    input logic ship_hit,
    input logic reset,
    input logic [3:0] score_hundo,
    input logic [3:0] score_ones,
    input logic [3:0] score_tens,
    input logic hard,
    input logic stop,
    output logic [9:0] column,
    output logic [9:0] location,
    output logic [9:0] x_pos = 10'd300,
    output logic ship_bullet_on,
    output logic al_bullet_on,
    output logic [2:0] hard_speed
);

    // One counter cycle is one "tick"
    logic [18:0] counter;
    logic [15:0] random = 16'd0;
    logic tick;
    assign tick = (counter == 19'd18);

    // Max instances of bullets on screen at once
    logic [7:0] num_al_bullets = 25;
    // Velocity of the bullets
    logic [3:0] speed = 0;
    // Intermediate variable to translate 10's digits into more usable speed calculations
    logic [2:0] hard_speed;
    
    always_comb begin    
        if (hard) begin
            hard_speed = (score_tens + (10 * score_hundo) - 6);
        end else begin
            hard_speed = 0;
        end
        // Speed equations for hard level
        if (hard) begin
            speed = 6 + hard_speed + (hard_speed > 2) + (hard_speed > 3) + (2 * (hard_speed > 4));
        end else begin
            speed = 3 + (score_tens / 2) + (score_tens > 4);      
        end
    end

    logic [23:0] al_period;

    // rate of fire based on al_period time, lookup table takes less logic
    // gates. Caluculated with (2^19)480/((max_bullets)(speed + 1)),
    // describing given max bullets and bullet speed, how often should bullets
    // be fired?
    always_comb begin
        case(speed)
            //calculated for 20 bullets
            4'd0: al_period = 12582910;
            4'd1: al_period = 6291456;
            4'd2: al_period = 4194304;
            4'd3: al_period = 3135728;
            4'd4: al_period = 2516582;
            4'd5: al_period = 2097152;
            //calculated for 24 bullets
            4'd6: al_period = 1497966;
            4'd7: al_period = 1310720;
            4'd8: al_period = 1165084;
            4'd9: al_period = 1048576;
            4'd10: al_period = 953251;
            4'd11: al_period = 873813;
            4'd12: al_period = 806597;
            4'd13: al_period = 748983;
            4'd14: al_period = 699051;
            4'd15: al_period = 655360;
            default: al_period = 873813;
        endcase
    end
    // al_timer keeps track of of a resetting timer that increases every
    // clk cycle, shooting when it hits given al_period value
    logic [23:0] al_timer = 24'd0;
    // Keeps track of what the next bullet will be (becuase each alien bullet
    // is indexed)
    logic [4:0]  al_next  = 5'd0;
    logic al_fire;
    assign al_fire = (al_timer >= al_period - 1);
    
    // one-clock pulse when button 7 is pressed (active-low)
    logic [2:0] sync = 3'b111;
    logic       press;
    assign press = sync[2] && !sync[1];

    // each press fires the next bullet, next keeps track of what the next bullet
    // will be (becuase each bullet is indexed)
    logic [2:0] next = 3'd0;
    // reload time prevents spam
    logic [22:0] reload = '1;
    always_ff @(posedge clk) begin
        if (reload < '1) begin
            reload <= reload + 1;
        end else if (press) begin
            next <= next + 1;
            reload <= '0;
        end
    end

    logic [7:0] ship_on;
    // creation of the 8 bullet instances 
    for (genvar i = 0; i < 8 ; i = i + 1) begin : bullets
        bullet b (
            .clk(clk),
            .counter(tick),
            .fire(press && (next == i) && (reload == '1)),
            .x_pos(x_pos + 10'd11),      // middle of the ship
            .location(location),
            .column(column),
            .hit(alien_hit),
            .reset(reset),
            .stop(stop),
            .on(ship_on[i]),
            .hard(hard)
        );
    end 
    assign ship_bullet_on = |ship_on;

    
    logic [24:0] al_on;
    // creation of the 25 alien bullet instances
    for (genvar i = 0; i < 25; i = i + 1) begin : al_bullets
        al_bullet b (
            .clk(clk),
            .counter(tick),
            .x_pos(random[9:0]),      // top of the screen
            .location(location),
            .column(column),
            .on(al_on[i]),
            .reset(reset),
            .stop(stop),
            .hit(ship_hit),
            .fire(al_fire && al_next == i),
            .speed(speed)
        );
    end 
    assign al_bullet_on = |al_on;

    always_ff @(posedge clk) begin
        counter <= counter + 1;
        sync <= {sync[1:0], buttons[7]};

        // "random" number generated each frame
        random <= {random[14:0], ~(random[15] ^ random[14] ^ random[12] ^ random[3])};
        // If the timer hits the given period, reset timer, else increase value
        al_timer <= al_fire ? '0 : al_timer + 24'd1;
        // if the alien fires make note of the next bullet to use
        if (al_fire) al_next <= (al_next == num_al_bullets - 1) ? 5'd0 : al_next + 5'd1;

        // The ship can move 4 times a tick
        if ((counter == '0) || (counter == 19'd131072) ||
            (counter == 19'd262144) || (counter == 19'd393216)) begin
            // press right
            if (!buttons[0] && x_pos != 613) begin
                x_pos <= x_pos + 1;
            end
            // press left
            else if (!buttons[1] && x_pos != 0) begin
                x_pos <= x_pos - 1;
            end
        end

        if (reset) x_pos <= 10'd300;
    end


endmodule
