/* 
nes_reader.sv
first implemented during Ainsley's lab 7
logic for NES controller inputs
    creates a new timer for controller and syncs the input to the FPGA clock
    takes in the 8-bits of information coming from the controller and puts it into a usable array
called from top.sv
*/

module nes_reader(
    input  logic       clk,         
    input  logic       nes_data,    
    output logic       nes_latch,   
    output logic       nes_clock,   
    output logic [7:0] buttons     
);

    // timer for NES reader, repeats every 2^20 = 1,048,576 clock cycles
    // 1,048,576 / 48 MHz HSOSC clock ~= 21.8 ms --> 45.8 Hz
    logic [19:0] counter; 

    // add 1 to counter at every clock edge
    always_ff @(posedge clk) begin
        counter <= counter + 1;
    end
 
    // clock slow enough to work with the controller
    logic NESclk;
    assign NESclk = counter[8];

    // changes once per NESclk period
    logic [10:0] NEScount;
    assign NEScount = counter[19:9];

    // high for one NESclk period
    assign nes_latch = (NEScount == 11'h7FF);

    // NESclk is always high, so output nes_clock is high for 8 periods when NEScount is in range
    assign nes_clock = NESclk & (NEScount >= 11'd1) & (NEScount <= 11'd8);
 
    logic sample_now;
    logic [7:0] shift;
 
    // high for one FPGA clock edge per NESclk period
    assign sample_now = (counter[8:0] == 9'd255) && (NEScount >= 11'd1) && (NEScount <= 11'd8);
 
    always_ff @(posedge clk) begin
        // logic to take controller inputs synchronized with both clocks
        if (sample_now) begin
            // shift register to read each bit
            shift <= {shift[6:0], nes_data};
            // buttons updates after all 8 inputs have been read            
            if (NEScount == 11'd8)
                buttons <= {shift[6:0], nes_data};
        end
    end
 
endmodule