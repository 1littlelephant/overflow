/* 
vga.sv
first implemented during Micah's lab 7
logic for VGA display and finite state machine
    determines which screen to be on based on the current state
calls vga_timing.sv, start_screen.sv, game_run_pattern.sv, next_level.sv, win.sv, game_over.sv
called from top.sv
*/

module vga(
    input  logic       clk,        // 12 MHz
    input  logic [7:0] buttons,
    output logic       hsync,
    output logic       vsync,
    output logic [5:0] rgb
);
    logic       pll_clk;
    logic       valid;
    logic [9:0] row;
    logic [9:0] col;
    logic [5:0] rgb_start_screen;
    logic [5:0] rgb_game_over;
    logic [5:0] rgb_game;
    logic [5:0] rgb_win;
    logic [5:0] rgb_next_level;
    logic dead;
    logic game_win;
    logic [3:0] score_hundo;
    logic [3:0] score_ones;
    logic [3:0] score_tens;
    logic stop;

    // state names must differ from module names
    typedef enum logic [2:0] {S_START, S_RUN_EASY, S_SWITCH, S_RUN_HARD, S_OVER, S_WIN} statetype;
    statetype game_state, nextstate;

    // react once per press of buttons[4] (Start, active-low)
    logic [2:0] btn_sync;
    always_ff @(posedge pll_clk)
        btn_sync <= {btn_sync[1:0], buttons[4]};

    logic pressed;
    assign pressed = btn_sync[2] && !btn_sync[1];


    
    logic hard = 1'b0;

    logic reset;
    assign reset = (pressed && (game_state == S_START));
    // The reset when game goes to hard mode
    logic hard_reset;
    assign hard_reset = (pressed && (game_state == S_SWITCH));


    // FINITE STATE MACHINEE!!!!! Switches between start screen, easy mode,
    // a stage 1 complete screen, hard mode, game over, and a win screen.
    always_comb begin
        nextstate = game_state;
        case (game_state)
            S_START:  if (pressed) nextstate = S_RUN_EASY;
            S_RUN_EASY:   if (dead) begin
                nextstate = S_OVER;
            end else if (game_win) begin;
                nextstate = S_SWITCH;
            end
            S_SWITCH: begin 
                if (hard_reset) nextstate = S_RUN_HARD;
            end
            S_RUN_HARD: if (dead) begin
                nextstate = S_OVER;
            end else if (game_win) begin
                nextstate = S_WIN;
            end 
            S_OVER:  if (!buttons[6]) nextstate = S_START;
            S_WIN:  if (!buttons[6]) nextstate = S_START;
            default: nextstate = S_START;
        endcase
    end

    always_ff @(posedge pll_clk)
        game_state <= nextstate;

    // Relevant variables to be assigned for the states
    always_comb begin
        case (game_state)
            S_START:  begin
                rgb = rgb_start_screen;
                hard = 0;
                stop = 1;
            end
            S_RUN_EASY: begin  
                rgb = rgb_game;
                hard = 0;
                stop = 0;
            end 
            S_SWITCH: begin 
                rgb = rgb_next_level;
                hard = 0;  
                stop = 1;
            end 
            S_RUN_HARD: begin
                rgb = rgb_game;
                hard = 1;
                stop = 0;
            end
            S_OVER:  begin 
                rgb = rgb_game_over;
                hard = 0;
                stop = 1;
            end 
            S_WIN: begin
                rgb = rgb_win; 
                hard = 0;
                stop = 1;
            end
            default: begin
                rgb = rgb_game_over; 
                hard = 0;
                stop = 1;
            end
        endcase
    end

    // Creates a 25.125 MHz clk signal, used for VGA syncing
    mypll pll(.clock_in(clk), .clock_out(pll_clk));

    // Returns hsync and vsync signals, as well as other variables
    vga_timing timing(
        .clk(pll_clk),
        .hsync(hsync),
        .vsync(vsync),
        .valid(valid),
        .row(row),
        .col(col)
    );

    // Start screen instance
    start_screen start_screen(
        .clk(pll_clk),
        .valid(valid),
        .row(row),
        .col(col),
        .rgb(rgb_start_screen)
    ); 

    // Running the game  
    game_run_pattern run_screen(
        .clk(pll_clk),
        .valid(valid),
        .row(row),
        .col(col),
        .hard(hard),
        .buttons(buttons),
        .reset(reset),
        .hard_reset(hard_reset),
        .stop(stop),
        .rgb(rgb_game),
        .dead(dead),
        .score_hundo(score_hundo),
        .score_tens(score_tens),
        .score_ones(score_ones),
        .game_win(game_win)
    );

    // Other screens
    next_level next_level_screen (
        .clk(pll_clk),
        .valid(valid),
        .row(row),
        .col(col),
        .rgb(rgb_next_level)
    );

    win win_screen (
        .clk(pll_clk),
        .valid(valid),
        .row(row),
        .col(col),
        .rgb(rgb_win)
    );

    game_over over_screen(
        .clk(pll_clk),
        .valid(valid),
        .row(row),
        .col(col),
        .score_hundo(score_hundo),
        .score_tens(score_tens),     
        .score_ones(score_ones),    
        .rgb(rgb_game_over)
    );
endmodule
